///|
/// Split configured executable arguments with POSIX quoting. Operators,
/// variables and substitutions remain plain argument data. No shell runs.
fn arguments(command : String) -> Array[String] raise {
  let words = []
  let word = StringBuilder()
  let mut quote : Char? = None
  let mut escape = false
  let mut started = false
  for ch in command {
    if escape {
      if quote == Some('"') && ch != '\\' && ch != '"' {
        word.write_char('\\')
      }
      word.write_char(ch)
      escape = false
      continue
    }
    if quote == Some(ch) {
      quote = None
      continue
    }
    if ch == '\\' && quote != Some('\'') {
      escape = true
      started = true
      continue
    }
    if quote is None {
      match ch {
        '\'' | '"' => {
          quote = Some(ch)
          started = true
          continue
        }
        ' ' | '\t' | '\r' | '\n' => {
          if started {
            words.push(word.to_string())
            word.reset()
            started = false
          }
          continue
        }
        _ => ()
      }
    }
    word.write_char(ch)
    started = true
  }
  guard !escape && quote is None else {
    raise Rejected("Invalid quoting in hook command")
  }
  if started {
    words.push(word.to_string())
  }
  guard words is [exe, ..] && !exe.is_empty() else {
    raise Rejected("Hook command is empty")
  }
  words
}

///|
fn result(stdout : String) -> Map[String, Json] raise {
  guard !stdout.trim().is_empty() else {
    raise Rejected("Hook command did not return JSON output")
  }
  let parsed = @json.parse(stdout) catch {
    err =>
      raise Rejected("Hook command returned invalid JSON: " + err.to_string())
  }
  guard parsed is Object(data) else {
    raise Rejected("Hook command JSON output must be an object")
  }
  data
}

///|
async fn run_hook(command : String, payload : Json) -> String {
  let args = arguments(command)
  @async.with_task_group() <| group => {
    let (input, feed) = @process.write_to_process()
    group.spawn_bg() <| () => {
      defer feed.close()
      feed.write(payload.stringify())
    }
    let (code, stdout, stderr) = @process.collect_output(
      args[0],
      args[1:],
      stdin=input,
    )
    if code != 0 {
      let reason = stderr.text().trim()
      raise Rejected(
        "Hook command failed with exit code \{code}" +
        (if reason.is_empty() { "" } else { ": " + reason.to_owned() }),
      )
    }
    stdout.text()
  }
}

///|
priv struct Config {
  domain : String
  task_topic : String
  status_topic : String
  board_uri : String
  dry_run : Bool
  custom : Bool
}

///|
fn enabled(value : String) -> Bool {
  ["1", "true", "yes"].contains(value.trim().to_lower().to_owned())
}

///|
fn config(env : Map[String, String], action : Action) -> Config raise {
  let allowed = env
    .get("ROBOT_ALLOWED_ACTIONS")
    .unwrap_or(names.join(","))
    .split(",")
    .map(s => s.trim().to_owned())
    .filter(x => !x.is_empty())
    .to_array()
  if !allowed.contains(action.name) {
    allowed.sort()
    raise Rejected(
      "Action '\{action.name}' is not allowed for this target. Allowed actions: " +
      allowed.join(", "),
    )
  }
  let dry_run = match
    env
    .get("MOONCLAW_ROBOT_DRY_RUN")
    .unwrap_or("true")
    .trim()
    .to_lower()
    .to_owned() {
    "true" | "yes" | "1" => true
    "false" | "no" | "0" => false
    _ => raise Rejected("Invalid MOONCLAW_ROBOT_DRY_RUN setting")
  }
  if action.safety == "high_level_motion" &&
    !dry_run &&
    !enabled(env.get("MOONCLAW_ROBOT_ALLOW_MOTION").unwrap_or("")) {
    raise Rejected(
      "High-level motion is blocked. Set MOONCLAW_ROBOT_ALLOW_MOTION=true or keep MOONCLAW_ROBOT_DRY_RUN=true.",
    )
  }
  {
    domain: env.get("ROBOT_DDS_DOMAIN").unwrap_or("17"),
    task_topic: env.get("ROBOT_DDS_TASK_TOPIC").unwrap_or("robot/task_request"),
    status_topic: env
    .get("ROBOT_DDS_STATUS_TOPIC")
    .unwrap_or("robot/task_status"),
    board_uri: env.get("ROBOT_BOARD_URI").unwrap_or("board://localhost"),
    dry_run,
    custom: env
    .get("MOONCLAW_ROBOT_BACKEND")
    .unwrap_or("stub")
    .trim()
    .to_lower() ==
    "custom",
  }
}

