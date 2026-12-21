///|
async test "evidence lookup is restricted to the snapshot and returns the original JSON" {
  let tools = evidence_tools({ "book/1": { "v": 42 } })
  assert_true(tools[0].call(Json::empty_object()) is Ok((["book/1"], _)))
  assert_true(
    tools[1].call({ "key": "book/1" })
    is Ok(({ "key": "book/1", "record": { "v": 42, .. }, .. }, _)),
  )
  assert_true(tools[1].call({ "key": "../book/1" }) is Error(_, _))
}

///|
async test "a research turn seals only after matched results and a final answer" {
  let home = @fs.tmpdir(prefix="tool-turn")
  defer @fs.rmdir(home, recursive=true)
  let generator = @uuid.generator(@rand.chacha8())
  let manager = @conversation.Manager::new(home~, uuid=generator)
  let base = begin(manager, home, "open", "", "moongate/fixture")
  let chat = load_at(manager, home, base)
  chat.add_event(@event.Event::new(id=generator.v4(), UserMessage("question")))
  for name in ["list_evidence", "read_evidence"] {
    let call = @ai.tool_call(id="id-" + name, name~, arguments="{}")
    chat.add_event(
      @event.Event::new(
        id=generator.v4(),
        AssistantMessage(usage=None, tool_calls=[call], ""),
      ),
    )
    assert_true(completed(chat, base, "question") is None)
    chat.add_event(
      @event.Event::new(
        id=generator.v4(),
        PostToolCall(call, result=Ok({ "answer": 42 }), rendered="private body"),
      ),
    )
    assert_true(completed(chat, base, "question") is None)
  }
  chat.add_event(
    @event.Event::new(
      id=generator.v4(),
      AssistantMessage(usage=None, tool_calls=[], "done"),
    ),
  )
  assert_eq(completed(chat, base, "question"), Some("done"))
  let log = tool_activity(chat, base)
  assert_true(
    log
    is {
      "batches": 2,
      "results": [
        { "name": "list_evidence", "ok": true, .. },
        { "name": "read_evidence", "ok": true, .. },
      ],
      ..
    },
  )
  assert_false(log.stringify().contains("private body"))
  let unexpected = @ai.tool_call(
    id="missing",
    name="read_evidence",
    arguments="{}",
  )
  chat.add_event(
    @event.Event::new(
      id=generator.v4(),
      PostToolCall(unexpected, result=Ok({}), rendered=""),
    ),
  )
  assert_true(
    (Some(completed(chat, base, "question")) catch { _ => None }) is None,
  )
}
