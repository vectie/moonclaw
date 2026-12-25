///|
priv struct MoonCodeConversationTurnDraft {
  turn_id : String
  client_turn_id : String
  command_id : String
  mut user : Json
  work_steps : Array[Json]
  mut work_live : Json
  mut gateway : Json
  mut reasoning_text : String
  mut reasoning_needs_break : Bool
  mut assistant : Json
  mut assistant_delta : String
  mut status : String
  mut started_at : String
  mut updated_at : String
  mut usage : Json
}

///|
fn mooncode_session_conversation(
  record : Json,
  commands : Array[Json],
  runtime_receipts : Array[Json],
  events : Array[Json],
  journal_sequence~ : MoonCodeJournalSequence,
) -> Json {
  let turns = mooncode_conversation_turns(commands, runtime_receipts, events)
  let turn_json : Array[Json] = []
  for ordinal, turn in turns {
    if mooncode_conversation_turn_visible(turn) {
      turn_json.push(mooncode_conversation_turn_json(turn, ordinal~))
    }
  }
  {
    "kind": @mooncode_core.conversation_kind(),
    "protocol": mooncode_protocol_version(),
    "contract_id": @mooncode_core.conversation_contract_id(),
    "session_id": mooncode_json_string(record, "session_id", default=""),
    "workspace_id": mooncode_conversation_workspace_field(
      commands,
      "workspace_id",
      fallback="",
    ),
    "workspace_name": mooncode_conversation_workspace_field(
      commands,
      "workspace_name",
      fallback="",
    ),
    "turn_count": turn_json.length(),
    "revision": journal_sequence.text(),
    "last_sequence": journal_sequence.text(),
    "source_event_count": events.length(),
    "turns": Json::array(turn_json),
    "ownership_contract": @mooncode_core.conversation_ownership_contract_json(),
    "owner": {
      "projection": "moonclaw",
      "runtime": "moonclaw",
      "ui": "moondesk",
    },
  }
}

///|
/// Usage is projected from once-journaled response observations. Receipts and
/// compacted historical plans cannot overwrite or duplicate those measurements.
fn mooncode_conversation_observed_usage(current : Json, metrics : Json) -> Json {
  if !mooncode_json_bool(metrics, "usage_observed", default=false) {
    return current
  }
  let input = mooncode_json_int(metrics, "prompt_tokens", default=-1)
  let output = mooncode_json_int(metrics, "completion_tokens", default=-1)
  let cached = mooncode_json_int(metrics, "cache_read_tokens", default=-1)
  let prior_input = mooncode_json_int(current, "input_tokens", default=0)
  let prior_output = mooncode_json_int(current, "output_tokens", default=0)
  let prior_cached = mooncode_json_int(
    current,
    "cached_input_tokens",
    default=0,
  )
  if input < 0 ||
    output < 0 ||
    cached < 0 ||
    cached > input ||
    input > 1_000_000_000 - prior_input ||
    output > 1_000_000_000 - prior_output ||
    cached > 1_000_000_000 - prior_cached {
    return current
  }
  {
    "contract": "mooncode.turn_usage.v1",
    "measured": true,
    "response_count": mooncode_json_int(current, "response_count", default=0) +
    1,
    "input_tokens": prior_input + input,
    "output_tokens": prior_output + output,
    "cached_input_tokens": prior_cached + cached,
  }
}

///|
fn mooncode_conversation_turns(
  commands : Array[Json],
  runtime_receipts : Array[Json],
  events : Array[Json],
) -> Array[MoonCodeConversationTurnDraft] {
  let turns : Array[MoonCodeConversationTurnDraft] = []
  let indices : Map[String, Int32] = Map([])
  for command_entry in commands {
    mooncode_conversation_apply_command(turns, indices, command_entry)
  }
  for event in events {
    mooncode_conversation_apply_event(turns, indices, event)
  }
  for receipt in runtime_receipts {
    mooncode_conversation_apply_receipt(turns, indices, receipt)
  }
  turns
}

///|
fn mooncode_conversation_apply_command(
  turns : Array[MoonCodeConversationTurnDraft],
  indices : Map[String, Int32],
  command_entry : Json,
) -> Unit {
  let command = mooncode_conversation_command_body(command_entry)
  let packet = mooncode_json_object_field_or_empty(command, "packet")
  let action = mooncode_conversation_command_action(command, packet)
  if action == "steer" ||
    action == "cancel" ||
    action == "note" ||
    action == "approve_tool" ||
    action == "reject_tool" {
    return
  }
  let command_id = mooncode_conversation_command_id(command_entry, command)
  if command_id == "" {
    return
  }
  let index = indices.get_or_default(command_id, -1)
  let created_at = mooncode_conversation_command_created_at(
    command_entry, command,
  )
  let target = if index >= 0 {
    index
  } else {
    turns.push(
      mooncode_conversation_turn_draft(
        turn_id=command_id,
        client_turn_id=mooncode_conversation_command_client_turn_id(
          command, command_id,
        ),
        command_id~,
        created_at~,
      ),
    )
    turns.length() - 1
  }
  indices[command_id] = target
  let turn = turns[target]
  turn.user = mooncode_conversation_user_message(command_entry, command)
  turn.status = "queued"
  turn.work_live = Json::object({})
  turn.started_at = mooncode_conversation_first_text(
    turn.started_at,
    created_at,
  )
  turn.updated_at = mooncode_conversation_latest_timestamp(
    turn.updated_at,
    created_at,
  )
  turns[target] = turn
}

