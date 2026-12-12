///|
fn ui_status_text(status : RunStatus) -> String {
  status.to_json().stringify()
}

///|
fn workflow_node_id(run_id : String) -> String {
  "workflow:\{run_id}"
}

///|
fn proposal_for_run(store : SystemStore, run : JobRun) -> JobProposal? {
  for proposal in store.list_job_proposals() {
    if proposal.last_run_id == Some(run.id) {
      return Some(proposal)
    }
  }
  None
}

///|
fn timeline_entry_id(run_id : String, index : Int32) -> String {
  "\{run_id}:event:\{index}"
}

///|
fn timeline_title(event : JobRunEvent) -> String {
  match event.step_id {
    Some(step_id) => "\{event.event_type} (\{step_id})"
    None => event.event_type
  }
}

///|
fn remote_link_timestamp(link : JobUiRemoteLink) -> Int32 {
  match link.metadata {
    { "updated_at": Number(ts, ..), .. } => ts.to_int()
    { "created_at": Number(ts, ..), .. } => ts.to_int()
    _ => 0
  }
}

///|
fn remote_handoff_timeline(
  run : JobRun,
  handoffs : Array[JobUiHandoff],
) -> Array[JobUiTimelineEntry] {
  let timeline : Array[JobUiTimelineEntry] = []
  let mut index = 0
  for handoff in handoffs {
    for remote in handoff.remote {
      let timestamp = remote_link_timestamp(remote)
      timeline.push({
        id: "\{run.id}:handoff:\{index}",
        run_id: run.id,
        event_type: "remote.handoff",
        title: match handoff.step_id {
          Some(step_id) => "remote.handoff (\{step_id})"
          None => "remote.handoff"
        },
        detail: "Linked \{remote.kind} \{remote.title} (\{remote.status})",
        timestamp,
        step_id: handoff.step_id,
        status: Some(remote.status),
        data: {
          "node_id": handoff.node_id,
          "remote_id": remote.id,
          "remote_kind": remote.kind,
          "remote_title": remote.title,
        },
      })
      index = index + 1
    }
  }
  timeline
}

///|
fn timeline_from_events(
  events : Array[JobRunEvent],
  synthetic~ : Array[JobUiTimelineEntry],
) -> Array[JobUiTimelineEntry] {
  let sorted = events.copy()
  sorted.sort_by(fn(left, right) { left.timestamp.compare(right.timestamp) })
  let timeline : Array[JobUiTimelineEntry] = synthetic.copy()
  for index in 0..<sorted.length() {
    let event = sorted[index]
    timeline.push({
      id: timeline_entry_id(event.run_id, index),
      run_id: event.run_id,
      event_type: event.event_type,
      title: timeline_title(event),
      detail: event.message,
      timestamp: event.timestamp,
      step_id: event.step_id,
      status: event.status.map(ui_status_text),
      data: event.data,
    })
  }
  timeline.sort_by(fn(left, right) { left.timestamp.compare(right.timestamp) })
  timeline
}

///|
fn node_updated_at(started_at : Int32?, finished_at : Int32?) -> Int32? {
  match finished_at {
    Some(value) => Some(value)
    None => started_at
  }
}

///|
fn snapshot_json_string_field(value : Json, key : String) -> String? {
  match value {
    Object(obj) =>
      match obj.get(key) {
        Some(String(text)) => Some(text)
        _ => None
      }
    _ => None
  }
}

///|
fn split_node_id(run_id : String) -> String {
  "split:\{run_id}"
}

///|
fn merge_node_id(run_id : String) -> String {
  "merge:\{run_id}"
}

///|
fn controller_split_status(run : JobRun, child_runs : Array[JobRun]) -> String {
  if child_runs.any(fn(child) {
      child.status is Running ||
      child.status is Pending ||
      child.status is WaitingForInput
    }) {
    return ui_status_text(Running)
  }
  if child_runs.any(fn(child) { child.status is Failed }) {
    return ui_status_text(Failed)
  }
  if !child_runs.is_empty() {
    return ui_status_text(Succeeded)
  }
  ui_status_text(run.status)
}

