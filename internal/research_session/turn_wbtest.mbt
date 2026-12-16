///|
async test "native checkpoint recovers an answer, forks the exact prefix and refuses stale resumes" {
  let home = @fs.tmpdir(prefix="session-check")
  defer @fs.rmdir(home, recursive=true)
  @fs.mkdir(home + "/turns")
  let generator = @uuid.generator(@rand.chacha8())
  let manager = @conversation.Manager::new(home~, uuid=generator)
  let model = "moongate/no-provider-in-this-test"
  let req : Json = {
    "prompt": "question",
    "action_id": "a",
    "model": model,
    "mode": "open",
    "previous": "",
  }
  let body = req.stringify()
  let key = digest(body)
  let request = home + "/request"
  @fs.write_file(request, body)
  let base = begin(manager, home, "open", "", model)
  seal(home + "/turns/" + key + ".start", ToJson::to_json(base))
  let chat = load_at(manager, home, base)
  chat.add_event(@event.Event::new(id=generator.v4(), UserMessage("question")))
  assert_true(completed(chat, base, "question") is None)
  chat.add_event(
    @event.Event::new(id=generator.v4(), AssistantMessageDelta("fragment")),
  )
  chat.add_event(
    @event.Event::new(
      id=generator.v4(),
      AssistantMessage(usage=None, tool_calls=[], "saved"),
    ),
  )
  manager.save(chat)
  let receipt = turn(home, request)
  assert_true(receipt is { "turns": 1, "text": "saved", "inherited": 0, .. })
  assert_eq(turn(home, request), receipt)
  let next = begin(manager, home, "resume", key, model)
  assert_eq(next.conversation, base.conversation)
  chat.add_event(@event.Event::new(id=generator.v4(), UserMessage("later")))
  manager.save(chat)
  assert_true(
    (Some(begin(manager, home, "resume", key, model)) catch { _ => None })
    is None,
  )
  let fork = begin(manager, home, "fork", key, model)
  assert_true(fork.conversation != next.conversation)
  assert_eq(fork.inherited, 1)
  assert_eq(fork.turns, 0)
  assert_eq(load_at(manager, home, fork).events().length(), next.events)
  assert_eq(turn(home, request), receipt)
  assert_true(
    (Some(begin(manager, home, "fork", key, "moongate/other")) catch {
      _ => None
    })
    is None,
  )
}
