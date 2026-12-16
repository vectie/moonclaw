///|
fn mooncode_capability_command_string(
  command : Json,
  key : String,
  default~ : String,
) -> String {
  let payload = mooncode_json_object_field_or_empty(command, "payload")
  mooncode_json_string(
    command,
    key,
    default=mooncode_json_string(payload, key, default~),
  )
}

///|
/// Resolve MoonFlow's book-local projection for one already claimed command.
/// This is a reader inside the existing MoonClaw runtime, not another runtime.
async fn mooncode_runtime_turn_attach_active_capability(
  book_root : String,
  session_id : String,
  command : Json,
) -> Json {
  let scope_id = mooncode_capability_command_string(
    command,
    "capability_scope_id",
    default="",
  )
  if scope_id == "" {
    return command
  }
  let participant_id = mooncode_capability_command_string(
    command,
    "capability_participant_id",
    default=session_id,
  )
  let resolution = @active_capability.resolve(
    book_root, scope_id, participant_id,
  )
  mooncode_json_object_with_field(command, "active_capability", resolution)
}
