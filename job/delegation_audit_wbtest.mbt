///|
async test "one retry obligation seen by two managers" {
  @fsx.with_temporary_directory("retry-probe-XXXXXX", root => {
    let first = RuntimeManager::new(root~)
    first.register_definition(runtime_definition(schedule=None))
    ignore(first.create_run("original", "job-1", Manual, 100))
    ignore(first.mark_run_started("original", 110))
    ignore(first.mark_run_failed("original", 200, "temporary"))
    let second = RuntimeManager::new(root~)
    second.load()
    let a = first.trigger_due_definitions(300, () => "retry-a")
    let b = second.trigger_due_definitions(301, () => "retry-b")
    let reopened = RuntimeManager::new(root~)
    reopened.load()
    let count = reopened
      .store()
      .list_runs()
      .filter(r => r.retry_of == Some("original") && r.attempt == 2)
      .length()
    assert_eq(a.length(), 1)
    assert_eq(b.length(), 0)
    assert_eq(count, 1)
  })
}

///|
async test "cancellation when a writer owns the lease" {
  @fsx.with_temporary_directory("cancel-probe-XXXXXX", root => {
    let owner = RuntimeManager::new(root~)
    owner.register_definition(runtime_definition(schedule=None))
    guard owner.create_run("original", "job-1", Manual, 100) is Ok(run) else {
      fail("setup")
    }
    let lease = owner.store().claim_execution(run).unwrap()
    defer lease.close()
    ignore(owner.mark_run_started("original", 110))
    let other = RuntimeManager::new(root~)
    other.load()
    ignore(other.cancel_run("original", 120))
    let before = other.store().inspect_run("original").0
    ignore(owner.mark_run_succeeded("original", 130))
    let after = other.store().inspect_run("original").0
    assert_true(before.status is Running)
    assert_true(after.status is Cancelled)
    assert_true(
      other.mark_run_succeeded("original", 140)
      is Some({ status: Cancelled, .. }),
    )
  })
}

///|
async test "skipped analysis when the previous artifact is missing" {
  @fsx.with_temporary_directory("reuse-probe-XXXXXX", root => {
    let config = AnalysisStepConfig::new(
      prompt="Analyze changed inputs",
      policy=AnalysisPolicy::new(skip_if_artifact_exists=true),
      artifacts=AnalysisArtifactConfig::new(logical_key=Some("sample")),
      metadata={ "disable_adaptive": true },
    )
    let engine = analysis_test_engine(root, config)
    let store = engine.runtime.store()
    let artifact = ArtifactStore::new(store~).write(
      ArtifactWriteRequest::new(
        run_id="earlier",
        job_id="job.analysis",
        artifact_type="analysis.report",
        logical_key=Some("sample"),
        content="Old bytes",
      ),
      "old",
      100,
    )
    @fsx.remove(artifact.path)
    let calls = Ref(0)
    engine.register_handler(
      analysis_step_handler(
        runtime=engine.runtime,
        executor=AnalysisExecutor::new(run=fn(_) {
          calls.val += 1
          Err("fixture was invoked")
        }),
        now=() => 200,
      ),
    )
    let result = engine.execute_run("run-analysis-1", () => 200)
    let (run, steps) = store.inspect_run("run-analysis-1")
    assert_true(result is Err(_))
    assert_eq(calls.val, 0)
    assert_true(
      store.run_receipt(run, steps)
      is { "failure": { "failure_code": "reconcile_effect", .. }, .. },
    )
  })
}

///|
async test "adaptive calls counted in step usage" {
  @fsx.with_temporary_directory("usage-probe-XXXXXX", root => {
    let config = AnalysisStepConfig::new(
      prompt="Summarize the input",
      policy=AnalysisPolicy::new(max_total_tokens=Some(50)),
    )
    let engine = analysis_test_engine(root, config)
    let calls = Ref(0)
    engine.register_handler(
      analysis_step_handler(
        runtime=engine.runtime,
        executor=AnalysisExecutor::new(run=fn(_) {
          calls.val += 1
          let content = match calls.val {
            1 => "A plain answer"
            2 => "Unparseable judgment"
            _ => "{\"verdict\":\"completed\"}"
          }
          Ok({
            model_name: "fixture",
            content,
            conversation_id: None,
            usage: Some(@ai.usage(input_tokens=20, output_tokens=10)),
            metadata: {},
          })
        }),
        now=() => 200,
      ),
    )
    ignore(engine.execute_run("run-analysis-1", () => 200))
    let (run, steps) = engine.runtime.store().inspect_run("run-analysis-1")
    assert_true(run.status is Succeeded)
    assert_eq(calls.val, 2)
    assert_true(
      steps[0].output
      is Some({ "result_decision": "review", "decision_source": "budget", .. }),
    )
    assert_true(
      steps[0].metrics is { "total_tokens": Number(n, ..), .. } &&
      n == (calls.val * 30).to_double(),
    )
  })
}

