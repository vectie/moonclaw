///|
fn completed_step_digest(step : JobStepRun) -> String {
  @capability.sha256_digest_ref_v1(
    @encoding/utf8.encode(step.to_json().stringify()),
  ).text()
}

///|
// Only a contiguous, verified prefix of this request can cross attempts.
// An uncertain checkpoint must not turn into another invocation.
async fn SystemStore::retry_steps(
  self : SystemStore,
  run : JobRun,
  workflow : WorkflowDefinition,
) -> Array[JobStepRun] {
  guard run.retry_of is Some(id) else { return [] }
  let (source, steps) = self.inspect_run(id)
  guard self.retry_claim(source) is Some(claim) && claim.matches(run) else {
    fail("Retry lineage changed")
  }
  if steps.is_empty() && self.request_for(source) is None {
    return []
  }
  guard self.request_for(source) is Some(previous) &&
    previous.workflow is Some(original) &&
    Json(original) == Json(workflow) &&
    previous.completed is Some(committed) else {
    fail("Missing retry checkpoint")
  }
  let restored : Array[JobStepRun] = []
  for step in workflow.steps {
    guard committed.get(step.id) is Some(digest) else { break }
    guard steps.filter(s => s.step_id == step.id) is [saved] &&
      saved.status is Succeeded &&
      completed_step_digest(saved) == digest else {
      fail("Completed step changed")
    }
    if report_reference(saved) is Some(_) {
      ignore(self.verified_step_report(source, saved))
    }
    restored.push({
      ..saved,
      id: run.id + ":" + step.id,
      run_id: run.id,
      started_at: None,
      finished_at: None,
      retry_count: 0,
      metrics: {
        "resumed_from": id,
        "source_scope": claim.source_scope,
        "calls": 0,
        "total_tokens": 0,
        "reused": true,
      },
      logs: ["Restored committed step from " + id],
    })
  }
  guard restored.length() == committed.length() &&
    steps.filter(s => s.status is Succeeded).length() == restored.length() else {
    fail("Incomplete retry history")
  }
  restored
}
