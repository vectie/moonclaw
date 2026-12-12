///|
async test "workspace preparation after a peer cancellation" {
  @fsx.with_temporary_directory("stale-prepare-XXXXXX", root => {
    let runtime = RuntimeManager::new(root=root + "/store")
    let peer = RuntimeManager::new(root=root + "/store")
    let definition = {
      ..runtime_definition(schedule=None),
      config: { "workspace": root },
    }
    runtime.register_definition(definition)
    guard runtime.create_run("r", "job-1", Manual, 100) is Ok(stale) else {
      fail("setup")
    }
    peer.load()
    assert_true(peer.cancel_run("r", 110) is Some({ status: Cancelled, .. }))
    assert_true(runtime.store().inspect_run("r").0.status is Cancelled)
    assert_true(runtime.store().claim_execution(stale) is None)
    let prepared = prepare_run_workspace(runtime.store(), definition, stale)
    assert_true(peer.store().inspect_run("r").0.status is Cancelled)
    assert_true(prepared.workspace_dir is None)
    assert_true(runtime.store().claim_execution(stale) is None)
  })
}

///|
async test "finished local tool followed by a temporary error" {
  @fsx.with_temporary_directory("tool-retry-XXXXXX", root => {
    let engine = analysis_test_engine(
      root + "/store",
      AnalysisStepConfig::new(
        prompt="Write once",
        cwd=Some(root),
        enable_tools=true,
        metadata={ "disable_adaptive": true },
      ),
    )
    let runtime = engine.runtime
    let wf = runtime.store().get_workflow("workflow.analysis").unwrap()
    runtime.register_workflow({
      ..wf,
      steps: [
        {
          ..wf.steps[0],
          retry_policy: Some({ max_attempts: 2, backoff_ms: Some(0), }),
        },
      ],
    })
    let writes = Ref(0)
    engine.register_handler(
      analysis_step_handler(
        runtime~,
        executor=AnalysisExecutor::new(run=async fn(request) {
          let tool = @ai.tool_call(id="write-fixture", name="write")
          checkpoint_analysis_tool(request, tool, "start")
          writes.val += 1
          checkpoint_analysis_tool(request, tool, "finish")
          checkpoint_analysis_tool(
            request,
            @ai.tool_call(id="later", name="read_file"),
            "finish",
          )
          if writes.val == 1 {
            return Err("temporary")
          }
          Ok({
            model_name: "fixture",
            content: "done",
            conversation_id: None,
            usage: Some(@ai.usage(input_tokens=4, output_tokens=2)),
            metadata: {},
          })
        }),
      ),
    )
    assert_true(engine.execute_run("run-analysis-1", () => 1000) is Err(_))
    assert_eq(writes.val, 1)
    let (run, steps) = runtime.store().inspect_run("run-analysis-1")
    assert_true(steps[0].metrics is { "calls": 1, "total_tokens": Null, .. })
    assert_true(
      runtime.store().run_receipt(run, steps)
      is { "action": "reconcile_effect", .. },
    )
  })
}

