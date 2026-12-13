///|
test "Book handoff UI names exact source limits and keeps detailed source collapsed" {
  let snapshot = test_canvas_snapshot([])
  let view = render_test_dom(
    component_of_html(render_book_outcome_panel(snapshot)),
  )
  assert_true(view.contains("Send completed output to Book"))
  assert_true(view.contains("8 MiB"))
  assert_true(view.contains("claw-book-freeze"))
  assert_true(view.contains("claw-book-receipt"))
  assert_true(view.contains("claw-book-recovery-open"))
  assert_true(view.contains("Three-Gap"))
  assert_false(view.contains("<details open"))
}

///|
#cfg(target="js")
fn test_book_gateway(install : (String) -> Unit) -> @js.Promise[@js.Value] {
  @browser_fixtures.test_book_gateway(
    @host.v(install),
    test_dom_loader(test_dom_package_path()),
  ).cast()
}

///|
#skip("Run through isolated native Book gateway fixture")
async test "Book source UI uses actual authenticated gateway and exact native bytes" {
  book_test_async(() => {
    let result : String = test_book_gateway(configure_gateway_transport)
      .wait()
      .cast()
    assert_eq(result, "ACTUAL_BOOK_GATEWAY_UI_PASSED")
    println(result)
  })
}
