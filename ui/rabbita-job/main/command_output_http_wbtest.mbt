///|
#cfg(target="js")
fn test_command_output_gateway(
  install : (String) -> Unit,
  verify_snapshot : (String) -> Bool,
) -> @js.Promise[@js.Value] {
  @browser_fixtures.test_command_output_gateway(
    @host.v(install),
    @host.v(verify_snapshot),
  ).cast()
}

///|
#skip("Run through the native Fort/Claw fixture, which supplies an isolated authenticated gateway")
async test "shipped UI downloads actual Fort retained binary through authenticated Claw gateway" {
  book_test_async(() => {
    let value : String = test_command_output_gateway(
        configure_gateway_transport,
        raw => {
          let json = @json.parse(raw) catch { _ => return false }
          guard parse_snapshot_payload(json) is Ok(snapshot) &&
            selected_command_output(snapshot, "run-fort-cross-product")
            is Some(output) &&
            output.run_id == "run-1" &&
            output.status == "available" else {
            return false
          }
          let html = render_test_dom(
            component_of_html(
              render_command_outputs(@cmd.Emit(_ => @rabbita.none), snapshot),
            ),
          )
          html.contains("Download retained output") &&
          html.contains("Command exited")
        },
      )
      .wait()
      .cast()
    assert_eq(value, "ACTUAL_FORT_CLAW_UI_PASSED")
    println(value)
  })
}
