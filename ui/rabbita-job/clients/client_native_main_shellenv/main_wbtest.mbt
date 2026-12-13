///|
test "login environment skips startup noise and preserves field boundaries" {
  let result = decode_environment(
    "banner=1\nabc123ONE=a=b\n雪\u0000EMPTY=\u0000__proto__=own\u0000trailing=ignore",
    "abc123",
  )
  assert_eq(string(prop(result, "ONE")), "a=b\n雪")
  assert_eq(string(prop(result, "EMPTY")), "")
  assert_eq(string(prop(result, "__proto__")), "own")
  assert_true(same(prop(result, "banner"), undef()))
  assert_true(same(prop(result, "trailing"), undef()))
}

///|
test "login environment requires the random marker" {
  let result = decode_environment("TOKEN=bad\u0000", "missing")
  assert_true(same(prop(result, "TOKEN"), undef()))
}
