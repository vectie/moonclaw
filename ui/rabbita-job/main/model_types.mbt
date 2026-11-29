///|
#derive(Eq)
enum Route {
  Overview
  Jobs
  Run(String)
  RunCanvas(String)
  Cowork
  Acp
}

///|
#derive(Eq, Compare, Debug)
enum RightPanel {
  Workspace
  Artifacts
  Memory
}

///|
#derive(Eq, Compare, Debug)
enum RunSort {
  Newest
  Oldest
  Depth
}

///|
#derive(Eq, Compare, Debug)
enum Surface {
  SurfaceOverview
  SurfaceJobs
  SurfaceCowork
  SurfaceAcp
}

///|
#derive(Eq, Compare, Debug)
enum CoworkPanel {
  CoworkPreview
  CoworkWorkspace
  CoworkArtifacts
  CoworkRun
}

///|
#derive(FromJson, Debug)
struct RunSummary {
  id : String
  job_id : String
  status : String
  depth : Int32
  started_at : Int32?
  finished_at : Int32?
  summary : String?
}

///|
#derive(FromJson, Debug)
struct RunsPayload {
  runs : Array[RunSummary]
}

///|
#derive(FromJson, Debug)
struct UiNode {
  id : String
  parent_id : String?
  kind : String
  title : String
  status : String
  summary : String?
  detail : String?
  run_id : String?
  step_id : String?
  artifact_id : String?
  memory_id : String?
  metadata : Json
  provisional : Bool
}

///|
#derive(FromJson, Debug)
struct UiTimelineEntry {
  id : String
  run_id : String
  event_type : String
  title : String
  detail : String
  timestamp : Int32
  step_id : String?
  status : String?
  data : Json
}

///|
#derive(FromJson, Debug)
struct UiArtifact {
  id : String
  artifact_type : String
  logical_key : String?
  path : String
  content_type : String
}

///|
#derive(FromJson, Debug)
struct LoadedArtifact {
  artifact : UiArtifact
  content : String?
  revision_source : ArtifactRevisionSource?
}

///|
#derive(FromJson, Debug)
struct ArtifactRevisionSource {
  run_id : String
  parent_digest : String
  parent_version : Int32
}

///|
#derive(FromJson, Debug)
struct CoworkSessionSummary {
  session_key : String
  session_id : String
  title : String
  updated_at : Int32
  state : String
  last_message_preview : String?
  channel : String?
  cwd : String?
  model_override : String?
  provider_override : String?
  has_plan_mode : Bool
  linked_proposal_id : String?
  linked_run_id : String?
}

///|
#derive(FromJson, Debug)
struct UiWorkspaceFile {
  name : String
  path : String
  content : String
}

///|
#derive(FromJson, Debug)
struct UiWorkspaceSnapshot {
  root : String
  configured_from : String
  files : Array[UiWorkspaceFile]
  prompt_context : String
}

///|
#derive(FromJson, Debug)
struct UiWorkspaceSnapshotPayload {
  workspace : UiWorkspaceSnapshot
}

///|
#derive(FromJson, Debug)
struct CoworkProposalRef {
  id : String
  title : String
  summary : String
  status : String
  request_text : String
  updated_at : Int32
}

///|
#derive(FromJson, Debug)
struct CoworkRunRef {
  id : String
  job_id : String
  status : String
  summary : String?
  error : String?
  current_step_id : String?
  workspace_dir : String?
}

///|
#derive(FromJson, Debug)
struct CoworkMessage {
  id : String
  role : String
  kind : String
  content : String
  timestamp : Int32
  metadata : Json
}

///|
#derive(FromJson, Debug)
struct CoworkSessionDetail {
  session : CoworkSessionSummary
  messages : Array[CoworkMessage]
  plan_preview : String?
  linked_proposal : CoworkProposalRef?
  linked_run : CoworkRunRef?
}

///|
#derive(Debug)
struct QueuedCoworkDraft {
  id : String
  action : String
  content : String
  quoted_message_id : String?
  quoted_preview : String?
}

