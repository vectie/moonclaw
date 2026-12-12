///|
#derive(ToJson, FromJson, Debug)
pub(all) struct AnalysisPolicy {
  timeout_ms : Int32?
  max_total_tokens : Int32?
  skip_if_artifact_exists : Bool
}

///|
pub fn AnalysisPolicy::new(
  timeout_ms~ : Int32? = None,
  max_total_tokens~ : Int32? = None,
  skip_if_artifact_exists~ : Bool = false,
) -> AnalysisPolicy {
  { timeout_ms, max_total_tokens, skip_if_artifact_exists, }
}

///|
#derive(ToJson, FromJson, Debug)
pub(all) struct AnalysisArtifactConfig {
  report_artifact_type : String
  result_artifact_type : String
  logical_key : String?
  report_file_name : String?
  result_file_name : String?
  scope : Array[String]
  append_only : Bool
}

///|
pub fn AnalysisArtifactConfig::new(
  report_artifact_type~ : String = "analysis.report",
  result_artifact_type~ : String = "analysis.result",
  logical_key~ : String? = None,
  report_file_name~ : String? = None,
  result_file_name~ : String? = None,
  scope~ : Array[String] = [],
  append_only~ : Bool = true,
) -> AnalysisArtifactConfig {
  {
    report_artifact_type,
    result_artifact_type,
    logical_key,
    report_file_name,
    result_file_name,
    scope,
    append_only,
  }
}

///|
#derive(ToJson, FromJson, Debug)
pub(all) struct AnalysisStepConfig {
  prompt : String
  model : String?
  cwd : String?
  home : String?
  workspace : String?
  execution_mode : String?
  execution_target : String?
  system_prompt : String?
  preferred_skills : Array[String]
  enable_tools : Bool
  web_search : Bool
  policy : AnalysisPolicy
  artifacts : AnalysisArtifactConfig
  metadata : Json
}

///|
pub fn AnalysisStepConfig::new(
  prompt~ : String,
  model~ : String? = None,
  cwd~ : String? = None,
  home~ : String? = None,
  workspace~ : String? = None,
  execution_mode~ : String? = None,
  execution_target~ : String? = None,
  system_prompt~ : String? = None,
  preferred_skills~ : Array[String] = [],
  enable_tools~ : Bool = true,
  web_search~ : Bool = false,
  policy~ : AnalysisPolicy = AnalysisPolicy::new(),
  artifacts~ : AnalysisArtifactConfig = AnalysisArtifactConfig::new(),
  metadata~ : Json = {},
) -> AnalysisStepConfig {
  {
    prompt,
    model,
    cwd,
    home,
    workspace,
    execution_mode,
    execution_target,
    system_prompt,
    preferred_skills,
    enable_tools,
    web_search,
    policy,
    artifacts,
    metadata,
  }
}

///|
#derive(ToJson, FromJson, Debug)
pub(all) struct AnalysisRequest {
  job_id : String
  run_id : String
  step_id : String
  source_prompt : String
  prompt : String
  model_name : String
  cwd : String
  home : String?
  execution_mode : String?
  execution_target : String?
  system_prompt : String
  preferred_skills : Array[String]
  enable_tools : Bool
  web_search : Bool
  tool_contract : AnalysisToolContract
  step_metadata : Json
  execution_isolation : Json?
  role_runtime_contract : RoleRuntimeContract?
}

///|
#derive(Debug)
pub(all) struct AnalysisExecution {
  model_name : String
  content : String
  conversation_id : String?
  usage : @ai.Usage?
  metadata : Json
}

///|
pub(all) struct AnalysisExecutor {
  run : async (AnalysisRequest) -> Result[AnalysisExecution, String]
}

///|
pub fn AnalysisExecutor::new(
  run~ : async (AnalysisRequest) -> Result[AnalysisExecution, String],
) -> AnalysisExecutor {
  { run, }
}

///|
fn requested_model_name_or_none(name : String) -> String? {
  let trimmed = name.trim().to_owned()
  if trimmed.is_blank() || trimmed == "default" {
    None
  } else {
    Some(trimmed)
  }
}

///|
async fn resolved_model_name(request : AnalysisRequest) -> String? {
  match requested_model_name_or_none(request.model_name) {
    Some(requested) => Some(requested)
    None => configured_primary_model(request.cwd, request.home)
  }
}

///|
pub async fn build_analysis_request(
  store : SystemStore,
  context : WorkflowStepContext,
  config : AnalysisStepConfig,
) -> AnalysisRequest {
  compose_job_analysis_request(store, context, config)
}

///|
fn usage_json(usage : @ai.Usage?) -> Json? {
  usage.map(fn(usage) {
    {
      "input_tokens": usage.input_tokens,
      "output_tokens": usage.output_tokens,
      "total_tokens": usage.total_tokens,
      "cache_read_tokens": usage.cache_read_tokens,
    }
  })
}

///|
fn result_metrics(execution : AnalysisExecution) -> Json {
  match execution.usage {
    Some(usage) =>
      {
        "input_tokens": usage.input_tokens,
        "output_tokens": usage.output_tokens,
        "total_tokens": usage.total_tokens,
      }
    None => {}
  }
}

///|
fn policy_budget_exceeded(
  execution : AnalysisExecution,
  policy : AnalysisPolicy,
) -> String? {
  match (policy.max_total_tokens, execution.usage) {
    (Some(max_total_tokens), Some(usage)) if usage.total_tokens >
      max_total_tokens =>
      Some(
        "Analysis exceeded token budget: \{usage.total_tokens} > \{max_total_tokens}",
      )
    _ => None
  }
}

///|
fn timeout_error_message(step_id : String, timeout_ms : Int32) -> String {
  "Analysis step \{step_id} timed out after \{timeout_ms}ms"
}

