///|
// New runs get an opaque identity under the store lock. A local run ID
// can repeat in a different home. The scope is an identifier, not a grant.
async fn SystemStore::ensure_run_scope(self : SystemStore, id : String) -> Unit {
  let path = @pathx.join(self.run_dir(id), "scope")
  if !@fsx.exists(self.run_meta_file(id)) && !@fsx.exists(path) {
    write_store_checkpoint(
      path,
      @encoding/utf8.encode(
        @capability.sha256_digest_ref_v1(@rand.bytes(32)).text(),
      ),
    )
  }
}

///|
async fn SystemStore::run_scope(self : SystemStore, id : String) -> String {
  comparison_id(id)
  let path = @pathx.join(self.run_dir(id), "scope")
  if @fsx.exists(path) {
    let scope = @fsx.read_file(path)
    guard scope.has_prefix("sha256:") && scope.length() == 71 else {
      fail("Invalid run scope")
    }
    scope
  } else {
    "legacy-" +
    @capability.sha256_digest_ref_v1(
      @encoding/utf8.encode(@fsx.resolve(self.root)),
    ).text()
  }
}

///|
fn report_reference(step : JobStepRun) -> Json? {
  guard step.status is Succeeded &&
    step.output is Some(output) &&
    output
    is {
      "report_artifact_id": String(id),
      "report_version": version,
      "report_sha256": String(digest),
      ..
    } else {
    return None
  }
  Some({
    "step_id": step.step_id,
    "artifact_id": id,
    "version": version,
    "sha256": digest,
    "result_decision": metadata_with_step_metadata(output, "result_decision").unwrap_or(
      Json::null(),
    ),
    "decision_source": metadata_with_step_metadata(output, "decision_source").unwrap_or(
      Json::null(),
    ),
  })
}

///|
// A checkpoint belongs to the job, so show it only for the attempt that
// actually scheduled the retry. Never attach it to a later manual run.
async fn SystemStore::retry_projection(
  self : SystemStore,
  run : JobRun,
) -> Json {
  guard run.status is Failed else { return Json::null() }
  comparison_id(run.job_id)
  let checkpoints = CheckpointStore::new(
    root=@pathx.join(self.root, "checkpoints"),
  )
  let path = checkpoints.checkpoint_file(run.job_id)
  if !@fsx.exists(path) {
    return Json::null()
  }
  let entry : CheckpointRecord? = try_load_json_file(path)
  guard entry is Some(checkpoint) else { return { "state": "unreadable" } }
  guard checkpoint.job_id == run.job_id &&
    checkpoint.retry_source_run_id == Some(run.id) &&
    checkpoint.next_retry_at is Some(low) else {
    return Json::null()
  }
  guard checkpoint.next_retry_epoch_ms_v2 is Some(epoch) &&
    epoch.to_int() == low else {
    return { "state": "needs_reconciliation" }
  }
  { "state": "scheduled", "deadline_ms": epoch.to_string() }
}

///|
/// A small projection of durable run facts. The producer digest is a claim
/// until read_report checks the bytes. No product acceptance is inferred.
pub async fn SystemStore::run_receipt(
  self : SystemStore,
  run : JobRun,
  steps : Array[JobStepRun],
) -> Json {
  let reports : Array[Json] = []
  for step in steps {
    guard step.run_id == run.id else { fail("Step does not belong to run") }
    if report_reference(step) is Some(report) {
      reports.push(report)
    }
  }
  let retry = self.retry_projection(run)
  let action = match run.status {
    Succeeded => if reports.is_empty() { "inspect" } else { "open_report" }
    Pending => "pending"
    Running => "inspect_before_retry"
    WaitingForInput => "provide_input"
    Failed if retry is { "state": "scheduled", .. } => "await_retry"
    Failed if !(retry is Null) => "inspect_checkpoint"
    Failed =>
      if retry_allowed(run.error) {
        "inspect_failure"
      } else {
        "resolve_prerequisite"
      }
    Cancelled => "cancelled"
  }
  {
    "schema": "moonclaw.proposal-receipt.v1",
    "scope": self.run_scope(run.id),
    "job_id": run.job_id,
    "run_id": run.id,
    "attempt": run.attempt,
    "status": run.status.to_json(),
    "terminal": run_status_is_terminal(run.status),
    "action": action,
    "reports": reports,
    "retry": retry,
    "failure": analysis_blocker(run.error).unwrap_or(Json::null()),
  }
}

///|
async fn SystemStore::inspect_reference(
  self : SystemStore,
  receipt : Json,
) -> (JobRun, Array[JobStepRun]) {
  guard receipt
    is {
      "schema": "moonclaw.proposal-receipt.v1",
      "scope": String(scope),
      "job_id": String(job),
      "run_id": String(id),
      "attempt": attempt,
      ..
    } else {
    fail("Expected a MoonClaw proposal receipt")
  }
  guard self.run_scope(id) == scope else { fail("Receipt scope mismatch") }
  let (run, steps) = self.inspect_run(id)
  guard job == run.job_id && attempt == Json(run.attempt) else {
    fail("Receipt job or attempt mismatch")
  }
  (run, steps)
}

///|
/// Resolve only explicit references, keeping failures local to their rows.
pub async fn SystemStore::inspect_batch(
  self : SystemStore,
  receipts : Array[Json],
) -> Array[Json] {
  let results : Array[Json] = []
  for i, receipt in receipts {
    let item = try {
      let (run, steps) = self.inspect_reference(receipt)
      self.run_receipt(run, steps)
    } catch {
      _ =>
        (
          {
            "index": i,
            "action": "check_reference",
            "error": "Unresolved run or mismatched receipt",
          } : Json)
    }
    results.push(item)
  }
  results
}

///|
/// Read a specific committed analysis report. The reference must match both
/// the durable step and the retained revision. A stale selection never follows
/// an updated artifact or falls back to a similarly named workspace file.
pub async fn SystemStore::read_report(
  self : SystemStore,
  receipt : Json,
  step_id : String,
) -> Json {
  let (run, steps) = self.inspect_reference(receipt)
  guard run.status is Succeeded &&
    receipt is { "status": "Succeeded", "reports": Array(reports), .. } else {
    fail("Select a completed receipt with a report")
  }
  guard steps.filter(step => step.step_id == step_id) is [step] &&
    report_reference(step) is Some(reference) &&
    reports.contains(reference) &&
    reference
    is {
      "artifact_id": String(id),
      "version": version,
      "sha256": String(digest),
      ..
    } else {
    fail("Report is absent or no longer matches the selected step")
  }
  let content = self.verified_report_content(run, step_id, id, version, digest)
  { "report": reference, "verified": true, "content": content }
}

///|
async fn SystemStore::verified_report_content(
  self : SystemStore,
  run : JobRun,
  step_id : String,
  id : String,
  version : Json,
  digest : String,
) -> String {
  let store = SystemStore::new(root=@fsx.resolve(self.root))
  let (record, _) = retained_artifact_record(store, id)
  guard record.job_id == run.job_id &&
    record.run_id == run.id &&
    Json(record.version) == version &&
    json_string_field(record.metadata, "step_id") == Some(step_id) else {
    fail("Report revision or producing step mismatch")
  }
  let bytes = comparison_bytes(record.path, 16777216)
  guard @capability.sha256_digest_ref_v1(bytes).text() == digest else {
    fail("Report digest mismatch")
  }
  @encoding/utf8.decode(bytes)
}
