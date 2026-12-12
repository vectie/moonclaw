///|
test "run evidence distinguishes a default label from an explicit decision" {
  inspect(
    report_evidence_label({
      "committed_report": {
        "step_id": "summary",
        "version": 3,
        "result_decision": "accepted",
        "decision_source": "default",
      },
    }).unwrap(),
    content="summary · Report v3 · No explicit decision",
  )
  let snapshot = test_canvas_snapshot([])
  let live = {
    ..snapshot,
    artifacts: [
      {
        id: "id",
        artifact_type: "report",
        logical_key: None,
        path: "path",
        content_type: "text/plain",
      },
    ],
  }
  let view = render_test_dom(component_of_html(render_run_evidence(live)))
  assert_true(view.contains("This run has not finished"))
}

///|
test "quota guidance does not promise a scheduled retry" {
  let label = failure_instruction({
    "failure_code": "provider_quota_exhausted",
    "resume_after": "2026-12-31T00:00:00+08:00",
  })
  inspect(
    label,
    content="Provider quota exhausted. Check availability after 2026-12-31T00:00:00+08:00.",
  )
}