///|
fn controller_split_summary(
  workflow : WorkflowDefinition?,
  child_runs : Array[JobRun],
) -> String? {
  let delegated_steps = match workflow {
    Some(workflow) =>
      workflow.steps.filter(fn(step) { step.kind == "job.delegate" }).length()
    None => 0
  }
  let running = child_runs
    .filter(fn(child) {
      child.status is Running ||
      child.status is Pending ||
      child.status is WaitingForInput
    })
    .length()
  let failed = child_runs.filter(fn(child) { child.status is Failed }).length()
  let completed = child_runs
    .filter(fn(child) { child.status is Succeeded })
    .length()
  let parts : Array[String] = []
  if delegated_steps > 0 {
    parts.push("\{delegated_steps} delegated steps")
  }
  if !child_runs.is_empty() {
    parts.push("\{child_runs.length()} worker runs")
    if completed > 0 {
      parts.push("\{completed} completed")
    }
    if running > 0 {
      parts.push("\{running} active")
    }
    if failed > 0 {
      parts.push("\{failed} failed")
    }
  }
  if parts.is_empty() {
    None
  } else {
    Some(parts.join(" · "))
  }
}

///|
fn controller_merge_summary(
  run : JobRun,
  state : JobControllerState,
  decisions : Array[JobControllerDecision],
  artifacts : Array[ArtifactRecord],
  memories : Array[MemoryRecord],
) -> String? {
  let accepted = state.accepted_iteration_ids.length()
  let rejected = state.rejected_iteration_ids.length()
  let parts : Array[String] = []
  if accepted > 0 {
    parts.push("\{accepted} accepted")
  }
  if rejected > 0 {
    parts.push("\{rejected} rejected")
  }
  if !decisions.is_empty() {
    parts.push("\{decisions.length()} decisions")
  }
  if !artifacts.is_empty() {
    parts.push("\{artifacts.length()} artifacts")
  }
  if !memories.is_empty() {
    parts.push("\{memories.length()} memories")
  }
  match run.summary {
    Some(summary) if !summary.is_blank() => parts.push(summary)
    _ => ()
  }
  if parts.is_empty() {
    None
  } else {
    Some(parts.join(" · "))
  }
}

///|
fn controller_split_node(
  run : JobRun,
  workflow : WorkflowDefinition?,
  child_runs : Array[JobRun],
  state : JobControllerState,
) -> JobUiNode {
  {
    id: split_node_id(run.id),
    parent_id: Some(workflow_node_id(run.id)),
    kind: Split,
    title: "Split Work",
    status: controller_split_status(run, child_runs),
    summary: controller_split_summary(workflow, child_runs),
    detail: Some("Controller dispatches delegated worker branches here."),
    run_id: Some(run.id),
    step_id: None,
    artifact_id: None,
    memory_id: None,
    created_at: run.started_at,
    updated_at: Some(state.updated_at),
    provisional: false,
    metadata: {
      "family": state.family,
      "frontier": Json::array(state.frontier.map(fn(id) { Json::string(id) })),
      "active_iteration_ids": Json::array(
        state.active_iteration_ids.map(fn(id) { Json::string(id) }),
      ),
    },
  }
}

