///|
test "proposal recovery only cancels non-terminal run states" {
  assert_true(is_recoverable_run_status(Pending))
  assert_true(is_recoverable_run_status(Running))
  assert_true(is_recoverable_run_status(WaitingForInput))
  assert_false(is_recoverable_run_status(Succeeded))
  assert_false(is_recoverable_run_status(Failed))
  assert_false(is_recoverable_run_status(Cancelled))
}

///|
test "batch groups preserve row order and keep lookup errors visible" {
  let rows = group_receipts([
    { "attention": "ready", "n": 2 },
    { "action": "check_reference", "index": 1 },
    { "attention": "ready", "n": 1 },
  ])
  assert_true(
    rows
    is {
      "ready": [{ "n": 2, .. }, { "n": 1, .. }],
      "inspect": [{ "index": 1, .. }],
      ..
    },
  )
}
