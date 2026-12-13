///|
#cfg(target="js")
fn test_live_native_flow(
  install : (String) -> Unit,
  read : (String, String, String, String) -> @js.Promise[@js.Value],
  accept : (String, String) -> String,
) -> @js.Promise[@js.Value] {
  @browser_fixtures.test_live_native_flow(
    @host.v(install),
    @host.v(read),
    @host.v(accept),
  ).cast()
}

///|
#skip("Run only through the native live Fort/Claw authenticated fixture")
async test "shipped live viewer tails appended native Fort bytes before terminal receipt" {
  book_test_async(() => {
    let model = Ref(live_ui_fixture())
    let stale_generation = Ref(0)
    let stale_cursor = Ref("start")
    let result : String = test_live_native_flow(
        configure_gateway_transport,
        browser_read_command_live,
        (action, raw) => {
          match action {
            "snapshot" => {
              let json = @json.parse(raw) catch { _ => abort("snapshot JSON") }
              guard parse_snapshot_payload(json) is Ok(snapshot) else {
                abort("snapshot decode")
              }
              let output = snapshot.linked_remote.filter(item => {
                  item.kind == "fort-command-live-output"
                })[0]
              let owner = selected_command_live_output(snapshot, output.id).unwrap()
              model.val = {
                ..model.val,
                snapshot: Some(snapshot),
                command_live_view: Some({
                  ..model.val.command_live_view.unwrap(),
                  owner,
                }),
              }
            }
            "chunk" => {
              let view = model.val.command_live_view.unwrap()
              stale_generation.val = model.val.command_live_generation
              stale_cursor.val = view.cursor
              model.val = artifact_test_update(
                model.val,
                CommandLiveRead(stale_generation.val, view.cursor, raw),
              )
            }
            "pause" =>
              model.val = artifact_test_update(model.val, PauseCommandLive)
            "resume" =>
              model.val = artifact_test_update(model.val, ResumeCommandLive)
            "stale" =>
              model.val = artifact_test_update(
                model.val,
                CommandLiveRead(stale_generation.val, stale_cursor.val, raw),
              )
            "reload" => {
              let id = model.val.command_live_view.unwrap().owner.output_id
              model.val = artifact_test_update(
                invalidate_command_live(model.val),
                TailCommandOutput(id),
              )
            }
            _ => abort("unknown fixture action")
          }
          let view = model.val.command_live_view.unwrap()
          (
            {
              "found": true,
              "run_status": normalize_status(
                model.val.snapshot.unwrap().run.status,
              ),
              "text": view.text,
              "carry": view.carry,
              "cursor": view.cursor,
              "terminal": view.terminal,
              "binary": view.binary,
              "html": render_test_dom(
                component_of_html(
                  render_command_live_view(
                    @cmd.Emit(_ => @rabbita.none),
                    model.val,
                  ),
                ),
              ),
            } : Json).stringify()
        },
      )
      .wait()
      .cast()
    assert_eq(result, "ACTUAL_FORT_LIVE_CLAW_UI_PASSED")
    println(result)
  })
}
