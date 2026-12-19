///|
test "research transport diagnostics retain status and distinguish retry policy" {
  let deadline = HttpError(code=408, body="local timeout")
  assert_eq(error_status(deadline), Some(408))
  assert_true(error_is_transient(deadline))
  let limited = HttpRetryError(code=429, body="", retry_after_ms=Some(2000))
  assert_eq(error_status(limited), Some(429))
  assert_eq(error_class(limited), "rate_limited")
  let auth = HttpError(code=401, body="private")
  assert_eq(error_status(auth), Some(401))
  assert_false(error_is_transient(auth))
}
