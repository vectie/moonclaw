///|
async fn execute(
  raw : String,
  env : Map[String, String],
  run : async (String, Json) -> String,
) -> Json {
  let req = load_request(raw)
  let action = action_for(req)
  let cfg = config(env, action)
  let id = req.target
  let name = action.name
  let metadata : Map[String, Json] = {
    "action": Json(name),
    "params": Json(action.params),
    "safety_class": Json(action.safety),
    "robot_id": Json(id),
    "summary": Json(action.summary),
  }
  let content = if !cfg.custom {
    metadata["bridge"] = Json("stub")
    metadata["task_id"] = Json("stub-\{id}-\{name}")
    "Stub bridge accepted action '\{name}' for \{id}."
  } else {
    metadata["bridge"] = Json("custom-dds")
    metadata["dry_run"] = Json(cfg.dry_run)
    metadata["dds_domain"] = Json(cfg.domain)
    metadata["task_topic"] = Json(cfg.task_topic)
    metadata["status_topic"] = Json(cfg.status_topic)
    metadata["board_uri"] = Json(cfg.board_uri)
    if cfg.dry_run {
      metadata["task_id"] = Json("dryrun-\{id}-\{name}")
      "Custom backend dry-run accepted '\{name}' for \{id}."
    } else {
      let receipt = dispatch(env, cfg, id, action, run)
      metadata["task_id"] = Json(
        field(receipt, "task_id", "custom-\{id}-\{name}"),
      )
      metadata["result"] = Json(receipt)
      field(receipt, "summary", "Custom backend executed '\{name}' for \{id}.")
    }
  }
  {
    "status": "completed",
    "content": Json(content),
    "metadata": Json(metadata),
  }
}

///|
pub async fn bridge(raw : String, env : Map[String, String]) -> Json {
  execute(raw, env, run_hook) catch {
    err => failure(err)
  }
}