///|
fn controller_merge_node(
  run : JobRun,
  state : JobControllerState,
  decisions : Array[JobControllerDecision],
  artifacts : Array[ArtifactRecord],
  memories : Array[MemoryRecord],
) -> JobUiNode {
  {
    id: merge_node_id(run.id),
    parent_id: Some(workflow_node_id(run.id)),
    kind: Merge,
    title: "Merge Results",
    status: ui_status_text(run.status),
    summary: controller_merge_summary(
      run, state, decisions, artifacts, memories,
    ),
    detail: Some(
      run.error.unwrap_or(
        "Controller collects branch outputs and final result here.",
      ),
    ),
    run_id: Some(run.id),
    step_id: None,
    artifact_id: None,
    memory_id: None,
    created_at: Some(state.created_at),
    updated_at: Some(state.updated_at),
    provisional: run.status is Pending,
    metadata: {
      "best_iteration_id": state.best_iteration_id,
      "accepted_iteration_ids": Json::array(
        state.accepted_iteration_ids.map(fn(id) { Json::string(id) }),
      ),
      "rejected_iteration_ids": Json::array(
        state.rejected_iteration_ids.map(fn(id) { Json::string(id) }),
      ),
      "decision_count": decisions.length(),
    },
  }
}

///|
fn step_node(
  run : JobRun,
  step_definition : WorkflowStepDefinition,
  step_run : JobStepRun?,
  parent_id~ : String?,
) -> JobUiNode {
  let status = match step_run {
    Some(step_run) => ui_status_text(step_run.status)
    None => "\"Pending\""
  }
  {
    id: "step:\{run.id}:\{step_definition.id}",
    parent_id,
    kind: Step,
    title: step_definition.id,
    status,
    summary: step_run.bind(fn(step) { step.summary }),
    detail: Some(step_definition.kind),
    run_id: Some(run.id),
    step_id: Some(step_definition.id),
    artifact_id: None,
    memory_id: None,
    created_at: step_run.bind(fn(step) { step.started_at }),
    updated_at: step_run.bind(fn(step) {
      node_updated_at(step.started_at, step.finished_at)
    }),
    provisional: step_run is None,
    metadata: match (step_definition.config, step_run.bind(report_reference)) {
      (Object(config), Some(report)) => {
        let metadata = config.copy()
        metadata["committed_report"] = report
        Json::object(metadata)
      }
      (Object(config), None) if config.contains("committed_report") => {
        let metadata = config.copy()
        ignore(metadata.remove("committed_report"))
        Json::object(metadata)
      }
      _ => step_definition.config
    },
  }
}

///|
fn child_run_node(
  store : SystemStore,
  parent_run_id : String,
  run : JobRun,
) -> JobUiNode {
  let parent_id = match run.parent_step_id {
    Some(step_id) => Some("step:\{parent_run_id}:\{step_id}")
    None => Some(workflow_node_id(parent_run_id))
  }
  let child_definition = store.get_definition(run.job_id)
  let family = child_definition.bind(fn(definition) {
    snapshot_json_string_field(definition.config, "family")
  })
  let role = child_definition.bind(fn(definition) {
    snapshot_json_string_field(definition.config, "role")
  })
  let worker_role = child_definition.bind(fn(definition) {
    match definition.config {
      { "profile_metadata": profile_metadata, .. } =>
        snapshot_json_string_field(profile_metadata, "worker_role")
      _ => None
    }
  })
  let (title, summary, detail, expansion_kind) = match run.trigger {
    Custom(kind) if kind == "analysis-subplan" =>
      (
        "Expanded Subplan",
        Some(
          run.summary.unwrap_or(
            "Spawned from an analysis step that requested further decomposition.",
          ),
        ),
        Some(run.job_id),
        Some(kind),
      )
    _ => (run.job_id, run.summary, run.error, None)
  }
  {
    id: "child:\{run.id}",
    parent_id,
    kind: ChildRun,
    title,
    status: ui_status_text(run.status),
    summary,
    detail,
    run_id: Some(run.id),
    step_id: run.parent_step_id,
    artifact_id: None,
    memory_id: None,
    created_at: run.started_at,
    updated_at: node_updated_at(run.started_at, run.finished_at),
    provisional: false,
    metadata: {
      "depth": run.depth,
      "job_id": run.job_id,
      "parent_run_id": match run.parent_run_id {
        Some(value) => Json::string(value)
        None => null
      },
      "family": match family {
        Some(value) => Json::string(value)
        None => null
      },
      "role": match role {
        Some(value) => Json::string(value)
        None => null
      },
      "worker_role": match worker_role {
        Some(value) => Json::string(value)
        None => null
      },
      "expansion_kind": match expansion_kind {
        Some(value) => Json::string(value)
        None => null
      },
    },
  }
}

