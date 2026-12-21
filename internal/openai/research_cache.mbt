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
fn with_lease(raw : String, key : String?) -> String raise {
  guard @json.parse(raw) is Object(body) else { fail("Missing research body") }
  // Old checkpoints may contain dozens of identical read_evidence bodies.
  // Keep the call pairs and first verbatim result in the wire projection.
  // The exact rendered bytes, never the key alone, establish identity.
  if body.get("messages") is Some(Array(messages)) {
    let seen : Map[String, String] = Map([])
    for message in messages {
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
          let reference = ({ "same_result_as": first } : Json).stringify()
          if reference.length() < text.length() {
            part[field] = Json::string(reference)
          }
        } else {
          seen[text] = id
        }
      }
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
