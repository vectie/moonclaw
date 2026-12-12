///|
async test "isolated homes keep receipts distinct and reports pinned without another model call" {
  @fsx.with_temporary_directory("job-receipt-XXXXXX", dir => {
    let config = AnalysisStepConfig::new(prompt="Summarize", metadata={
      "disable_adaptive": true,
    })
    let calls = Ref(0)
    let receipts : Array[Json] = []
    let stores : Array[SystemStore] = []
    for name in ["one", "two"] {
      let engine = analysis_test_engine(@pathx.join(dir, name), config)
      let store = engine.runtime.store()
      stores.push(store)
      engine.register_handler(
        analysis_step_handler(
          runtime=engine.runtime,
          executor=AnalysisExecutor::new(run=fn(request) {
            calls.val += 1
            Ok({
              model_name: request.model_name,
              content: name,
              conversation_id: None,
              usage: None,
              metadata: {},
            })
          }),
          now=() => 1000,
        ),
      )
      let result = engine.execute_run("run-analysis-1", () => 1000)
      guard result is Ok(done) else { fail("Expected analysis completion") }
      let receipt = store.run_receipt(done.run, done.steps)
      receipts.push(@json.parse(receipt.stringify()))
      assert_true(
        store.read_report(receipt, "analyze")
        is { "verified": true, "content": String(text), .. } &&
        text == name,
      )
    }
    let rows = stores[0].inspect_batch(receipts)
    inspect(
      rows[0]
      is {
        "action": "open_report",
        "reports": [{ "decision_source": "default", .. }],
        ..
      },
      content="true",
    )
    inspect(rows[1] is { "action": "check_reference", .. }, content="true")
    let swapped = try stores[1].read_report(receipts[0], "analyze") catch {
      _ => true
    } noraise {
      _ => false
    }
    inspect(swapped, content="true")
    guard receipts[0] is { "reports": [{ "artifact_id": String(id), .. }], .. } else {
      fail("Expected a report")
    }
    let artifact = stores[0].get_artifact(id).unwrap()
    @fsx.write_to_file(artifact.path, "changed")
    let changed = try stores[0].read_report(receipts[0], "analyze") catch {
      _ => true
    } noraise {
      _ => false
    }
    inspect(changed, content="true")
    let store = stores[0]
    let run = store.get_run("run-analysis-1").unwrap()
    store.save_run({ ..run, status: Running, finished_at: None, })
    let recovered = SystemStore::new(root=store.root)
    recovered.load()
    inspect(
      recovered.get_run(run.id).unwrap().status is Running,
      content="true",
    )
    @fsx.write_to_file(artifact.path, "one")
    recovered.load()
    recovered.load()
    inspect(
      recovered.get_run(run.id).unwrap().status is Succeeded,
      content="true",
    )
    inspect(calls.val, content="2")
  })
}

///|
async test "declared patch contract is checked before accepting a live analysis" {
  @fsx.with_temporary_directory("job-patch-XXXXXX", dir => {
    let config = AnalysisStepConfig::new(prompt="repair", metadata={
      "step_metadata": {
        "patch_receipt_contract": "planbook.repair.patch_receipt.v1",
        "disable_adaptive": true,
      },
    })
    let engine = analysis_test_engine(dir, config)
    engine.register_handler(
      analysis_step_handler(
        runtime=engine.runtime,
        executor=AnalysisExecutor::new(run=fn(request) {
          Ok({
            model_name: request.model_name,
            content: "accepted",
            conversation_id: None,
            usage: None,
            metadata: {},
          })
        }),
      ),
    )
    guard engine.execute_run("run-analysis-1", () => 1000) is Err(error) else {
      fail("Accepted a missing receipt")
    }
    inspect(
      error,
      content="analysis output missing planbook.repair.patch_receipt.v1 evidence",
    )
  })
}

///|
test "explicit decision requirement leaves unmarked output for review" {
  let result = structured_analysis_result_payload(
    "s",
    AnalysisStepConfig::new(prompt="summarize", metadata={
      "require_explicit_decision": true,
    }),
    {
      model_name: "fixture",
      content: "draft",
      conversation_id: None,
      usage: None,
      metadata: {},
    },
  )
  inspect(
    result
    is { "requires_review": true, "decision_source": "missing_decision", .. },
    content="true",
  )
}