///|
async test "retry across restart uses the approved input and workflow without repeating a write" {
  @fsx.with_temporary_directory("prefix-retry-XXXXXX", root => {
    for change in [false, true] {
      let root = root + (if change { "/changed" } else { "/same" })
      let workflow = WorkflowDefinition::{
        id: "flow",
        kind: "fixture",
        steps: [
          {
            id: "publish",
            kind: "test.write",
            config: { "revision": "A" },
            retry_policy: None,
          },
          {
            id: "summarize",
            kind: "test.summarize",
            config: {},
            retry_policy: None,
          },
        ],
        output_bindings: ["summarize"],
      }
      let engine = workflow_test_engine_with_definition(root, workflow, {
        ..workflow_test_definition(workflow.id),
        retry_policy: Some({ max_attempts: 1, backoff_ms: Some(100), }),
      })
      let seen : Array[(Json?, Json)] = []
      engine.register_handler(
        WorkflowStepHandler::new(kind="test.write", run=fn(ctx) {
          seen.push((ctx.initial_input, ctx.step.config))
          Ok(WorkflowStepResult::new(output={ "record": "saved" }))
        }),
      )
      engine.register_handler(
        WorkflowStepHandler::new(kind="test.summarize", run=fn(ctx) {
          if ctx.run.attempt == 1 {
            return Err("temporary")
          }
          guard ctx.initial_input is Some({ "source": "original", .. }) &&
            ctx.output("publish") is Some({ "record": "saved", .. }) else {
            return Err("missing input")
          }
          Ok(WorkflowStepResult::new(output={ "result": "ok" }))
        }),
      )
      let seed : Json = { "source": "original" }
      assert_true(
        engine.execute_run(
          "run-workflow-1",
          () => 100,
          initial_input=Some(seed),
        )
        is Err(_),
      )
      let runtime = engine.runtime
      assert_true(
        runtime.store().get_step_run("run-workflow-1", "publish")
        is Some({ status: Succeeded, .. }),
      )
      if change {
        runtime.register_workflow({
          ..workflow,
          steps: [
            { ..workflow.steps[0], config: { "revision": "B" }, },
            workflow.steps[1],
          ],
        })
      }
      runtime.load()
      guard runtime.trigger_due_definitions(201, () => "retry") is [next] else {
        fail("missing retry")
      }
      assert_true(
        engine.execute_run(next.id, () => 300)
        is Ok({ run: { status: Succeeded, .. }, .. }),
      )
      assert_true(
        seen is [(Some({ "source": "original", .. }), { "revision": "A", .. })],
      )
      assert_true(
        runtime.store().get_step_run(next.id, "publish")
        is Some({ metrics: { "resumed_from": "run-workflow-1", .. }, .. }),
      )
    }
  })
}

///|
async test "a fixed oneoff uses the declared source revision outside the home lock" {
  @fsx.with_temporary_directory("input-revision-XXXXXX", root => {
    let app = oneoff_test_app(root)
    let path = oneoff_test_packet(root, "source-a", "Read the captured source")
    guard app.start_external_oneoff_file(path, execute=false) is Ok(pending) else {
      fail("setup")
    }
    @fsx.write_to_file(root + "/input/source.md", "Changed bytes")
    let seen = Ref("")
    let locked = Ref(false)
    let executor = AnalysisExecutor::new(run=async fn(request) {
      let other = @fs.open(
        app.runtime().store().root_dir() + "/oneoff/initialize.lock",
        mode=ReadWrite,
      )
      defer other.close()
      locked.val = !other.try_lock(Exclusive)
      seen.val = @fsx.read_file(request.cwd + "/input/source.md")
      Ok({
        model_name: "fixture",
        content: seen.val,
        conversation_id: None,
        usage: None,
        metadata: {},
      })
    })
    guard app.start_external_oneoff_file(path, analysis_executor=Some(executor))
      is Ok(done) else {
      fail("execution")
    }
    assert_eq(done.run_id, pending.run_id)
    assert_eq(done.status, "Succeeded")
    assert_eq(seen.val, "Local captured fixture input")
    assert_false(locked.val)
    let store = app.runtime().store()
    let (run, steps) = store.inspect_run(done.run_id)
    let receipt = store.run_receipt(run, steps)
    guard receipt
      is {
        "reports": [{ "artifact_id": String(id), "step_id": String(step), .. }],
        ..
      } else {
      fail("report")
    }
    guard store.read_report(receipt, step)
      is { "content": "Local captured fixture input", .. } else {
      fail("first read")
    }
    @fsx.remove(store.get_artifact(id).unwrap().path)
    assert_true(
      store.inspect_batch([receipt]) is [{ "attention": "recorded", .. }],
    )
    let refused = try {
      ignore(store.read_report(receipt, step))
      false
    } catch {
      _ => true
    }
    assert_true(refused)
  })
}

