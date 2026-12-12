///|
#derive(ToJson, FromJson, Debug)
pub(all) struct CheckpointRecord {
  job_id : String
  last_triggered_at : Int32?
  last_started_at : Int32?
  last_completed_at : Int32?
  last_success_at : Int32?
  last_run_id : String?
  retry_attempts : Int32
  next_retry_at : Int32?
  // v1 readers retain the residue. All new scheduling uses this instant.
  next_retry_epoch_ms_v2 : Int64?
  retry_source_run_id : String?
}

///|
pub struct CheckpointStore {
  root : String
  checkpoints : Map[String, CheckpointRecord]
}

///|
pub fn CheckpointStore::new(root~ : String) -> CheckpointStore {
  { root, checkpoints: {}, }
}

///|
fn CheckpointStore::checkpoint_file(
  self : CheckpointStore,
  job_id : String,
) -> String {
  self.root |> @pathx.join("\{job_id}.json")
}

///|
pub async fn CheckpointStore::load(self : CheckpointStore) -> Unit {
  clear_map(self.checkpoints)
  if !@fsx.exists(self.root) {
    return
  }
  let entries = @fsx.list_directory(self.root)
  for entry in entries {
    if !(entry.kind is Regular) || !entry.name.has_suffix(".json") {
      continue
    }
    let content = @fsx.read_file(entry.path)
    let checkpoint : CheckpointRecord = @json.from_json(@json.parse(content)) catch {
      error =>
        fail("Failed to load job checkpoint from \{entry.path}: \{error}")
    }
    self.checkpoints.set(checkpoint.job_id, checkpoint)
  }
}

///|
pub async fn CheckpointStore::save(self : CheckpointStore) -> Unit {
  for checkpoint in self.list() {
    self.save_checkpoint(checkpoint)
  }
}

///|
pub async fn CheckpointStore::save_checkpoint(
  self : CheckpointStore,
  checkpoint : CheckpointRecord,
) -> Unit {
  @fsx.make_directory(self.root, recursive=true, exists_ok=true)
  write_store_checkpoint(
    self.checkpoint_file(checkpoint.job_id),
    @encoding/utf8.encode(checkpoint.to_json().stringify()),
  )
  self.checkpoints.set(checkpoint.job_id, checkpoint)
}

///|
pub fn CheckpointStore::get(
  self : CheckpointStore,
  job_id : String,
) -> CheckpointRecord? {
  self.checkpoints.get(job_id)
}

///|
pub fn CheckpointStore::list(self : CheckpointStore) -> Array[CheckpointRecord] {
  self.checkpoints.values().to_array()
}

///|
pub struct RuntimeManager {
  store : SystemStore
  checkpoints : CheckpointStore
  active_runs : Map[String, String]
}

///|
pub fn RuntimeManager::new(root~ : String) -> RuntimeManager {
  {
    store: SystemStore::new(root~),
    checkpoints: CheckpointStore::new(root=root |> @pathx.join("checkpoints")),
    active_runs: {},
  }
}

///|
pub async fn RuntimeManager::load(self : RuntimeManager) -> Unit {
  self.store.load()
  self.checkpoints.load()
  clear_map(self.active_runs)
  for run in self.store.list_runs() {
    if run.status is Running {
      self.active_runs.set(run.job_id, run.id)
    }
  }
}

///|
pub fn RuntimeManager::store(self : RuntimeManager) -> SystemStore {
  self.store
}

///|
pub fn RuntimeManager::checkpoints(self : RuntimeManager) -> CheckpointStore {
  self.checkpoints
}

///|
pub fn RuntimeManager::is_job_active(
  self : RuntimeManager,
  job_id : String,
) -> Bool {
  self.active_runs.get(job_id) is Some(_)
}

///|
pub fn RuntimeManager::active_run_id(
  self : RuntimeManager,
  job_id : String,
) -> String? {
  self.active_runs.get(job_id)
}

///|
pub async fn RuntimeManager::register_definition(
  self : RuntimeManager,
  definition : JobDefinition,
) -> Unit {
  self.store.save_definition(definition)
}

///|
pub async fn RuntimeManager::register_workflow(
  self : RuntimeManager,
  workflow : WorkflowDefinition,
) -> Unit {
  self.store.save_workflow(workflow)
}

///|
pub async fn RuntimeManager::create_run(
  self : RuntimeManager,
  run_id : String,
  job_id : String,
  trigger : TriggerSource,
  now_ms : Int32,
  parent_run_id~ : String? = None,
  parent_step_id~ : String? = None,
  depth~ : Int32 = 0,
) -> Result[JobRun, String] {
  self.create_prepared_run(
    run_id,
    job_id,
    trigger,
    now_ms,
    parent_run_id~,
    parent_step_id~,
    depth~,
  )
}