///|
async test "reconnect with a receipt after retry success" {
  @fsx.with_temporary_directory("resume-probe-XXXXXX", root => {
    let manager = RuntimeManager::new(root~)
    manager.register_definition(runtime_definition(schedule=None))
    ignore(manager.create_run("original", "job-1", Manual, 100))
    ignore(manager.mark_run_started("original", 110))
    let failed = manager.mark_run_failed("original", 200, "temporary").unwrap()
    let original = manager.store().run_receipt(failed, [])
    guard manager.trigger_due_definitions(300, () => "recovery") is [_] else {
      fail("setup")
    }
    ignore(manager.mark_run_started("recovery", 310))
    ignore(manager.mark_run_succeeded("recovery", 340))
    let reader = SystemStore::new(root~)
    let updated = reader.inspect_batch([original])[0]
    assert_true(
      updated
      is {
        "status": "Failed",
        "latest": { "status": "Succeeded", "run_id": "recovery", .. },
        ..
      },
    )
    ignore(manager.create_run("unrelated", "job-1", Manual, 350))
    assert_true(reader.inspect_batch([original])[0] == updated)
  })
}

///|
async test "control compare paths to the same plain answer" {
  @fsx.with_temporary_directory("control-probe-XXXXXX", root => {
    let counts : Array[Int32] = []
    for mode in ["direct", "judgment", "repair"] {
      let engine = analysis_test_engine(
        @pathx.join(root, mode),
        AnalysisStepConfig::new(prompt="Summarize the input", metadata={
          "disable_adaptive": mode == "direct",
        }),
      )
      let calls = Ref(0)
      engine.register_handler(
        analysis_step_handler(
          runtime=engine.runtime,
          executor=AnalysisExecutor::new(run=fn(_) {
            calls.val += 1
            let content = if calls.val == 1 {
              "A plain answer"
            } else if mode == "repair" && calls.val == 2 {
              "Unparseable judgment"
            } else {
              "{\"verdict\":\"completed\"}"
            }
            Ok({
              model_name: "fixture",
              content,
              conversation_id: None,
              usage: Some(@ai.usage(input_tokens=20, output_tokens=10)),
              metadata: {},
            })
          }),
          now=() => 200,
        ),
      )
      guard engine.execute_run("run-analysis-1", () => 200) is Ok(done) else {
        fail("setup")
      }
      let store = engine.runtime.store()
      let receipt = store.run_receipt(done.run, done.steps)
      let report = store.read_report(receipt, "analyze")
      assert_true(
        report is { "verified": true, "content": "A plain answer", .. },
      )
      counts.push(calls.val)
      assert_true(
        done.steps[0].metrics is { "total_tokens": Number(total, ..), .. } &&
        total == (calls.val * 30).to_double(),
      )
    }
    assert_eq(counts, [1, 2, 3])
  })
}

///|
async test "restart finishes one durable retry reservation and a late cancel cannot undo success" {
  @fsx.with_temporary_directory("restart-reservation-XXXXXX", root => {
    let manager = RuntimeManager::new(root~)
    manager.register_definition(runtime_definition(schedule=None))
    ignore(manager.create_run("original", "job-1", Manual, 100))
    let source = manager.mark_run_failed("original", 200, "temporary").unwrap()
    let store = manager.store()
    ignore(store.with_store_lock(() => store.reserve_retry(source, "reserved")))
    assert_true(
      store.run_receipt(source, []) is { "request_action": "inspect_claim", .. },
    )
    let restarted = RuntimeManager::new(root~)
    restarted.load()
    assert_true(
      restarted.trigger_due_definitions(300, () => "new")
      is [{ id: "reserved", .. }],
    )
    let late = RuntimeManager::new(root~)
    late.load()
    ignore(restarted.mark_run_started("reserved", 310))
    ignore(restarted.mark_run_succeeded("reserved", 320))
    assert_true(
      late.cancel_run("reserved", 330) is Some({ status: Succeeded, .. }),
    )
    assert_true(store.inspect_run("reserved").0.status is Succeeded)
    assert_true(
      store.run_receipt(source, [])
      is { "latest": { "run_id": "reserved", "status": "Succeeded", .. }, .. },
    )
  })
}

