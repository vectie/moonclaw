///|
fn runtime_definition(
  schedule~ : SchedulePolicy? = Some({
    kind: "interval",
    interval_minutes: Some(60),
    timezone: Some("Asia/Shanghai"),
  }),
) -> JobDefinition {
  {
    id: "job-1",
    kind: "research.topic.sync",
    enabled: true,
    config: { "query": "agents" },
    schedule,
    retry_policy: Some({ max_attempts: 2, backoff_ms: Some(100), }),
    workflow_id: None,
    created_at: 1,
    updated_at: 1,
    tags: ["research"],
  }
}

///|
async test "RuntimeManager persists checkpoints and prevents duplicate active runs" {
  @fsx.with_temporary_directory("job-runtime-XXXXXX", dir => {
    let root = @pathx.join(dir, "jobs")
    let manager = RuntimeManager::new(root~)
    manager.register_definition(runtime_definition())

    let run = match manager.create_run("run-1", "job-1", Manual, 100) {
      Ok(run) => run
      Err(error) => fail(error)
    }
    inspect(run.status.to_json().stringify(), content="\"Pending\"")
    inspect(run.attempt, content="1")
    ignore(manager.mark_run_started("run-1", 120))
    inspect(manager.is_job_active("job-1"), content="true")
    inspect(
      manager.create_run("run-2", "job-1", Manual, 130) is Err(_),
      content="true",
    )
    ignore(manager.mark_run_succeeded("run-1", 200, summary=Some("done")))
    inspect(manager.is_job_active("job-1"), content="false")

    let reloaded = RuntimeManager::new(root~)
    reloaded.load()
    let checkpoint = match reloaded.checkpoints().get("job-1") {
      Some(checkpoint) => checkpoint
      None => fail("expected checkpoint after reload")
    }
    inspect(checkpoint.last_triggered_at.unwrap_or(0), content="100")
    inspect(checkpoint.last_started_at.unwrap_or(0), content="120")
    inspect(checkpoint.last_completed_at.unwrap_or(0), content="200")
    inspect(checkpoint.last_success_at.unwrap_or(0), content="200")
    inspect(checkpoint.last_run_id.unwrap_or(""), content="run-1")
    inspect(
      @fsx.exists(
        root |> @pathx.join("checkpoints") |> @pathx.join("job-1.json"),
      ),
      content="true",
    )
  })
}

///|
async test "RuntimeManager returns due scheduled definitions from checkpoints" {
  @fsx.with_temporary_directory("job-runtime-due-XXXXXX", dir => {
    let root = @pathx.join(dir, "jobs")
    let manager = RuntimeManager::new(root~)
    manager.register_definition(runtime_definition())
    manager.register_definition({
      ..runtime_definition(
        schedule=Some({
          kind: "interval",
          interval_minutes: Some(10),
          timezone: None,
        }),
      ),
      id: "job-2",
      kind: "research.paper.fetch",
    })

    let due_initial = manager.due_definitions(1_000)
    inspect(due_initial.length(), content="2")

    ignore(manager.create_run("run-1", "job-1", Scheduled, 1_000))
    ignore(manager.mark_run_started("run-1", 1_100))
    ignore(manager.mark_run_succeeded("run-1", 1_200))
    let due_after_short_interval = manager.due_definitions(1_500)
    inspect(
      due_after_short_interval.map(fn(job) { job.id }).join(","),
      content="job-2",
    )

    let due_after_hour = manager.due_definitions(1_000 + 60 * 60 * 1000 + 1)
    inspect(
      due_after_hour.map(fn(job) { job.id }).join(","),
      content="job-1,job-2",
    )
  })
}

