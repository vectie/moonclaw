///|
pub(all) struct RunExecutionHooks {
  on_started : async (JobDefinition, JobRun) -> Unit
  on_finished : async (JobDefinition, JobRun) -> Unit
  on_info : async (String) -> Unit
  on_warn : async (String) -> Unit
}

///|
pub fn RunExecutionHooks::new(
  on_started~ : async (JobDefinition, JobRun) -> Unit = (_, _) => (),
  on_finished~ : async (JobDefinition, JobRun) -> Unit = (_, _) => (),
  on_info~ : async (String) -> Unit = _ => (),
  on_warn~ : async (String) -> Unit = _ => (),
) -> RunExecutionHooks {
  { on_started, on_finished, on_info, on_warn, }
}

///|
async fn notify_run_started(
  state : GatewayJobState,
  definition : JobDefinition,
  run : JobRun,
  now_ms : Int32,
  send : async (JobNotifyTarget, String) -> Unit,
) -> Unit {
  let existing_event_count = state
    .runtime()
    .store()
    .list_run_events(run.id)
    .length()
  let target = match
    resolve_job_notify_target(state.runtime().store(), definition) {
    Some(target) => target
    None => return
  }
  if target.verbosity is Off {
    return
  }
  send(
    target,
    render_status_text(
      state.runtime().store(),
      definition,
      run,
      "Job started",
      now_ms,
    ),
  )
  state.set_notification_runtime_state(
    run.id,
    initial_notification_runtime_state(
      now_ms,
      last_notified_event_count=existing_event_count,
    ),
  )
}

///|
async fn notify_run_finished(
  state : GatewayJobState,
  definition : JobDefinition,
  run : JobRun,
  now_ms : Int32,
  send : async (JobNotifyTarget, String) -> Unit,
) -> Unit {
  ignore(
    capture_successful_run_memories(
      state.runtime().store(),
      definition,
      run,
      now_ms,
    ),
  )
  refresh_run_workspace_memory(state.runtime().store(), definition, run)
  let target = match
    resolve_job_notify_target(state.runtime().store(), definition) {
    Some(target) => target
    None => return
  }
  if !(target.verbosity is Off) {
    send(
      target,
      render_status_text(
        state.runtime().store(),
        definition,
        run,
        finished_status_prefix(run.status),
        now_ms,
      ),
    )
  }
  state.clear_notification_runtime_state(run.id)
}

///|
async fn cleanup_run_execution_isolation_artifacts(
  runtime : RuntimeManager,
  run : JobRun,
  now : () -> Int32,
  hooks : RunExecutionHooks,
) -> Unit {
  let removed = cleanup_run_execution_isolations(runtime.store(), run)
  if removed.is_empty() {
    return
  }
  runtime
  .store()
  .append_run_event({
    run_id: run.id,
    job_id: run.job_id,
    event_type: "execution_isolation.cleaned",
    timestamp: now(),
    step_id: None,
    status: Some(run.status),
    message: "Removed \{removed.length()} isolated worktree(s)",
    data: { "paths": removed },
  })
  (hooks.on_info)(
    "Cleaned up \{removed.length()} execution isolation worktree(s) for run \{run.id}",
  )
}

///|
pub fn execution_notification_hooks(
  state : GatewayJobState,
  now : () -> Int32,
  send : async (JobNotifyTarget, String) -> Unit,
  on_info~ : async (String) -> Unit = _ => (),
  on_warn~ : async (String) -> Unit = _ => (),
) -> RunExecutionHooks {
  RunExecutionHooks::new(
    on_started=async fn(definition, run) {
      notify_run_started(state, definition, run, now(), send)
    },
    on_finished=async fn(definition, run) {
      notify_run_finished(state, definition, run, now(), send)
    },
    on_info~,
    on_warn~,
  )
}

///|
pub async fn execute_run_lifecycle(
  runtime : RuntimeManager,
  run_id : String,
  now : () -> Int32,
  engine_factory : () -> WorkflowEngine,
  initial_input~ : Json? = None,
  prepare_input~ : async (JobRun, Json?) -> Json? = (_, input) => input,
  control~ : WorkflowExecutionControl = WorkflowExecutionControl::new(),
  hooks~ : RunExecutionHooks = RunExecutionHooks::new(),
) -> Unit {
  let run = match runtime.store().get_run(run_id) {
    Some(run) => run
    None => {
      (hooks.on_warn)("Skipping unknown job run: \{run_id}")
      return
    }
  }
  guard runtime.store().claim_execution(run) is Some(lease) else {
    (hooks.on_warn)("Skipped active or non-pending run " + run_id)
    return
  }
  defer lease.close()
  execute_owned_run(
    runtime,
    run,
    now,
    engine_factory,
    initial_input~,
    prepare_input~,
    control~,
    hooks~,
  )
}