///|
async test "original receipt opens the successful retry after a restart and excludes manual runs" {
  @fsx.with_temporary_directory("delegation-reconnect-XXXXXX", root => {
    let config = AnalysisStepConfig::new(
      prompt="Summarize",
      enable_tools=false,
      metadata={ "disable_adaptive": true },
    )
    let first = analysis_test_engine(root, config)
    let store = first.runtime.store()
    let definition = store.get_definition("job.analysis").unwrap()
    first.runtime.register_definition({
      ..definition,
      retry_policy: Some({ max_attempts: 1, backoff_ms: Some(100), }),
    })
    let receipt = store.run_receipt(store.get_run("run-analysis-1").unwrap(), [])
    let failed = first.runtime
      .mark_run_failed("run-analysis-1", 200, "temporary")
      .unwrap()
    ignore(store.with_store_lock(() => store.reserve_retry(failed, "winner")))
    let runtime = RuntimeManager::new(root~)
    runtime.load()
    guard runtime.trigger_due_definitions(300, () => "other") is [run] &&
      run.id == "winner" else {
      fail("missing retained claim")
    }
    assert_true(
      first.runtime.trigger_due_definitions(301, () => "stale").is_empty(),
    )
    let engine = WorkflowEngine::new(runtime~)
    let calls = Ref(0)
    engine.register_handler(
      analysis_step_handler(
        runtime~,
        executor=AnalysisExecutor::new(run=fn(_) {
          calls.val += 1
          Ok({
            model_name: "fixture",
            content: "winner",
            conversation_id: None,
            usage: None,
            metadata: {},
          })
        }),
      ),
    )
    guard engine.execute_run("winner", () => 320) is Ok(_) else {
      fail("retry")
    }
    ignore(runtime.create_run("manual", "job.analysis", Manual, 350))
    let reader = SystemStore::new(root~)
    for _ in 0..<2 {
      guard reader.inspect_batch([receipt])
        is [
          { "status": "Failed", "attention": "recorded", "latest": latest, .. },
        ] else {
        fail("lost successor")
      }
      assert_true(
        reader.read_report(latest, "analyze")
        is { "verified": true, "content": "winner", .. },
      )
      assert_true(
        latest is { "reports": [Object(report)], .. } &&
        !report.contains("producer_run_id"),
      )
    }
    assert_true(
      reader.deliver_report(receipt)
      is {
        "verified": true,
        "content": "winner",
        "receipt": { "run_id": "winner", .. },
        ..
      },
    )
    assert_eq(calls.val, 1)
    @fsx.write_to_file(
      @pathx.join(store.run_dir("winner"), "scope"),
      store.run_scope("manual"),
    )
    assert_true(
      reader.inspect_batch([receipt])
      is [{ "request_action": "check_reference", .. }],
    )
  })
}

///|
async test "abandoned cancellation is settled only after the owner releases its lease" {
  @fsx.with_temporary_directory("delegation-cancel-XXXXXX", root => {
    let runtime = RuntimeManager::new(root~)
    runtime.register_definition(runtime_definition(schedule=None))
    guard runtime.create_run("r", "job-1", Manual, 10) is Ok(run) else {
      fail("setup")
    }
    let lease = runtime.store().claim_execution(run).unwrap()
    ignore(runtime.mark_run_started("r", 11))
    ignore(runtime.cancel_run("r", 12))
    let reader = SystemStore::new(root~)
    reader.load()
    assert_true(
      reader.run_receipt(reader.get_run("r").unwrap(), [])
      is { "action": "cancellation_requested", "terminal": false, .. },
    )
    lease.close()
    reader.load()
    assert_true(
      reader.get_run("r") is Some({ status: Cancelled, finished_at: None, .. }),
    )
    assert_true(
      runtime.mark_run_succeeded("r", 14) is Some({ status: Cancelled, .. }),
    )
  })
}