///|
fn mooncode_conversation_apply_event(
  turns : Array[MoonCodeConversationTurnDraft],
  indices : Map[String, Int32],
  event : Json,
) -> Unit {
  if mooncode_conversation_event_is_service_lifecycle(event) {
    return
  }
  let command_id = mooncode_json_string(event, "command_id", default="")
  if command_id == "" {
    return
  }
  let index = indices.get_or_default(command_id, -1)
  if index < 0 {
    return
  }
  let turn = turns[index]
  if event is { "kind": "runtime.gateway_progress", "gateway": gateway, .. } {
    if turn.status == "queued" {
      turn.status = "running"
    }
    turn.gateway = if gateway is { "phase": "finished", .. } {
      Json::null()
    } else {
      gateway
    }
    turn.updated_at = mooncode_json_string(
      event,
      "created_at",
      default=turn.updated_at,
    )
    return
  }
  turn.usage = mooncode_conversation_observed_usage(
    turn.usage,
    mooncode_json_object_field_or_empty(event, "planner_metrics"),
  )
  let created_at = mooncode_json_string(event, "created_at", default="")
  if mooncode_json_string(event, "kind", default="") ==
    mooncode_runtime_continuation_kind() &&
    mooncode_json_string(event, "state", default="") == "planner-replan-paused" &&
    mooncode_json_bool(event, "finish_rejected", default=false) {
    turn.assistant = Json::object({})
    turn.assistant_delta = ""
    turn.status = "running"
  } else if mooncode_conversation_event_is_assistant_delta(event) {
    let content = mooncode_conversation_event_content(event)
    if content != "" {
      turn.assistant_delta = turn.assistant_delta + content
      turn.status = mooncode_conversation_merge_status(turn.status, "running")
      turn.work_live = Json::object({})
    }
  } else if mooncode_conversation_event_is_assistant_final(event) {
    let content = mooncode_conversation_event_assistant_content(event)
    if content != "" {
      turn.assistant = mooncode_conversation_assistant_message(
        event,
        content,
        client_turn_id=turn.client_turn_id,
        fallback_created_at=turn.updated_at,
      )
      turn.assistant_delta = ""
      turn.status = "done"
      turn.work_live = Json::object({})
      mooncode_conversation_settle_work_steps(turn, "done")
    }
  } else if mooncode_conversation_event_is_visible_progress(event) {
    mooncode_conversation_apply_work_event(turn, event)
  } else if mooncode_conversation_event_is_terminal(event) {
    if mooncode_conversation_message_content(turn.assistant) == "" &&
      turn.assistant_delta.trim().to_owned() != "" {
      turn.assistant = mooncode_conversation_assistant_message(
        event,
        turn.assistant_delta.trim().to_owned(),
        client_turn_id=turn.client_turn_id,
      )
      turn.assistant_delta = ""
    }
    if mooncode_conversation_message_content(turn.assistant) == "" &&
      mooncode_json_string(event, "status", default="") == "failed" {
      turn.assistant = mooncode_conversation_assistant_message(
        event,
        "MoonCode could not complete this request. Review the failed work details and try again.",
        client_turn_id=turn.client_turn_id,
      )
    }
    turn.work_live = Json::object({})
    let terminal_status = mooncode_json_string(event, "status", default="done")
    mooncode_conversation_settle_work_steps(turn, terminal_status)
    turn.status = mooncode_conversation_merge_status(
      turn.status,
      terminal_status,
    )
  }
  turn.updated_at = mooncode_conversation_latest_timestamp(
    turn.updated_at,
    created_at,
  )
  turns[index] = turn
}

///|
fn mooncode_conversation_settle_work_steps(
  turn : MoonCodeConversationTurnDraft,
  terminal_status : String,
) -> Unit {
  let settled = if terminal_status == "failed" {
    "failed"
  } else if terminal_status == "cancelled" {
    "cancelled"
  } else {
    "done"
  }
  for index in 0..<turn.work_steps.length() {
    let step = turn.work_steps[index]
    let status = mooncode_json_string(step, "status", default="")
    if status == "running" || status == "queued" {
      turn.work_steps[index] = mooncode_json_object_with_field(
        step,
        "status",
        Json(settled),
      )
    }
  }
}

///|
fn mooncode_conversation_apply_receipt(
  turns : Array[MoonCodeConversationTurnDraft],
  indices : Map[String, Int32],
  receipt : Json,
) -> Unit {
  let command_id = mooncode_json_string(receipt, "command_id", default="")
  let index = indices.get_or_default(command_id, -1)
  if index < 0 {
    return
  }
  let status = mooncode_json_string(receipt, "status", default="")
  // Receipts replay after events. Claims and other nonterminal receipts must
  // not overwrite newer progress, assistant text, or terminal event outcomes.
  if !mooncode_runtime_receipt_status_delivered(status) &&
    !@mooncode_core.runtime_receipt_status_is_delivered(status) &&
    status != @mooncode_core.runtime_receipt_status_failed() {
    return
  }
  let turn = turns[index]
  if mooncode_conversation_message_content(turn.assistant) == "" {
    let answer = mooncode_conversation_receipt_answer(receipt)
    if answer != "" {
      turn.assistant = mooncode_conversation_assistant_message(
        receipt,
        answer,
        client_turn_id=turn.client_turn_id,
      )
      turn.assistant_delta = ""
    }
  }
  let failed = status == "runtime-failed" ||
    status == @mooncode_core.runtime_receipt_status_failed()
  turn.status = if failed {
    "failed"
  } else if status == "runtime-cancelled" {
    "cancelled"
  } else {
    "done"
  }
  if failed && mooncode_conversation_message_content(turn.assistant) == "" {
    turn.assistant = mooncode_conversation_assistant_message(
      receipt,
      "MoonCode could not complete this request. Review the failed work details and try again.",
      client_turn_id=turn.client_turn_id,
    )
  }
  turn.work_live = Json::object({})
  turn.updated_at = mooncode_conversation_latest_timestamp(
    turn.updated_at,
    mooncode_json_string(receipt, "completed_at", default=""),
  )
  turns[index] = turn
}

///|
fn mooncode_conversation_turn_draft(
  turn_id~ : String,
  client_turn_id~ : String,
  command_id~ : String,
  created_at~ : String,
) -> MoonCodeConversationTurnDraft {
  {
    turn_id,
    client_turn_id,
    command_id,
    user: Json::object({}),
    work_steps: [],
    work_live: Json::object({}),
    gateway: Json::null(),
    reasoning_text: "",
    reasoning_needs_break: false,
    assistant: Json::object({}),
    assistant_delta: "",
    status: "queued",
    started_at: created_at,
    updated_at: created_at,
    usage: Json::object({}),
  }
}

///|
fn mooncode_conversation_turn_visible(
  turn : MoonCodeConversationTurnDraft,
) -> Bool {
  mooncode_conversation_message_content(turn.user) != "" ||
  mooncode_conversation_message_content(turn.assistant) != "" ||
  turn.assistant_delta.trim().to_owned() != "" ||
  turn.work_steps.length() > 0 ||
  turn.work_live.stringify() != "{}"
}

///|
fn mooncode_conversation_turn_json(
  turn : MoonCodeConversationTurnDraft,
  ordinal~ : Int32,
) -> Json {
  let assistant = if mooncode_conversation_message_content(turn.assistant) != "" {
    turn.assistant
  } else if turn.assistant_delta.trim().to_owned() != "" {
    {
      "role": "assistant",
      "item_id": mooncode_conversation_slot_id(turn.command_id, "assistant"),
      "content": turn.assistant_delta.trim().to_owned(),
      "status": "running",
      "command_id": turn.command_id,
      "client_turn_id": turn.client_turn_id,
    }
  } else {
    Json::object({})
  }
  let result : Json = {
    "kind": @mooncode_core.conversation_turn_kind(),
    "turn_id": turn.turn_id,
    "client_turn_id": turn.client_turn_id,
    "command_id": turn.command_id,
    "ordinal": ordinal,
    "owner": {
      "turn_id": turn.turn_id,
      "client_turn_id": turn.client_turn_id,
      "command_id": turn.command_id,
    },
    "status": mooncode_conversation_final_status(turn, assistant),
    "started_at": turn.started_at,
    "updated_at": turn.updated_at,
    "user": turn.user,
    "work": mooncode_conversation_work_json(turn, assistant),
    "assistant": assistant,
    "usage": turn.usage,
  }
  if turn.gateway is Object(_) && result is Object(obj) {
    obj["gateway"] = turn.gateway
  }
  result
}

