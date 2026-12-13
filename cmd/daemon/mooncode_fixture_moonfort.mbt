///|
/// Install a fixture-bound MoonFort deployment for daemon tests. The
/// fake publisher and executor still exercise the complete grant/receipt
/// protocol; the executor is fixed to one temporary MoonBook and reports the
/// local-kernel boundary as degraded instead of pretending it is enforced.
async fn[T] mooncode_with_fixture_moonfort(
  book_root : String,
  body : async (@execution_sandbox.SandboxExecutorConfig) -> T,
) -> T {
  @fsx.with_temporary_directory("mooncode-fixture-moonfort-XXXXXX", async fn(
    infrastructure,
  ) {
    let pending = @pathx.join(infrastructure, "pending")
    let consumed = @pathx.join(infrastructure, "consumed")
    let receipts = @pathx.join(infrastructure, "receipts")
    @fsx.make_directory(pending)
    @fsx.make_directory(consumed)
    @fsx.make_directory(receipts)
    let executor_config = @pathx.join(infrastructure, "executor.json")
    @fsx.write_to_file(executor_config, "{}")
    let bridge = @execution_sandbox_fixture.install_bridge(infrastructure)
    let moon = mooncode_fixture_moon_executable()
    let fixture_path = @os.getenv("PATH").unwrap_or("")
    let config = {
      ..@execution_sandbox.local_sandbox_executor_config(
        bridge,
        bridge,
        @fsx.resolve(executor_config),
        @fsx.resolve(receipts),
        "fixture-book",
        allow_degraded=true,
      ),
      allowed_commands: ["moon", "shell-compat"],
      grant_publisher_args: [
        "publish", pending, consumed, "book", book_root, moon, fixture_path,
      ],
      executor_args: [
        "execute", pending, consumed, "book", book_root, moon, fixture_path,
      ],
    }
    mooncode_install_fixture_sandbox_config(book_root, config)
    defer @async.protect_from_cancel(() => {
      mooncode_remove_fixture_sandbox_config(book_root)
    })
    body(config)
  })
}

///|
async fn mooncode_fixture_moon_executable() -> String {
  let path = @os.getenv("PATH").unwrap_or("")
  for directory in path.split(":") {
    let candidate = @pathx.join(directory, "moon")
    if @fsx.exists(candidate) {
      return @fsx.resolve(candidate)
    }
  }
  let moon_home = @os.getenv("MOON_HOME").unwrap_or("")
  if moon_home != "" {
    let candidate = @pathx.join(moon_home, "bin/moon")
    if @fsx.exists(candidate) {
      return @fsx.resolve(candidate)
    }
  }
  fail("MoonFort fixture requires a Moon executable on PATH")
}

///|
async fn mooncode_fixture_authorized_tool_body(
  config : @execution_sandbox.SandboxExecutorConfig,
  book_root : String,
  body : Json,
) -> Json {
  if mooncode_json_string(body, "tool", default="") != "shell" {
    return body
  }
  let arguments = mooncode_json_object_field_or_empty(body, "arguments")
  if arguments is { "_execution_sandbox_plan": _, .. } {
    return body
  }
  guard arguments is Object(fields) else { return body }
  let cwd = mooncode_tool_cwd(book_root, arguments)
  let cwd_path = mooncode_json_string(cwd, "absolute_path", default=book_root)
  let command = mooncode_json_string(arguments, "cmd", default="")
  let timeout = mooncode_json_int(arguments, "timeout_ms", default=30000)
  let plan = @execution_sandbox.make_sandbox_plan(
    config, book_root, cwd_path, command, timeout,
  )
  fields["_execution_sandbox_plan"] = plan.to_json()
  body
}

///|
#warnings("-unused_value")
async fn mooncode_fixture_execute_tool_call(
  config : @execution_sandbox.SandboxExecutorConfig,
  session_id : String,
  book_root : String,
  body : Json,
  now~ : @clock.Timestamp,
) -> Json {
  mooncode_execute_tool_call(
    session_id,
    book_root,
    mooncode_fixture_authorized_tool_body(config, book_root, body),
    now~,
  )
}

///|
#warnings("-unused_value")
async fn mooncode_fixture_authorized_runtime_command(
  config : @execution_sandbox.SandboxExecutorConfig,
  book_root : String,
  command : Json,
) -> Json {
  guard command is Object(fields) else { return command }
  let calls = mooncode_json_array_items(command, "runtime_tool_calls")
  if calls.length() == 0 {
    return command
  }
  let authorized : Array[Json] = []
  for call in calls {
    authorized.push(
      mooncode_fixture_authorized_tool_body(config, book_root, call),
    )
  }
  fields["runtime_tool_calls"] = Json(authorized)
  command
}

///|
/// Record fixture-owned operator decisions for any runtime calls whose normal
/// contract requires approval. The decision binds the exact MoonFort plan
/// already installed by `mooncode_fixture_authorized_runtime_command`.
#warnings("-unused_value")
async fn mooncode_fixture_approve_runtime_commands(
  book_root : String,
  command : Json,
) -> Unit {
  let session_id = mooncode_json_string(command, "session_id", default="")
  let packet = mooncode_json_object_field_or_empty(command, "packet")
  let command_id = mooncode_json_string(packet, "command_id", default="")
  for
    index, tool_call in mooncode_json_array_items(command, "runtime_tool_calls") {
    if mooncode_runtime_tool_requires_approval(tool_call) {
      let event = mooncode_runtime_tool_approval_event(
        session_id,
        command_id,
        tool_call,
        occurrence=index,
        state="approved",
        tool_call_id=mooncode_runtime_turn_tool_call_id(
          tool_call,
          step=1,
          index~,
        ),
        control_command_id="fixture-approval-\{index}",
        now=@clock.Timestamp::from_ms(3L + index.to_int64()),
      )
      ignore(
        mooncode_append_session_journal(
          book_root,
          session_id,
          mooncode_journal_event(),
          event,
        ),
      )
    }
  }
}
