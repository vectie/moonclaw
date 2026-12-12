///|
#skip("Requires the isolated MOONGATE_UI_FIXTURE on 127.0.0.1:15733")
async test "delayed MoonGate stream reaches the planner and clears its progress" {
  @fsx.with_temporary_directory("mooncode-round-XXXXXX", root => {
    let daemon = mooncode_control_test_daemon(root)
    defer daemon.httpx.close()
    mooncode_management_test_create_session(daemon, root, "slow")
    let command : Json = {
      "session_id": "slow",
      "book_root": root,
      "packet": { "command_id": "c" },
    }
    let model = @model.new(
      api_key="",
      base_url="http://127.0.0.1:15733/openclaw/v1",
      name="fixture-free:free",
      safe_zone_tokens=16000,
    )
    let request = @openai.chat_completion(
      model=model.model_name,
      messages=[@openai.user_message(content="fixture-slow")],
      stream=true,
    )
    let output = StringBuilder()
    let _ = daemon.with_gateway_progress(command, model.base_url, next_round => {
      mooncode_runtime_turn_model_chat(model, request, command, next_round~, on_text_delta=chunk => {
        output.write_string(chunk)
      })
    })
    assert_eq(output.to_string(), "OK")
    let events = mooncode_journal_entries(
      mooncode_read_session_journal(root, "slow"),
      mooncode_journal_event(),
    ).filter(e => e is { "kind": "runtime.gateway_progress", .. })
    assert_true(
      events
      is [
        { "gateway": { "phase": "waiting", "round": String(key), .. }, .. },
        { "gateway": { "phase": "finished", "round": String(last), .. }, .. },
      ] &&
      key == last,
      msg=Json::array(events).stringify(),
    )
  })
}

///|
async test "progress links a delayed local call to one turn then clears it" {
  let server = @httpx.Server::new("127.0.0.1", 0)
  defer server.close()
  @fsx.with_temporary_directory("mooncode-progress-XXXXXX", root => {
    let daemon = mooncode_control_test_daemon(root)
    defer daemon.httpx.close()
    mooncode_management_test_create_session(daemon, root, "progress")
    let command : Json = {
      "session_id": "progress",
      "book_root": root,
      "packet": { "command_id": "c" },
    }
    let mut key = ""
    @async.with_task_group(group => {
      group.spawn_bg(
        () => {
          server.serve((r, w) => {
            assert_eq(r.path, "/openclaw/v1/progress")
            assert_eq(r.headers.get("x-moongate-round"), Some(key))
            w.header().set("Content-Type", "application/json")
            w.write("{\"phase\":\"waiting\"}")
          })
        },
        no_wait=true,
      )
      daemon.with_gateway_progress(
        command,
        "http://127.0.0.1:\{server.port()}/openclaw/v1",
        next => {
          key = next().unwrap()
          assert_eq(key.length(), 36)
          @async.with_timeout(8000, () => {
            while true {
              @async.sleep(100)
              let seen = mooncode_journal_entries(
                mooncode_read_session_journal(root, "progress"),
                mooncode_journal_event(),
              )
              if seen.any(e => {
                  e is { "gateway": { "phase": "waiting", .. }, .. }
                }) {
                break
              }
            }
          })
        },
      )
    })
    daemon.with_gateway_progress(
      command,
      "https://example.invalid/openclaw/v1",
      next => assert_true(next() is None),
    )
    let events = mooncode_journal_entries(
      mooncode_read_session_journal(root, "progress"),
      mooncode_journal_event(),
    ).filter(e => e is { "kind": "runtime.gateway_progress", .. })
    assert_eq(events.length(), 2, msg=Json::array(events).stringify())
    let turns = ["c", "other"].map(id => {
      mooncode_conversation_turn_draft(
        turn_id=id,
        client_turn_id=id,
        command_id=id,
        created_at="",
      )
    })
    let indices = { "c": 0, "other": 1 }
    mooncode_conversation_apply_event(turns, indices, events[0])
    assert_true(
      mooncode_conversation_turn_json(turns[0], ordinal=1)
      is {
        "status": "running",
        "gateway": { "round": String(id), "phase": "waiting", .. },
        ..
      } &&
      id == key,
    )
    assert_true(turns[1].gateway is Null)
    mooncode_conversation_apply_event(turns, indices, events[1])
    assert_true(turns[0].gateway is Null)
  })
}