///|
async test "detached failure before publication leaves no run and failed spawn preserves the reference" {
  @fsx.with_temporary_directory("missing-intake-XXXXXX", root => {
    let app = oneoff_test_app(root)
    let path = oneoff_test_packet(root, "input", "Analyze the captured source")
    guard parse_external_proposal_packet_text(@fsx.read_file(path))
      is Ok(packet) else {
      fail("packet")
    }
    guard app.import_external_proposal_packet(packet, path) is Ok(imported) else {
      fail("import")
    }
    let proposal = {
      ..imported.proposal,
      profile_metadata: merge_json_metadata(
        imported.proposal.profile_metadata,
        { "job_intake": { "source": "approved" } },
      ),
    }
    let store = app.runtime().store()
    store.save_job_proposal(proposal)
    @fsx.write_to_file(
      detached_run_input_dir(root),
      "fixture blocks input persistence",
    )
    let launched = Ref(false)
    let result = app.confirm_proposal_and_launch(
      proposal,
      proposal.id,
      detached_exec_path="/bin/true",
      spawn_runner=fn(_, _) { launched.val = true },
    )
    guard result is Err(error) else { fail("expected input persistence error") }
    assert_true(error.contains("input"))
    assert_false(launched.val)
    let peer = RuntimeManager::new(root=store.root_dir())
    peer.load()
    assert_true(
      peer.store().get_job_proposal(proposal.id) is Some({ status: Draft, .. }),
    )
    assert_true(peer.store().list_runs().is_empty())
    @fsx.remove(detached_run_input_dir(root))
    guard app.confirm_proposal_and_launch(
        proposal,
        proposal.id,
        detached_exec_path="/bin/true",
        spawn_runner=(_, _) => fail("spawn refused"),
      )
      is Ok(confirmed) else {
      fail("missing launch receipt")
    }
    peer.load()
    let run = peer.store().get_run(confirmed.run.id).unwrap()
    assert_true(
      peer.store().get_job_proposal(proposal.id)
      is Some({ status: Confirmed, .. }),
    )
    assert_true(
      peer.store().run_receipt(run, []) is { "action": "resume_launch", .. },
    )
    assert_true(
      peer.store().request_for(run)
      is Some({ input: Some({ "source": "approved", .. }), .. }),
    )
  })
}

///|
async test "independent oneoffs overlap and duplicate submissions share a single execution" {
  @fsx.with_temporary_directory("oneoff-overlap-XXXXXX", root => {
    let a = oneoff_test_app(root)
    let b = oneoff_test_app(root)
    let duplicate = oneoff_test_app(root)
    let pa = oneoff_test_packet(root, "a", "first")
    let pb = oneoff_test_packet(root, "b", "second")
    let entered = Ref(0)
    let release = Ref(false)
    let provider = AnalysisExecutor::new(run=async fn(request) {
      entered.val += 1
      while !release.val {
        @async.sleep(2)
      }
      Ok({
        model_name: "fixture",
        content: request.run_id,
        conversation_id: None,
        usage: None,
        metadata: {},
      })
    })
    @async.with_timeout(10000, () => {
      @async.with_task_group(group => {
        for pair in [(a, pa), (b, pb)] {
          let (app, path) = pair
          group.spawn_bg(() => {
            assert_true(
              app.start_external_oneoff_file(
                path,
                analysis_executor=Some(provider),
              )
              is Ok({ status: "Succeeded", .. }),
            )
          })
        }
        while entered.val < 2 {
          @async.sleep(2)
        }
        assert_true(
          duplicate.start_external_oneoff_file(
            pa,
            analysis_executor=Some(provider),
          )
          is Ok({ status: "Running", .. }),
        )
        release.val = true
      })
    })
    assert_eq(entered.val, 2)
    a.load()
    let store = a.runtime().store()
    assert_eq(store.list_runs().length(), 2)
    for run in store.list_runs() {
      let receipt = store.run_receipt(run, store.list_step_runs(run.id))
      assert_true(
        store.deliver_report(receipt)
        is { "content": String(content), "verified": true, .. } &&
        content == run.id,
      )
    }
  })
}

