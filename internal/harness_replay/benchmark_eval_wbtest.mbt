///|
test "benchmark scorecard evaluates SWE-bench resolved cases and detects regressions" {
  let card = score_benchmark_cases("SWE-bench_Lite", [
    {
      benchmark: "SWE-bench_Lite",
      instance_id: "pallets__flask-4992",
      repo: "pallets/flask",
      fail_to_pass_total: 2,
      fail_to_pass_passed: 2,
      pass_to_pass_total: 40,
      pass_to_pass_passed: 40,
      patch_applied: true,
      elapsed_ms: 10600,
      input_tokens: 11372,
      output_tokens: 320,
    },
    {
      benchmark: "SWE-bench_Lite",
      instance_id: "psf__requests-3362",
      repo: "psf/requests",
      fail_to_pass_total: 1,
      fail_to_pass_passed: 1,
      pass_to_pass_total: 30,
      pass_to_pass_passed: 29,
      patch_applied: true,
      elapsed_ms: 15400,
      input_tokens: 9200,
      output_tokens: 410,
    },
  ])
  assert_eq(card.contract, "moonclaw.benchmark-eval.v1")
  assert_eq(card.total_cases, 2)
  assert_eq(card.resolved_cases, 1)
  assert_eq(card.regression_cases, 1)
  assert_eq(card.resolve_rate, 0.5)
  assert_eq(card.total_input_tokens, 20572)
}
