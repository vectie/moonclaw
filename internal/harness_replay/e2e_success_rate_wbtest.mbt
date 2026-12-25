///|
test "e2e success rate merges retries, separates human fallback, and counts validated negative conclusions" {
  let report = evaluate_e2e_success_rate("2026-12-25", [
    // Task A: failed attempt 1, succeeded attempt 2 -> 1 unique autonomous completion, 1 merged retry
    {
      task_id: "H-367",
      task_type: "research_experiment",
      due: true,
      attempt: 1,
      accepted: false,
      human_assisted: false,
      negative_conclusion_accepted: false,
    },
    {
      task_id: "H-367",
      task_type: "research_experiment",
      due: true,
      attempt: 2,
      accepted: false,
      human_assisted: false,
      negative_conclusion_accepted: true,
    },
    // Task B: completed with human fallback -> tracked separately from autonomous
    {
      task_id: "C-101",
      task_type: "coding_fix",
      due: true,
      attempt: 1,
      accepted: true,
      human_assisted: true,
      negative_conclusion_accepted: false,
    },
    // Task C: failed due task
    {
      task_id: "C-102",
      task_type: "coding_fix",
      due: true,
      attempt: 1,
      accepted: false,
      human_assisted: false,
      negative_conclusion_accepted: false,
    },
    // Task D: not due in this window -> excluded from denominator
    {
      task_id: "C-103",
      task_type: "coding_fix",
      due: false,
      attempt: 1,
      accepted: true,
      human_assisted: false,
      negative_conclusion_accepted: false,
    },
  ])
  assert_eq(report.contract, "moonclaw.e2e-success-rate.v1")
  assert_eq(report.due_unique_tasks, 3)
  assert_eq(report.autonomous_completed, 1)
  assert_eq(report.human_assisted_completed, 1)
  assert_eq(report.negative_conclusions_completed, 1)
  assert_eq(report.failed_unique_tasks, 1)
  assert_eq(report.merged_retries, 1)
  assert_eq(report.cohorts.length(), 2)
}
