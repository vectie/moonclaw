///|
fn task_stream_failure_projection(error : Json, created : Json) -> Json {
  let failure = @openai.provider_failure(error)
  guard failure is Object(fields) else { return failure }
  fields["contract"] = Json(TASK_STREAM_CONTRACT)
  fields["kind"] = Json("warning")
  fields["state"] = Json("failed")
  fields["created"] = created
  if error is { "terminal_not_saved": true, .. } {
    fields["durable"] = Json(false)
    fields["message"] = Json(
      "The task failed and its final state could not be saved. Inspect existing evidence before retrying.",
    )
  }
  Json::object(fields)
}
