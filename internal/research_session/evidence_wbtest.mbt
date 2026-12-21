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
async test "one snapshot, one read per key even across batches and retries" {
  let seen : Set[String] = Set([])
  let pages : Map[String, Json] = { "a": 1, "b": 2, "c": 3 }
  let tools = evidence_tools(pages, seen~)
  assert_true(tools[1].call({ "keys": ["a", "bad"] }) is Error(_, _))
  assert_eq(seen.length(), 0)
  assert_true(
    tools[1].call({ "keys": ["a", "b", "a"] })
    is Ok(
      (
        {
          "records": [
            { "key": "a", "record": 1, .. },
            { "key": "b", "record": 2, .. },
          ],
          ..
        },
        _,
      ),
    ),
  )
  assert_true(tools[0].call({}) is Ok((["c"], _)))
  let recovered = evidence_tools(pages, seen~, listed=true)
  assert_true(recovered[0].call({}) is Ok(({ "already_listed": true, .. }, _)))
  assert_true(
    recovered[1].call({ "key": "a" }) is Ok(({ "already_read": true, .. }, _)),
  )
  assert_true(
    recovered[1].call({ "keys": ["b", "c"] })
    is Ok(({ "key": "c", "record": 3, .. }, _)),
  )
  assert_eq(seen.length(), 3)
}

///|
async test "resume after the last paired tool batch and end on no new evidence" {
  let home = @fs.tmpdir(prefix="resume-evidence")
  defer @fs.rmdir(home, recursive=true)
  let generator = @uuid.generator(@rand.chacha8())
  let manager = @conversation.Manager::new(home~, uuid=generator)
  let base = begin(manager, home, "open", "", "moongate/fixture")
  let chat = load_at(manager, home, base)
  chat.add_event(@event.Event::new(id=generator.v4(), UserMessage("inspect")))
  for i in 0..<2 {
    let call = @ai.tool_call(
      id="read-" + i.to_string(),
      name="read_evidence",
      arguments="{}",
    )
    let position = evidence_state(chat, base).checkpoint
    chat.add_event(
      @event.Event::new(
        id=generator.v4(),
        AssistantMessage(usage=None, tool_calls=[call], ""),
      ),
    )
    assert_eq(evidence_state(chat, base).checkpoint, position)
    chat.add_event(
      @event.Event::new(
        id=generator.v4(),
        PostToolCall(
          call,
          result=Ok({ "key": "a", "record": 1 }),
          rendered="data",
        ),
      ),
    )
    let state = evidence_state(chat, base)
    assert_eq(state.progressed, i == 0)
    assert_eq(state.seen.length(), 1)
    assert_eq(state.checkpoint, chat.events().length())
  }
  assert_true(completed(chat, base, "inspect") is None)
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
