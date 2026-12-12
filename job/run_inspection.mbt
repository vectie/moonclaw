///|
// A nonblocking lease keeps startup recovery away from live handlers.
// The store lock remains short-lived and never spans model execution.
async fn SystemStore::try_execution_lease(
  self : SystemStore,
  run_id : String,
) -> @fs.File? {
  comparison_id(run_id)
  let dir = self.run_dir(run_id)
  @fsx.make_directory(dir, recursive=true, exists_ok=true)
  let file = @fs.open(
    @pathx.join(dir, "execution.lock"),
    mode=ReadWrite,
    create_mode=OpenOrCreate,
  )
  errdefer file.close()
  let locked = file.try_lock(Exclusive)
  if locked {
    Some(file)
  } else {
    file.close()
    None
  }
}

///|
async fn SystemStore::claim_execution(
  self : SystemStore,
  run : JobRun,
) -> @fs.File? {
  guard run.status is (Pending | WaitingForInput) else { return None }
  self.with_store_lock(() => {
    guard self.try_execution_lease(run.id) is Some(file) else { return None }
    let current = Some(self.inspect_run(run.id).0) catch { _ => None }
    guard current is Some(saved) &&
      saved.id == run.id &&
      saved.job_id == run.job_id &&
      saved.status.to_json() == run.status.to_json() &&
      saved.attempt == run.attempt else {
      file.close()
      return None
    }
    Some(file)
  })
}

///|
/// Read the requested durable records without starting recovery, initializing
/// a workspace, scanning artifacts or rewriting an index. Index-only stores
/// predate per-run records. Never hide a damaged record behind their cache.
pub async fn SystemStore::inspect_run(
  self : SystemStore,
  id : String,
) -> (JobRun, Array[JobStepRun]) {
  comparison_id(id)
  let path = self.run_meta_file(id)
  if !@fsx.exists(path) {
    guard !@fsx.exists(@pathx.join(self.run_dir(id), "scope")) else {
      fail("Missing run metadata")
    }
    let index : RunsIndexFile = load_json_file(
      self.runs_index_file(),
      "Unreadable legacy run index",
    )
    guard index.runs.filter(r => r.id == id) is [run] else {
      fail("Unknown or ambiguous run: " + id)
    }
    return (run, index.steps.filter(step => step.run_id == id))
  }
  let run : JobRun = load_json_file(path, "Unreadable run metadata")
  guard run.id == id else { fail("Run metadata identity mismatch") }
  let steps : Array[JobStepRun] = []
  let dir = self.step_dir(id)
  if @fsx.exists(dir) {
    for entry in @fsx.list_directory(dir) {
      guard entry.kind is Regular && entry.name.has_suffix(".json") else {
        continue
      }
      let step : JobStepRun = load_json_file(
        entry.path,
        "Unreadable step checkpoint",
      )
      guard step.run_id == id else { fail("Step belongs to another run") }
      steps.push(step)
    }
  }
  steps.sort_by((a, b) => a.step_id.compare(b.step_id))
  (run, steps)
}

///|
// Observe an existing lease without creating a lock file during inspection.
async fn SystemStore::worker_present(self : SystemStore, id : String) -> Bool {
  let file = @fs.open(
    @pathx.join(self.run_dir(id), "execution.lock"),
    mode=ReadOnly,
  ) catch {
    _ => return false
  }
  defer file.close()
  (!file.try_lock(Shared)) catch {
    _ => false
  }
}
