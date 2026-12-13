///|
#cfg(target="js")
fn test_actual_gateway(
  install : (String) -> Unit,
  verify_text : (String) -> Bool,
) -> @js.Promise[@js.Value] {
  @browser_fixtures.test_actual_gateway(@host.v(install), @host.v(verify_text)).cast()
}

///|
#skip("Run through the native artifact HTTP fixture, which supplies an isolated authenticated gateway")
async test "UI fetch and binary download integrate with actual authenticated gateway" {
  let initial = init_model()
  book_test_async(() => {
    let result : String = test_actual_gateway(configure_gateway_transport, raw => {
        let json = @json.parse(raw) catch { _ => return false }
        let loaded = match parse_loaded_artifact_payload(json) {
          Ok(loaded) => loaded
          Err(_) => return false
        }
        let pending = artifact_test_update(initial, OpenArtifact("text-exact"))
        let displayed = artifact_test_update(
          pending,
          ArtifactLoaded(
            "text-exact",
            pending.artifact_request_generation,
            Ok(loaded),
          ),
        )
        displayed.artifact_editor_draft == "retained text 世界" &&
        displayed.artifact_modal is Some(result) &&
        result.artifact.id == "text-exact"
      })
      .wait()
      .cast()
    assert_eq(result, "ACTUAL_GATEWAY_UI_PASSED")
    println(result)
  })
}
