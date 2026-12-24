///|
test "closing a local evidence turn preserves declarations without a cache credential" {
  let chat : Json = { "messages": [{ "role": "user", "content": "paper" }] }
  assert_eq(@json.parse(research_body(chat.stringify(), false)), chat)
  let body = (
    {
      "messages": [{ "role": "user", "content": "paper" }],
      "tools": [{ "type": "function" }],
    } : Json).stringify()
  let cold = @json.parse(research_body(body, false))
  assert_true(cold is { "cache_prompt": true, .. })
  assert_false(cold is { "prompt_cache_key": _, .. })
  let hit = @json.parse(research_body(body, true))
  assert_true(
    hit
    is {
      "tool_choice": "none",
      "tools": [{ "type": "function", .. }],
      "messages": [{ "content": "paper", .. }],
      ..
    },
  )
  assert_false(hit is { "prompt_cache_key": _, .. })
  assert_eq(@json.parse(research_body(body, false)), cold)
}

///|
test "pre-upgrade duplicate observations keep their tool IDs and every distinct value" {
  let value = ({ "key": "x", "record": "original evidence" } : Json).stringify()
  let changed = ({ "key": "x", "record": "revised evidence" } : Json).stringify()
  let raw : Json = {
    "messages": [
      { "role": "tool", "tool_call_id": "t1", "content": value },
      { "role": "tool", "tool_call_id": "t2", "content": value },
      { "role": "tool", "tool_call_id": "t3", "content": changed },
      { "role": "user", "content": value },
    ],
  }
  assert_true(
    @json.parse(research_body(raw.stringify(), false))
    is {
      "messages": [
        { "content": String(a), .. },
        { "content": String(b), "tool_call_id": "t2", .. },
        { "content": String(c), .. },
        { "content": String(d), .. },
      ],
      ..
    } &&
    a == value &&
    c == changed &&
    d == value &&
    @json.parse(b) is { "same_result_as": "t1", .. },
  )
}

///|
test "the native tool message representation keeps its text part when referring to a prior result" {
  let body = ({ "key": "same", "record": "from a checkpoint" } : Json).stringify()
  let rows = ["call1", "call2"].map(id => {
    (
      {
        "role": "tool",
        "tool_call_id": id,
        "content": [{ "type": "text", "text": body }],
      } : Json)
  })
  let raw : Json = { "messages": rows }
  assert_true(
    @json.parse(research_body(raw.stringify(), false))
    is {
      "messages": [
        { "content": [{ "text": String(a), .. }], .. },
        { "content": [{ "text": String(b), .. }], .. },
      ],
      ..
    } &&
    a == body &&
    @json.parse(b) is { "same_result_as": "call1", .. },
  )
}

///|
test "a repeated evidence cycle is removed only as a complete pair in one turn" {
  let record = ({ "key": "x", "record": "full result" } : Json).stringify()
  fn pair(id : String) -> Array[Json] {
    [
      {
        "role": "assistant",
        "tool_calls": [{ "id": id, "function": { "name": "read_evidence" } }],
      },
      { "role": "tool", "tool_call_id": id, "content": record },
    ]
  }
  let messages = pair("a")
  messages.append(pair("b"))
  messages.push({ "role": "user", "content": "verify a later snapshot" })
  messages.append(pair("c"))
  let raw : Json = { "messages": messages }
  assert_true(
    @json.parse(research_body(raw.stringify(), false))
    is {
      "messages": [
        _,
        { "tool_call_id": "a", .. },
        { "role": "user", .. },
        _,
        { "tool_call_id": "c", .. },
      ],
      ..
    },
  )
  messages[2] = {
    "role": "assistant",
    "content": "important",
    "tool_calls": [{ "id": "b", "function": { "name": "read_evidence" } }],
  }
  assert_true(
    @json.parse(
      research_body(({ "messages": messages } : Json).stringify(), false),
    )
    is { "messages": Array(rows), .. } &&
    rows.length() == 7,
  )
}

///|
test "archival projection keeps decisions, revisions and current tools without replaying waits" {
  let sys : Json = { "role": "system", "content": "system" }
  let current : Json = { "role": "user", "content": "current".repeat(120) }
  let calls : Json = { "role": "assistant", "tool_calls": [{ "id": "active" }] }
  let tool : Json = {
    "role": "tool",
    "tool_call_id": "active",
    "content": "latest",
  }
  let messages = [sys]
  for action in ["test", "pass", "revise", "pass", "pass"] {
    let thread : Json = if action == "revise" {
      {
        "question": "next",
        "judgment": "changed",
        "revision": { "evidence": "receipt-1" },
      }
    } else {
      { "question": "next", "judgment": "original" }
    }
    let text = ({ "action": action, "thread": thread } : Json).stringify()
    messages.push({ "role": "user", "content": "old paper".repeat(3000) })
    messages.push(calls)
    messages.push(tool)
    messages.push({
      "role": "assistant",
      "content": [{ "type": "text", "text": text }],
    })
  }
  messages.append([current, calls, tool])
  let original = Json::array(messages).stringify()
  let wire = research_history(messages)
  assert_eq(wire.length(), 10)
  assert_eq(wire[0], sys)
  assert_eq(wire[7:].to_owned(), [current, calls, tool])
  assert_true(wire[4].stringify().contains("receipt-1"))
  assert_false(Json::array(wire).stringify().contains("old paper"))
  assert_eq(Json::array(messages).stringify(), original)
  assert_false(Json::array(wire).stringify().contains("pass"))
  assert_eq(research_history(wire), wire)
  let legacy : Array[Json] = [
    sys,
    { "role": "user", "content": "old question" },
    {
      "role": "assistant",
      "content": "<invoke name=\"read_evidence\"></invoke>",
    },
  ]
  legacy.append(messages[1:].to_owned())
  assert_eq(research_history(legacy), wire)
}

///|
test "a newly delivered outcome does not inherit the old no-evidence explanation" {
  let old : Json = {
    "action": "pass",
    "why": "no measurements",
    "thread": { "question": "what changed?", "judgment": "unknown" },
  }
  let packet : Json = {
    "question": "what changed?",
    "previous": "unknown",
    "measurement": 0.1,
  }
  let latest : Json = { "role": "user", "content": packet.stringify() }
  let history : Array[Json] = [
    { "role": "user", "content": "catalog" },
    { "role": "assistant", "content": old.stringify() },
    latest,
  ]
  assert_eq(research_history(history), [latest])
  history[2] = {
    "role": "user",
    "content": "fresh packet without prior judgment",
  }
  let view = Json::array(research_history(history)).stringify()
  assert_true(view.contains("what changed?") && view.contains("unknown"))
  assert_false(view.contains("no measurements"))
}