///|
async fn RuntimeManager::create_prepared_run(
  self : RuntimeManager,
  run_id : String,
  job_id : String,
  trigger : TriggerSource,
  now_ms : Int32,
  parent_run_id~ : String? = None,
  parent_step_id~ : String? = None,
  depth~ : Int32 = 0,
  initial_input~ : Json? = None,
  sources~ : Map[String, String]? = None,
  detached_home~ : String? = None,
) -> Result[JobRun, String] {
  if self.is_job_active(job_id) {
    return Err("Job \{job_id} already has an active run")
  }
  let definition = match self.store.get_definition(job_id) {
    Some(definition) => definition
    None => return Err("Unknown job definition: \{job_id}")
  }
  let run = JobRun::{
    id: run_id,
    job_id,
    trigger,
    parent_run_id,
    parent_step_id,
    depth,
    workspace_dir: None,
    status: Pending,
    attempt: 1,
    retry_of: None,
    started_at: None,
    finished_at: None,
    summary: None,
    error: None,
  }
  let created = self.store.with_store_lock(() => {
    comparison_id(run_id)
    if self.store.get_run(run_id) is Some(_) ||
      @fsx.exists(self.store.run_meta_file(run_id)) ||
      @fsx.exists(@pathx.join(self.store.run_dir(run_id), "scope")) {
      return false
    }
    let checkpoint = self.refresh_checkpoint(job_id)
    if detached_home is Some(home) && initial_input is Some(input) {
      @fsx.make_directory(
        detached_run_input_dir(home),
        recursive=true,
        exists_ok=true,
      )
      write_store_checkpoint(
        detached_run_input_path(home, run_id),
        @encoding/utf8.encode(input.stringify()),
      )
    }
    ignore(self.store.bind_request(run, definition, initial_input, sources~))
    self.store.commit_run_unlocked(run)
    self.checkpoints.save_checkpoint({
      ..RuntimeManager::clear_retry_state(checkpoint),
      last_triggered_at: Some(now_ms),
      last_run_id: Some(run_id),
    })
    true
  })
  guard created else { return Err("Run ID already exists: " + run_id) }
  ensure_controller_records_for_run(self.store, definition, run, now_ms)
  Ok(run)
}

///|
pub async fn RuntimeManager::mark_run_started(
  self : RuntimeManager,
  run_id : String,
  now_ms : Int32,
) -> JobRun? {
  self.begin_attempt(run_id, now_ms, resuming=false)
}

///|
pub async fn RuntimeManager::mark_run_resumed(
  self : RuntimeManager,
  run_id : String,
  now_ms : Int32,
) -> JobRun? {
  self.begin_attempt(run_id, now_ms, resuming=true)
}

///|
fn RuntimeManager::checkpoint_for(
  self : RuntimeManager,
  job_id : String,
) -> CheckpointRecord {
  self.checkpoints
  .get(job_id)
  .unwrap_or_else(() => {
    job_id,
    last_triggered_at: None,
    last_started_at: None,
    last_completed_at: None,
    last_success_at: None,
    last_run_id: None,
    retry_attempts: 0,
    next_retry_at: None,
    next_retry_epoch_ms_v2: None,
    retry_source_run_id: None,
  })
}

///|
// Only expand the current clock sample. A persisted legacy residue alone
// cannot distinguish two epochs separated by a wrap. Leave it for inspection.
fn CheckpointRecord::retry_due(self : CheckpointRecord, now_ms : Int32) -> Bool {
  guard self.next_retry_at is Some(low) &&
    self.next_retry_epoch_ms_v2 is Some(deadline) &&
    deadline.to_int() == low else {
    return false
  }
  unwrapped_epoch_ms_near(now_ms, @async.now()) >= deadline
}

///|
fn RuntimeManager::definition_retry_policy(
  self : RuntimeManager,
  job_id : String,
) -> RetryPolicy? {
  self.store
  .get_definition(job_id)
  .bind(fn(definition) { definition.retry_policy })
}

///|
fn RuntimeManager::clear_retry_state(
  checkpoint : CheckpointRecord,
) -> CheckpointRecord {
  {
    ..checkpoint,
    retry_attempts: 0,
    next_retry_at: None,
    next_retry_epoch_ms_v2: None,
    retry_source_run_id: None,
  }
}

