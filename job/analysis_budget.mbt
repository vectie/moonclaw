///|
// One accounting boundary per analysis step. A provider may report usage
// only after a call returns. Account for overshoot before admitting more work.
priv struct AnalysisBudget {
  executor : AnalysisExecutor
  limit : Int32?
  deadline : Int64?
  samples : Array[Json]
  mut stopped : Bool
}

///|
fn AnalysisBudget::new(
  executor : AnalysisExecutor,
  config : AnalysisStepConfig,
  request : AnalysisRequest,
) -> AnalysisBudget {
  let timeout = match config.policy.timeout_ms {
    Some(ms) => Some(ms)
    None => analysis_request_timeout_ms(request)
  }
  let limit = match config.policy.max_total_tokens {
    Some(tokens) => Some(tokens)
    None =>
      metadata_int_with_step_metadata_option(
        request.step_metadata,
        "max_total_tokens",
      )
  }
  {
    executor,
    limit,
    deadline: timeout.map(ms => @async.now() + ms.to_int64()),
    samples: [],
    stopped: false,
  }
}

///|
fn AnalysisBudget::metrics(self : AnalysisBudget) -> Json {
  let mut input = 0
  let mut output = 0
  let mut known = 0
  let mut complete = true
  let mut cached = Some(0)
  for sample in self.samples {
    cached = match (cached, sample) {
      (Some(sum), { "cache_read_tokens": Number(n, ..), .. }) =>
        Some(sum + n.to_int())
      _ => None
    }
    if sample
      is {
        "total_tokens": Number(total, ..),
        "input_tokens": Number(i, ..),
        "output_tokens": Number(o, ..),
        ..
      } {
      known += total.to_int()
      input += i.to_int()
      output += o.to_int()
    } else {
      complete = false
      if sample is { "known_tokens": Number(total, ..), .. } {
        known += total.to_int()
      }
    }
  }
  {
    "calls": self.samples.length(),
    "usage_by_call": Json::array(self.samples.copy()),
    "input_tokens": if complete {
      Json(input)
    } else {
      Json::null()
    },
    "output_tokens": if complete {
      Json(output)
    } else {
      Json::null()
    },
    "total_tokens": if complete {
      Json(known)
    } else {
      Json::null()
    },
    "cache_read_tokens": cached.map(n => Json(n)).unwrap_or(Json::null()),
    "known_tokens": known,
    "budget_stopped": self.stopped,
  }
}

///|
fn AnalysisBudget::remaining(self : AnalysisBudget) -> AnalysisPolicy {
  let timeout_ms = self.deadline.map(end => {
    (end - @async.now()).max(0L).to_int()
  })
  let max_total_tokens = self.limit.map(limit => {
    match self.metrics() {
      { "total_tokens": Number(used, ..), .. } => (limit - used.to_int()).max(0)
      _ => 0
    }
  })
  if timeout_ms == Some(0) || max_total_tokens == Some(0) {
    self.stopped = true
  }
  AnalysisPolicy::new(timeout_ms~, max_total_tokens~)
}

///|
async fn AnalysisBudget::call(
  self : AnalysisBudget,
  request : AnalysisRequest,
  phase : String,
) -> Result[AnalysisExecution, String] {
  let policy = self.remaining()
  if self.stopped {
    return Err("Analysis budget exhausted")
  }
  let metadata = match request.step_metadata {
    Object(fields) => fields.copy()
    _ => Map([])
  }
  if policy.timeout_ms is Some(ms) {
    metadata["timeout_ms"] = Json(ms)
  }
  if policy.max_total_tokens is Some(limit) {
    metadata["max_total_tokens"] = Json(limit)
  }
  let result = execute_analysis_request(
    self.executor,
    { ..request, step_metadata: Json::object(metadata), },
    AnalysisPolicy::new(timeout_ms=policy.timeout_ms),
    request.step_id,
  )
  match result {
    Ok(execution) => {
      let sample = match result_metrics(execution) {
        Object(fields) => fields
        _ => Map([])
      }
      if execution.usage is Some({ cache_read_tokens: Some(n), .. }) {
        sample["cache_read_tokens"] = Json(n)
      }
      sample["phase"] = Json(phase)
      self.samples.push(Json::object(sample))
      if policy_budget_exceeded(execution, policy) is Some(error) {
        self.stopped = true
        return Err(error)
      }
    }
    Err(_) => {
      self.samples.push({ "phase": phase })
      if self.deadline is Some(end) && @async.now() >= end {
        self.stopped = true
      }
    }
  }
  result
}

///|
fn AnalysisBudget::include_child(
  self : AnalysisBudget,
  store : SystemStore,
  id : String,
) -> Unit {
  let steps = store.list_step_runs(id)
  if steps.is_empty() {
    self.samples.push({ "phase": "child", "run_id": id })
  }
  for step in steps {
    if step.metrics is { "usage_by_call": Array(calls), .. } {
      for call in calls {
        if call is Object(fields) {
          let sample = fields.copy()
          sample["child_run_id"] = Json(id)
          self.samples.push(Json::object(sample))
        }
      }
    } else if !(step.metrics is { "reused": true, .. }) {
      let sample = match step.metrics {
        Object(fields) => fields.copy()
        _ => Map([])
      }
      sample["phase"] = Json("child")
      sample["child_run_id"] = Json(id)
      self.samples.push(Json::object(sample))
    }
  }
}

///|
async fn AnalysisBudget::finish(
  self : AnalysisBudget,
  store : SystemStore,
  request : AnalysisRequest,
  result : Result[WorkflowStepResult, String],
) -> Result[WorkflowStepResult, String] {
  let metrics = self.metrics()
  match result {
    Err(error) => {
      if store.get_step_run(request.run_id, request.step_id) is Some(step) {
        store.save_step_run({ ..step, metrics, })
      }
      if request.enable_tools && analysis_tool_effect(request) {
        Err(RECONCILE_ANALYSIS_EFFECT)
      } else {
        Err(error)
      }
    }
    Ok(done) => {
      if done.output is Object(fields) {
        // Keep per-call detail in step metrics and out of downstream prompts.
        if metrics is Object(all) {
          let totals = all.copy()
          ignore(totals.remove("usage_by_call"))
          fields["usage"] = Json::object(totals)
        }
        if self.stopped {
          fields["requires_review"] = Json(true)
          fields["result_decision"] = Json("review")
          fields["decision_source"] = Json("budget")
        }
      }
      Ok({ ..done, metrics, })
    }
  }
}