///|
fn artifact_metadata_string(metadata : Json, key : String) -> String? {
  match metadata {
    Object(obj) =>
      match obj.get(key) {
        Some(String(value)) => Some(value)
        _ => None
      }
    _ => None
  }
}

///|
fn artifact_step_id(artifact : ArtifactRecord) -> String? {
  match artifact_metadata_string(artifact.metadata, "step_id") {
    Some(step_id) => Some(step_id)
    None => artifact_metadata_string(artifact.metadata, "proposal_step_id")
  }
}

///|
fn artifact_execution_isolation_label(metadata : Json) -> String? {
  match metadata {
    {
      "execution_isolation": {
        "mode": String(mode),
        "cleanup_policy": String(cleanup_policy),
        ..
      },
      ..
    } => {
      let mode_label = mode.replace_all(old="_", new=" ")
      let cleanup_label = cleanup_policy.replace_all(old="_", new=" ")
      Some("\{mode_label} · cleanup \{cleanup_label}")
    }
    { "execution_isolation": { "mode": String(mode), .. }, .. } =>
      Some(mode.replace_all(old="_", new=" "))
    _ => None
  }
}

///|
fn artifact_node_title(artifact : ArtifactRecord) -> String {
  if artifact.artifact_type == "starter_attachment.text" {
    match artifact_metadata_string(artifact.metadata, "filename") {
      Some(filename) => "Starter Attachment Text: \{filename}"
      None => "Starter Attachment Text"
    }
  } else if artifact.artifact_type == "starter_attachment.digest" {
    "Starter Attachment Digest"
  } else if artifact.artifact_type == "starter_attachment.summary" {
    match artifact_metadata_string(artifact.metadata, "filename") {
      Some(filename) => "Starter Attachment Summary: \{filename}"
      None => "Starter Attachment Summary"
    }
  } else if artifact.artifact_type == "starter_attachment.manifest" {
    match artifact_metadata_string(artifact.metadata, "kind") {
      Some("json") => "Starter Attachment Manifest: JSON"
      Some("markdown") => "Starter Attachment Manifest: Markdown"
      Some(kind) => "Starter Attachment Manifest: \{kind}"
      None => "Starter Attachment Manifest"
    }
  } else {
    artifact.logical_key.unwrap_or(artifact.artifact_type)
  }
}

///|
fn artifact_node_summary(artifact : ArtifactRecord) -> String? {
  if artifact.artifact_type == "starter_attachment.text" {
    match artifact_metadata_string(artifact.metadata, "saved_path") {
      Some(saved_path) => Some(saved_path)
      None => Some(artifact.path)
    }
  } else if artifact.artifact_type == "starter_attachment.digest" {
    match artifact_metadata_string(artifact.metadata, "path") {
      Some(path) => Some(path)
      None => Some(artifact.path)
    }
  } else if artifact.artifact_type == "starter_attachment.summary" {
    match artifact_metadata_string(artifact.metadata, "saved_path") {
      Some(saved_path) => Some(saved_path)
      None => Some(artifact.path)
    }
  } else if artifact.artifact_type == "starter_attachment.manifest" {
    match artifact_metadata_string(artifact.metadata, "path") {
      Some(path) => Some(path)
      None => Some(artifact.path)
    }
  } else {
    match artifact_execution_isolation_label(artifact.metadata) {
      Some(label) => Some("\{artifact.path} · \{label}")
      None => Some(artifact.path)
    }
  }
}