///|
#derive(FromJson, Debug)
struct CoworkLocalUpload {
  id : String
  name : String
  media_type : String
  content : String
  source : String
}

///|
#derive(Debug)
struct CoworkContextChip {
  id : String
  label : String
  content : String
}

///|
struct CoworkComposerDraft {
  session_key : String?
  revision : Int32
  content : String
  uploads : Array[CoworkLocalUpload]
  context : Array[CoworkContextChip]
  reply : String?
}

///|
struct CoworkPendingRequest {
  generation : Int32
  session_key : String
  draft_revision : Int32
  consumes_draft : Bool
}

///|
#derive(FromJson, Debug)
struct CoworkSessionsPayload {
  sessions : Array[CoworkSessionSummary]
}

///|
#derive(FromJson, Debug)
struct CoworkSessionPayload {
  session : CoworkSessionDetail
}

///|
#derive(FromJson, Debug)
struct UiMemory {
  id : String
  kind : String
  title : String?
  content : String
  workspace : String?
}

///|
#derive(FromJson, Debug)
struct UiRemoteLink {
  id : String
  kind : String
  title : String
  status : String
  summary : String?
  detail : String?
  metadata : Json
}

///|
#derive(FromJson, Debug)
struct UiHandoff {
  node_id : String
  step_id : String?
  remote : Array[UiRemoteLink]
}

///|
#derive(FromJson, Debug)
struct UiRun {
  id : String
  job_id : String
  status : String
  workspace_dir : String?
  summary : String?
  error : String?
}

///|
#derive(FromJson, Debug)
struct UiSnapshot {
  run : UiRun
  workspace_dir : String?
  current_step_id : String?
  artifacts : Array[UiArtifact]
  memories : Array[UiMemory]
  linked_remote : Array[UiRemoteLink]
  handoffs : Array[UiHandoff]
  nodes : Array[UiNode]
  timeline : Array[UiTimelineEntry]
}

///|
#derive(FromJson, Debug)
struct UiSnapshotPayload {
  snapshot : UiSnapshot
}

///|
#derive(FromJson, Debug)
struct UiEventsPayload {
  timeline : Array[UiTimelineEntry]
}

///|
#derive(Eq, Compare, FromJson, Debug)
enum AcpUiNodeKind {
  Target
  Session
  Run
}

///|
#derive(FromJson, Debug)
struct AcpUiNode {
  id : String
  parent_id : String?
  kind : AcpUiNodeKind
  title : String
  status : String
  summary : String?
  detail : String?
  target_id : String?
  session_id : String?
  run_id : String?
  created_at : Int32?
  updated_at : Int32?
  metadata : Json
}

///|
#derive(FromJson, Debug)
struct AcpUiTimelineEntry {
  id : String
  event_type : String
  title : String
  detail : String
  timestamp : Int32
  target_id : String?
  session_id : String?
  run_id : String?
  status : String?
  data : Json
}

///|
#derive(FromJson, Debug)
struct AcpUiSnapshot {
  targets : Array[Json]
  sessions : Array[Json]
  runs : Array[Json]
  nodes : Array[AcpUiNode]
  timeline : Array[AcpUiTimelineEntry]
}

///|
#derive(FromJson, Debug)
struct AcpUiSnapshotPayload {
  snapshot : AcpUiSnapshot
}

///|
#derive(FromJson, Debug)
struct AcpUiEventsPayload {
  timeline : Array[AcpUiTimelineEntry]
}

///|
struct TimelineGroup {
  id : String
  title : String
  entries : Array[UiTimelineEntry]
}

///|
struct MixedHandoffGroup {
  key : String
  handoffs : Array[UiHandoff]
  remote : Array[UiRemoteLink]
}

///|
struct NodeEventStats {
  event_count : Int32
  max_attempt : Int32
  metric_events : Int32
  artifact_hits : Int32
  memory_hits : Int32
  workspace_hits : Int32
  failed_events : Int32
}