///|
fn mooncode_conversation_command_body(command_entry : Json) -> Json {
  let command = mooncode_json_object_field_or_empty(command_entry, "command")
  if command.stringify() == "{}" {
    command_entry
  } else {
    command
  }
}

///|
fn mooncode_conversation_command_id(
  command_entry : Json,
  command : Json,
) -> String {
  let direct = mooncode_json_string(command_entry, "command_id", default="")
  if direct != "" {
    return direct
  }
  let packet = mooncode_json_object_field_or_empty(command, "packet")
  let packet_id = mooncode_json_string(packet, "command_id", default="")
  if packet_id != "" {
    return packet_id
  }
  mooncode_json_string(command, "command_id", default="")
}

///|
fn mooncode_conversation_command_client_turn_id(
  command : Json,
  command_id : String,
) -> String {
  let packet = mooncode_json_object_field_or_empty(command, "packet")
  let client_turn_id = mooncode_json_string(
    packet,
    "client_turn_id",
    default="",
  )
  if client_turn_id != "" {
    return client_turn_id
  }
  let direct = mooncode_json_string(command, "client_turn_id", default="")
  if direct != "" {
    direct
  } else {
    command_id
  }
}

///|
fn mooncode_conversation_command_created_at(
  command_entry : Json,
  command : Json,
) -> String {
  let entry_created = mooncode_json_string(
    command_entry,
    "created_at",
    default="",
  )
  if entry_created != "" {
    return entry_created
  }
  let packet = mooncode_json_object_field_or_empty(command, "packet")
  let packet_created = mooncode_json_string(packet, "created_at", default="")
  if packet_created != "" {
    packet_created
  } else {
    mooncode_json_string(command, "created_at", default="")
  }
}

///|
fn mooncode_conversation_user_message(
  command_entry : Json,
  command : Json,
) -> Json {
  let packet = mooncode_json_object_field_or_empty(command, "packet")
  let command_id = mooncode_conversation_command_id(command_entry, command)
  let client_turn_id = mooncode_conversation_command_client_turn_id(
    command, command_id,
  )
  let content = mooncode_conversation_command_message(command, packet)
  let content_parts = mooncode_conversation_public_content_parts(command)
  if content == "" && content_parts.is_empty() {
    return Json::object({})
  }
  let message : Json = {
    "role": "user",
    "item_id": mooncode_conversation_slot_id(command_id, "user"),
    "content": content,
    "status": "done",
    "event_id": "",
    "created_at": mooncode_conversation_command_created_at(
      command_entry, command,
    ),
    "turn_id": command_id,
    "client_turn_id": client_turn_id,
    "command_id": command_id,
    "owner": {
      "turn_id": command_id,
      "client_turn_id": client_turn_id,
      "command_id": command_id,
      "action": mooncode_conversation_command_action(command, packet),
    },
  }
  if content_parts.is_empty() {
    message
  } else {
    mooncode_json_object_with_field(
      message,
      "content_parts",
      Json::array(content_parts),
    )
  }
}

///|
/// Canonical conversation is a bounded projection. Image bytes stay in the
/// durable command journal and are fetched by reference only when displayed.
fn mooncode_conversation_public_content_parts(command : Json) -> Array[Json] {
  let projected : Array[Json] = []
  for index, part in mooncode_json_array_items(command, "content_parts") {
    if mooncode_json_string(part, "type", default="") == "image" {
      projected.push({
        "type": "image",
        "media_type": mooncode_json_string(part, "media_type", default=""),
        "name": mooncode_json_string(part, "name", default=""),
        "image_index": index,
      })
    } else {
      projected.push(part)
    }
  }
  projected
}

///|
fn mooncode_conversation_command_message(
  command : Json,
  packet : Json,
) -> String {
  for
    text in [
      mooncode_json_string(command, "text", default=""),
      mooncode_json_string(packet, "message", default=""),
      mooncode_json_string(
        mooncode_json_object_field_or_empty(command, "payload"),
        "message",
        default="",
      ),
    ] {
    let trimmed = text.trim().to_owned()
    if trimmed != "" {
      return trimmed
    }
  }
  ""
}

///|
fn mooncode_conversation_command_action(
  command : Json,
  packet : Json,
) -> String {
  let action = mooncode_json_string(command, "command", default="")
  if action != "" {
    return action
  }
  mooncode_json_string(packet, "action", default="prompt")
}

///|
fn mooncode_conversation_workspace_field(
  commands : Array[Json],
  key : String,
  fallback~ : String,
) -> String {
  for command_entry in commands {
    let command = mooncode_conversation_command_body(command_entry)
    let packet = mooncode_json_object_field_or_empty(command, "packet")
    let value = mooncode_json_string(packet, key, default="")
    if value != "" {
      return value
    }
    let direct = mooncode_json_string(command, key, default="")
    if direct != "" {
      return direct
    }
  }
  fallback
}

///|
fn mooncode_conversation_assistant_message(
  event : Json,
  content : String,
  client_turn_id~ : String,
  fallback_created_at~ : String = "",
) -> Json {
  let command_id = mooncode_json_string(event, "command_id", default="")
  {
    "role": "assistant",
    "item_id": mooncode_conversation_slot_id(command_id, "assistant"),
    "content": content.trim().to_owned(),
    "status": mooncode_conversation_assistant_status(event),
    "event_id": mooncode_json_string(event, "id", default=""),
    "created_at": mooncode_conversation_first_text(
      mooncode_json_string(event, "created_at", default=""),
      mooncode_conversation_first_text(
        mooncode_json_string(event, "completed_at", default=""),
        fallback_created_at,
      ),
    ),
    "turn_id": command_id,
    "client_turn_id": client_turn_id,
    "command_id": command_id,
    "owner": {
      "turn_id": command_id,
      "client_turn_id": client_turn_id,
      "command_id": command_id,
      "event_kind": mooncode_json_string(event, "kind", default=""),
    },
  }
}

///|
fn mooncode_conversation_assistant_status(event : Json) -> String {
  let status = mooncode_json_string(event, "status", default="done")
  if status == "running" {
    "running"
  } else if status == "failed" {
    "failed"
  } else if status == "cancelled" || status == "runtime-cancelled" {
    "cancelled"
  } else {
    "done"
  }
}

