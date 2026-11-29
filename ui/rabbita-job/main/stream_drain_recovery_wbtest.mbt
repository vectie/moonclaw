///|

///|

///|

///|
fn stream_recovery_effect_count(command : Cmd) -> Int32 {
  let restore = stream_recovery_fetch_fixture()
  defer restore()
  let (scheduler, close_host) = fixture_command_host()
  defer close_host()
  fixture_run_command(scheduler, command)
  stream_recovery_fetch_count()
}

///|
extern "js" fn stream_recovery_fetch_fixture() -> () -> Unit =
  #| () => {const before=globalThis.fetch;globalThis.__recoveryFetchCount=0;globalThis.fetch=()=>{globalThis.__recoveryFetchCount++;return new Promise(()=>{});};return()=>{globalThis.fetch=before;delete globalThis.__recoveryFetchCount;};}

///|
extern "js" fn stream_recovery_fetch_count() -> Int32 = "() => globalThis.__recoveryFetchCount"

///|
test "job malformed terminal batch requests one bounded final snapshot recovery" {
  let payload : Json = {
    "entries": ["not-json"],
    "closed": true,
    "error": Json::null(),
  }
  let parsed = parse_stream_drain_payload(payload.stringify())
  assert_true(parsed is Err(_))
  let model = { ..init_model(), selected_run_id: Some("run-1"), }
  let dispatch = @cmd.Emit(_ => @rabbita.none)
  let (recovery, next) = update(dispatch, StreamDrained("run-1", parsed), model)
  assert_true(next.detail_error is Some(_))
  // Same snapshot + runs refresh as a valid terminal batch, without a timer.
  let (completed, _) = update(
    dispatch,
    StreamDrained("run-1", Ok(([], true))),
    model,
  )
  assert_eq(stream_recovery_effect_count(recovery), 2)
  assert_eq(stream_recovery_effect_count(completed), 2)
  let (stale, _) = update(dispatch, StreamDrained("other", parsed), model)
  assert_eq(stream_recovery_effect_count(stale), 0)
}

///|
test "acp malformed terminal batch requests one bounded final snapshot recovery" {
  let payload : Json = {
    "entries": ["not-json"],
    "closed": true,
    "error": Json::null(),
  }
  let parsed = parse_acp_stream_drain_payload(payload.stringify())
  assert_true(parsed is Err(_))
  let model = init_model()
  let dispatch = @cmd.Emit(_ => @rabbita.none)
  let (recovery, next) = update(dispatch, AcpStreamDrained(parsed), model)
  assert_true(next.acp_error is Some(_))
  let (completed, _) = update(dispatch, AcpStreamDrained(Ok(([], true))), model)
  assert_eq(stream_recovery_effect_count(recovery), 1)
  assert_eq(stream_recovery_effect_count(completed), 1)
}