///|
async test "latest oneoff source mode reads live context" {
  @fsx.with_temporary_directory("oneoff-latest-XXXXXX", root => {
    let app = oneoff_test_app(root)
    let path = oneoff_test_packet(root, "live", "Read latest")
    guard @json.parse(@fsx.read_file(path)) is Object(packet) else {
      fail("packet")
    }
    packet["metadata"] = { "source_mode": "latest", "workspace_root": root }
    @fsx.write_to_file(path, Json::object(packet).stringify())
    assert_true(app.start_external_oneoff_file(path, execute=false) is Ok(_))
    @fsx.write_to_file(root + "/input/source.md", "updated")
    let provider = AnalysisExecutor::new(run=async fn(request) {
      Ok({
        model_name: "fixture",
        content: @fsx.read_file(request.cwd + "/input/source.md"),
        conversation_id: None,
        usage: None,
        metadata: {},
      })
    })
    guard app.start_external_oneoff_file(path, analysis_executor=Some(provider))
      is Ok(done) else {
      fail("missing")
    }
    let store = app.runtime().store()
    let (run, steps) = store.inspect_run(done.run_id)
    assert_true(
      store.deliver_report(store.run_receipt(run, steps))
      is { "content": "updated", .. },
    )
  })
}

///|
async test "a read-only retry retains the unknown call and known subtotal" {
  @fsx.with_temporary_directory("read-retry-XXXXXX", root => {
    let engine = analysis_test_engine(
      root,
      AnalysisStepConfig::new(prompt="Inspect", cwd=Some(root), metadata={
        "disable_adaptive": true,
      }),
    )
    let runtime = engine.runtime
    let wf = runtime.store().get_workflow("workflow.analysis").unwrap()
    runtime.register_workflow({
      ..wf,
      steps: [
        {
          ..wf.steps[0],
          retry_policy: Some({ max_attempts: 2, backoff_ms: None, }),
        },
      ],
    })
    let calls = Ref(0)
    engine.register_handler(
      analysis_step_handler(
        runtime~,
        executor=AnalysisExecutor::new(run=async fn(request) {
          calls.val += 1
          let tool = @ai.tool_call(id="read", name="read_file")
          checkpoint_analysis_tool(request, tool, "start")
          checkpoint_analysis_tool(request, tool, "finish")
          if calls.val == 1 {
            return Err("temporary")
          }
          Ok({
            model_name: "fixture",
            content: "done",
            conversation_id: None,
            usage: Some(@ai.usage(input_tokens=4, output_tokens=2)),
            metadata: {},
          })
        }),
      ),
    )
    guard engine.execute_run("run-analysis-1", () => 200) is Ok(done) else {
      fail("read retry")
    }
    assert_eq(calls.val, 2)
    assert_true(
      done.steps[0].metrics
      is { "calls": 2, "known_tokens": 6, "total_tokens": Null, .. },
    )
  })
}

