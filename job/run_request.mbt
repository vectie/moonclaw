///|
// The workflow index is editable. Store the selected revision and intake
// beside the attempt before publishing its pending metadata.
#derive(ToJson, FromJson)
priv struct RunRequest {
  scope : String
  definition : JobDefinition
  workflow : WorkflowDefinition?
  input : Json?
  sources : Map[String, String]?
  completed : Map[String, String]?
}

///|
fn SystemStore::request_path(self : SystemStore, id : String) -> String {
  @pathx.join(self.run_dir(id), "request.json")
}

///|
async fn SystemStore::save_request(
  self : SystemStore,
  run : JobRun,
  request : RunRequest,
) -> Unit {
  write_store_checkpoint(
    self.request_path(run.id),
    @encoding/utf8.encode(Json(request).stringify()),
  )
}

///|
async fn SystemStore::request_for(
  self : SystemStore,
  run : JobRun,
) -> RunRequest? {
  let path = self.request_path(run.id)
  if !@fsx.exists(path) {
    let metadata : Json? = try_load_json_file(self.run_meta_file(run.id))
    if metadata is Some({ "request_bound": true, .. }) {
      fail("Missing bound request")
    }
    return None
  }
  let request : RunRequest = load_json_file(path, "Unreadable run request")
  guard request.scope == self.run_scope(run.id) &&
    request.definition.id == run.job_id else {
    fail("Run request identity mismatch")
  }
  Some(request)
}

///|
async fn SystemStore::bind_request(
  self : SystemStore,
  run : JobRun,
  definition : JobDefinition,
  input : Json?,
  sources~ : Map[String, String]? = None,
) -> RunRequest {
  @fsx.make_directory(self.run_dir(run.id), recursive=true, exists_ok=true)
  self.ensure_run_scope(run.id)
  let request = RunRequest::{
    scope: self.run_scope(run.id),
    definition,
    input,
    sources,
    completed: None,
    workflow: definition.workflow_id.bind(id => self.get_workflow(id)),
  }
  self.save_request(run, request)
  request
}

///|
fn RunRequest::execution_input(
  self : RunRequest,
  run : JobRun,
  supplied : Json?,
) -> Json? {
  match (run.status, self.input, supplied) {
    (WaitingForInput, base, Some(answer)) =>
      Some(merge_initial_input_for_resume(base, answer))
    (_, Some(saved), _) => Some(saved)
    _ => supplied
  }
}