///|
struct Model {
  recovery : RecoveryUiState
  gateway_base : String
  gateway_token_draft : String
  gateway_token_notice : String?
  artifact_download_generation : Int32
  artifact_download_pending : String?
  artifact_download_notice : String?
  command_live_generation : Int32
  command_live_view : CommandLiveView?
  route : Route
  selected_mixed_handoff_key : String?
  runs : Array[RunSummary]
  runs_loading : Bool
  runs_error : String?
  selected_run_id : String?
  runs_status_filter : String?
  runs_query : String
  runs_sort : RunSort
  runs_page : Int32
  snapshot : UiSnapshot?
  timeline : Array[UiTimelineEntry]
  fresh_node_ids : Array[String]
  fresh_timeline_ids : Array[String]
  collapsed_node_ids : Array[String]
  expanded_node_ids : Array[String]
  focused_node_id : String?
  timeline_scope_node_id : String?
  timeline_scope_branch_only : Bool
  detail_loading : Bool
  detail_error : String?
  artifact_request_generation : Int32
  artifact_pending_id : String?
  artifact_modal_loading : Bool
  artifact_modal_error : String?
  artifact_modal : LoadedArtifact?
  artifact_editor_draft : String
  artifact_drafts : Map[String, HumanRevisionDraft]
  right_panel : RightPanel
  cowork_panel : CoworkPanel
  canvas_zoom : Int32
  canvas_fullscreen : Bool
  cowork_sessions : Array[CoworkSessionSummary]
  cowork_sessions_loading : Bool
  cowork_sessions_error : String?
  selected_cowork_session_key : String?
  cowork_detail : CoworkSessionDetail?
  cowork_detail_loading : Bool
  cowork_detail_error : String?
  cowork_linked_snapshot : UiSnapshot?
  cowork_linked_snapshot_loading : Bool
  cowork_linked_snapshot_error : String?
  cowork_workspace_snapshot : UiWorkspaceSnapshot?
  cowork_workspace_loading : Bool
  cowork_workspace_error : String?
  cowork_composer : String
  cowork_title_override : String
  cowork_model_override : String
  cowork_provider_override : String
  cowork_cwd_override : String
  cowork_session_query : String
  cowork_pinned_session_keys : Array[String]
  cowork_reply_preview : String?
  cowork_local_uploads : Array[CoworkLocalUpload]
  cowork_context_chips : Array[CoworkContextChip]
  cowork_draft_queue : Array[QueuedCoworkDraft]
  cowork_queue_editing_id : String?
  cowork_queue_editing_content : String
  cowork_queue_paused : Bool
  cowork_input_history : Array[String]
  cowork_input_history_index : Int32?
  cowork_notice : String?
  cowork_action_loading : Bool
  cowork_action_error : String?
  cowork_request_generation : Int32
  cowork_create_pending : Bool
  cowork_draft_revision : Int32
  cowork_detail_generation : Int32
  cowork_saved_drafts : Array[CoworkComposerDraft]
  cowork_pending_requests : Array[CoworkPendingRequest]
  acp_snapshot : AcpUiSnapshot?
  acp_timeline : Array[AcpUiTimelineEntry]
  acp_loading : Bool
  acp_error : String?
  selected_acp_node_id : String?
  fresh_acp_node_ids : Array[String]
  fresh_acp_timeline_ids : Array[String]
  expanded_acp_output_ids : Array[String]
  acp_run_message : String
  acp_action_notice : String?
}

