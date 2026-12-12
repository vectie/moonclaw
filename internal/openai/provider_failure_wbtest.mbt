///|
test "typed HTTP failures and task replay share retry policy" {
  let error : Error = HttpRetryError(
    code=429,
    body="insufficient_quota",
    retry_after_ms=Some(12),
  )
  assert_false(error_is_transient(error))
  let transient : Error = HttpRetryError(
    code=429,
    body="{}",
    retry_after_ms=Some(200),
  )
  assert_true(
    provider_failure(Json(transient))
    is { "retry_after_ms": 200, "retryable": true, .. },
  )
  assert_true(
    provider_failure(Json(error))
    is { "failure_code": "provider_quota_exhausted", "retryable": false, .. },
  )
  assert_true(quota_reset("reset at 2025-02-29 00:00:00 +0800") is Null)
  assert_true(quota_reset("reset at 2026-12-31 00:00:00 +2561") is Null)
  assert_true(quota_reset("no reset") is Null)
  let bad = provider_failure([
    "HttpRetryError",
    { "code": 503, "retry_after_ms": "private", "body": "private" },
  ])
  assert_false(bad.stringify().contains("private"))
  assert_true(
    provider_failure(["HttpError", { "code": 401, "body": "{}" }])
    is { "failure_code": "provider_auth_required", "retryable": false, .. },
  )
}