///|
async fn dispatch(
  env : Map[String, String],
  config : Config,
  robot : String,
  action : Action,
  run : async (String, Json) -> String,
) -> Map[String, Json] {
  let id = Json(robot)
  let name = Json(action.name)
  let safety = Json(action.safety)
  let uri = Json(config.board_uri)
  let domain = Json(config.domain)
  let task = Json(config.task_topic)
  let status = Json(config.status_topic)
  let hooks : Array[(String, Json)] = [
    (
      "ROBOT_BOARD_CONNECT_COMMAND",
      { "kind": "board.connect", "robot_id": id, "board_uri": uri },
    ),
    (
      "ROBOT_BOARD_SAFE_MODE_COMMAND",
      {
        "kind": "board.ensure_safe_mode",
        "robot_id": id,
        "board_uri": uri,
        "action": name,
        "safety_class": safety,
      },
    ),
    (
      "ROBOT_DDS_CONNECT_COMMAND",
      {
        "kind": "dds.connect",
        "robot_id": id,
        "dds_domain": domain,
        "task_topic": task,
        "status_topic": status,
      },
    ),
    (
      "ROBOT_DDS_PUBLISH_COMMAND",
      {
        "kind": "dds.publish_task",
        "robot_id": id,
        "dds_domain": domain,
        "task_topic": task,
        "action": name,
        "params": Json(action.params),
        "safety_class": safety,
      },
    ),
    (
      "ROBOT_DDS_WAIT_COMMAND",
      {
        "kind": "dds.wait_result",
        "robot_id": id,
        "dds_domain": domain,
        "status_topic": status,
      },
    ),
  ]
  // Verify required commands before connecting or publishing.
  for (key, _) in hooks {
    let cmd = env.get(key).unwrap_or("").trim()
    if cmd.is_empty() {
      match key {
        "ROBOT_DDS_PUBLISH_COMMAND" =>
          raise Rejected(
            "DDSRuntime.publish_task is not implemented. Set ROBOT_DDS_PUBLISH_COMMAND.",
          )
        "ROBOT_DDS_WAIT_COMMAND" =>
          raise Rejected(
            "DDSRuntime.wait_for_result is not implemented. Set ROBOT_DDS_WAIT_COMMAND.",
          )
        _ => ()
      }
    } else {
      ignore(arguments(cmd.to_owned()))
    }
  }
  for (key, payload) in hooks {
    let cmd = env.get(key).unwrap_or("").trim()
    if cmd.is_empty() {
      continue
    }
    let output = run(cmd.to_owned(), payload)
    // Connection hooks can emit plain text. A structured failure must
    // stop the chain before any subsequent hook can run.
    let data = if key == "ROBOT_DDS_WAIT_COMMAND" {
      result(output)
    } else {
      match (@json.parse(output) catch { _ => Json::null() }) {
        Object(fields) => fields
        _ => continue
      }
    }
    if data.get("status") is Some(String("failed" | "error")) {
      raise Rejected(field(data, "error", key + " reported failure"))
    }
    if key == "ROBOT_DDS_WAIT_COMMAND" {
      return data
    }
  }
  raise Rejected("Missing DDS result")
}