///|
fn mooncode_conversation_work_step(event : Json) -> Json {
  let command_id = mooncode_json_string(event, "command_id", default="")
  let step_id = mooncode_conversation_work_step_id(event)
  let metadata = mooncode_json_object_field_or_empty(
    mooncode_tool_result_value(event),
    "metadata",
  )
  let source_kind = mooncode_json_string(
    event,
    "kind",
    default="runtime_update",
  )
  {
    "item_id": step_id,
    "event_id": mooncode_json_string(event, "id", default=""),
    "lane": mooncode_json_string(event, "lane", default="runtime"),
    "kind": mooncode_conversation_work_step_kind(event),
    "source_kind": source_kind,
    "title": mooncode_conversation_progress_title(event),
    "summary": mooncode_conversation_progress_detail(event),
    "status": if source_kind == "runtime.planner_selected" ||
      source_kind == "runtime.planner_failed" {
      "done"
    } else {
      mooncode_json_string(event, "status", default="running")
    },
    "tool": mooncode_json_string(event, "tool", default=""),
    "planner_step": mooncode_json_int(event, "planner_step", default=0),
    "path": mooncode_json_string(event, "path", default=""),
    "changed_paths": mooncode_json_array_string_items(event, "changed_paths"),
    "recalls": mooncode_json_string(metadata, "evidence_ref", default=""),
    "inputs": mooncode_json_array_items(metadata, "verification_inputs").map(input => {
      (
        {
          "path": mooncode_json_string(input, "path", default=""),
          "fingerprint": mooncode_json_string(input, "fingerprint", default=""),
        } : Json)
    }),
    "evidence": mooncode_conversation_work_evidence(event),
    "created_at": mooncode_json_string(event, "created_at", default=""),
    "command_id": command_id,
  }
}

///|
fn mooncode_conversation_sandbox_string_array(
  items : Array[Json],
  relative_paths~ : Bool = false,
) -> Array[String] {
  let output : Array[String] = []
  guard items.length() <= 256 else { return output }
  for item in items {
    guard item is String(text) &&
      text.length() <= 4_096 &&
      (!relative_paths || moondesk_promotion_safe_relative_path(text)) else {
      return []
    }
    output.push(text)
  }
  output
}

///|
fn mooncode_conversation_sandbox_entry(value : Json) -> Json {
  let relative_path = mooncode_json_string(value, "relative_path", default="")
  let fingerprint = mooncode_json_string(value, "fingerprint", default="")
  let kind = mooncode_json_string(value, "kind", default="")
  guard moondesk_promotion_safe_relative_path(relative_path) &&
    (fingerprint == "" || moondesk_promotion_safe_digest(fingerprint)) &&
    (
      kind == "RegularFile" ||
      kind == "DirectoryEntry" ||
      kind == "SymbolicLink"
    ) else {
    return Json::object({})
  }
  {
    "relative_path": relative_path,
    "kind": kind,
    "size_bytes": mooncode_json_int(value, "size_bytes", default=0),
    "fingerprint": fingerprint,
  }
}

///|
fn mooncode_conversation_sandbox_changes(items : Array[Json]) -> Array[Json] {
  let output : Array[Json] = []
  guard items.length() <= 256 else { return output }
  for item in items {
    let relative_path = mooncode_json_string(item, "relative_path", default="")
    let change = mooncode_json_string(item, "change", default="")
    guard moondesk_promotion_safe_relative_path(relative_path) &&
      (change == "Added" || change == "Modified" || change == "Removed") else {
      return []
    }
    let before = mooncode_json_object_field_or_empty(item, "before")
    let after = mooncode_json_object_field_or_empty(item, "after")
    output.push({
      "relative_path": relative_path,
      "change": change,
      "before": if before is Object(fields) && !fields.is_empty() {
        mooncode_conversation_sandbox_entry(before)
      } else {
        Json::null()
      },
      "after": if after is Object(fields) && !fields.is_empty() {
        mooncode_conversation_sandbox_entry(after)
      } else {
        Json::null()
      },
    })
  }
  output
}

///|
fn mooncode_conversation_sandbox_evidence(metadata : Json) -> Json {
  let source = mooncode_json_object_field_or_empty(metadata, "sandbox_evidence")
  guard source is Object(fields) && !fields.is_empty() else {
    return Json::object({})
  }
  let approval_digest = mooncode_json_string(
    source,
    "approval_digest",
    default="",
  )
  let approval_plan_digest = mooncode_json_string(
    source,
    "approval_plan_digest",
    default=mooncode_json_string(metadata, "approval_plan_digest", default=""),
  )
  let profile_digest = mooncode_json_string(
    source,
    "profile_digest",
    default="",
  )
  let command_digest = mooncode_json_string(
    source,
    "command_digest",
    default="",
  )
  guard moondesk_promotion_safe_digest(approval_digest) &&
    moondesk_promotion_safe_digest(approval_plan_digest) &&
    moondesk_promotion_safe_digest(profile_digest) &&
    moondesk_promotion_safe_digest(command_digest) else {
    return Json::object({})
  }
  let policy = mooncode_json_object_field_or_empty(source, "requested_policy")
  let limits = mooncode_json_object_field_or_empty(policy, "limits")
  let backend = mooncode_json_string(source, "backend", default="")
  let enforcement = mooncode_json_string(source, "enforcement", default="")
  let network = mooncode_json_string(policy, "network", default="")
  guard (
      backend == "LocalOs" || backend == "MicroVm" || backend == "Unavailable"
    ) &&
    (
      enforcement == "Enforced" ||
      enforcement == "Degraded" ||
      enforcement == "Refused"
    ) &&
    (network == "Deny" || network == "AllowList" || network == "Unrestricted") else {
    return Json::object({})
  }
  let retention_id = mooncode_json_string(source, "retention_id", default="")
  guard retention_id == "" ||
    (
      retention_id.length() <= 128 &&
      retention_id.all(character => {
        character.is_ascii_alphabetic() ||
        character.is_ascii_digit() ||
        character == '-' ||
        character == '_'
      })
    ) else {
    return Json::object({})
  }
  {
    "approval_digest": approval_digest,
    "approval_plan_digest": approval_plan_digest,
    "backend": backend,
    "enforcement": enforcement,
    "cleanup_verified": mooncode_json_bool(
      source,
      "cleanup_verified",
      default=false,
    ),
    "profile_digest": profile_digest,
    "command_digest": command_digest,
    "network": network,
    "limits": {
      "wall_clock_ms": mooncode_json_int(limits, "wall_clock_ms", default=0),
      "cpu_seconds": mooncode_json_int(limits, "cpu_seconds", default=0),
      "memory_mib": mooncode_json_int(limits, "memory_mib", default=0),
      "disk_mib": mooncode_json_int(limits, "disk_mib", default=0),
      "processes": mooncode_json_int(limits, "processes", default=0),
      "output_bytes": mooncode_json_int(limits, "output_bytes", default=0),
    },
    "unverified_limits": mooncode_conversation_sandbox_string_array(
      mooncode_json_array_items(source, "unverified_limits"),
    ),
    "changed_paths": mooncode_conversation_sandbox_string_array(
      mooncode_json_array_items(source, "changed_paths"),
      relative_paths=true,
    ),
    "changes": mooncode_conversation_sandbox_changes(
      mooncode_json_array_items(source, "changes"),
    ),
    "artifacts": mooncode_conversation_sandbox_string_array(
      mooncode_json_array_items(source, "artifacts"),
      relative_paths=true,
    ),
    "retention_id": retention_id,
  }
}

