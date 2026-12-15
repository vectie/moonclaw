///|
test "only a bounded structured search query is forwarded" {
  assert_true(
    request("日内波动") is { "query": "日内波动", "count": 10, .. },
  )
  assert_true((Some(request("  ")) catch { _ => None }) is None)
  assert_true((Some(request("A".repeat(129))) catch { _ => None }) is None)
}
