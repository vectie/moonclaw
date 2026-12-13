///|
#cfg(target="js")
fn test_gateway_transport(install : (String) -> Unit) -> @js.Promise[@js.Value] {
  @browser_fixtures.test_gateway_transport(@host.v(install)).cast()
}

///|
async test "gateway transport scopes token and preserves cancellable binary downloads" {
  book_test_async(() => {
    let result : String = test_gateway_transport(configure_gateway_transport)
      .wait()
      .cast()
    assert_eq(result, "passed")
  })
}
