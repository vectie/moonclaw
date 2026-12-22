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
