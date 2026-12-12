///|
fn report_evidence_label(metadata : Json) -> String? {
  guard metadata
    is {
      "committed_report": {
        "step_id": String(step),
        "version": Number(version, ..),
        "result_decision": String(decision),
        "decision_source": String(source),
        ..
      },
      ..
    } else {
    return None
  }
  let judgment = match source {
    "default" => "No explicit decision"
    "budget" => "Budget reached · Review required"
    "missing_decision" => "Review required"
    "execution_metadata" => "Agent decision · " + decision
    "configuration" => "Configured decision · " + decision
    _ => "Inferred from text · " + decision
  }
  Some("\{step} · Report v\{version.to_int()} · \{judgment}")
}

///|
fn failure_instruction(failure : Json) -> String {
  match failure {
    { "failure_code": "request_unavailable", .. } =>
      "Restore the approved request and source revision before continuing."
    { "failure_code": "reconcile_effect", .. } =>
      "Check the prior effect with its owner before running again."
    { "failure_code": "analysis_budget_exhausted", .. } =>
      "Review usage and the saved output before granting more budget."
    { "failure_code": "acp_grant_required", .. } =>
      "Request a MoonFort sandbox grant before launching ACP."
    { "failure_code": "acp_configuration_required", .. } =>
      "Check the ACP target and its command before retrying."
    { "failure_code": "model_configuration_required", .. } =>
      "Check which model is configured for this job."
    { "failure_code": "provider_auth_required", .. } =>
      "Check the provider account in MoonGate."
    {
      "failure_code": "provider_quota_exhausted",
      "resume_after": String(time),
      ..
    } => "Provider quota exhausted. Check availability after " + time + "."
    { "failure_code": "provider_quota_exhausted", .. } =>
      "Provider quota exhausted. Check the account in MoonGate before retrying."
    { "retryable": true, .. } =>
      "The provider is temporarily unavailable. Check scheduled retries before resubmitting."
    _ => "Inspect the failed step and any saved effects before retrying."
  }
}

///|
fn render_run_evidence(dispatch : Emit[Msg], snapshot : UiSnapshot) -> Html {
  let reports : Array[String] = []
  let mut receipt = Json::null()
  let mut failure = Json::null()
  for node in snapshot.nodes {
    if node.run_id == Some(snapshot.run.id) && node.kind == "Workflow" {
      if node.metadata is { "failure": value, .. } {
        failure = value
      }
      if node.metadata is { "receipt": info, .. } {
        receipt = info
      }
    }
    if node.run_id == Some(snapshot.run.id) &&
      node.kind == "Step" &&
      !node.provisional &&
      normalize_status(node.status) == "Succeeded" &&
      report_evidence_label(node.metadata) is Some(label) {
      reports.push(label)
    }
  }
  let status = normalize_status(snapshot.run.status)
  let instruction = if receipt
    is { "latest": { "run_id": String(id), "status": String(state), .. }, .. } {
    "Latest retry " + id + " · " + state
  } else if receipt is { "request_action": "cancellation_requested", .. } {
    "Cancellation requested. Waiting for the worker to stop."
  } else if receipt is { "request_action": "resume_launch", .. } {
    "Launch interrupted. Resume this attempt without submitting again."
  } else if receipt is { "request_action": "in_progress", .. } {
    "Worker active. No action needed."
  } else if receipt is { "question": { "text": String(question), .. }, .. } {
    "Input needed · " + question
  } else if receipt is { "request_action": "await_retry", .. } {
    "A retry is scheduled. No action needed."
  } else if receipt
    is {
      "request_action": "inspect_claim"
      | "check_reference"
      | "inspect_checkpoint",
      ..
    } {
    "Inspect the recorded retry before resubmitting."
  } else if run_status_is_live(status) &&
    (!snapshot.artifacts.is_empty() || !reports.is_empty()) {
    "Outputs are available. This run has not finished. Inspect progress before retrying."
  } else if status == "WaitingForInput" {
    "Provide the requested input to continue this run."
  } else if status == "Failed" {
    failure_instruction(failure)
  } else if !reports.is_empty() {
    "Report recorded. Verify the selected revision before use."
  } else {
    return nothing
  }
  div(
    class="focus-block",
    [
      p(class="kv-label", "Run evidence"),
      p(class="timeline-detail", instruction),
      match receipt {
        { "latest": { "run_id": String(id), .. }, .. } =>
          button(
            class="focus-event",
            on_click=dispatch(SelectRun(id)),
            "Open latest attempt",
          )
        _ => nothing
      },
      ..reports.map(label => p(class="muted", label)),
    ],
  )
}
