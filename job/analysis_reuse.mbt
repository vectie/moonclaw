///|
fn analysis_reuse_allowed(config : AnalysisStepConfig) -> Bool {
  config.policy.skip_if_artifact_exists &&
  config.artifacts.logical_key is Some(_) &&
  !config.enable_tools &&
  !config.web_search &&
  config.execution_mode is None &&
  metadata_with_step_metadata(config.metadata, "patch_receipt_contract") is None
}

///|
// An index match is only a candidate. Re-open the successful producing
// step and the retained bytes before skipping any work.
async fn SystemStore::reuse_analysis(
  self : SystemStore,
  context : WorkflowStepContext,
  candidate : ArtifactRecord,
  revision : String,
) -> WorkflowStepResult? {
  let (source, steps) = self.inspect_run(candidate.run_id)
  guard source.status is Succeeded &&
    source.job_id == context.run.job_id &&
    steps.filter(s => s.step_id == context.step.id) is [step] &&
    step.output
    is Some({ "input_sha256": String(saved), "status": "completed", .. }) &&
    saved == revision &&
    report_reference(step)
    is Some(
      {
        "artifact_id": String(id),
        "version": version,
        "sha256": String(digest),
        "result_decision": "accepted"
        | "no_change",
        ..
      },
    ) &&
    candidate.id == id &&
    Json(candidate.version) == version else {
    return None
  }
  let content = self.verified_report_content(
    source,
    step.step_id,
    id,
    version,
    digest,
  )
  guard step.output is Some(Object(fields)) else { return None }
  let output = fields.copy()
  output["status"] = Json("skipped")
  output["content"] = Json(content)
  output["producer_run_id"] = Json(source.id)
  output["producer_scope"] = Json(self.run_scope(source.id))
  ignore(output.remove("usage"))
  ignore(output.remove("conversation_id"))
  ignore(output.remove("execution_isolation"))
  Some(
    WorkflowStepResult::new(
      output=Json::object(output),
      summary=Some("Reused verified analysis report"),
      metrics={ "calls": 0, "total_tokens": 0, "reused": true },
      logs=["Verified report " + id + " from " + source.id],
    ),
  )
}

///|
async fn SystemStore::verified_step_report(
  self : SystemStore,
  run : JobRun,
  step : JobStepRun,
) -> String {
  guard report_reference(step)
    is Some(
      {
        "artifact_id": String(id),
        "version": version,
        "sha256": String(digest),
        ..
      },
    ) else {
    fail("Missing committed report")
  }
  if step.metrics
    is { "resumed_from": String(parent), "source_scope": String(scope), .. } {
    guard run.retry_of == Some(parent) && self.run_scope(parent) == scope else {
      fail("Retry scope mismatch")
    }
    let (source, steps) = self.inspect_run(parent)
    guard self.retry_claim(source) is Some(claim) &&
      claim.matches(run) &&
      steps.filter(s => s.step_id == step.step_id) is [saved] &&
      saved.status is Succeeded &&
      saved.output == step.output &&
      self.request_for(source) is Some({ completed: Some(committed), .. }) &&
      committed.get(step.step_id) == Some(completed_step_digest(saved)) else {
      fail("Recovered report has changed")
    }
    return self.verified_step_report(source, saved)
  }
  let producer = if step.output is Some({ "status": "skipped", .. }) {
    guard step.output
      is Some(
        {
          "producer_run_id": String(source),
          "producer_scope": String(scope),
          "input_sha256": String(key),
          ..
        },
      ) &&
      self.run_scope(source) == scope else {
      fail("Missing producer binding")
    }
    let (original, steps) = self.inspect_run(source)
    guard original.job_id == run.job_id &&
      original.status is Succeeded &&
      steps.filter(s => s.step_id == step.step_id) is [saved] &&
      saved.status is Succeeded &&
      saved.output
      is Some(
        {
          "status": "completed",
          "input_sha256": String(old),
          "report_artifact_id": String(artifact),
          "report_sha256": String(sha),
          "report_version": v,
          ..
        },
      ) &&
      key == old &&
      id == artifact &&
      sha == digest &&
      version == v else {
      fail("The producing step has changed")
    }
    original
  } else {
    run
  }
  self.verified_report_content(producer, step.step_id, id, version, digest)
}
