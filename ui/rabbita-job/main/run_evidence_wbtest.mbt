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
  let view = render_test_dom(
    component_of_html(render_run_evidence(@cmd.Emit(_ => @rabbita.none), live)),
  )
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

///|
test "a failed attempt links to its successful retry" {
  let snapshot = test_canvas_snapshot([
    UiNode::{
      id: "workflow:run-1",
      parent_id: None,
      kind: "Workflow",
      title: "Analysis",
      status: "Failed",
      summary: None,
      detail: None,
      run_id: Some("run-1"),
      step_id: None,
      artifact_id: None,
      memory_id: None,
      metadata: {
        "failure": null,
        "receipt": { "latest": { "run_id": "retry-2", "status": "Succeeded" } },
      },
      provisional: false,
    },
  ])
  let view = render_test_dom(
    component_of_html(
      render_run_evidence(@cmd.Emit(_ => @rabbita.none), snapshot),
    ),
  )
  assert_true(view.contains("retry-2") && view.contains("Open latest attempt"))
}

///|
test "the operator sees the blocking question or a quiet progress message" {
  for
    pair in [
      (
        (
          {
            "request_action": "provide_input",
            "question": { "text": "Which source?" },
          } : Json),
        "Which source?",
      ),
      (({ "request_action": "in_progress" } : Json), "Worker active"),
      (({ "request_action": "resume_launch" } : Json), "Resume this attempt"),
    ] {
    let (receipt, label) = pair
    let snapshot = test_canvas_snapshot([
      UiNode::{
        id: "workflow:run-1",
        parent_id: None,
        kind: "Workflow",
        title: "work",
        status: "Running",
        summary: None,
        detail: None,
        run_id: Some("run-1"),
        step_id: None,
        artifact_id: None,
        memory_id: None,
        metadata: { "receipt": receipt },
        provisional: false,
      },
    ])
    let view = render_test_dom(
      component_of_html(
        render_run_evidence(@cmd.Emit(_ => @rabbita.none), snapshot),
      ),
    )
    assert_true(view.contains(label))
  }
}