///|
fn mooncode_conversation_work_evidence(event : Json) -> Json {
  let lane = mooncode_json_string(event, "lane", default="")
  let kind = mooncode_conversation_work_step_kind(event)
  if kind != "edit" &&
    kind != "test" &&
    kind != "artifact" &&
    kind != "tool" &&
    kind != "context" &&
    kind != "skill" &&
    kind != "approval" {
    return Json::object({})
  }
  let evidence_kind = if kind == "context" { "tool" } else { kind }
  let tool_result = mooncode_json_object_field_or_empty(event, "tool_result")
  let metadata = mooncode_json_object_field_or_empty(tool_result, "metadata")
  if kind == "skill" {
    let name = mooncode_json_string(metadata, "name", default="")
    let resource = mooncode_json_string(metadata, "path", default="")
    let digest = mooncode_json_string(
      metadata,
      "content_sha256_base64",
      default="",
    )
    let loaded = mooncode_json_bool(tool_result, "ok", default=false)
    return {
      "kind": "skill",
      "state": mooncode_conversation_evidence_state(event, kind, lane),
      "path": if name == "" {
        "Installed skill"
      } else {
        name + "/" + resource
      },
      "diff": "",
      "command": "",
      "output": if !loaded {
        "Installed skill could not be loaded"
      } else if digest == "" {
        "Loaded from the installed skill catalog"
      } else {
        "Loaded from the installed skill catalog · SHA-256 (base64): " + digest
      },
      "exit_code": -1,
      "truncated": false,
      "approval_id": "",
      "target_command_id": "",
      "tool_call_id": mooncode_json_string(event, "tool_call_id", default=""),
      "arguments": "",
      "sandbox_evidence": Json::object({}),
    }
  }
  let tool_name = mooncode_json_string(event, "tool", default="")
  let path = mooncode_conversation_first_text(
    mooncode_json_string(event, "path", default=""),
    mooncode_conversation_first_text(
      mooncode_json_string(metadata, "path", default=""),
      mooncode_conversation_first_text(
        mooncode_json_string(metadata, "query", default=""),
        mooncode_conversation_first_text(
          mooncode_json_string(metadata, "pattern", default=""),
          mooncode_json_string(metadata, "url", default=""),
        ),
      ),
    ),
  )
  let diff = mooncode_conversation_first_text(
    mooncode_json_string(event, "diff", default=""),
    mooncode_json_string(metadata, "diff", default=""),
  )
  let raw_output = mooncode_conversation_first_text(
    mooncode_json_string(tool_result, "output", default=""),
    mooncode_json_string(event, "output", default=""),
  )
  let output = if raw_output != "" {
    raw_output
  } else if mooncode_json_bool(tool_result, "is_error", default=false) ||
    mooncode_json_string(event, "status", default="") == "failed" {
    mooncode_conversation_first_text(
      mooncode_json_string(tool_result, "message", default=""),
      mooncode_json_string(event, "detail", default=""),
    )
  } else {
    ""
  }
  let command = mooncode_conversation_first_text(
    mooncode_json_string(metadata, "cmd", default=""),
    mooncode_json_string(event, "command", default=""),
  )
  {
    "kind": evidence_kind,
    "tool": tool_name,
    "state": mooncode_conversation_evidence_state(event, evidence_kind, lane),
    "path": path,
    "diff": diff,
    "command": command,
    "output": output,
    "exit_code": mooncode_json_int(
      metadata,
      "status",
      default=mooncode_json_int(event, "exit_code", default=-1),
    ),
    "truncated": mooncode_json_bool(
      metadata,
      "truncated",
      default=mooncode_json_bool(event, "truncated", default=false),
    ),
    "approval_id": mooncode_json_string(event, "approval_id", default=""),
    "target_command_id": mooncode_json_string(
      event,
      "target_command_id",
      default="",
    ),
    "tool_call_id": mooncode_json_string(event, "tool_call_id", default=""),
    "arguments": mooncode_json_object_field_or_empty(event, "arguments").stringify(
      indent=2,
    ),
    "sandbox_evidence": mooncode_conversation_sandbox_evidence(metadata),
  }
}

///|
fn mooncode_conversation_evidence_state(
  event : Json,
  kind : String,
  lane : String,
) -> String {
  let status = mooncode_json_string(event, "status", default="running")
  let tool = mooncode_json_string(event, "tool", default="")
  let source_kind = mooncode_json_string(event, "kind", default="")
  if kind == "approval" {
    mooncode_json_string(event, "state", default="pending")
  } else if status == "failed" {
    "failed"
  } else if status == "cancelled" {
    "cancelled"
  } else if status == "running" {
    "pending"
  } else if kind == "edit" || lane == "diff" {
    if source_kind == "runtime.patch_reverted" || tool == "revert_patch" {
      "reverted"
    } else {
      "applied"
    }
  } else if kind == "test" || lane == "test" {
    "passed"
  } else {
    "recorded"
  }
}

