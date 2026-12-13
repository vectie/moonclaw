///|
priv struct Request {
  target : String
  prompt : String
  metadata : Map[String, Json]
}

///|
priv struct Action {
  name : String
  params : Map[String, Json]
  safety : String
  summary : String
}

///|
priv suberror BridgeError {
  Rejected(String)
}

///|
fn field(
  data : Map[String, Json],
  key : String,
  default_value : String,
) -> String {
  match data.get(key) {
    Some(String(s)) if !s.is_empty() => s
    Some(Number(n, ..)) => n.to_string()
    _ => default_value
  }
}

///|
fn load_object(raw : String) -> Map[String, Json] raise {
  if raw.trim().is_empty() {
    return Map([])
  }
  let payload = @json.parse(raw) catch {
    err => raise Rejected("Invalid JSON request: " + err.to_string())
  }
  guard payload is Object(fields) else {
    raise Rejected("Request must be a JSON object")
  }
  fields
}

///|
fn load_request(raw : String) -> Request raise {
  let data = load_object(raw)
  let metadata = match data.get("metadata") {
    Some(Object(fields)) => fields
    _ => Map([])
  }
  {
    target: field(data, "execution_target", "robot-main"),
    prompt: field(data, "prompt", ""),
    metadata,
  }
}

///|
fn infer_name(request : Request, stand~ : Bool) -> String {
  let explicit = field(request.metadata, "robot_action", "").trim()
  if !explicit.is_empty() {
    return explicit.to_owned()
  }
  let text = request.prompt.to_lower()
  for
    (word, name) in [
      ("wave", "wave"),
      ("turn", "turn"),
      ("home", "go_home"),
      ("walk", "walk"),
      ("stop", "stop"),
    ] {
    if text.contains(word) {
      return name
    }
  }
  if stand && text.contains("stand") {
    "stand"
  } else {
    "inspect"
  }
}

///|
let names : Array[String] = [
  "go_home", "inspect", "stand", "stop", "turn", "walk", "wave",
]

///|
fn action_for(request : Request) -> Action raise {
  let name = infer_name(request, stand=true)
  let params : Map[String, Json] = match name {
    "wave" => { "arm": "right" }
    "walk" => { "x": 0.2, "yaw": 0.0, "duration_ms": 3000 }
    "turn" => { "yaw": 0.5, "duration_ms": 2000 }
    _ => Map([])
  }
  let summary = match name {
    "inspect" => "Inspecting current robot state."
    "stand" => "Standing in a stable pose."
    "wave" => "Waving at the operator."
    "walk" => "Walking with the requested base motion."
    "turn" => "Turning in place."
    "go_home" => "Returning to the home pose."
    "stop" => "Stopping active motion."
    _ =>
      raise Rejected(
        "Unknown robot action '" +
        name +
        "'. Allowed actions: " +
        names.join(", "),
      )
  }
  let explicit = !field(request.metadata, "robot_action", "").trim().is_empty()
  if explicit && request.metadata.get("robot_params") is Some(Object(overrides)) {
    for key, value in overrides {
      params[key] = value
    }
  }
  // A caller's metadata can request a stricter class. It cannot downgrade
  // an action which the built-in policy classifies as motion.
  let requested = field(request.metadata, "robot_safety_class", "").trim()
  let safety = if name != "inspect" {
    "high_level_motion"
  } else if explicit && !requested.is_empty() {
    requested.to_owned()
  } else {
    "inspect_only"
  }
  { name, params, safety, summary, }
}

///|
fn failure(err : Error) -> Json {
  let message = match err {
    Rejected(text) => text
    _ => err.to_string()
  }
  { "status": "failed", "error": Json(message) }
}

///|
/// The minimal stub echoes metadata verbatim. It has no command runner.
pub fn stub(raw : String) -> Json {
  let req = load_request(raw) catch { err => return failure(err) }
  let action = infer_name(req, stand=false)
  let metadata = req.metadata
  {
    "status": "completed",
    "content": Json(
      "Stub bridge accepted action '\{action}' for \{req.target}.",
    ),
    "metadata": {
      "bridge": "stub",
      "action": Json(action),
      "robot_params": metadata
      .get("robot_params")
      .unwrap_or(Json::object(Map([]))),
      "robot_safety_class": metadata
      .get("robot_safety_class")
      .unwrap_or(Json("inspect_only")),
      "robot_id": Json(req.target),
    },
  }
}

///|
/// Synthetic responses only. This endpoint has no DDS or board connection.
pub fn example(raw : String) -> Json raise {
  let data = load_object(raw)
  let kind = field(data, "kind", "")
  let id = field(data, "robot_id", "robot-main")
  let action = field(data, "action", "inspect")
  match kind {
    "board.connect" => { "status": "connected", "robot_id": Json(id) }
    "board.ensure_safe_mode" =>
      {
        "status": "ok",
        "robot_id": Json(id),
        "safety_class": data.get("safety_class").unwrap_or(Json("inspect_only")),
      }
    "dds.connect" => { "status": "connected" }
    "dds.publish_task" =>
      { "status": "published", "task_id": Json("example-\{id}-\{action}") }
    "dds.wait_result" =>
      {
        "status": "completed",
        "task_id": Json("example-\{id}"),
        "summary": Json("Example hook completed for \{id}."),
      }
    _ => { "status": "ignored", "kind": Json(kind) }
  }
}