///|
enum Msg {
  SetRecoveryField(String, String)
  InspectRecovery
  RecoveryRead(Int32, String)
  ClearRecovery
  SetGatewayTokenDraft(String)
  ApplyGatewayToken
  ClearGatewayToken
  DownloadArtifact(String)
  DownloadCommandOutput(String)
  TailCommandOutput(String)
  PollCommandLive(Int32)
  CommandLiveRead(Int32, String, String)
  PauseCommandLive
  ResumeCommandLive
  ReloadCommandLive
  CloseCommandLive
  CancelArtifactDownload
  ArtifactDownloadFinished(Int32, Result[String, String])
  LoadRuns
  RunsLoaded(Result[Array[RunSummary], String])
  SelectRun(String)
  LoadRun(String)
  PollRun(String)
  PumpStream(String)
  SnapshotLoaded(String, Result[UiSnapshot, String])
  EventsLoaded(String, Result[Array[UiTimelineEntry], String])
  OpenArtifact(String)
  ArtifactLoaded(String, Int32, Result[LoadedArtifact, String])
  SetArtifactEditorDraft(String)
  SaveHumanRevision
  RebaseHumanRevision
  HumanRevisionSaved(String, Int32, String, Result[UiArtifact, String])
  CloseArtifactModal
  LoadCoworkSessions
  CoworkSessionsLoaded(Result[Array[CoworkSessionSummary], String])
  CreateCoworkSession
  CoworkSessionCreated(Int32, Result[CoworkSessionDetail, String])
  SelectCoworkSession(String)
  LoadCoworkSession(String)
  CoworkSessionLoaded(String, Int32, Result[CoworkSessionDetail, String])
  CoworkLinkedSnapshotLoaded(String, Result[UiSnapshot, String])
  CoworkWorkspaceLoaded(Result[UiWorkspaceSnapshot, String])
  SetCoworkComposer(String)
  SetCoworkTitleOverride(String)
  SetCoworkModelOverride(String)
  SetCoworkProviderOverride(String)
  SetCoworkCwdOverride(String)
  SetCoworkSessionQuery(String)
  TogglePinnedCoworkSession(String)
  SaveCoworkConfig
  OpenCoworkFilePicker
  PollCoworkDroppedFiles
  CoworkFilesPicked(Result[Array[CoworkLocalUpload], String])
  SendCoworkMessage
  StartCoworkPlan
  PreviewCoworkPlan
  PromoteCoworkPlan
  ConfirmCoworkProposal(String)
  ResumeCoworkRun(String)
  QueueCoworkDraft(String)
  RunQueuedCoworkDraft(String)
  RunAllQueuedCoworkDrafts
  RemoveQueuedCoworkDraft(String)
  MoveQueuedCoworkDraftUp(String)
  MoveQueuedCoworkDraftDown(String)
  EditQueuedCoworkDraft(String)
  SetQueuedCoworkDraftContent(String)
  SaveQueuedCoworkDraftEdit
  CancelQueuedCoworkDraftEdit
  ToggleCoworkQueuePaused
  ReuseCoworkMessage(String)
  CopyCoworkMessage(String)
  CoworkCopyFinished(Result[String, String])
  ClearCoworkReply
  RemoveCoworkLocalUpload(String)
  AttachCoworkContext(String, String, String)
  RemoveCoworkContext(String)
  RecallPreviousCoworkInput
  RecallNextCoworkInput
  CoworkActionFinished(
    Int32,
    String,
    Int32,
    Bool,
    Result[CoworkSessionDetail, String],
  )
  SelectCoworkPanel(CoworkPanel)
  StreamDrained(String, Result[(Array[UiTimelineEntry], Bool), String])
  LoadAcp
  PollAcp
  PumpAcpStream
  AcpSnapshotLoaded(Result[AcpUiSnapshot, String])
  AcpEventsLoaded(Result[Array[AcpUiTimelineEntry], String])
  AcpStreamDrained(Result[(Array[AcpUiTimelineEntry], Bool), String])
  SetAcpRunMessage(String)
  AttachAcpTarget(String)
  DetachAcpSession(String)
  ResetAcpSession(String)
  StartAcpRun(String)
  CancelAcpRun(String)
  AcpActionFinished(Result[String, String])
  ExpandActiveBranches
  CollapseCompletedBranches
  ResetTree
  SelectRunsStatus(String?)
  SetRunsQuery(String)
  SelectRunsSort(RunSort)
  SelectRunsPage(Int32)
  SelectMixedHandoff(String?)
  ExportMixedLineage(String)
  ExportMixedCase(String)
  ToggleNode(String)
  FocusBranchPanel(String, RightPanel)
  FocusBranchEvents(String)
  ClearTimelineScope
  FocusNode(String)
  FocusTimeline(String)
  SelectAcpNode(String)
  ToggleAcpOutput(String)
  CopyAcpOutput(String, String)
  AcpCopyFinished(Result[String, String])
  ExportAcpSession(String)
  ExportAcpSessionTimeline(String)
  ExportAcpRun(String)
  AcpExportFinished(Result[String, String])
  MixedExportFinished(Result[String, String])
  SelectPanel(RightPanel)
  CanvasZoomIn
  CanvasZoomOut
  CanvasZoomReset
  ToggleCanvasFullscreen
  UrlChanged(@url.Url)
  UrlRequest(@url.UrlRequest)
}