///|
fn mooncode_conversation_apply_work_event(
  turn : MoonCodeConversationTurnDraft,
  event : Json,
) -> Unit {
  let kind = mooncode_json_string(event, "kind", default="")
  if kind == "runtime.planner_started" {
    if turn.reasoning_text != "" {
      turn.reasoning_needs_break = true
    }
    turn.work_live = {
      "item_id": mooncode_conversation_slot_id(turn.command_id, "work-live"),
      "event_id": mooncode_json_string(event, "id", default=""),
      "kind": "thought",
      "title": "Planning next steps",
      "summary": "Choosing the tools needed for this request.",
      "status": "running",
    }
    turn.status = mooncode_conversation_merge_status(turn.status, "running")
    return
  }
  if kind == "runtime.planner_retrying" {
    let detail = mooncode_json_string(
      event,
      "detail",
      default="Provider unavailable; waiting to retry.",
    )
    turn.work_live = {
      "item_id": mooncode_conversation_slot_id(turn.command_id, "work-live"),
      "event_id": mooncode_json_string(event, "id", default=""),
      "kind": "status",
      "title": "Model temporarily unavailable — retrying",
      "summary": detail,
      "status": "waiting",
    }
    turn.status = mooncode_conversation_merge_status(turn.status, "running")
    return
  }
  if kind == "reasoning_delta" {
    let live_reasoning = mooncode_json_bool(
      event,
      "live_reasoning",
      default=false,
    )
    if live_reasoning {
      let chunk = mooncode_json_string(event, "content", default="")
      if chunk != "" {
        let sep = if turn.reasoning_needs_break && turn.reasoning_text != "" {
          "\n\n"
        } else {
          ""
        }
        turn.reasoning_needs_break = false
        let combined = turn.reasoning_text + sep + chunk
        turn.reasoning_text = if combined.length() > 16000 {
          combined[combined.length() - 16000:].to_owned()
        } else {
          combined
        }
      }
      let trimmed = turn.reasoning_text.trim().to_owned()
      let preview = if trimmed == "" {
        "Thinking through the request."
      } else if trimmed.length() > 260 {
        "…" + trimmed[trimmed.length() - 260:].to_owned()
      } else {
        trimmed
      }
      turn.work_live = {
        "item_id": mooncode_conversation_slot_id(turn.command_id, "work-live"),
        "event_id": mooncode_json_string(event, "id", default=""),
        "kind": "thought",
        "title": "Thinking",
        "summary": preview,
        "reasoning": trimmed,
        "status": "running",
      }
    } else if turn.reasoning_text.trim().to_owned() == "" {
      turn.work_live = {
        "item_id": mooncode_conversation_slot_id(turn.command_id, "work-live"),
        "event_id": mooncode_json_string(event, "id", default=""),
        "kind": "thought",
        "title": "Reviewing the request",
        "summary": "Thinking through the request.",
        "status": "running",
      }
    }
    turn.status = mooncode_conversation_merge_status(turn.status, "running")
    return
  }
  let step = mooncode_conversation_work_step(event)
  let index = mooncode_conversation_work_step_index(turn.work_steps, step)
  if index >= 0 {
    let stable_id = mooncode_json_string(
      turn.work_steps[index],
      "item_id",
      default="",
    )
    turn.work_steps[index] = step
      |> mooncode_json_object_with_field("item_id", Json(stable_id))
  } else {
    turn.work_steps.push(step)
  }
  turn.work_live = Json::object({})
  // A recoverable work-step error is not a terminal outcome of the request.
  // Only terminal events and settlement receipts own that outcome.
  if turn.status == "queued" {
    turn.status = "running"
  }
}

///|
fn mooncode_conversation_work_step_index(
  steps : Array[Json],
  step : Json,
) -> Int32 {
  let item_id = mooncode_json_string(step, "item_id", default="")
  for index, existing in steps {
    if item_id != "" &&
      mooncode_json_string(existing, "item_id", default="") == item_id {
      return index
    }
  }
  -1
}

///|
fn mooncode_conversation_work_step_id(event : Json) -> String {
  let command_id = mooncode_json_string(event, "command_id", default="")
  let kind = mooncode_json_string(event, "kind", default="")
  let approval_id = mooncode_json_string(event, "approval_id", default="")
  if approval_id != "" {
    return "turn:\{command_id}:work:approval:\{approval_id}"
  }
  if kind == "runtime.planner_selected" || kind == "runtime.planner_failed" {
    return "turn:\{command_id}:work:planner"
  }
  let operation_id = mooncode_json_string(event, "operation_id", default="")
  if operation_id != "" {
    return "turn:\{command_id}:work:\{operation_id}"
  }
  let tool_call_id = mooncode_json_string(event, "tool_call_id", default="")
  if tool_call_id != "" {
    return "turn:\{command_id}:work:\{tool_call_id}"
  }
  let event_id = mooncode_json_string(event, "id", default="")
  if event_id != "" {
    return "turn:\{command_id}:work:\{event_id}"
  }
  let kind = mooncode_json_string(event, "kind", default="status")
  let step = mooncode_json_int(event, "planner_step", default=0)
  "turn:\{command_id}:work:\{kind}:\{step}"
}

///|
fn mooncode_conversation_work_step_kind(event : Json) -> String {
  let kind = mooncode_json_string(event, "kind", default="")
  let lane = mooncode_json_string(event, "lane", default="")
  let tool = mooncode_json_string(event, "tool", default="")
  if kind.has_prefix("tool.approval_") {
    "approval"
  } else if kind == "reasoning_message" || kind.has_prefix("runtime.planner_") {
    "thought"
  } else if tool == "read" || tool == "grep" || tool == "glob" {
    "context"
  } else if tool == "web_search" || tool == "web_fetch" {
    "tool"
  } else if tool == "read_skill" {
    "skill"
  } else if lane == "diff" {
    "edit"
  } else if lane == "test" {
    "test"
  } else if lane == "artifact" {
    "artifact"
  } else if tool != "" {
    "tool"
  } else {
    "status"
  }
}

///|
fn mooncode_conversation_slot_id(command_id : String, slot : String) -> String {
  "turn:\{command_id}:\{slot}"
}

///|
fn mooncode_conversation_work_json(
  turn : MoonCodeConversationTurnDraft,
  assistant : Json,
) -> Json {
  let status = mooncode_conversation_work_status(turn, assistant)
  if status == "queued" &&
    turn.work_steps.length() == 0 &&
    turn.work_live.stringify() == "{}" {
    return Json::object({})
  }
  let reasoning = turn.reasoning_text.trim().to_owned()
  let work : Json = {
    "item_id": mooncode_conversation_slot_id(turn.command_id, "work"),
    "status": status,
    "summary": mooncode_conversation_work_summary(turn, status),
    "steps": Json::array(turn.work_steps),
    "graph": mooncode_conversation_work_graph(turn.command_id, turn.work_steps),
    "live": if status == "done" || status == "failed" || status == "cancelled" {
      Json::object({})
    } else {
      turn.work_live
    },
  }
  if reasoning == "" {
    work
  } else {
    mooncode_json_object_with_field(work, "reasoning", Json(reasoning))
  }
}

///|
fn mooncode_conversation_work_status(
  turn : MoonCodeConversationTurnDraft,
  assistant : Json,
) -> String {
  if turn.status == "failed" || turn.status == "cancelled" {
    turn.status
  } else if mooncode_conversation_message_content(assistant) != "" &&
    mooncode_json_string(assistant, "status", default="") == "done" {
    "done"
  } else if turn.status == "queued" {
    "queued"
  } else {
    "running"
  }
}