///|
async fn stamp_running_step_with_analysis_session(
  store : SystemStore,
  request : AnalysisRequest,
) -> Unit {
  let journal_path = initialize_analysis_tool_journal(request)
  match store.get_step_run(request.run_id, request.step_id) {
    Some(step) => {
      let logs = step.logs
      let journal_line = "analysis session journal: \{journal_path}"
      if !logs.any(fn(line) { line == journal_line }) {
        logs.push(journal_line)
      }
      let cwd_line = "analysis cwd: \{request.cwd}"
      if !logs.any(fn(line) { line == cwd_line }) {
        logs.push(cwd_line)
      }
      let timeout_line = match analysis_request_timeout_ms(request) {
        Some(timeout_ms) if timeout_ms > 0 =>
          Some("analysis timeout_ms: \{timeout_ms}")
        _ => None
      }
      match timeout_line {
        Some(timeout_line) =>
          if !logs.any(fn(line) { line == timeout_line }) {
            logs.push(timeout_line)
          }
        None => ()
      }
      store.save_step_run({ ..step, logs, })
    }
    None => ignore(journal_path)
  }
}

///|
pub fn default_analysis_executor() -> AnalysisExecutor {
  AnalysisExecutor::new(run=run_default_analysis_runner)
}

///|
pub fn analysis_step_handler(
  runtime~ : RuntimeManager,
  executor~ : AnalysisExecutor = default_analysis_executor(),
  compiler~ : ProposalCompiler? = None,
  engine_factory~ : (() -> WorkflowEngine)? = None,
  child_executor~ : ChildRunExecutor? = None,
  now~ : () -> Int32 = fn() { @async.now().to_int() },
  next_run_id~ : () -> String = fn() { "run.\{now()}" },
  kind~ : String = "job.analysis",
) -> WorkflowStepHandler {
  let store = runtime.store()
  let artifacts = ArtifactStore::new(store~)
  WorkflowStepHandler::new(kind~, run=async fn(context) {
    let config : AnalysisStepConfig = @json.from_json(context.step.config) catch {
      error => return Err("Invalid analysis step config: \{error}")
    }
    let (request, revision) = prepare_analysis_request(store, context, config)
    if config.policy.skip_if_artifact_exists &&
      config.artifacts.logical_key is Some(_) {
      let candidates = artifacts.list(
        query=ArtifactQuery::new(
          job_id=Some(context.run.job_id),
          artifact_type=Some(config.artifacts.report_artifact_type),
          logical_key=config.artifacts.logical_key,
          status=Some(Active),
        ),
      )
      for candidate in candidates {
        if candidate.run_id == context.run.id {
          continue
        }
        guard revision is Some(key) else {
          return Err(RECONCILE_ANALYSIS_EFFECT)
        }
        let hit = store.reuse_analysis(context, candidate, key) catch {
          _ => None
        }
        if hit is Some(result) {
          return Ok(result)
        }
      }
    }
    stamp_running_step_with_analysis_session(store, request)

    let budget = AnalysisBudget::new(executor, config, request)
    if store.get_step_run(request.run_id, request.step_id)
      is Some({ metrics: { "usage_by_call": Array(previous), .. }, .. }) {
      for sample in previous {
        budget.samples.push(sample)
      }
    }
    let primary = budget.call(request, "primary")
    if request.enable_tools && analysis_tool_pending(request) {
      return budget.finish(store, request, Err(RECONCILE_ANALYSIS_EFFECT))
    }
    let execution = match primary {
      Ok(execution) => execution
      Err(error) => return budget.finish(store, request, Err(error))
    }
    if metadata_with_step_metadata(config.metadata, "patch_receipt_contract")
      is Some(String(required)) {
      guard metadata_with_step_metadata(execution.metadata, "patch_receipt")
        is Some({ "contract": String(actual), .. }) &&
        actual == required else {
        return budget.finish(
          store,
          request,
          Err("analysis output missing " + required + " evidence"),
        )
      }
    }
    let persisted = persist_analysis_execution(
      store, artifacts, context, config, execution, now,
    )
    let adaptive_result = resolve_adaptive_analysis_result(
      runtime,
      compiler,
      engine_factory,
      child_executor,
      budget,
      request,
      context,
      config,
      persisted.execution,
      persisted.completed_result,
      now,
      next_run_id,
    )
    let result = budget.finish(
      store,
      request,
      match adaptive_result {
        Some(Err("Analysis budget exhausted")) | None =>
          persisted.completed_result
        Some(other) => other
      },
    )
    if revision is Some(key) &&
      result is Ok({ output: Object(fields), .. }) &&
      fields.get("status") is Some("completed") &&
      !fields.contains("child_run_id") {
      fields["input_sha256"] = Json(key)
    }
    result
  })
}

///|
pub extend AnalysisPolicy with ToJson::{to_json}

///|
pub extend AnalysisPolicy with @moonbitlang/core/json.FromJson::{from_json}

///|
pub extend AnalysisPolicy with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend AnalysisArtifactConfig with ToJson::{to_json}

///|
pub extend AnalysisArtifactConfig with @moonbitlang/core/json.FromJson::{
  from_json,
}

///|
pub extend AnalysisArtifactConfig with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend AnalysisStepConfig with ToJson::{to_json}

///|
pub extend AnalysisStepConfig with @moonbitlang/core/json.FromJson::{from_json}

///|
pub extend AnalysisStepConfig with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend AnalysisRequest with ToJson::{to_json}

///|
pub extend AnalysisRequest with @moonbitlang/core/json.FromJson::{from_json}

///|
pub extend AnalysisRequest with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend AnalysisExecution with @moonbitlang/core/debug.Debug::{to_repr}
