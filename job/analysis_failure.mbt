///|
const RECONCILE_ANALYSIS_EFFECT = "Reconcile the prior tool or provider execution before repeating it"

///|
const REQUEST_UNAVAILABLE = "The approved request or source revision is unavailable"

///|
// The legacy executor returns a string. Encode only our allowlisted public
// projection for HTTP failures; keep other executor errors unchanged.
fn analysis_failure(error : Json, fallback : String) -> String {
  guard error is [String(kind), _] &&
    ["HttpError", "HttpRetryError"].contains(kind) else {
    return fallback
  }
  @openai.provider_failure(error).stringify()
}

///|
fn analysis_blocker(error : String?) -> Json? {
  guard error is Some(text) else { return None }
  if text == REQUEST_UNAVAILABLE {
    return Some({ "failure_code": "request_unavailable", "retryable": false })
  }
  if text == "Analysis budget exhausted" ||
    text.has_prefix("Analysis exceeded token budget: ") {
    return Some({
      "failure_code": "analysis_budget_exhausted",
      "retryable": false,
    })
  }
  if text == RECONCILE_ANALYSIS_EFFECT {
    return Some({ "failure_code": "reconcile_effect", "retryable": false })
  }
  // These are specific pre-launch errors produced by the local adapters.
  // A generic process failure may already have effects.
  if text.has_prefix("ACP backend execution is disabled for target ") &&
    text.has_suffix("a MoonFort ExecutionSandbox grant is required") {
    return Some({ "failure_code": "acp_grant_required", "retryable": false })
  }
  if text.has_prefix("Unknown ACP target: ") ||
    text == "ACP analysis execution requires execution_target" ||
    text.has_prefix("ACP launch plan is missing a command for backend ") {
    return Some({
      "failure_code": "acp_configuration_required",
      "retryable": false,
    })
  }
  if text.has_prefix("Model not found: ") {
    return Some({
      "failure_code": "model_configuration_required",
      "retryable": false,
    })
  }
  guard text.has_prefix("{") else { return None }
  let value = @json.parse(text) catch { _ => return None }
  guard value
    is {
      "failure_code": String(code),
      "retryable": True
      | False,
      "http_status": Number(status, ..),
      ..
    } &&
    status >= 100 &&
    status <= 599 else {
    return None
  }
  let retryable = match code {
    "provider_temporarily_unavailable" | "provider_rate_limited" => true
    "provider_quota_exhausted"
    | "provider_auth_required"
    | "provider_context_limit"
    | "provider_request_rejected" => false
    _ => return None
  }
  let fields : Map[String, Json] = {
    "failure_code": Json(code),
    "http_status": Json(status.to_int()),
    "retryable": Json(retryable),
  }
  if retryable &&
    value is { "retry_after_ms": Number(delay, ..), .. } &&
    delay >= 0 &&
    delay <= 2147483647 {
    fields["retry_after_ms"] = Json(delay.to_int())
  }
  if code == "provider_quota_exhausted" &&
    value is { "resume_after": String(instant), .. } &&
    instant.length() == 25 &&
    instant
    .iter()
    .all(c => {
      (c >= '0' && c <= '9') || c == 'T' || c == ':' || c == '+' || c == '-'
    }) {
    fields["resume_after"] = Json(instant)
  }
  Some(Json::object(fields))
}

///|
fn retry_allowed(error : String?) -> Bool {
  !(analysis_blocker(error) is Some({ "retryable": false, .. }))
}

///|
fn retry_delay_ms(configured : Int32, error : String?) -> Int32 {
  if analysis_blocker(error)
    is Some({ "retry_after_ms": Number(delay, ..), .. }) &&
    delay >= 0 &&
    delay <= 2147483647 {
    configured.max(delay.to_int())
  } else {
    configured.max(0)
  }
}