///|
fn RuntimeManager::with_failure_retry_state(
  self : RuntimeManager,
  run : JobRun,
  checkpoint : CheckpointRecord,
  now_ms : Int32,
) -> CheckpointRecord {
  match self.definition_retry_policy(run.job_id) {
    Some(policy) if policy.max_attempts > checkpoint.retry_attempts &&
      retry_allowed(run.error) => {
      let next_attempt = checkpoint.retry_attempts + 1
      let delay_ms = retry_delay_ms(policy.backoff_ms.unwrap_or(0), run.error)
      let deadline = unwrapped_epoch_ms_near(now_ms, @async.now()) +
        delay_ms.to_int64()
      {
        ..checkpoint,
        retry_attempts: next_attempt,
        next_retry_at: Some(deadline.to_int()),
        next_retry_epoch_ms_v2: Some(deadline),
        retry_source_run_id: Some(run.id),
      }
    }
    _ => RuntimeManager::clear_retry_state(checkpoint)
  }
}

///|
async fn RuntimeManager::finish_run_with_status(
  self : RuntimeManager,
  run_id : String,
  status : RunStatus,
  now_ms : Int32,
  summary : String?,
  error : String?,
  request_cancel~ : Bool = false,
) -> JobRun? {
  self.store.with_store_lock(() => {
    guard self.current_attempt(run_id) is Some(run) else { return None }
    if run_status_is_terminal(run.status) {
      if self.active_runs.get(run.job_id) == Some(run.id) {
        ignore(self.active_runs.remove(run.job_id))
      }
      return Some(run)
    }
    if request_cancel {
      match self.store.try_execution_lease(run_id) {
        None => {
          write_store_checkpoint(
            self.store.cancel_marker(run),
            @encoding/utf8.encode("cancel"),
          )
          return Some(run)
        }
        Some(lease) => lease.close()
      }
    }
    let stopping = self.store.stop_requested(run)
    let status = if stopping { RunStatus::Cancelled } else { status }
    let summary = if stopping {
      Some(
        "Cancellation acknowledged. Inspect recorded effects before retrying.",
      )
    } else {
      summary
    }
    let previous = self.refresh_checkpoint(run.job_id)
    let updated = JobRun::{
      ..run,
      status,
      finished_at: Some(now_ms),
      summary: match summary {
        Some(summary) => Some(summary)
        None => run.summary
      },
      error: match error {
        Some(error) => Some(error)
        None => run.error
      },
    }
    if status is Failed &&
      error != Some(REQUEST_UNAVAILABLE) &&
      self.store.request_for(run) is Some(request) {
      let completed : Map[String, String] = Map([])
      for step in self.store.inspect_run(run.id).1 {
        if step.status is Succeeded {
          completed[step.step_id] = completed_step_digest(step)
        }
      }
      self.store.save_request(run, { ..request, completed: Some(completed), })
    }
    self.store.commit_run_unlocked(updated)
    if self.active_runs.get(updated.job_id) == Some(updated.id) {
      ignore(self.active_runs.remove(updated.job_id))
    }
    if previous.last_run_id is Some(other) && other != run.id {
      return Some(updated)
    }
    let base = CheckpointRecord::{
      ..previous,
      last_completed_at: Some(now_ms),
      last_success_at: if status is Succeeded {
        Some(now_ms)
      } else {
        previous.last_success_at
      },
      last_run_id: Some(updated.id),
    }
    let checkpoint = if status is Failed {
      self.with_failure_retry_state(updated, base, now_ms)
    } else {
      RuntimeManager::clear_retry_state(base)
    }
    self.checkpoints.save_checkpoint(checkpoint)
    Some(updated)
  })
}

///|
pub async fn RuntimeManager::mark_run_succeeded(
  self : RuntimeManager,
  run_id : String,
  now_ms : Int32,
  summary? : String?,
) -> JobRun? {
  self.finish_run_with_status(
    run_id,
    Succeeded,
    now_ms,
    summary.unwrap_or(None),
    None,
  )
}

///|
pub async fn RuntimeManager::mark_run_failed(
  self : RuntimeManager,
  run_id : String,
  now_ms : Int32,
  error : String,
  summary? : String?,
) -> JobRun? {
  self.finish_run_with_status(
    run_id,
    Failed,
    now_ms,
    summary.unwrap_or(None),
    Some(error),
  )
}

///|
pub async fn RuntimeManager::cancel_run(
  self : RuntimeManager,
  run_id : String,
  now_ms : Int32,
  summary? : String?,
) -> JobRun? {
  self.finish_run_with_status(
    run_id,
    Cancelled,
    now_ms,
    summary.unwrap_or(None),
    None,
    request_cancel=true,
  )
}

///|
pub async fn RuntimeManager::mark_run_waiting_for_input(
  self : RuntimeManager,
  run_id : String,
  now_ms : Int32,
  summary? : String?,
) -> JobRun? {
  self.finish_run_with_status(
    run_id,
    WaitingForInput,
    now_ms,
    summary.unwrap_or(None),
    None,
  )
}