///|
fn artifact_node_detail(artifact : ArtifactRecord) -> String? {
  if artifact.artifact_type == "starter_attachment.text" {
    Some("starter document text")
  } else if artifact.artifact_type == "starter_attachment.digest" {
    Some("starter document digest")
  } else if artifact.artifact_type == "starter_attachment.summary" {
    Some("starter document summary")
  } else if artifact.artifact_type == "starter_attachment.manifest" {
    Some("starter attachment manifest")
  } else {
    match artifact_execution_isolation_label(artifact.metadata) {
      Some(label) => Some("\{artifact.artifact_type} (\{label})")
      None => Some(artifact.artifact_type)
    }
  }
}

///|
fn artifact_node(run : JobRun, artifact : ArtifactRecord) -> JobUiNode {
  {
    id: "artifact:\{artifact.id}",
    parent_id: Some(workflow_node_id(run.id)),
    kind: Artifact,
    title: artifact_node_title(artifact),
    status: artifact.status.to_json().stringify(),
    summary: artifact_node_summary(artifact),
    detail: artifact_node_detail(artifact),
    run_id: Some(run.id),
    step_id: artifact_step_id(artifact),
    artifact_id: Some(artifact.id),
    memory_id: None,
    created_at: Some(artifact.created_at),
    updated_at: Some(artifact.archived_at.unwrap_or(artifact.created_at)),
    provisional: false,
    metadata: artifact.metadata,
  }
}

///|
fn artifact_node_with_parent(
  run : JobRun,
  artifact : ArtifactRecord,
  parent_id : String?,
) -> JobUiNode {
  { ..artifact_node(run, artifact), parent_id, }
}

///|
fn artifact_parent_id(
  run : JobRun,
  artifact : ArtifactRecord,
  controller_state : JobControllerState?,
) -> String? {
  match artifact_step_id(artifact) {
    Some(step_id) => Some("step:\{run.id}:\{step_id}")
    None =>
      match controller_state {
        Some(_) => Some(merge_node_id(run.id))
        None => Some(workflow_node_id(run.id))
      }
  }
}

///|
fn synthetic_run_output_artifact(
  run : JobRun,
  output_kind : String,
  path : String,
) -> ArtifactRecord {
  let (artifact_type, logical_key, content_type) = match output_kind {
    "report" => ("job.run.report", Some("final_report"), "text/markdown")
    "result" => ("job.run.result", Some("final_result"), "application/json")
    _ => ("job.run.output", Some(output_kind), "text/plain")
  }
  {
    id: "synthetic:\{run.id}:\{output_kind}",
    run_id: run.id,
    job_id: run.job_id,
    artifact_type,
    logical_key,
    version: 1,
    status: Active,
    path,
    content_type,
    metadata: { "synthetic": true, "run_output_kind": output_kind },
    created_at: run.finished_at.unwrap_or(run.started_at.unwrap_or(0)),
    archived_at: None,
    scope: ["run-output"],
  }
}

///|
async fn append_synthetic_run_output_artifacts(
  run : JobRun,
  artifacts : Array[ArtifactRecord],
) -> Array[ArtifactRecord] {
  let next = artifacts.copy()
  match run.workspace_dir {
    Some(workspace_dir) => {
      let report_path = workspace_dir |> @pathx.join("report.md")
      let report_exists = @fsx.exists(report_path) catch { _ => false }
      if report_exists &&
        !next.any(fn(artifact) { artifact.path == report_path }) {
        next.push(synthetic_run_output_artifact(run, "report", report_path))
      }
      let result_path = workspace_dir |> @pathx.join("result.json")
      let result_exists = @fsx.exists(result_path) catch { _ => false }
      if result_exists &&
        !next.any(fn(artifact) { artifact.path == result_path }) {
        next.push(synthetic_run_output_artifact(run, "result", result_path))
      }
      next
    }
    None => next
  }
}

///|
fn source_artifact_for_memory(
  artifacts : Array[ArtifactRecord],
  memory : MemoryRecord,
) -> ArtifactRecord? {
  match memory.source_artifact_id {
    Some(source_id) => {
      for artifact in artifacts {
        if artifact.id == source_id {
          return Some(artifact)
        }
      }
      None
    }
    None => None
  }
}