///|
test "local agent usage sums turns and preserves missing usage" {
  let first = @ai.usage(
    input_tokens=10,
    output_tokens=4,
    total_tokens=15,
    cache_read_tokens=3,
  )
  let second = @ai.usage(input_tokens=24, output_tokens=10, cache_read_tokens=5)
  assert_true(
    sum_analysis_turns([Some(first), Some(second)])
    is Some(
      {
        input_tokens: 34,
        output_tokens: 14,
        total_tokens: 49,
        cache_read_tokens: Some(8),
      },
    ),
  )
  assert_true(sum_analysis_turns([Some(first), None, Some(second)]) is None)
}

///|
async test "an interrupted tool holds a transient retry until reconciled" {
  @fsx.with_temporary_directory("job-tool-stop-XXXXXX", root => {
    let engine = analysis_test_engine(
      root,
      AnalysisStepConfig::new(
        prompt="Make one change",
        enable_tools=true,
        cwd=Some(root),
      ),
    )
    let runtime = engine.runtime
    let store = runtime.store()
    let workflow = store.get_workflow("workflow.analysis").unwrap()
    runtime.register_workflow({
      ..workflow,
      steps: [
        {
          ..workflow.steps[0],
          retry_policy: Some({ max_attempts: 2, backoff_ms: Some(0), }),
        },
      ],
    })
    let calls = Ref(0)
    engine.register_handler(
      analysis_step_handler(
        runtime~,
        executor=AnalysisExecutor::new(run=async fn(request) {
          calls.val += 1
          let tool = @ai.tool_call(
            id="call-1",
            name="write",
            arguments="private fixture",
          )
          checkpoint_analysis_tool(request, tool, "start")
          assert_true(analysis_tool_pending(request))
          checkpoint_analysis_tool(request, tool, "finish")
          assert_false(analysis_tool_pending(request))
          checkpoint_analysis_tool(
            request,
            @ai.tool_call(
              id="call-2",
              name="write",
              arguments="private fixture",
            ),
            "start",
          )
          assert_false(
            @fsx.read_file(analysis_tool_journal_path(request)).contains(
              "private fixture",
            ),
          )
          Err("temporary")
        }),
      ),
    )
    assert_true(engine.execute_run("run-analysis-1", () => 200) is Err(_))
    let (run, steps) = store.inspect_run("run-analysis-1")
    assert_eq(calls.val, 1)
    assert_true(
      store.run_receipt(run, steps)
      is {
        "action": "reconcile_effect",
        "failure": { "retryable": false, .. },
        ..
      },
    )
  })
}

///|
async test "explicit patch decisions skip judgment while declared input still blocks" {
  @fsx.with_temporary_directory("analysis-explicit-XXXXXX", dir => {
    for mode in ["accepted", "review", "needs_input"] {
      let config = AnalysisStepConfig::new(prompt="Repair", metadata={
        "patch_receipt_contract": "fixture.v1",
      })
      let engine = analysis_test_engine(@pathx.join(dir, mode), config)
      let calls = Ref(0)
      engine.register_handler(
        analysis_step_handler(
          runtime=engine.runtime,
          executor=AnalysisExecutor::new(run=fn(request) {
            calls.val += 1
            Ok({
              content: if mode == "needs_input" {
                "{\"verdict\":\"needs_input\",\"missing_inputs\":[\"target\"]}"
              } else {
                "Draft"
              },
              model_name: request.model_name,
              conversation_id: None,
              usage: Some(
                @ai.usage(input_tokens=5, output_tokens=1, cache_read_tokens=3),
              ),
              metadata: {
                "patch_receipt": { "contract": "fixture.v1" },
                "result_decision": if mode == "review" {
                  "review"
                } else {
                  "accepted"
                },
              },
            })
          }),
        ),
      )
      guard engine.execute_run("run-analysis-1", () => 1000) is Ok(result) else {
        fail("execution")
      }
      assert_eq(calls.val, 1)
      assert_true(
        result.steps[0].metrics
        is { "cache_read_tokens": 3, "total_tokens": 6, .. },
      )
      let receipt = engine.runtime.store().run_receipt(result.run, result.steps)
      match mode {
        "needs_input" =>
          assert_true(receipt is { "action": "provide_input", .. })
        "review" => assert_true(receipt is { "attention": "review", .. })
        _ => assert_true(receipt is { "attention": "recorded", .. })
      }
    }
  })
}
