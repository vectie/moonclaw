///|
// All job transitions re-read the durable record under the store lock.
// Keep the execution lease across handler work, never the store lock.
async fn SystemStore::commit_run_unlocked(
  self : SystemStore,
  run : JobRun,
) -> Unit {
  self.save_run_unlocked(run)
  self.update_runs_index_unlocked(Run(run))
}

///|
async fn RuntimeManager::current_attempt(
  self : RuntimeManager,
  id : String,
) -> JobRun? {
  guard self.store.get_run(id) is Some(expected) else { return None }
  let (run, _) = self.store.inspect_run(id)
  guard run.job_id == expected.job_id && run.attempt == expected.attempt else {
    return None
  }
  self.store.runs[id] = run
  Some(run)
}

///|
async fn RuntimeManager::refresh_checkpoint(
  self : RuntimeManager,
  job : String,
) -> CheckpointRecord {
  let path = self.checkpoints.checkpoint_file(job)
  if @fsx.exists(path) {
    let current : CheckpointRecord = load_json_file(
      path, "Unreadable job checkpoint",
    )
    guard current.job_id == job else { fail("Checkpoint job mismatch") }
    self.checkpoints.checkpoints[job] = current
  } else {
    ignore(self.checkpoints.checkpoints.remove(job))
  }
  self.checkpoint_for(job)
}

///|
fn SystemStore::cancel_marker(self : SystemStore, run : JobRun) -> String {
  @pathx.join(self.run_dir(run.id), "cancel-\{run.attempt}.requested")
}

///|
async fn SystemStore::stop_requested(self : SystemStore, run : JobRun) -> Bool {
  !run_status_is_terminal(run.status) && @fsx.exists(self.cancel_marker(run))
}

///|
async fn RuntimeManager::begin_attempt(
  self : RuntimeManager,
  id : String,
  now : Int32,
  resuming~ : Bool,
) -> JobRun? {
  self.store.with_store_lock(() => {
    guard self.current_attempt(id) is Some(run) &&
      !run_status_is_terminal(run.status) else {
      return None
    }
    let next = JobRun::{
      ..run,
      status: Running,
      started_at: if resuming {
        run.started_at
      } else {
        Some(now)
      },
      finished_at: None,
      summary: None,
      error: None,
    }
    let previous = self.refresh_checkpoint(run.job_id)
    self.store.commit_run_unlocked(next)
    self.active_runs[next.job_id] = next.id
    self.checkpoints.save_checkpoint({
      ..previous,
      last_triggered_at: Some(previous.last_triggered_at.unwrap_or(now)),
      last_started_at: Some(now),
      last_run_id: Some(next.id),
    })
    Some(next)
  })
}

///|
// A successor is reserved once, before any worker can take its lease.
// The request link survives advancement of the job's scheduling checkpoint.
#derive(ToJson, FromJson)
priv struct RetryClaim {
  source_scope : String
  source_id : String
  job_id : String
  attempt : Int32
  id : String
  scope : String
}

///|
fn SystemStore::successor_file(self : SystemStore, id : String) -> String {
  @pathx.join(self.run_dir(id), "successor.json")
}

///|
async fn SystemStore::retry_claim(
  self : SystemStore,
  source : JobRun,
) -> RetryClaim? {
  let path = self.successor_file(source.id)
  if !@fsx.exists(path) {
    return None
  }
  let claim : RetryClaim = load_json_file(path, "Unreadable retry claim")
  guard source.status is Failed &&
    claim.source_id == source.id &&
    claim.job_id == source.job_id &&
    claim.attempt == source.attempt + 1 &&
    claim.source_scope == self.run_scope(source.id) &&
    claim.id != source.id &&
    claim.scope == self.run_scope(claim.id) else {
    fail("Retry identity mismatch")
  }
  Some(claim)
}

///|
async fn SystemStore::reserve_retry(
  self : SystemStore,
  source : JobRun,
  id : String,
) -> RetryClaim {
  comparison_id(id)
  guard !@fsx.exists(self.run_dir(id)) && self.get_run(id) is None else {
    fail("Retry ID already exists")
  }
  @fsx.make_directory(self.run_dir(id), recursive=true, exists_ok=true)
  self.ensure_run_scope(id)
  let claim = RetryClaim::{
    source_scope: self.run_scope(source.id),
    source_id: source.id,
    job_id: source.job_id,
    attempt: source.attempt + 1,
    id,
    scope: self.run_scope(id),
  }
  write_store_checkpoint(
    self.successor_file(source.id),
    @encoding/utf8.encode(Json(claim).stringify()),
  )
  claim
}

///|
fn RetryClaim::matches(self : RetryClaim, run : JobRun) -> Bool {
  run.trigger is Recovery &&
  run.job_id == self.job_id &&
  run.id == self.id &&
  run.attempt == self.attempt &&
  run.retry_of == Some(self.source_id)
}

///|
async fn RuntimeManager::claim_retry_unlocked(
  self : RuntimeManager,
  id : String,
  job : String,
  now : Int32,
) -> Result[JobRun, String] {
  let checkpoint = self.refresh_checkpoint(job)
  guard checkpoint.retry_due(now) &&
    checkpoint.retry_source_run_id is Some(source_id) &&
    checkpoint.last_run_id == Some(source_id) else {
    return Err("Job \{job} is not due for retry")
  }
  let store = self.store
  let (source, _) = store.inspect_run(source_id)
  guard source.status is Failed &&
    source.job_id == job &&
    source.attempt == checkpoint.retry_attempts &&
    retry_allowed(source.error) else {
    return Err("Retry source is no longer eligible")
  }
  let claim = match store.retry_claim(source) {
    Some(claim) => claim
    None => store.reserve_retry(source, id)
  }
  let run = if @fsx.exists(store.run_meta_file(claim.id)) {
    let (saved, _) = store.inspect_run(claim.id)
    guard claim.matches(saved) && saved.status is Pending else {
      return Err("Retry already started")
    }
    saved
  } else {
    JobRun::{
      ..source,
      id: claim.id,
      trigger: Recovery,
      status: Pending,
      attempt: claim.attempt,
      retry_of: Some(source.id),
      workspace_dir: None,
      started_at: None,
      finished_at: None,
      summary: None,
      error: None,
    }
  }
  if store.request_for(source) is Some(bound) {
    store.save_request(run, { ..bound, scope: claim.scope, completed: None, })
  }
  store.commit_run_unlocked(run)
  self.checkpoints.save_checkpoint({
    ..checkpoint,
    last_triggered_at: Some(now),
    last_run_id: Some(run.id),
    next_retry_at: None,
    next_retry_epoch_ms_v2: None,
  })
  Ok(run)
}