///|
fn memory_step_id(
  artifacts : Array[ArtifactRecord],
  memory : MemoryRecord,
) -> String? {
  source_artifact_for_memory(artifacts, memory).bind(fn(artifact) {
    artifact_step_id(artifact)
  })
}

///|
fn memory_parent_id(
  run : JobRun,
  artifacts : Array[ArtifactRecord],
  memory : MemoryRecord,
  controller_state : JobControllerState?,
) -> String? {
  match source_artifact_for_memory(artifacts, memory) {
    Some(artifact) =>
      match artifact_step_id(artifact) {
        Some(step_id) => Some("step:\{run.id}:\{step_id}")
        None => artifact_parent_id(run, artifact, controller_state)
      }
    None =>
      match controller_state {
        Some(_) => Some(merge_node_id(run.id))
        None => Some(workflow_node_id(run.id))
      }
  }
}

///|
fn memory_node(
  run : JobRun,
  artifacts : Array[ArtifactRecord],
  memory : MemoryRecord,
) -> JobUiNode {
  {
    id: "memory:\{memory.id}",
    parent_id: Some(workflow_node_id(run.id)),
    kind: Memory,
    title: memory.title.unwrap_or(memory.kind),
    status: memory.status.to_json().stringify(),
    summary: Some(memory.content),
    detail: Some(memory.kind),
    run_id: Some(run.id),
    step_id: memory_step_id(artifacts, memory),
    artifact_id: memory.source_artifact_id,
    memory_id: Some(memory.id),
    created_at: Some(memory.created_at),
    updated_at: Some(memory.updated_at),
    provisional: false,
    metadata: memory.metadata,
  }
}

///|
fn memory_node_with_parent(
  run : JobRun,
  artifacts : Array[ArtifactRecord],
  memory : MemoryRecord,
  parent_id : String?,
) -> JobUiNode {
  { ..memory_node(run, artifacts, memory), parent_id, }
}

///|
pub fn current_step_id_for_ui(
  store : SystemStore,
  run : JobRun,
  workflow : WorkflowDefinition?,
) -> String? {
  let steps = store.list_step_runs(run.id)
  let running = steps.filter(fn(step) { step.status is Running })
  if !running.is_empty() {
    return Some(running[0].step_id)
  }
  let waiting = steps.filter(fn(step) { step.status is WaitingForInput })
  if !waiting.is_empty() {
    return Some(waiting[0].step_id)
  }
  match workflow {
    Some(workflow) =>
      if steps.is_empty() {
        workflow.steps.get(0).map(fn(step) { step.id })
      } else {
        let sorted = steps.copy()
        sorted.sort_by(fn(left, right) {
          let left_ts = left.finished_at.unwrap_or(left.started_at.unwrap_or(0))
          let right_ts = right.finished_at.unwrap_or(
            right.started_at.unwrap_or(0),
          )
          right_ts.compare(left_ts)
        })
        sorted.get(0).map(fn(step) { step.step_id })
      }
    None => None
  }
}

