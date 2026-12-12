///|
async test "gateway force stop acknowledges a claimed job after the worker exits" {
  @fsx.with_temporary_directory("gateway-job-stop-XXXXXX", dir => {
    let gateway = Gateway::new(port=0, cwd=dir[:], home=dir[:], auth={
      token: Some("fixture"),
      _password: None,
    })
    defer gateway.httpx.close()
    let runtime = gateway.job_runtime()
    runtime.register_definition({
      id: "job-stop",
      kind: "generic",
      enabled: true,
      config: {},
      schedule: None,
      retry_policy: None,
      workflow_id: Some("stop-workflow"),
      created_at: 1,
      updated_at: 1,
      tags: [],
    })
    runtime.register_workflow({
      id: "stop-workflow",
      kind: "generic",
      steps: [
        { id: "work", kind: "test.wait", config: {}, retry_policy: None, },
      ],
      output_bindings: [],
    })
    guard runtime.create_run("stop-run", "job-stop", Manual, 100) is Ok(_) else {
      fail("setup")
    }
    let started : @aqueue.Queue[Unit] = Queue(kind=Unbounded)
    let waiting : @aqueue.Queue[Unit] = Queue(kind=Unbounded)
    @async.with_timeout(10000, () => {
      @async.with_task_group(group => {
        let task = group.spawn(
          () => {
            @job.execute_run_lifecycle(runtime, "stop-run", () => 110, () => {
              let engine = @job.WorkflowEngine::new(runtime~)
              engine.register_handler(
                @job.WorkflowStepHandler::new(kind="test.wait", run=async fn(
                  _,
                ) {
                  started.put(())
                  waiting.get()
                  Err("unexpected wakeup")
                }),
              )
              engine
            })
          },
          no_wait=true,
          allow_failure=true,
        )
        gateway.register_active_job_task("stop-run", task)
        started.get()
        guard gateway.cancel_job_definition_run("job-stop", force=true) is Ok(_) else {
          fail("stop")
        }
        task.wait() catch {
          _ => ()
        }
        let (run, steps) = runtime.store().inspect_run("stop-run")
        assert_true(run.status is Cancelled)
        assert_true(
          runtime.store().run_receipt(run, steps)
          is { "terminal": true, "action": "cancelled", .. },
        )
      })
    })
  })
}
