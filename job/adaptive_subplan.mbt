///|
fn adaptive_subplan_title(
  config : AnalysisStepConfig,
  context : WorkflowStepContext,
  envelope : AdaptiveAnalysisEnvelope,
) -> String {
  match config.metadata {
    { "proposal_step_title": String(title), .. } if !title.trim().is_blank() =>
      title
    _ => envelope.summary.unwrap_or("Subplan for \{context.step.id}")
  }
}

///|
fn adaptive_subplan_summary(envelope : AdaptiveAnalysisEnvelope) -> String {
  envelope.summary.unwrap_or(
    "Auto-generated subplan from adaptive analysis verdict.",
  )
}

///|
fn adaptive_subplan_string_metadata(metadata : Json, key : String) -> String? {
  match metadata_with_step_metadata(metadata, key) {
    Some(String(value)) if !value.trim().to_owned().is_blank() =>
      Some(value.trim().to_owned())
    _ => None
  }
}

///|
fn adaptive_subplan_string_array_metadata(
  metadata : Json,
  key : String,
) -> Array[String] {
  match metadata_with_step_metadata(metadata, key) {
    Some(Array(values)) => {
      let items : Array[String] = []
      for value in values {
        guard value is String(text) else { continue }
        let trimmed = text.trim().to_owned()
        if !trimmed.is_blank() {
          items.push(trimmed)
        }
      }
      items
    }
    _ => []
  }
}

///|
fn adaptive_subplan_provider_derived(request : AnalysisRequest) -> Bool {
  provider_execution_requested(request.execution_mode) ||
  metadata_with_step_metadata(request.step_metadata, "extension_task_id")
  is Some(_) ||
  metadata_bool_with_step_metadata(
    request.step_metadata,
    "provider_subplan_execution",
    false,
  )
}

///|
fn adaptive_subplan_policy_metadata(
  request : AnalysisRequest,
  config : AnalysisStepConfig,
) -> Json {
  let policy : Map[String, Json] = Map([])
  match
    metadata_int_with_step_metadata_option(request.step_metadata, "timeout_ms") {
    Some(value) => policy.set("timeout_ms", Json(value))
    None => ()
  }
  match
    metadata_int_with_step_metadata_option(
      request.step_metadata,
      "max_total_tokens",
    ) {
    Some(value) => policy.set("max_total_tokens", Json(value))
    None => ()
  }
  match waiting_for_input_disabled_from_metadata(request.step_metadata) {
    Some(value) => policy.set("disable_waiting_for_input", Json(value))
    None => ()
  }
  match best_effort_on_missing_input_from_metadata(request.step_metadata) {
    Some(value) => policy.set("best_effort_on_missing_input", Json(value))
    None => ()
  }
  match
    requested_model_name_or_none(config.model.unwrap_or(request.model_name)) {
    Some(model) => policy.set("model", Json(model))
    None => ()
  }
  let system_prompt = adaptive_subplan_string_metadata(
    request.step_metadata,
    "system_prompt",
  ).unwrap_or(config.system_prompt.unwrap_or(""))
  if !system_prompt.is_blank() {
    policy.set("system_prompt", Json(system_prompt))
  }
  let preferred_skills = if !config.preferred_skills.is_empty() {
    config.preferred_skills
  } else {
    adaptive_subplan_string_array_metadata(
      request.step_metadata,
      "preferred_skills",
    )
  }
  if !preferred_skills.is_empty() {
    policy.set("preferred_skills", Json(preferred_skills))
  }
  policy.set("enable_tools", Json(config.enable_tools))
  policy.set("web_search", Json(config.web_search))
  // Adaptive child steps must retain the structured tool contract. A boolean
  // web_search flag alone does not register web_search/web_fetch tools because
  // the safe default contract deliberately leaves remote tools disabled.
  policy.set("tool_contract", request.tool_contract.to_json())
  if adaptive_subplan_provider_derived(request) {
    policy.set("provider_subplan_execution", Json(true))
  }
  Json::object(policy)
}

///|
fn adaptive_subplan_proposal(
  proposal_id : String,
  title : String,
  request_text : String,
  summary : String,
  steps : Array[AdaptiveSubstepPayload],
  policy_metadata : Json,
  execution_mode : String?,
  execution_target : String?,
  now_ms : Int32,
) -> JobProposal {
  let proposal_steps : Array[JobProposalStep] = []
  let mut index = 0
  for step in steps {
    let step_id = "step_\{index + 1}"
    proposal_steps.push({
      id: step_id,
      title: step.title.trim().to_owned(),
      prompt: step.prompt.trim().to_owned(),
      kind: match step.kind.map(fn(value) { value.trim().to_lower() }) {
        Some("job.delegate") | Some("delegate") => "job.delegate"
        // Suggested kinds are often semantic labels such as `research` or
        // `verification`. They are not executable handler identifiers.
        _ => "job.analysis"
      },
      metadata: merge_json_metadata(
        subtask_execution_isolation_metadata(
          step_id,
          step.title,
          step.prompt,
          step.kind,
        ),
        policy_metadata,
      ),
      child_profile: None,
      execution_mode,
      execution_target,
      include_parent_outputs: None,
      max_depth: None,
    })
    index += 1
  }
  {
    id: proposal_id,
    title,
    request_text,
    summary,
    revision_history: [],
    suggested_family: Some("generic"),
    profile_id: None,
    profile_role: None,
    profile_metadata: policy_metadata,
    status: Draft,
    steps: proposal_steps,
    tags: ["job", "adaptive-subplan"],
    channel_id: None,
    account_id: None,
    recipient: None,
    thread_id: None,
    presented_message_id: None,
    job_id: None,
    workflow_id: None,
    last_run_id: None,
    created_at: now_ms,
    updated_at: now_ms,
  }
}