///|
async test "RuntimeManager triggers due runs and exposes active and recent status" {
  @fsx.with_temporary_directory("job-runtime-schedule-XXXXXX", dir => {
    let root = @pathx.join(dir, "jobs")
    let manager = RuntimeManager::new(root~)
    manager.register_definition(runtime_definition())
    manager.register_definition({
      ..runtime_definition(schedule=None),
      id: "job-2",
      kind: "research.paper.ask",
    })

    let scheduled = manager.trigger_due_definitions(60 * 60 * 1000 + 1, fn() {
      "run-scheduled-1"
    })
    inspect(
      scheduled.map(fn(run) { run.id }).join(","),
      content="run-scheduled-1",
    )
    inspect(scheduled.map(fn(run) { run.job_id }).join(","), content="job-1")

    ignore(manager.mark_run_started("run-scheduled-1", 60 * 60 * 1000 + 2))
    inspect(
      manager.list_active_runs().map(fn(run) { run.id }).join(","),
      content="run-scheduled-1",
    )

    ignore(
      manager.mark_run_succeeded(
        "run-scheduled-1",
        60 * 60 * 1000 + 3,
        summary=Some("scheduled"),
      ),
    )
    inspect(manager.list_active_runs().length(), content="0")
    inspect(
      manager
      .list_recent_runs(limit=1)
      .map(fn(run) { "\{run.id}:\{run.status.to_json().stringify()}" })
      .join(","),
      content="run-scheduled-1:\"Succeeded\"",
    )
  })
}

///|
async test "RuntimeManager schedules retry runs with backoff and resets retry state on success" {
  @fsx.with_temporary_directory("job-runtime-retry-XXXXXX", dir => {
    let root = @pathx.join(dir, "jobs")
    let manager = RuntimeManager::new(root~)
    manager.register_definition(runtime_definition())

    ignore(manager.create_run("run-1", "job-1", Manual, 100))
    ignore(manager.mark_run_started("run-1", 110))
    ignore(manager.mark_run_failed("run-1", 200, "tool failed"))

    let checkpoint_after_failure = match manager.checkpoints().get("job-1") {
      Some(checkpoint) => checkpoint
      None => fail("expected retry checkpoint")
    }
    inspect(checkpoint_after_failure.retry_attempts, content="1")
    inspect(checkpoint_after_failure.next_retry_at.unwrap_or(0), content="300")
    inspect(
      checkpoint_after_failure.retry_source_run_id.unwrap_or(""),
      content="run-1",
    )

    let before_due = manager.trigger_due_definitions(299, fn() { "run-2" })
    inspect(before_due.length(), content="0")

    let retries = manager.trigger_due_definitions(300, fn() { "run-2" })
    inspect(retries.length(), content="1")
    inspect(retries[0].trigger.to_json().stringify(), content="\"Recovery\"")
    inspect(retries[0].attempt, content="2")
    inspect(retries[0].retry_of.unwrap_or(""), content="run-1")

    ignore(manager.mark_run_started("run-2", 310))
    ignore(manager.mark_run_succeeded("run-2", 320, summary=Some("recovered")))

    let checkpoint_after_success = match manager.checkpoints().get("job-1") {
      Some(checkpoint) => checkpoint
      None => fail("expected checkpoint after success")
    }
    inspect(checkpoint_after_success.retry_attempts, content="0")
    inspect(checkpoint_after_success.next_retry_at is None, content="true")
    inspect(
      checkpoint_after_success.retry_source_run_id is None,
      content="true",
    )
  })
}

///|
async test "RuntimeManager initializes controller state for controller jobs" {
  @fsx.with_temporary_directory("job-runtime-controller-XXXXXX", dir => {
    let root = @pathx.join(dir, "jobs")
    let manager = RuntimeManager::new(root~)
    manager.register_definition({
      id: "job-controller-1",
      kind: "job.controller",
      enabled: true,
      config: {
        "proposal_id": "proposal-controller-1",
        "family": "research_controller",
        "profile_id": "research_controller",
        "role": "controller",
        "profile_metadata": { "domain": "research" },
      },
      schedule: None,
      retry_policy: None,
      workflow_id: None,
      created_at: 1,
      updated_at: 1,
      tags: ["controller"],
    })
    manager
    .store()
    .save_job_proposal({
      ..draft_job_proposal("proposal-controller-1", "Research VLA papers.", 1),
      suggested_family: Some("research_controller"),
      profile_id: Some("research_controller"),
      profile_role: Some("controller"),
      profile_metadata: { "domain": "research" },
    })
    let run = match
      manager.create_run("run-controller-1", "job-controller-1", Manual, 100) {
      Ok(run) => run
      Err(error) => fail(error)
    }
    let state = match manager.store().get_controller_state(run.id) {
      Some(state) => state
      None => fail("expected controller state")
    }
    inspect(state.family, content="research_controller")
    inspect(state.profile_id.unwrap_or(""), content="research_controller")
    inspect(
      state.active_iteration_ids.join(","),
      content="run-controller-1:iter:root",
    )
    let iteration = match
      manager.store().get_controller_iteration("run-controller-1:iter:root") {
      Some(iteration) => iteration
      None => fail("expected root iteration")
    }
    inspect(iteration.status, content="active")
    inspect(iteration.hypothesis, content="Research VLA papers.")
  })
}

