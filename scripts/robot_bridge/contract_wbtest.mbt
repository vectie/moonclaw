///|
test "hook argv handles paths, empty arguments and literal shell metacharacters" {
  assert_eq(
    arguments("'/path with spaces/hook' --tag \"a b\" '' arg\\ value $HOME ;"),
    ["/path with spaces/hook", "--tag", "a b", "", "arg value", "$HOME", ";"],
  )
  assert_true(
    (Ok(arguments("hook 'unfinished")) catch { e => Err(e) }) is Err(_),
  )
  assert_true((Ok(arguments("  ")) catch { e => Err(e) }) is Err(_))
}

///|
test "minimal stub has its independent response schema" {
  let raw =
    #|{"prompt":"walk","metadata":{"robot_action":"inspect","robot_params":{"view":"summary"}}}
  let reply = stub(raw)
  assert_true(
    reply
    is {
      "status": "completed",
      "metadata": {
        "action": "inspect",
        "robot_id": "robot-main",
        "robot_params": { "view": "summary", .. },
        "robot_safety_class": "inspect_only",
        ..
      },
      ..
    },
  )
  assert_true(stub("broken") is { "status": "failed", .. })
  assert_true(example("{}") is { "status": "ignored", "kind": "", .. })
}

///|
async test "missing metadata never lowers the motion class" {
  let env : Map[String, String] = {
    "MOONCLAW_ROBOT_DRY_RUN": "false",
    "MOONCLAW_ROBOT_BACKEND": "custom",
  }
  for name in ["wave", "turn", "walk", "go_home", "stand", "stop"] {
    for
      meta in [
        Json::object({ "robot_action": Json(name) }),
        Json::object({
          "robot_action": Json(name),
          "robot_safety_class": "inspect_only",
        }),
      ] {
      let request : Json = { "metadata": meta }
      assert_true(
        bridge(request.stringify(), env)
        is { "status": "failed", "error": String(text), .. } &&
        text.contains("motion is blocked"),
      )
    }
  }
}

///|
async test "custom backend defaults to dry run without invoking any hook" {
  let env : Map[String, String] = {
    "MOONCLAW_ROBOT_BACKEND": "custom",
    "ROBOT_DDS_PUBLISH_COMMAND": "invalid hook",
  }
  let request : Json = {
    "prompt": "wave",
    "metadata": {
      "robot_action": "walk",
      "robot_params": { "duration_ms": 42 },
    },
  }
  let reply = execute(request.stringify(), env, (_, _) => {
    fail("dry run invoked hook")
  })
  assert_true(
    reply
    is {
      "status": "completed",
      "metadata": {
        "bridge": "custom-dds",
        "task_id": "dryrun-robot-main-walk",
        "dry_run": True,
        "action": "walk",
        "safety_class": "high_level_motion",
        "params": { "duration_ms": 42, "x": 0.2, "yaw": 0.0, .. },
        "dds_domain": "17",
        ..
      },
      ..
    },
  )
  env["ROBOT_ALLOWED_ACTIONS"] = "inspect"
  assert_true(
    bridge(request.stringify(), env)
    is { "status": "failed", "error": String(msg), .. } &&
    msg.contains("not allowed"),
  )
  assert_true(bridge("[]", env) is { "status": "failed", .. })
  assert_true(bridge("{", env) is { "status": "failed", .. })
}

///|
async test "custom inspection emits ordered synthetic payloads" {
  let env : Map[String, String] = {
    "MOONCLAW_ROBOT_BACKEND": "custom",
    "MOONCLAW_ROBOT_DRY_RUN": "false",
    "ROBOT_BOARD_CONNECT_COMMAND": "fixture",
    "ROBOT_BOARD_SAFE_MODE_COMMAND": "fixture",
    "ROBOT_DDS_CONNECT_COMMAND": "fixture",
    "ROBOT_DDS_PUBLISH_COMMAND": "fixture",
    "ROBOT_DDS_WAIT_COMMAND": "fixture",
  }
  let calls = []
  let reply = execute("{}", env, (command, payload) => {
    assert_eq(command, "fixture")
    guard payload is { "kind": String(kind), "robot_id": "robot-main", .. } else {
      fail("hook contract")
    }
    calls.push(kind)
    example(payload.stringify()).stringify()
  })
  assert_eq(calls, [
    "board.connect", "board.ensure_safe_mode", "dds.connect", "dds.publish_task",
    "dds.wait_result",
  ])
  assert_true(
    reply
    is {
      "status": "completed",
      "metadata": {
        "dry_run": False,
        "action": "inspect",
        "task_id": "example-robot-main",
        "result": { "status": "completed", .. },
        ..
      },
      ..
    },
  )
  env["ROBOT_DDS_WAIT_COMMAND"] = ""
  let before = calls.length()
  let rejected = Ok(
    execute("{}", env, (_, _) => {
      calls.push("unexpected")
      ""
    }),
  ) catch {
    e => Err(e)
  }
  assert_true(rejected is Err(_))
  assert_eq(calls.length(), before)
}

///|
test "wait hook requires a JSON object" {
  for text in ["", "invalid", "42", "null", "[]"] {
    assert_true((Ok(result(text)) catch { e => Err(e) }) is Err(_))
  }
}

///|
async test "failed safety hook stops the chain before DDS" {
  let env : Map[String, String] = {
    "MOONCLAW_ROBOT_BACKEND": "custom",
    "MOONCLAW_ROBOT_DRY_RUN": "false",
    "ROBOT_BOARD_SAFE_MODE_COMMAND": "guard",
    "ROBOT_DDS_PUBLISH_COMMAND": "publish",
    "ROBOT_DDS_WAIT_COMMAND": "wait",
  }
  let calls = []
  let rejected = Ok(
    execute("{}", env, (command, _) => {
      calls.push(command)
      let reply : Json = { "status": "failed", "error": "not ready" }
      reply.stringify()
    }),
  ) catch {
    e => Err(e)
  }
  assert_true(rejected is Err(Rejected("not ready")))
  assert_eq(calls, ["guard"])
  env["MOONCLAW_ROBOT_DRY_RUN"] = "typo"
  assert_true(
    bridge("{}", env)
    is {
      "status": "failed",
      "error": "Invalid MOONCLAW_ROBOT_DRY_RUN setting",
      ..
    },
  )
}