///|
async fn execute_analysis_subplan(
  runtime : RuntimeManager,
  compiler : ProposalCompiler,
  engine_factory : () -> WorkflowEngine,
  child_executor : ChildRunExecutor?,
  request : AnalysisRequest,
  context : WorkflowStepContext,
  config : AnalysisStepConfig,
  envelope : AdaptiveAnalysisEnvelope,
  now : () -> Int32,
  next_run_id : () -> String,
  max_depth : Int32,
  budget : AnalysisBudget,
) -> Result[(String, String, Map[String, Json]), String] {
  let steps = adaptive_substeps(envelope)
  if steps.is_empty() {
    let detail = envelope.summary.unwrap_or(
      "Adaptive subplan requested but no substeps were provided.",
    )
    return Err("Analysis requires input: \{detail}")
  }
  guard context.run.depth < max_depth else {
    return Err(
      "Adaptive subplan depth limit reached: \{context.run.depth} >= \{max_depth}",
    )
  }
  let cwd = context.run.workspace_dir.unwrap_or(config.cwd.unwrap_or("."))
  let home = config.home.unwrap_or(".")
  let remaining = budget.remaining()
  if budget.stopped {
    return Err("Analysis budget exhausted")
  }
  let policy_metadata = adaptive_subplan_policy_metadata(request, config)
  if policy_metadata is Object(fields) {
    if remaining.max_total_tokens is Some(tokens) {
      if tokens < steps.length() {
        budget.stopped = true
        return Err("Analysis budget exhausted")
      }
      fields["max_total_tokens"] = Json(tokens / steps.length())
    }
    if remaining.timeout_ms is Some(ms) {
      if ms < steps.length() {
        budget.stopped = true
        return Err("Analysis budget exhausted")
      }
      fields["timeout_ms"] = Json(ms / steps.length())
    }
  }
  let execution_mode = if provider_execution_requested(request.execution_mode) {
    None
  } else {
    request.execution_mode
  }
  let execution_target = if provider_execution_requested(request.execution_mode) {
    None
  } else {
    request.execution_target
  }
  let proposal = adaptive_subplan_proposal(
    human_readable_proposal_id(
      adaptive_subplan_title(config, context, envelope),
      now(),
      next_run_id(),
    ),
    adaptive_subplan_title(config, context, envelope),
    config.prompt,
    adaptive_subplan_summary(envelope),
    steps,
    policy_metadata,
    execution_mode,
    execution_target,
    now(),
  )
  let compilation = (compiler.run)(proposal, now(), cwd, home)
  runtime
  .store()
  .save_job_proposal({
    ..proposal,
    status: Confirmed,
    job_id: Some(compilation.definition.id),
    workflow_id: Some(compilation.workflow.id),
    updated_at: now(),
  })
  runtime.register_definition(compilation.definition)
  runtime.register_workflow(compilation.workflow)
  for binding in compilation.bindings {
    runtime.store().save_chat_binding(binding)
  }
  let child_run = match
    runtime.trigger_definition(
      next_run_id(),
      compilation.definition.id,
      Custom("analysis-subplan"),
      now(),
      parent_run_id=Some(context.run.id),
      parent_step_id=Some(context.step.id),
      depth=context.run.depth + 1,
    ) {
    Ok(run) => run
    Err(error) => return Err(error)
  }
  let store = runtime.store()
  record_controller_child_run(
    store,
    context.run,
    context.step,
    compilation.definition.id,
    child_run.id,
    compilation.family,
    now(),
  )
  record_parent_child_run_started(store, context, compilation, child_run, now())
  let child_request = ChildRunExecutionRequest::{
    parent_context: context,
    child_run,
    compilation,
    config: SubjobStepConfig::new(
      request_text=config.prompt,
      cwd=Some(cwd),
      home=Some(home),
      include_parent_outputs=true,
      max_depth~,
    ),
    control: context.control,
  }
  defer budget.include_child(store, child_run.id)
  let child_result = match child_executor {
    Some(executor) =>
      match (executor.run)(child_request) {
        Ok(Some(result)) => result
        Ok(None) =>
          match
            execute_child_run_locally(
              child_run,
              engine_factory,
              now,
              context.control,
            ) {
            Ok(result) => result
            Err(error) => {
              record_parent_child_run_finished(
                store,
                context,
                compilation,
                child_run,
                Failed,
                "Child run \{child_run.id} failed: \{error}",
                now(),
              )
              return Err(error)
            }
          }
        Err(error) => {
          record_parent_child_run_finished(
            store,
            context,
            compilation,
            child_run,
            Failed,
            "Child run \{child_run.id} failed: \{error}",
            now(),
          )
          return Err(error)
        }
      }
    None =>
      match
        execute_child_run_locally(
          child_run,
          engine_factory,
          now,
          context.control,
        ) {
        Ok(result) => result
        Err(error) => {
          record_parent_child_run_finished(
            store,
            context,
            compilation,
            child_run,
            Failed,
            "Child run \{child_run.id} failed: \{error}",
            now(),
          )
          return Err(error)
        }
      }
  }
  record_parent_child_run_finished(
    store,
    context,
    compilation,
    child_run,
    Succeeded,
    "Child run \{child_run.id} completed",
    now(),
  )
  Ok((compilation.definition.id, child_run.id, child_result.outputs))
}