///|
async test "retry deadline crosses signed boundary and survives restart" {
  @fsx.with_temporary_directory("job-retry-rollover-XXXXXX", dir => {
    let root = @pathx.join(dir, "jobs")
    let manager = RuntimeManager::new(root~)
    manager.register_definition(runtime_definition(schedule=None))
    ignore(manager.create_run("first", "job-1", Manual, 2147483590))
    ignore(manager.mark_run_started("first", 2147483595))
    ignore(manager.mark_run_failed("first", 2147483600, "test"))
    let retry = RuntimeManager::new(root~)
    retry.load()
    inspect(
      retry.trigger_due_definitions(2147483601, () => "early").length(),
      content="0",
    )
    inspect(
      retry.trigger_due_definitions(-2147483597, () => "early").length(),
      content="0",
    )
    inspect(
      retry.trigger_due_definitions(-2147483596, () => "due").length(),
      content="1",
    )
    inspect(
      retry.trigger_due_definitions(-2147483595, () => "duplicate").length(),
      content="0",
    )
  })
}

///|
test "legacy retry residues have no reliable epoch" {
  let checkpoint : CheckpointRecord = @json.from_json({
    "job_id": "old",
    "last_completed_at": 200,
    "retry_attempts": 1,
    "next_retry_at": 300,
    "retry_source_run_id": "old-r1",
  })
  inspect(checkpoint.retry_due(301), content="false")
}

///|
async test "quota exhaustion does not enqueue a retry and transient retries respect the provider delay" {
  @fsx.with_temporary_directory("job-retry-quota-XXXXXX", dir => {
    let manager = RuntimeManager::new(root=dir)
    manager.register_definition(runtime_definition(schedule=None))
    let quota = analysis_failure(
      ["HttpError", { "code": 429, "body": "quota exhausted" }],
      "unexpected",
    )
    ignore(manager.create_run("first", "job-1", Manual, 10))
    ignore(manager.mark_run_failed("first", 20, quota))
    inspect(
      manager.trigger_due_definitions(1000, () => "bad").length(),
      content="0",
    )
    let transient = analysis_failure(
      ["HttpRetryError", { "code": 429, "body": "{}", "retry_after_ms": 200 }],
      "unexpected",
    )
    ignore(manager.create_run("second", "job-1", Manual, 1100))
    ignore(manager.mark_run_failed("second", 1200, transient))
    inspect(
      manager.trigger_due_definitions(1399, () => "early").length(),
      content="0",
    )
    inspect(
      manager.trigger_due_definitions(1400, () => "due").length(),
      content="1",
    )
  })
}

///|
test "launch prerequisites stop retries without publishing private details" {
  let grant = Some(
    "ACP backend execution is disabled for target private: a MoonFort ExecutionSandbox grant is required",
  )
  assert_false(retry_allowed(grant))
  assert_false(analysis_blocker(grant).unwrap().stringify().contains("private"))
  assert_false(retry_allowed(Some("Unknown ACP target: private")))
  let error : Json = {
    "failure_code": "provider_auth_required",
    "retryable": false,
    "http_status": 401,
    "body": "private",
  }
  assert_false(
    analysis_blocker(Some(error.stringify()))
    .unwrap()
    .stringify()
    .contains("private"),
  )
}