///|
fn mooncode_conversation_work_summary(
  turn : MoonCodeConversationTurnDraft,
  status : String,
) -> String {
  let live_title = mooncode_json_string(turn.work_live, "title", default="")
  if status == "running" && live_title != "" {
    return live_title
  }
  if status == "queued" {
    return "Request queued"
  }
  if status == "failed" || status == "cancelled" {
    return "Work interrupted"
  }
  if turn.work_steps.length() > 0 {
    let title = mooncode_json_string(
      turn.work_steps[turn.work_steps.length() - 1],
      "title",
      default="",
    )
    if title != "" {
      return title
    }
  }
  if status == "done" {
    "Completed work"
  } else {
    "Working on request"
  }
}

///|
fn mooncode_conversation_event_is_service_lifecycle(event : Json) -> Bool {
  let kind = mooncode_json_string(event, "kind", default="")
  kind == "runtime.service_started" ||
  kind == "runtime.service_finished" ||
  kind == "runtime.service_failed"
}

///|
fn mooncode_conversation_event_is_assistant_delta(event : Json) -> Bool {
  let kind = mooncode_json_string(event, "kind", default="")
  let event_name = mooncode_json_string(event, "event", default="")
  kind == "assistant_delta" || event_name == "assistant_delta"
}

///|
fn mooncode_conversation_event_is_assistant_final(event : Json) -> Bool {
  let kind = mooncode_json_string(event, "kind", default="")
  let event_name = mooncode_json_string(event, "event", default="")
  kind == "finish" || event_name == "finish"
}

///|
fn mooncode_conversation_event_is_terminal(event : Json) -> Bool {
  let kind = mooncode_json_string(event, "kind", default="")
  kind == mooncode_event_runtime_turn_finished() ||
  kind == "runtime.turn_finished" ||
  kind == @moonlib_conversation.cancellation_event_kind() ||
  mooncode_json_string(event, "status", default="") == "failed" ||
  mooncode_json_string(event, "status", default="") == "cancelled"
}

///|
fn mooncode_conversation_event_is_visible_progress(event : Json) -> Bool {
  let kind = mooncode_json_string(event, "kind", default="")
  let event_name = mooncode_json_string(event, "event", default="")
  let lane = mooncode_json_string(event, "lane", default="")
  kind == "runtime.turn_started" ||
  kind == "runtime.planner_started" ||
  kind == "runtime.planner_retrying" ||
  kind == "runtime.planner_selected" ||
  kind == "runtime.planner_failed" ||
  kind == "reasoning_delta" ||
  kind == "reasoning_message" ||
  kind.has_prefix("tool.approval_") ||
  kind == mooncode_event_tool_call() ||
  event_name == mooncode_event_tool_call() ||
  event_name == "tool_result" ||
  kind == mooncode_event_test_result() ||
  kind == mooncode_event_package_built() ||
  lane == "diff" ||
  lane == "artifact" ||
  lane == "test"
}

///|
fn mooncode_conversation_event_content(event : Json) -> String {
  for key in ["content", "detail", "message", "text"] {
    let text = mooncode_json_string(event, key, default="").trim().to_owned()
    if text != "" {
      return text
    }
  }
  ""
}

///|
fn mooncode_conversation_event_assistant_content(event : Json) -> String {
  let tool_result = mooncode_json_object_field_or_empty(event, "tool_result")
  let metadata = mooncode_json_object_field_or_empty(tool_result, "metadata")
  for
    text in [
      mooncode_json_string(metadata, "answer", default=""),
      mooncode_json_string(tool_result, "output", default=""),
      mooncode_json_string(event, "content", default=""),
      mooncode_json_string(event, "detail", default=""),
    ] {
    let trimmed = text.trim().to_owned()
    if trimmed != "" && trimmed != "finished" {
      return trimmed
    }
  }
  ""
}

///|
fn mooncode_conversation_receipt_answer(receipt : Json) -> String {
  let execution = mooncode_json_object_field_or_empty(receipt, "execution")
  for result in mooncode_json_array_items(execution, "tool_results") {
    if mooncode_json_string(result, "tool", default="") == "finish" {
      let result = mooncode_tool_result_value(result)
      let metadata = mooncode_json_object_field_or_empty(result, "metadata")
      for
        text in [
          mooncode_json_string(metadata, "answer", default=""),
          mooncode_json_string(result, "output", default=""),
        ] {
        let trimmed = text.trim().to_owned()
        if trimmed != "" {
          return trimmed
        }
      }
    }
  }
  ""
}

///|
fn mooncode_conversation_progress_title(event : Json) -> String {
  let kind = mooncode_json_string(event, "kind", default="")
  let event_name = mooncode_json_string(event, "event", default="")
  let lane = mooncode_json_string(event, "lane", default="")
  let tool = mooncode_json_string(event, "tool", default="")
  let failed = mooncode_json_string(event, "status", default="") == "failed"
  if kind == "runtime.turn_started" {
    "Starting request"
  } else if kind == "tool.approval_requested" {
    "Approval needed"
  } else if kind == "tool.approval_approved" {
    "Tool approved"
  } else if kind == "tool.approval_rejected" {
    "Tool rejected"
  } else if kind == "runtime.planner_started" {
    "Planning next steps"
  } else if kind == "runtime.planner_selected" {
    "Plan ready"
  } else if kind == "runtime.planner_failed" {
    "Using a local plan"
  } else if kind == "reasoning_delta" || kind == "reasoning_message" {
    "Thinking"
  } else if event_name == mooncode_event_tool_call() ||
    kind == mooncode_event_tool_call() {
    mooncode_conversation_tool_title(lane, tool, started=true, failed~)
  } else if event_name == "tool_result" {
    mooncode_conversation_tool_title(lane, tool, started=false, failed~)
  } else if lane == "test" {
    "Checking result"
  } else if lane == "diff" {
    "Editing files"
  } else if lane == "artifact" {
    "Preparing output"
  } else {
    "Working on request"
  }
}