///|
fn canonical_gateway_base(candidate : String) -> String? {
  let value = candidate.trim(chars=" \t\r\n/").to_owned()
  if value.is_empty() {
    return None
  }
  let parsed = @url.parse(value) catch { _ => return None }
  match parsed.protocol {
    @url.Http | @url.Https => ()
    _ => return None
  }
  if parsed.host.trim().is_empty() ||
    parsed.query is Some(_) ||
    parsed.fragment is Some(_) {
    return None
  }
  let authority = match value.strip_prefix("http://") {
    Some(rest) => rest
    None =>
      match value.strip_prefix("https://") {
        Some(rest) => rest
        None => return None
      }
  }
  let authority = match authority.split_once("/") {
    Some((head, _)) => head
    None => authority
  }
  if authority.contains("@") {
    return None
  }
  Some(value)
}

///|
fn loopback_gateway_host(host : String) -> Bool {
  host == "127.0.0.1" || host == "localhost" || host == "[::1]" || host == "::1"
}

///|
fn explicit_gateway_base_allowed(candidate : String, current : String) -> Bool {
  let candidate_url = @url.parse(candidate) catch { _ => return false }
  let current_url = @url.parse(current) catch { _ => return false }
  let host_allowed = candidate_url.host == current_url.host ||
    (
      loopback_gateway_host(candidate_url.host) &&
      loopback_gateway_host(current_url.host)
    )
  let protocol_allowed = match current_url.protocol {
    @url.Https => candidate_url.protocol == @url.Https
    @url.Http =>
      candidate_url.protocol == @url.Http ||
      candidate_url.protocol == @url.Https
    _ => false
  }
  host_allowed && protocol_allowed
}

///|
fn resolve_gateway_base(
  host_supplied : String,
  explicit_override : String,
  current_origin : String,
) -> String {
  match canonical_gateway_base(host_supplied) {
    Some(value) => return value
    None => ()
  }
  let current = canonical_gateway_base(current_origin)
  match canonical_gateway_base(explicit_override) {
    Some(value) =>
      match current {
        Some(current_value) =>
          if explicit_gateway_base_allowed(value, current_value) {
            return value
          }
        None => ()
      }
    None => ()
  }
  current.unwrap_or("http://127.0.0.1:18123")
}

///|
#cfg(target="js")
extern "js" fn browser_host_gateway_base() -> String =
  #| () => {
  #|   const runtime = globalThis.__MOONCLAW_RUNTIME_CONFIG__;
  #|   const meta =
  #|     typeof document === "undefined"
  #|       ? null
  #|       : document.querySelector('meta[name="moonclaw-gateway-base"]');
  #|   const candidates = [
  #|     globalThis.__MOONCLAW_GATEWAY_BASE__,
  #|     globalThis.__MOONCLAW_RUNTIME_BASE__,
  #|     runtime?.gatewayBase,
  #|     runtime?.gateway_base,
  #|     meta?.content,
  #|   ];
  #|   const selected = candidates.find(
  #|     (candidate) => typeof candidate === "string" && candidate.trim() !== "",
  #|   );
  #|   return selected ?? "";
  #| }

