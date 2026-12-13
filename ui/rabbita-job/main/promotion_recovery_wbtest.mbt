///|
fn recovery_ui_fixture() -> Model {
  {
    ..init_model(),
    route: Overview,
    recovery: {
      ..recovery_initial(),
      instance_id: "a".repeat(32),
      workspace_id: "book",
      retention_id: "return55-desired-applied",
      pending_attempt_id: "attempt55-desired-applied",
      token: "b".repeat(64),
      generation: 7,
      pending: true,
    },
  }
}

///|
fn recovery_projection_fixture() -> RecoveryProjection {
  {
    protocol_version: 1,
    instance_id: "a".repeat(32),
    workspace_id: "book",
    retention_id: "return55-desired-applied",
    pending_attempt_id: "attempt55-desired-applied",
    request_id: "inspection-7",
    destination_relative: "reviewed/desired-applied",
    approval_digest: "b".repeat(64),
    command_digest: "c".repeat(64),
    outcome: "desired-applied",
    observed_at_ms: 1000L,
    pending_attempt: true,
    retry_allowed: false,
    historical_success_confirmed: false,
  }
}

///|
test "owner recovery rejects stale and mismatched observations and renders no mutation controls" {
  let model = recovery_ui_fixture()
  let value = recovery_projection_fixture()
  let raw = Json(value).stringify()
  assert_true(recovery_accept(model, 6, raw).recovery.projection is None)
  for
    wrong in [
      { ..value, pending_attempt_id: "other-attempt", },
      { ..value, request_id: "inspection-old", },
      { ..value, retention_id: "other-retention", },
      { ..value, workspace_id: "other", },
      { ..value, instance_id: "other", },
      { ..value, retry_allowed: true, },
      { ..value, historical_success_confirmed: true, },
      { ..value, destination_relative: "/private/CANARY", },
    ] {
    assert_true(
      recovery_accept(model, 7, Json(wrong).stringify()).recovery.projection
      is None,
    )
  }
  let accepted = recovery_accept(model, 7, raw)
  assert_true(accepted.recovery.projection is Some(_))
  let html = render_test_dom(
    component_of_html(
      render_recovery_panel(@cmd.Emit(_ => @rabbita.none), accepted),
    ),
  )
  assert_true(html.contains("Observed bytes match"))
  assert_true(html.contains("does not prove the earlier return succeeded"))
  assert_true(html.contains("Unix milliseconds 1000"))
  assert_true(html.contains("Inspect destination read-only"))
  assert_false(html.contains(">Retry return<"))
  assert_false(html.contains(">Unlock<"))
  assert_true(
    recovery_set_field(accepted, "attempt", "another").recovery.projection
    is None,
  )
  let invalidated = recovery_invalidate(accepted)
  assert_true(invalidated.recovery.projection is None)
  assert_eq(invalidated.recovery.token, "")
  assert_true(recovery_accept(invalidated, 7, raw).recovery.projection is None)
  let failed = recovery_accept(
    model, 7, "{\"error\":\"CANARY-private-diagnostic\"}",
  )
  assert_true(failed.recovery.projection is None)
  assert_false(failed.recovery.notice.contains("CANARY"))
}

///|
#cfg(target="js")
fn real_recovery_ui_http(
  install : (String) -> Unit,
  inspect : (String, String, String) -> @js.Promise[@js.Value],
  render : (String) -> Bool,
) -> @js.Promise[@js.Value] {
  @browser_fixtures.real_recovery_ui_http(
    @host.v(install),
    @host.v(inspect),
    @host.v(render),
  ).cast()
}

///|
#skip("Requires the private real Fort inspector and authenticated Claw gateway fixture")
async test "real Fort observation reaches normal gateway and compiled owner DOM" {
  book_test_async(() => {
    // Initialize once before the fixture installs its authenticated gateway.
    // init_model intentionally reconfigures transport; doing it per outcome
    // would correctly clear the token as a gateway context change.
    let fixture_model = recovery_ui_fixture()
    let result : String = real_recovery_ui_http(
        configure_gateway_transport,
        browser_inspect_recovery,
        raw => {
          let value : RecoveryProjection = @json.from_json(@json.parse(raw)) catch {
            _ => return false
          }
          let model = {
            ..fixture_model,
            recovery: {
              ..fixture_model.recovery,
              retention_id: value.retention_id,
              pending_attempt_id: value.pending_attempt_id,
            },
          }
          let model = recovery_accept(model, 7, raw)
          guard model.recovery.projection is Some(projection) else {
            return false
          }
          let html = render_test_dom(
            component_of_html(
              render_recovery_panel(@cmd.Emit(_ => @rabbita.none), model),
            ),
          )
          projection.outcome == value.outcome &&
          html.contains("Return remains unresolved") &&
          html.contains(value.destination_relative) &&
          html.contains("Inspect destination read-only")
        },
      )
      .wait()
      .cast()
    assert_eq(result, "ROUND55_ACTUAL_FORT_GATEWAY_COMPILED_UI_PASSED")
    println(result)
  })
}
