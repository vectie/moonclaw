///|
/// The deployment matches KV by prefix. Keep the evidence declarations
/// stable, even on a final answer that is forbidden to invoke a function.
pub fn research_transport(
  model : @model.Model,
  logger : @pino.Logger,
  conclude~ : () -> Bool = () => false,
) -> ChatTransport {
  async fn(request, delta) {
    let closed = conclude()
    let body = research_body(request.body, closed)
    let response = send_chat_request(
      { ..request, body, },
      model~,
      logger~,
      on_text_delta=delta,
    )
    if closed && response.choices.any(c => !c.message.tool_calls.is_empty()) {
      fail("Unexpected tool call after evidence collection ended")
    }
    response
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
fn research_body(raw : String, closed : Bool) -> String raise {
  guard @json.parse(raw) is Object(body) else { fail("Missing research body") }
  // Old checkpoints may contain dozens of identical read_evidence bodies.
  // Keep the call pairs and first verbatim result in the wire projection.
  // The exact rendered bytes, never the key alone, establish identity.
  if body.get("messages") is Some(Array(original)) {
    let messages = research_history(original)
    body["messages"] = Json::array(messages)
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
  if body.get("tools") is Some([_, ..]) {
    body["cache_prompt"] = true
    if closed {
      body["tool_choice"] = "none"
    }
  }
  Json::object(body).stringify()
}

///|
/// Only completed research turns are archival. Project one history of
/// decisions, not a replay of every prompt/catalog, read and wait. The
/// conversation, event cursor, branch parent and evidence receipts on disk
/// stay verbatim. Never alter a pending tool exchange.
fn research_history(messages : Array[Json]) -> Array[Json] {
  let users : Array[Int32] = []
  for i, message in messages {
    if message is { "role": "user", .. } {
      users.push(i)
    }
  }
  guard users.length() > 1 else { return messages }
  let current = users[users.length() - 1]
  let prompt = match messages[current] {
    { "content": String(raw), .. }
    | { "content": [{ "text": String(raw), .. }], .. } => raw
    _ => ""
  }
  let history : Array[(String, Bool)] = []
  let mut recognized = false
  let mut last_wait : String? = None
  let seen : Set[String] = Set([])
  for i in 1..<users.length() {
    let end = users[i] - 1
    let reply = messages[end]
    guard reply is { "role": "assistant", "content": content, .. } &&
      !(reply is { "tool_calls": [_, ..], .. }) else {
      return messages
    }
    let text = match content {
      String(t) | [{ "type": "text", "text": String(t), .. }] => t
      _ => return messages
    }
    // A legacy provider sometimes closed a turn with an unparsed
    // evidence invocation. It is neither a result nor an instruction.
    let trimmed = text.trim()
    if (
        trimmed.has_prefix("<invoke name=") || trimmed.has_prefix("<｜DSML｜")
      ) &&
      (trimmed.contains("read_evidence") || trimmed.contains("list_evidence")) {
      continue
    }
    let answer = @json.parse(text) catch { _ => Json::null() }
    if answer is { "action": "pass", .. } &&
      !(answer is { "thread": Object(_), .. }) {
      continue
    }
    guard answer is { "action": String(action), "thread": Object(thread), .. } &&
      answer is Object(fields) else {
      return messages
    }
    recognized = true
    let row : Map[String, Json] = { "action": Json(action) }
    for
      key in [
        "parent", "topic", "why", "refute", "need", "formula", "variable", "definition",
      ] {
      if fields.get(key) is Some(v) && !(v is (Null | String(""))) {
        row[key] = v
      }
    }
    for key in ["judgment", "question", "revision"] {
      if thread.get(key) is Some(v) {
        row[key] = v
      }
    }
    let revised = thread.contains("revision")
    if action == "pass" && !revised {
      // Retain the unresolved question without priming another pass.
      // A previous reason for waiting is stale once a receipt arrives.
      // Never show the same judgment as both an assistant answer and
      // part of the current question.
      let unresolved : Map[String, Json] = Map([])
      for key in ["judgment", "question"] {
        if row.get(key) is Some(String(t)) &&
          !t.is_blank() &&
          !prompt.contains(Json::string(t).stringify()) {
          unresolved[key] = Json(t)
        }
      }
      last_wait = if unresolved.is_empty() {
        None
      } else {
        Some(Json::object(unresolved).stringify())
      }
      continue
    }
    let value = Json::object(row).stringify()
    last_wait = None
    if !seen.contains(value) {
      seen.insert(value)
      history.push((value, revised))
    }
  }
  if last_wait is Some(value) {
    history.push((value, false))
  }
  if !recognized {
    return messages
  }
  // Bound the historical recap to one fresh question's wire footprint.
  // Keep the origin and latest judgment, then revisions before ordinary
  // steps. Omit whole records only; source pages stay available by receipt.
  let selected : Set[Int32] = Set([])
  let mut remaining = messages[current].stringify().length()
  for priority in [0, 1, 2] {
    for j in 0..<history.length() {
      let i = history.length() - 1 - j
      let (value, revised) = history[i]
      let rank = if i == 0 || j == 0 { 0 } else if revised { 1 } else { 2 }
      if rank == priority && (priority == 0 || value.length() <= remaining) {
        selected.insert(i)
        remaining -= value.length()
      }
    }
  }
  let result : Array[Json] = []
  for i in 0..<current {
    if messages[i] is { "role": "system" | "developer", .. } {
      result.push(messages[i])
    }
  }
  for i, item in history {
    if selected.contains(i) {
      result.push({
        "role": "user",
        "content": "已归档的研究判断，仅供追溯。以本次问题、原始证据与实际回执为准。",
      })
      result.push({ "role": "assistant", "content": item.0 })
    }
  }
  result.append(messages[current:].to_owned())
  result
}