///|
#cfg(target="js")
extern "js" fn browser_explicit_gateway_base() -> String =
  #| () => {
  #|   const search = globalThis.location?.search ?? "";
  #|   const params = new URLSearchParams(search);
  #|   return (
  #|     params.get("moonclaw_gateway_base") ??
  #|     params.get("gateway_base") ??
  #|     ""
  #|   );
  #| }

///|
#cfg(target="js")
extern "js" fn browser_current_origin() -> String =
  #| () => globalThis.location?.origin ?? ""

///|
fn gateway_base_url() -> String {
  resolve_gateway_base(
    browser_host_gateway_base(),
    browser_explicit_gateway_base(),
    browser_current_origin(),
  )
}

///|
fn runs_poll_interval_ms() -> Int32 {
  10000
}

///|
fn acp_poll_interval_ms() -> Int32 {
  5000
}

///|
fn runs_page_size() -> Int32 {
  12
}

///|
fn init_model() -> Model {
  let gateway_base = gateway_base_url()
  configure_gateway_transport(gateway_base)
  {
    gateway_base,
    recovery: recovery_initial(),
    gateway_token_draft: "",
    gateway_token_notice: None,
    artifact_download_generation: 0,
    artifact_download_pending: None,
    artifact_download_notice: None,
    command_live_generation: 0,
    command_live_view: None,
    route: Overview,
    selected_mixed_handoff_key: None,
    runs: [],
    runs_loading: true,
    runs_error: None,
    selected_run_id: None,
    runs_status_filter: None,
    runs_query: "",
    runs_sort: Newest,
    runs_page: 0,
    snapshot: None,
    timeline: [],
    fresh_node_ids: [],
    fresh_timeline_ids: [],
    collapsed_node_ids: [],
    expanded_node_ids: [],
    focused_node_id: None,
    timeline_scope_node_id: None,
    timeline_scope_branch_only: false,
    detail_loading: false,
    detail_error: None,
    artifact_request_generation: 0,
    artifact_pending_id: None,
    artifact_modal_loading: false,
    artifact_modal_error: None,
    artifact_modal: None,
    artifact_editor_draft: "",
    artifact_drafts: Map([]),
    right_panel: Artifacts,
    cowork_panel: CoworkPreview,
    canvas_zoom: 100,
    canvas_fullscreen: false,
    cowork_sessions: [],
    cowork_sessions_loading: false,
    cowork_sessions_error: None,
    selected_cowork_session_key: None,
    cowork_detail: None,
    cowork_detail_loading: false,
    cowork_detail_error: None,
    cowork_linked_snapshot: None,
    cowork_linked_snapshot_loading: false,
    cowork_linked_snapshot_error: None,
    cowork_workspace_snapshot: None,
    cowork_workspace_loading: false,
    cowork_workspace_error: None,
    cowork_composer: "",
    cowork_title_override: "",
    cowork_model_override: "",
    cowork_provider_override: "",
    cowork_cwd_override: "",
    cowork_session_query: "",
    cowork_pinned_session_keys: [],
    cowork_reply_preview: None,
    cowork_local_uploads: [],
    cowork_context_chips: [],
    cowork_draft_queue: [],
    cowork_queue_editing_id: None,
    cowork_queue_editing_content: "",
    cowork_queue_paused: false,
    cowork_input_history: [],
    cowork_input_history_index: None,
    cowork_notice: None,
    cowork_action_loading: false,
    cowork_action_error: None,
    cowork_request_generation: 0,
    cowork_create_pending: false,
    cowork_draft_revision: 0,
    cowork_detail_generation: 0,
    cowork_saved_drafts: [],
    cowork_pending_requests: [],
    acp_snapshot: None,
    acp_timeline: [],
    acp_loading: true,
    acp_error: None,
    selected_acp_node_id: None,
    fresh_acp_node_ids: [],
    fresh_acp_timeline_ids: [],
    expanded_acp_output_ids: [],
    acp_run_message: "",
    acp_action_notice: None,
  }
}
