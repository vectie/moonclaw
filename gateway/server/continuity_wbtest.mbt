///|
// A queued gateway launch must respect a peer cancellation.
// The empty workflow has no provider or tools.
async test "gateway skips preparation after peer cancellation" {
  @fsx.with_temporary_directory("gateway-stale-start-XXXXXX", dir => {
    let gateway = Gateway::new(port=0, cwd=dir[:], home=dir[:], auth={
      token: Some("fixture"),
      _password: None,
    })
    defer gateway.httpx.close()
    let runtime = gateway.job_runtime()
    runtime.register_definition({
      id: "example",
      kind: "generic",
      enabled: true,
      config: { "workspace": dir },
      schedule: None,
      retry_policy: None,
      workflow_id: Some("empty"),
      created_at: 1,
      updated_at: 1,
      tags: [],
    })
    runtime.register_workflow({
      id: "empty",
      kind: "generic",
      steps: [],
      output_bindings: [],
    })
    guard runtime.create_run("queued", "example", Manual, 100) is Ok(_) else {
      fail("setup")
    }
    let peer = @job.RuntimeManager::new(root=runtime.store().root_dir())
    peer.load()
    assert_true(
      peer.cancel_run("queued", 110) is Some({ status: Cancelled, .. }),
    )
    assert_true(runtime.store().inspect_run("queued").0.status is Cancelled)
    gateway.execute_job_run_async("queued")
    let (run, _) = peer.store().inspect_run("queued")
    assert_true(run.status is Cancelled && run.workspace_dir is None)
    assert_false(@fsx.exists(@job.moonclaw_jobs_root(dir) + "/queued"))
    assert_true(runtime.store().list_run_events(run.id).is_empty())
  })
}