///|
async test "live ownership is quiet and stale answers cannot consume a later question" {
  @fsx.with_temporary_directory("resume-receipt-XXXXXX", root => {
    let app = oneoff_test_app(root)
    let runtime = app.runtime()
    let store = runtime.store()
    let definition = {
      ..runtime_definition(schedule=None),
      config: { "workspace": root },
      workflow_id: Some("empty"),
    }
    runtime.register_definition(definition)
    runtime.register_workflow({
      id: "empty",
      kind: "fixture",
      steps: [],
      output_bindings: [],
    })
    guard runtime.create_run("run", "job-1", Manual, 10) is Ok(pending) else {
      fail("setup")
    }
    let lease = store.claim_execution(pending).unwrap()
    let run = runtime.mark_run_started("run", 20).unwrap()
    assert_true(
      store.run_receipt(run, [])
      is { "action": "in_progress", "attention": "waiting", .. },
    )
    lease.close()
    assert_true(
      store.run_receipt(run, []) is { "action": "inspect_before_retry", .. },
    )
    let waiting = runtime.mark_run_waiting_for_input("run", 30).unwrap()
    let step = WorkflowEngine::step_run_record(
      "run",
      { id: "q", kind: "test", config: {}, retry_policy: None, },
      WaitingForInput,
      Some(20),
      Some(30),
      0,
      [],
      summary=Some("Which file?"),
    )
    store.save_step_run(step)
    let first = store.run_receipt(waiting, [step])
    assert_true(first is { "question": { "text": "Which file?", .. }, .. })
    let changed = { ..step, summary: Some("Which date?"), }
    store.save_step_run(changed)
    let rejected = try {
      ignore(app.resume_receipt(first, answer="a"))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
    let fresh = store.run_receipt(waiting, [changed])
    assert_true(
      app.resume_receipt(fresh, answer="today") is { "status": "Succeeded", .. },
    )
    assert_true(
      store.request_for(waiting)
      is Some({ input: Some({ "resume_content": "today", .. }), .. }),
    )
  })
}

///|
async test "fixed intake survives restart and delivery verifies the original and recovered producers" {
  @fsx.with_temporary_directory("continuity-delivery-XXXXXX", root => {
    let runtime = RuntimeManager::new(root=root + "/store")
    let cfg = AnalysisStepConfig::new(prompt="Report", enable_tools=false, metadata={
      "disable_adaptive": true,
    })
    let workflow = WorkflowDefinition::{
      id: "review",
      kind: "fixture",
      steps: [
        { id: "publish", kind: "owner.write", config: {}, retry_policy: None, },
        {
          id: "evidence",
          kind: "job.analysis",
          config: cfg.to_json(),
          retry_policy: None,
        },
        {
          id: "summary",
          kind: "job.analysis",
          config: cfg.to_json(),
          retry_policy: None,
        },
      ],
      output_bindings: ["summary"],
    }
    runtime.register_definition({
      ..workflow_test_definition(workflow.id),
      config: { "workspace": root },
      retry_policy: Some({ max_attempts: 1, backoff_ms: Some(10), }),
    })
    runtime.register_workflow(workflow)
    @fsx.make_directory(root + "/input")
    @fsx.write_to_file(root + "/input/source.md", "approved")
    guard runtime.create_prepared_run(
        "first",
        "job.workflow",
        Manual,
        100,
        initial_input=Some({ "intent": "original" }),
        sources=Some({ "input/source.md": "approved" }),
      )
      is Ok(pending) else {
      fail("publish")
    }
    let launch = runtime.store().run_receipt(pending, [])
    let writes = Ref(0)
    let calls : Array[String] = []
    fn factory(manager : RuntimeManager) -> WorkflowEngine {
      let engine = WorkflowEngine::new(runtime=manager)
      engine.register_handler(
        WorkflowStepHandler::new(kind="owner.write", run=fn(_) {
          writes.val += 1
          Ok(WorkflowStepResult::new(output={ "owner_receipt": "record-001" }))
        }),
      )
      engine.register_handler(
        analysis_step_handler(
          runtime=manager,
          executor=AnalysisExecutor::new(run=async fn(request) {
            calls.push(request.step_id)
            if request.run_id == "first" && request.step_id == "summary" {
              return Err("temporary")
            }
            let content = @fsx.read_file(request.cwd + "/input/source.md")
            Ok({
              model_name: "fixture",
              content: request.step_id + " " + content,
              conversation_id: None,
              usage: Some(@ai.usage(input_tokens=2, output_tokens=3)),
              metadata: {},
            })
          }),
        ),
      )
      engine
    }
    execute_run_lifecycle(runtime, pending.id, () => 120, () => factory(runtime))
    @fsx.write_to_file(root + "/input/source.md", "changed")
    let second = RuntimeManager::new(root=root + "/store")
    second.load()
    guard second.trigger_due_definitions(150, () => "second") is [retry] else {
      fail("retry")
    }
    execute_run_lifecycle(second, retry.id, () => 180, () => factory(second))
    let reader = SystemStore::new(root=root + "/store")
    let ambiguous = try {
      ignore(reader.deliver_report(launch))
      false
    } catch {
      _ => true
    }
    assert_true(ambiguous)
    assert_true(
      reader.deliver_report(launch, step_id="evidence")
      is { "verified": true, "content": "evidence approved", .. },
    )
    assert_true(
      reader.deliver_report(launch, step_id="summary")
      is {
        "verified": true,
        "content": "summary approved",
        "receipt": { "run_id": "second", .. },
        ..
      },
    )
    assert_eq(writes.val, 1)
    assert_eq(calls, ["evidence", "summary", "summary"])
  })
}

///|
async test "a lost request cannot fall back to a replacement workflow" {
  @fsx.with_temporary_directory("lost-intake-XXXXXX", root => {
    let app = oneoff_test_app(root)
    let path = oneoff_test_packet(root, "lost", "Summarize")
    guard app.start_external_oneoff_file(path, execute=false) is Ok(pending) else {
      fail("setup")
    }
    let store = app.runtime().store()
    @fsx.remove(store.request_path(pending.run_id))
    let calls = Ref(0)
    let provider = AnalysisExecutor::new(run=fn(_) {
      calls.val += 1
      Err("must not run")
    })
    assert_true(
      app.start_external_oneoff_file(path, analysis_executor=Some(provider))
      is Ok({ status: "Failed", .. }),
    )
    let (run, steps) = store.inspect_run(pending.run_id)
    assert_true(
      store.run_receipt(run, steps)
      is {
        "failure": {
          "failure_code": "request_unavailable",
          "retryable": false,
          ..
        },
        ..
      },
    )
    assert_eq(calls.val, 0)
  })
}

///|
async test "reply loss after dispatch keeps the completed receipt and prevents relaunch" {
  @fsx.with_temporary_directory("dispatch-ack-XXXXXX", root => {
    let app = oneoff_test_app(root)
    let path = oneoff_test_packet(root, "ack", "Report")
    guard app.import_external_proposal_packet_file(path) is Ok(imported) else {
      fail("import")
    }
    let store = app.runtime().store()
    let calls = Ref(0)
    let provider = AnalysisExecutor::new(run=fn(request) {
      calls.val += 1
      Ok({
        content: "saved",
        model_name: request.model_name,
        conversation_id: None,
        usage: None,
        metadata: {},
      })
    })
    guard app.confirm_proposal_and_launch(
        imported.proposal,
        imported.proposal.id,
        detached_exec_path="/bin/true",
        spawn_runner=(_, args) => {
          guard store.get_job_proposal(imported.proposal.id)
            is Some({ status: Confirmed, .. }) else {
            fail("unconfirmed")
          }
          ignore(
            app.execute_existing_run(args[2], analysis_executor=Some(provider)),
          )
          fail("lost acknowledgement")
        },
      )
      is Ok(confirmed) else {
      fail("missing reference")
    }
    let (run, steps) = store.inspect_run(confirmed.run.id)
    let receipt = store.run_receipt(run, steps)
    assert_true(
      store.deliver_report(receipt)
      is { "content": "saved", "verified": true, .. },
    )
    let refused = try {
      ignore(app.resume_receipt(receipt))
      false
    } catch {
      _ => true
    }
    assert_true(refused)
    assert_eq(calls.val, 1)
  })
}
