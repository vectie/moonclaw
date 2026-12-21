///|
/// Keep the private KV lease inside one transport. Never put it on the
/// conversation, trace, tool receipts, completion objects or another turn.
pub fn research_transport(
  model : @model.Model,
  logger : @pino.Logger,
) -> ChatTransport {
  let lease : Ref[String?] = Ref(None)
  async fn(request, delta) {
    let body = with_lease(request.body, lease.val)
    send_chat_request(
      { ..request, body, },
      model~,
      logger~,
      on_text_delta=delta,
      on_usage=usage => {
        if usage is { "prompt_cache_key": String(ticket), .. } &&
          !ticket.is_empty() {
          lease.val = Some(ticket)
        }
      },
    )
  }
}

///|
/// A run of empty assistant calls followed only by identical tool data
/// teaches a restarted model to repeat the pattern, even with tools off.
/// Elide whole repeated batches inside one question, never part of a pair.
fn compact_research_calls(
  messages : Array[Json],
  repeated : Set[Int32],
) -> Array[Json] {
  let projected = []
  let mut next = 0
  for i, message in messages {
    if i < next {
      continue
    }
    if message is { "role": "assistant", "tool_calls": Array(calls), .. } &&
      (
        message is { "content": Null | String(""), .. } ||
        !(message is { "content": _, .. })
      ) &&
      !(message is { "reasoning_content": String(_), .. }) &&
      !calls.is_empty() &&
      i + calls.length() < messages.length() {
      let mut duplicate = true
      for j, call in calls {
        let at = i + 1 + j
        guard repeated.contains(at) &&
          call
          is {
            "id": String(id),
            "function": { "name": "read_evidence", .. },
            ..
          } &&
          messages[at] is { "role": "tool", "tool_call_id": String(actual), .. } &&
          actual == id else {
          duplicate = false
          break
        }
      }
      if duplicate {
        next = i + 1 + calls.length()
        continue
      }
    }
    projected.push(message)
  }
  projected
}

///|
fn with_lease(raw : String, key : String?) -> String raise {
  guard @json.parse(raw) is Object(body) else { fail("Missing research body") }
  // Old checkpoints may contain dozens of identical read_evidence bodies.
  // Keep the call pairs and first verbatim result in the wire projection.
  // The exact rendered bytes, never the key alone, establish identity.
  if body.get("messages") is Some(Array(messages)) {
    let seen : Map[String, String] = Map([])
    let repeated : Set[Int32] = Set([])
    for i, message in messages {
      if message is { "role": "user", .. } {
        seen.clear()
      }
      if message is Object(fields) &&
        message
        is {
          "role": "tool",
          "tool_call_id": String(id),
          "content": content,
          ..
        } {
        let (part, field, text) = match content {
          String(value) => (fields, "content", value)
          [Object(chunk)] if chunk.get("type") is Some(String("text")) &&
            chunk.get("text") is Some(String(value)) => (chunk, "text", value)
          _ => continue
        }
        if !text.has_prefix("{\"key\":") {
          continue
        }
        if seen.get(text) is Some(first) {
          repeated.insert(i)
          let reference = ({ "same_result_as": first } : Json).stringify()
          if reference.length() < text.length() {
            part[field] = Json::string(reference)
          }
        } else {
          seen[text] = id
        }
      }
    }
    if !repeated.is_empty() {
      body["messages"] = Json::array(compact_research_calls(messages, repeated))
    }
  }
  // cache_prompt forces the paged arena on LunaFlux. An answer-only
  // request cannot spend the new ticket. A changed tool schema also
  // invalidates the preceding prefix, so omit both fields in this case.
  if body.get("tools") is Some([_, ..]) {
    body["cache_prompt"] = true
    if key is Some(ticket) {
      body["prompt_cache_key"] = Json(ticket)
    }
  }
  Json::object(body).stringify()
}
