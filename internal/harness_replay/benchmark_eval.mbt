///|
/// Public agent benchmark evaluation adapter (`moonclaw.benchmark-eval.v1`)
/// supporting standard SWE-bench, GAIA, and AgentBench case records.

///|
#derive(Eq, Debug)
pub(all) struct BenchmarkCaseResult {
  benchmark : String
  instance_id : String
  repo : String
  fail_to_pass_total : Int32
  fail_to_pass_passed : Int32
  pass_to_pass_total : Int32
  pass_to_pass_passed : Int32
  patch_applied : Bool
  elapsed_ms : Int32
  input_tokens : Int32
  output_tokens : Int32
}

///|
#derive(Eq, Debug)
pub(all) struct BenchmarkScorecard {
  contract : String
  benchmark : String
  total_cases : Int32
  resolved_cases : Int32
  patch_applied_cases : Int32
  regression_cases : Int32
  resolve_rate : Double
  total_input_tokens : Int32
  total_output_tokens : Int32
  mean_elapsed_ms : Double
}

///|
pub fn BenchmarkCaseResult::is_resolved(self : BenchmarkCaseResult) -> Bool {
  self.patch_applied &&
  self.fail_to_pass_total > 0 &&
  self.fail_to_pass_passed == self.fail_to_pass_total &&
  self.pass_to_pass_passed == self.pass_to_pass_total
}

///|
pub fn BenchmarkCaseResult::has_regression(self : BenchmarkCaseResult) -> Bool {
  self.pass_to_pass_total > 0 &&
  self.pass_to_pass_passed < self.pass_to_pass_total
}

///|
pub fn score_benchmark_cases(
  benchmark : String,
  cases : Array[BenchmarkCaseResult],
) -> BenchmarkScorecard {
  let total = cases.length()
  let mut resolved = 0
  let mut applied = 0
  let mut regressions = 0
  let mut in_toks = 0
  let mut out_toks = 0
  let mut total_ms = 0
  for item in cases {
    if item.patch_applied {
      applied += 1
    }
    if item.is_resolved() {
      resolved += 1
    }
    if item.has_regression() {
      regressions += 1
    }
    in_toks += item.input_tokens
    out_toks += item.output_tokens
    total_ms += item.elapsed_ms
  }
  {
    contract: "moonclaw.benchmark-eval.v1",
    benchmark,
    total_cases: total,
    resolved_cases: resolved,
    patch_applied_cases: applied,
    regression_cases: regressions,
    resolve_rate: if total == 0 {
      0.0
    } else {
      resolved.to_double() / total.to_double()
    },
    total_input_tokens: in_toks,
    total_output_tokens: out_toks,
    mean_elapsed_ms: if total == 0 {
      0.0
    } else {
      total_ms.to_double() / total.to_double()
    },
  }
}

///|
pub fn BenchmarkScorecard::to_json(self : BenchmarkScorecard) -> Json {
  {
    "contract": self.contract,
    "benchmark": self.benchmark,
    "total_cases": self.total_cases,
    "resolved_cases": self.resolved_cases,
    "patch_applied_cases": self.patch_applied_cases,
    "regression_cases": self.regression_cases,
    "resolve_rate": self.resolve_rate,
    "total_input_tokens": self.total_input_tokens,
    "total_output_tokens": self.total_output_tokens,
    "mean_elapsed_ms": self.mean_elapsed_ms,
  }
}
