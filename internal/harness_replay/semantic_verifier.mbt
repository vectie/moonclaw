///|
/// Claim-vs-evidence semantic verifier (`moonclaw.semantic-verifier.v1`).
///
/// Catches semantic misattribution bugs that pass syntactic/numeric checks
/// (e.g., citing a pre-signal return window as post-signal performance, unit
/// mismatches, sample-size mismatches, or baseline-pool mismatches) and
/// aggregates structured rubric scores.

///|
#derive(Eq, Debug)
pub(all) struct EvidenceReference {
  date_window : String
  unit : String
  sample_size : Int32
  baseline_pool : String
}

///|
#derive(Eq, Debug)
pub(all) struct ClaimAssertion {
  claim_id : String
  date_window : String
  unit : String
  sample_size : Int32
  baseline_pool : String
  rubric_score : Double?
}

///|
#derive(Eq, Debug)
pub(all) struct SemanticVerificationReport {
  contract : String
  claim_id : String
  passed : Bool
  violations : Array[String]
  rubric_score : Double?
}

///|
pub fn verify_claim_against_evidence(
  claim : ClaimAssertion,
  evidence : EvidenceReference,
  min_rubric_score~ : Double = 0.7,
) -> SemanticVerificationReport {
  let violations : Array[String] = []
  if claim.date_window != evidence.date_window {
    violations.push(
      "date_window mismatch: claimed `\{claim.date_window}` vs evidence `\{evidence.date_window}`",
    )
  }
  if claim.unit != evidence.unit {
    violations.push(
      "unit mismatch: claimed `\{claim.unit}` vs evidence `\{evidence.unit}`",
    )
  }
  if claim.sample_size != evidence.sample_size {
    violations.push(
      "sample_size mismatch: claimed \{claim.sample_size} vs evidence \{evidence.sample_size}",
    )
  }
  if claim.baseline_pool != evidence.baseline_pool {
    violations.push(
      "baseline_pool mismatch: claimed `\{claim.baseline_pool}` vs evidence `\{evidence.baseline_pool}`",
    )
  }
  match claim.rubric_score {
    Some(score) if score < min_rubric_score =>
      violations.push(
        "rubric_score \{score} is below minimum threshold \{min_rubric_score}",
      )
    _ => ()
  }
  {
    contract: "moonclaw.semantic-verifier.v1",
    claim_id: claim.claim_id,
    passed: violations.is_empty(),
    violations,
    rubric_score: claim.rubric_score,
  }
}