///|
fn mooncode_conversation_progress_detail(event : Json) -> String {
  let kind = mooncode_json_string(event, "kind", default="")
  let event_name = mooncode_json_string(event, "event", default="")
  let lane = mooncode_json_string(event, "lane", default="")
  let tool = mooncode_json_string(event, "tool", default="")
  let path = mooncode_json_string(event, "path", default="").trim().to_owned()
  let failed = mooncode_json_string(event, "status", default="") == "failed"
  if kind == "runtime.turn_started" {
    "Started working on the request."
  } else if kind == "tool.approval_requested" {
    let tool = mooncode_json_string(event, "tool", default="operation")
    "Review `\{tool}` before MoonClaw continues."
  } else if kind == "tool.approval_approved" {
    "Approved this operation. MoonClaw can continue."
  } else if kind == "tool.approval_rejected" {
    "Rejected this operation. MoonClaw will not execute it."
  } else if kind == "runtime.planner_started" {
    "Choosing the tools needed for this request."
  } else if kind == "runtime.planner_selected" {
    "Selected the next bounded actions."
  } else if kind == "runtime.planner_failed" {
    "The model plan was unavailable, so MoonClaw continued with a bounded local plan."
  } else if kind == "reasoning_delta" || kind == "reasoning_message" {
    "Reviewed the request."
  } else if event_name == mooncode_event_tool_call() ||
    kind == mooncode_event_tool_call() {
    mooncode_conversation_tool_detail(lane, tool, path, started=true, failed~)
  } else if event_name == "tool_result" {
    mooncode_conversation_tool_detail(lane, tool, path, started=false, failed~)
  } else if lane == "test" {
    "Finished checking the result."
  } else if lane == "diff" {
    if path == "" {
      "Updated the relevant files."
    } else {
      "Updated `\{path}`."
    }
  } else if lane == "artifact" {
    "Prepared the requested output."
  } else {
    "Made progress on the request."
  }
}

///|
fn mooncode_conversation_tool_title(
  lane : String,
  tool : String,
  started~ : Bool,
  failed~ : Bool,
) -> String {
  if tool == "web_search" {
    if failed {
      "Web search failed"
    } else if started {
      "Searching web"
    } else {
      "Searched web"
    }
  } else if tool == "web_fetch" {
    if failed {
      "Could not fetch web page"
    } else if started {
      "Reading web page"
    } else {
      "Read web page"
    }
  } else if tool == "glob" {
    if failed {
      "Could not find files"
    } else if started {
      "Searching files"
    } else {
      "Found files"
    }
  } else if tool == "grep" {
    if failed {
      "Code search failed"
    } else if started {
      "Searching code"
    } else {
      "Searched code"
    }
  } else if tool == "read" || tool == "read_skill" {
    if failed {
      "Could not check context"
    } else if started {
      "Checking context"
    } else {
      "Checked context"
    }
  } else if lane == "diff" {
    if started {
      "Editing files"
    } else {
      "Updated files"
    }
  } else if lane == "test" {
    if started {
      "Checking result"
    } else {
      "Checked result"
    }
  } else if lane == "artifact" {
    if started {
      "Preparing output"
    } else {
      "Prepared output"
    }
  } else if tool == "ask_user" {
    if started {
      "Waiting for your answer"
    } else {
      "Asked a clarifying question"
    }
  } else if tool == "shell" || tool == "moon_cmd" {
    if failed {
      "Command failed"
    } else if started {
      "Running command"
    } else {
      "Finished command"
    }
  } else if started {
    "Choosing next action"
  } else {
    "Finished action"
  }
}

///|
fn mooncode_conversation_tool_detail(
  lane : String,
  tool : String,
  path : String,
  started~ : Bool,
  failed~ : Bool,
) -> String {
  if tool == "web_search" {
    if failed {
      "Could not search the web."
    } else if started {
      if path == "" {
        "Searching the web."
      } else {
        "Searching the web for `\{path}`."
      }
    } else if path == "" {
      "Searched the web."
    } else {
      "Searched the web for `\{path}`."
    }
  } else if tool == "web_fetch" {
    if failed {
      if path == "" {
        "Could not fetch the web page."
      } else {
        "Could not fetch `\{path}`."
      }
    } else if started {
      if path == "" {
        "Fetching web page."
      } else {
        "Fetching `\{path}`."
      }
    } else if path == "" {
      "Read web page."
    } else {
      "Read `\{path}`."
    }
  } else if tool == "glob" {
    if failed {
      "Could not search workspace files."
    } else if started {
      if path == "" {
        "Searching workspace files."
      } else {
        "Finding files matching `\{path}`."
      }
    } else if path == "" {
      "Found matching workspace files."
    } else {
      "Found files matching `\{path}`."
    }
  } else if tool == "grep" {
    if failed {
      "Could not search workspace content."
    } else if started {
      if path == "" {
        "Searching workspace content."
      } else {
        "Searching code for `\{path}`."
      }
    } else if path == "" {
      "Searched workspace content."
    } else {
      "Searched code for `\{path}`."
    }
  } else if tool == "read" || tool == "read_skill" {
    if failed {
      if path == "" {
        "Could not read project context."
      } else {
        "Could not read `\{path}`."
      }
    } else if started {
      if path == "" {
        "Reading project context."
      } else {
        "Reading `\{path}`."
      }
    } else if path == "" {
      "Checked project context."
    } else {
      "Read `\{path}`."
    }
  } else if lane == "diff" {
    if started {
      if path == "" {
        "Preparing file changes."
      } else {
        "Preparing changes to `\{path}`."
      }
    } else if path == "" {
      "Updated the relevant files."
    } else {
      "Updated `\{path}`."
    }
  } else if lane == "test" {
    if started {
      "Running the requested check."
    } else {
      "Finished checking the result."
    }
  } else if lane == "artifact" {
    if started {
      "Preparing the requested output."
    } else {
      "Prepared the requested output."
    }
  } else if tool == "ask_user" {
    if started {
      "Waiting for your answer before continuing."
    } else {
      "Recorded your answer."
    }
  } else if failed {
    "This work step failed."
  } else if started {
    "Chose what to do next."
  } else {
    "Finished a work step."
  }
}

///|
fn mooncode_conversation_message_content(value : Json) -> String {
  mooncode_json_string(value, "content", default="").trim().to_owned()
}

///|
fn mooncode_conversation_final_status(
  turn : MoonCodeConversationTurnDraft,
  assistant : Json,
) -> String {
  if turn.status == "failed" || turn.status == "cancelled" {
    turn.status
  } else if mooncode_conversation_message_content(assistant) != "" &&
    mooncode_json_string(assistant, "status", default="") == "done" {
    "done"
  } else {
    turn.status
  }
}

///|
fn mooncode_conversation_merge_status(
  current : String,
  next : String,
) -> String {
  if current == "failed" || next == "failed" {
    "failed"
  } else if current == "cancelled" || next == "cancelled" {
    "cancelled"
  } else if current == "done" || next == "done" {
    "done"
  } else if current == "running" || next == "running" {
    "running"
  } else {
    current
  }
}

///|
fn mooncode_conversation_latest_timestamp(
  current : String,
  next : String,
) -> String {
  if next == "" {
    current
  } else if current == "" || next > current {
    next
  } else {
    current
  }
}

///|
fn mooncode_conversation_first_text(a : String, b : String) -> String {
  if a != "" {
    a
  } else {
    b
  }
}