///|
pub async fn RuntimeManager::trigger_definition(
  self : RuntimeManager,
  run_id : String,
  job_id : String,
  trigger : TriggerSource,
  now_ms : Int32,
  parent_run_id~ : String? = None,
  parent_step_id~ : String? = None,
  depth~ : Int32 = 0,
  initial_input~ : Json? = None,
) -> Result[JobRun, String] {
  self.create_prepared_run(
    run_id,
    job_id,
    trigger,
    now_ms,
    initial_input~,
    parent_run_id~,
    parent_step_id~,
    depth~,
  )
}

///|
pub async fn RuntimeManager::trigger_retry_run(
  self : RuntimeManager,
  run_id : String,
  job_id : String,
  now_ms : Int32,
) -> Result[JobRun, String] {
  if self.is_job_active(job_id) {
    return Err("Job \{job_id} already has an active run")
  }
  let definition = match self.store.get_definition(job_id) {
    Some(definition) => definition
    None => return Err("Unknown job definition: \{job_id}")
  }
  guard definition.retry_policy is Some(_) else {
    return Err("Job \{job_id} has no retry policy")
  }
  self.store.with_store_lock(() => {
    self.claim_retry_unlocked(run_id, job_id, now_ms)
  })
}

///|
pub async fn RuntimeManager::trigger_due_definitions(
  self : RuntimeManager,
  now_ms : Int32,
  next_run_id : () -> String,
) -> Array[JobRun] {
  let created : Array[JobRun] = []
  let scheduled_job_ids : Map[String, Unit] = Map([])
  for checkpoint in self.checkpoints.list() {
    if scheduled_job_ids.contains(checkpoint.job_id) ||
      self.is_job_active(checkpoint.job_id) {
      continue
    }
    if checkpoint.retry_due(now_ms) {
      match self.trigger_retry_run(next_run_id(), checkpoint.job_id, now_ms) {
        Ok(run) => {
          created.push(run)
          scheduled_job_ids.set(run.job_id, ())
        }
        Err(_) => ()
      }
    }
  }
  for definition in self.due_definitions(now_ms) {
    if scheduled_job_ids.contains(definition.id) {
      continue
    }
    match self.create_run(next_run_id(), definition.id, Scheduled, now_ms) {
      Ok(run) => created.push(run)
      Err(_) => ()
    }
  }
  created
}

///|
pub fn RuntimeManager::list_active_runs(self : RuntimeManager) -> Array[JobRun] {
  let active : Array[JobRun] = []
  for run_id in self.active_runs.values() {
    match self.store.get_run(run_id) {
      Some(run) => active.push(run)
      None => ()
    }
  }
  active.sort_by(fn(left, right) { left.id.compare(right.id) })
  active
}

///|
pub fn RuntimeManager::list_recent_runs(
  self : RuntimeManager,
  limit~ : Int32 = 20,
) -> Array[JobRun] {
  let runs = self.store.list_runs()
  runs.sort_by(fn(left, right) {
    let left_ts = left.finished_at.unwrap_or(left.started_at.unwrap_or(0))
    let right_ts = right.finished_at.unwrap_or(right.started_at.unwrap_or(0))
    right_ts.compare(left_ts)
  })
  if limit >= runs.length() {
    runs
  } else {
    runs[:limit].to_owned()
  }
}

///|
pub fn RuntimeManager::due_definitions(
  self : RuntimeManager,
  now_ms : Int32,
) -> Array[JobDefinition] {
  let due : Array[JobDefinition] = []
  for definition in self.store.list_definitions() {
    if !definition.enabled {
      continue
    }
    if self.is_job_active(definition.id) {
      continue
    }
    let schedule = match definition.schedule {
      Some(schedule) => schedule
      None => continue
    }
    let interval_minutes = match schedule.interval_minutes {
      Some(interval_minutes) if interval_minutes > 0 => interval_minutes
      _ => continue
    }
    let interval_ms = interval_minutes * 60 * 1000
    let checkpoint = self.checkpoints.get(definition.id)
    let retry_pending = match checkpoint {
      Some(checkpoint) => checkpoint.next_retry_at is Some(_)
      None => false
    }
    if retry_pending {
      continue
    }
    let last_mark = match checkpoint {
      Some(checkpoint) =>
        checkpoint.last_triggered_at.unwrap_or(
          checkpoint.last_started_at.unwrap_or(0),
        )
      None => 0
    }
    if last_mark == 0 || now_ms - last_mark >= interval_ms {
      due.push(definition)
    }
  }
  due
}

///|
pub extend CheckpointRecord with ToJson::{to_json}

///|
pub extend CheckpointRecord with @moonbitlang/core/json.FromJson::{from_json}

///|
pub extend CheckpointRecord with @moonbitlang/core/debug.Debug::{to_repr}
