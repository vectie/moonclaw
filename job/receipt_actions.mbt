///|
/// Follow a launch reference. Previously selected successful receipts stay
/// pinned, including the reference embedded in a saved delivery response.
pub async fn SystemStore::deliver_report(
  self : SystemStore,
  reference : Json,
  step_id? : String,
) -> Json {
  let (run, steps) = self.inspect_reference(reference)
  let current = self.run_receipt(run, steps)
  guard current is { "request_action": "open_report", .. } else {
    fail("No completed report on the verified request chain")
  }
  let selected = match reference {
    { "status": "Succeeded", .. } => reference
    { "latest": { "status": "Succeeded", .. } as pinned, .. } => {
      guard current is { "latest": live, .. } &&
        self.inspect_reference(pinned).0.id == self.inspect_reference(live).0.id else {
        fail("Saved retry selection changed")
      }
      pinned
    }
    _ =>
      match current {
        { "latest": latest, .. } => latest
        _ => current
      }
  }
  let step = match (step_id, selected) {
    (Some(id), _) => id
    (None, { "reports": [{ "step_id": String(id), .. }], .. }) => id
    _ => fail("Select exactly one report with --step ID")
  }
  let delivery = self.read_report(selected, step)
  if delivery is Object(fields) {
    fields["receipt"] = selected
  }
  delivery
}

///|
/// The lease spans checkpoint validation and consumption. Never follow a
/// newer attempt when applying an operator answer or retrying a handoff.
pub async fn GatewayJobApp::resume_receipt(
  self : GatewayJobApp,
  reference : Json,
  answer? : String,
) -> Json {
  let runtime = self.runtime()
  let store = runtime.store()
  let (run, _) = store.inspect_reference(reference)
  guard store.claim_execution(run) is Some(lease) else {
    fail("Run is active or no longer resumable")
  }
  defer lease.close()
  let (current, steps) = store.inspect_reference(reference)
  let validated = store.attempt_receipt(current, steps)
  let initial_input = match (reference, validated, answer) {
    ({ "action": "resume_launch", .. }, { "action": "resume_launch", .. }, None) =>
      None
    (
      { "action": "provide_input", "question": question, .. },
      { "action": "provide_input", "question": actual, .. },
      Some(text),
    ) if question == actual && !text.is_blank() && text.length() <= 16000 =>
      Some(({ "resume_content": text } : Json))
    _ => fail("Refresh this attempt and answer its current checkpoint")
  }
  execute_owned_run(
    runtime,
    current,
    () => self.now(),
    () => self.new_workflow_engine(),
    initial_input~,
  )
  let (updated, saved) = store.inspect_run(run.id)
  store.run_receipt(updated, saved)
}
