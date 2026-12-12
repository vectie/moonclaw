///|
async fn oneoff_packet(args : Array[String], packet_path : String) -> Unit {
  let home = resolve_home(args)
  let cwd = resolve_cwd(args)
  let store_home = parse_string_arg(args, "--store-home").unwrap_or(home)
  let workspace = @workspace.WorkspaceRuntime::captured(cwd)
  let app = @job.GatewayJobApp::new(
    root=@job.moonclaw_jobs_root(store_home),
    cwd~,
    home~,
    workspace~,
    next_id=() => "oneoff",
    now=() => @clock.epoch.now().ms().to_int(),
  )
  match app.start_external_oneoff_file(packet_path) {
    Ok(receipt) => {
      let store = app.runtime().store()
      let (run, steps) = store.inspect_run(receipt.run_id)
      guard receipt.to_json() is Object(fields) else {
        fail("Invalid one-off receipt")
      }
      fields["receipt"] = store.run_receipt(run, steps)
      println(Json::object(fields).stringify(indent=2))
    }
    Err(error) => fail(error)
  }
}
