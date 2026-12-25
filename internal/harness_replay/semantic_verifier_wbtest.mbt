///|
test "semantic verifier catches pre-signal vs post-signal date window and unit mismatches" {
  let evidence : EvidenceReference = {
    date_window: "pre_signal_5d",
    unit: "bps",
    sample_size: 35,
    baseline_pool: "csi300_control",
  }
  let bad = verify_claim_against_evidence(
    {
      claim_id: "resident-B-01",
      date_window: "post_signal_5d",
      unit: "percent",
      sample_size: 35,
      baseline_pool: "csi300_control",
      rubric_score: Some(0.85),
    },
    evidence,
  )
  assert_false(bad.passed)
  assert_eq(bad.violations.length(), 2)

  let good = verify_claim_against_evidence(
    {
      claim_id: "resident-H-367",
      date_window: "pre_signal_5d",
      unit: "bps",
      sample_size: 35,
      baseline_pool: "csi300_control",
      rubric_score: Some(0.92),
    },
    evidence,
  )
  assert_true(good.passed)
  assert_eq(good.violations.length(), 0)
}