///|
pub async fn build_job_ui_snapshot(
  store : SystemStore,
  run_id : String,
  linked_remote~ : Array[JobUiRemoteLink] = [],
  handoffs~ : Array[JobUiHandoff] = [],
) -> JobUiSnapshot? {
  let run = match store.get_run(run_id) {
    Some(run) => run
    None => return None
  }
  let definition = match store.get_definition(run.job_id) {
    Some(definition) => definition
    None => return None
  }
  let proposal = proposal_for_run(store, run)
  let workflow_id = match proposal {
    Some(proposal) =>
      match proposal.workflow_id {
        Some(workflow_id) => Some(workflow_id)
        None => definition.workflow_id
      }
    None => definition.workflow_id
  }
  let workflow = workflow_id.bind(fn(workflow_id) {
    store.get_workflow(workflow_id)
  })
  let controller_state = store.get_controller_state(run.id)
  let controller_decisions = store.list_controller_decisions(
    controller_run_id=Some(run.id),
  )
  let child_runs = store
    .list_runs()
    .filter(fn(candidate) { candidate.parent_run_id == Some(run.id) })
  let artifacts = append_synthetic_run_output_artifacts(
    run,
    store.list_artifacts(run_id=run.id),
  )
  let memories = store
    .list_memories()
    .filter(fn(memory) {
      if memory.workspace == run.workspace_dir {
        return true
      }
      match memory.source_artifact_id {
        Some(source_id) =>
          artifacts.any(fn(artifact) { artifact.id == source_id })
        None => false
      }
    })
  let nodes : Array[JobUiNode] = []
  match proposal {
    Some(proposal) =>
      nodes.push({
        id: "proposal:\{proposal.id}",
        parent_id: None,
        kind: Proposal,
        title: proposal.title,
        status: proposal.status.to_json().stringify(),
        summary: Some(proposal.summary),
        detail: Some(proposal.request_text),
        run_id: proposal.last_run_id,
        step_id: None,
        artifact_id: None,
        memory_id: None,
        created_at: Some(proposal.created_at),
        updated_at: Some(proposal.updated_at),
        provisional: proposal.status is Draft,
        metadata: { "suggested_family": proposal.suggested_family },
      })
    None => ()
  }
  nodes.push({
    id: workflow_node_id(run.id),
    parent_id: proposal.map(fn(p) { "proposal:\{p.id}" }),
    kind: Workflow,
    title: workflow.map(fn(item) { item.kind }).unwrap_or(definition.kind),
    status: ui_status_text(run.status),
    summary: run.summary,
    detail: run.error,
    run_id: Some(run.id),
    step_id: None,
    artifact_id: None,
    memory_id: None,
    created_at: run.started_at,
    updated_at: node_updated_at(run.started_at, run.finished_at),
    provisional: false,
    metadata: {
      "job_id": definition.id,
      "workflow_id": definition.workflow_id,
      "failure": analysis_blocker(run.error).unwrap_or(Json::null()),
      "receipt": store.run_receipt(run, store.list_step_runs(run.id)) catch {
        _ => Json::null()
      },
      "workspace_dir": run.workspace_dir,
    },
  })
  match controller_state {
    Some(state) =>
      nodes.push(controller_split_node(run, workflow, child_runs, state))
    None => ()
  }
  match workflow {
    Some(workflow) =>
      for step_definition in workflow.steps {
        nodes.push(
          step_node(
            run,
            step_definition,
            store.get_step_run(run.id, step_definition.id),
            parent_id=match controller_state {
              Some(_) => Some(split_node_id(run.id))
              None => Some(workflow_node_id(run.id))
            },
          ),
        )
      }
    None => ()
  }
  for child_run in child_runs {
    nodes.push(child_run_node(store, run.id, child_run))
  }
  match controller_state {
    Some(state) =>
      nodes.push(
        controller_merge_node(
          run, state, controller_decisions, artifacts, memories,
        ),
      )
    None => ()
  }
  for artifact in artifacts {
    nodes.push(
      artifact_node_with_parent(
        run,
        artifact,
        artifact_parent_id(run, artifact, controller_state),
      ),
    )
  }
  for memory in memories {
    nodes.push(
      memory_node_with_parent(
        run,
        artifacts,
        memory,
        memory_parent_id(run, artifacts, memory, controller_state),
      ),
    )
  }
  Some({
    run,
    definition,
    workflow,
    proposal,
    workspace_dir: run.workspace_dir,
    current_step_id: current_step_id_for_ui(store, run, workflow),
    child_runs,
    artifacts,
    memories,
    linked_remote,
    handoffs,
    nodes,
    timeline: timeline_from_events(
      store.list_run_events(run.id),
      synthetic=remote_handoff_timeline(run, handoffs),
    ),
  })
}