///|
async fn execute_owned_run(
  runtime : RuntimeManager,
  run : JobRun,
  now : () -> Int32,
  engine_factory : () -> WorkflowEngine,
  initial_input~ : Json?,
  prepare_input~ : async (JobRun, Json?) -> Json? = (_, input) => input,
  control~ : WorkflowExecutionControl = WorkflowExecutionControl::new(),
  hooks~ : RunExecutionHooks = RunExecutionHooks::new(),
) -> Unit {
  let run_id = run.id
  defer (if @async.is_being_cancelled() {
    @async.protect_from_cancel(() => {
      if runtime.store().stop_requested(run) {
        ignore(
          runtime.finish_run_with_status(
            run_id,
            Cancelled,
            now(),
            Some("Worker stopped"),
            None,
          ),
        )
      }
    })
  })
  let bound = runtime.store().request_for(run) catch {
      _ => {
        ignore(runtime.mark_run_failed(run_id, now(), REQUEST_UNAVAILABLE))
        return
      }
    }
  let definition = match (bound, runtime.store().get_definition(run.job_id)) {
    (Some(saved), _) => saved.definition
    (_, Some(definition)) => definition
    _ => {
      let message = "Skipping job run \{run_id}; missing definition \{run.job_id}"
      (hooks.on_warn)(message)
      ignore(
        runtime.mark_run_failed(
          run_id,
          now(),
          "Missing job definition: \{run.job_id}",
          summary=Some("Job execution failed"),
        ),
      )
      return
    }
  }
  let prepared_run = prepare_run_workspace(runtime.store(), definition, run) catch {
    _ => {
      ignore(runtime.mark_run_failed(run_id, now(), REQUEST_UNAVAILABLE))
      return
    }
  }
  if run_status_is_terminal(prepared_run.status) {
    return
  }
  if runtime.store().stop_requested(prepared_run) {
    ignore(runtime.finish_run_with_status(run_id, Cancelled, now(), None, None))
    return
  }
  let workspace_dir = prepared_run.workspace_dir.unwrap_or(".")
  if definition.workflow_id is None {
    let message = "Skipping job run \{run_id}; no workflow configured"
    (hooks.on_warn)(message)
    ignore(
      runtime.mark_run_failed(
        run_id,
        now(),
        "Job \{definition.id} has no workflow_id",
        summary=Some("Job execution failed"),
      ),
    )
    return
  }
  let initial_input = match bound {
    Some(request) => request.execution_input(run, initial_input)
    None => initial_input
  }
  let initial_input = prepare_input(prepared_run, initial_input)
  (hooks.on_info)(
    "Starting job run \{definition.id} -> \{run_id} in \{workspace_dir}",
  )
  if !(prepared_run.status is WaitingForInput) {
    (hooks.on_started)(definition, prepared_run)
  }
  let engine = engine_factory()
  let result = engine.execute_claimed_run(
    prepared_run,
    now,
    initial_input~,
    prepared_input=true,
    control~,
  ) catch {
    error => {
      let message = "Job run \{run_id} crashed before completion: \{error}"
      (hooks.on_warn)(message)
      ignore(
        runtime.mark_run_failed(
          run_id,
          now(),
          message,
          summary=Some("Job execution crashed"),
        ),
      )
      ignore(
        checkpoint_run_workspace(
          runtime.store(),
          run_id,
          "moonclaw: job crashed",
        ),
      )
      match runtime.store().get_run(run_id) {
        Some(updated_run) => {
          cleanup_run_execution_isolation_artifacts(
            runtime, updated_run, now, hooks,
          )
          (hooks.on_finished)(definition, updated_run)
        }
        None => ()
      }
      return
    }
  }
  match result {
    Ok(result) => {
      ignore(
        checkpoint_run_workspace(
          runtime.store(),
          run_id,
          "moonclaw: run finished \{result.run.status.to_json().stringify()}",
        ),
      )
      (hooks.on_info)(
        "Completed job run \{result.run.job_id} -> \{result.run.id} with \{result.steps.length()} step(s)",
      )
      cleanup_run_execution_isolation_artifacts(runtime, result.run, now, hooks)
      (hooks.on_finished)(definition, result.run)
    }
    Err(error) => {
      ignore(
        checkpoint_run_workspace(
          runtime.store(),
          run_id,
          "moonclaw: run ended with error",
        ),
      )
      (hooks.on_warn)("Job run \{run_id} finished with error: \{error}")
      match runtime.store().get_run(run_id) {
        Some(updated_run) => {
          cleanup_run_execution_isolation_artifacts(
            runtime, updated_run, now, hooks,
          )
          (hooks.on_finished)(definition, updated_run)
        }
        None => ()
      }
    }
  }
}
