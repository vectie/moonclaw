///|
// Public task streams expose a stable recovery class, never raw provider
// response bodies, credentials, request identifiers or private diagnostics.
fn task_stream_failure_field(value : Json, key : String) -> Json {
  match value {
    Object(fields) => fields.get(key).unwrap_or(Json::null())
    _ => Json::null()
  }
}

///|
fn task_stream_failure_text(value : Json) -> String {
  match value {
    String(text) => text
    _ => ""
  }
}

///|
fn task_stream_quota_reset(message : String) -> Json {
  let pieces = message.split("reset at ").to_array()
  guard pieces.get(1) is Some(tail) && tail.length() >= 25 else {
    return Json::null()
  }
  let value = tail[:25].to_owned()
  for index in 0..<25 {
    let ch = value[index]
    let valid = match index {
      4 | 7 => ch == '-'
      10 | 19 => ch == ' '
      13 | 16 => ch == ':'
      20 => ch == '+' || ch == '-'
      _ => ch >= '0' && ch <= '9'
    }
    if !valid {
      return Json::null()
    }
  }
  Json(
    value[:10].to_owned() +
    "T" +
    value[11:19].to_owned() +
    value[20:23].to_owned() +
    ":" +
    value[23:25].to_owned(),
  )
}

///|
fn task_stream_failure_projection(error : Json, created : Json) -> Json {
  let fields : Map[String, Json] = {
    "contract": Json(TASK_STREAM_CONTRACT),
    "kind": Json("warning"),
    "state": Json("failed"),
    "created": created,
    "failure_code": Json("agent_failed"),
    "retryable": Json(false),
    "message": Json(
      "The general agent could not complete this turn. Saved evidence and document context are retained.",
    ),
  }
  guard error is Array([String(kind), details]) &&
    ["HttpError", "HttpRetryError"].contains(kind) else {
    return Json::object(fields)
  }
  let status = task_stream_failure_field(details, "code")
  let body = task_stream_failure_text(
    task_stream_failure_field(details, "body"),
  )
  guard body.length() <= 65536 else { return Json::object(fields) }
  let packet = @json.parse(body) catch { _ => Json::null() }
  let provider_error = task_stream_failure_field(packet, "error")
  let provider_code = task_stream_failure_text(
    task_stream_failure_field(provider_error, "code"),
  ).to_lower()
  let provider_message = task_stream_failure_text(
    task_stream_failure_field(provider_error, "message"),
  )
  let normalized = body.to_lower()
  fields["http_status"] = status
  if provider_code.contains("quotaexceeded") ||
    normalized.contains("insufficient_quota") ||
    normalized.contains("quota exhausted") ||
    provider_code.contains("accountoverdue") {
    fields["failure_code"] = Json("provider_quota_exhausted")
    fields["message"] = Json(
      "The model provider account has exhausted its quota. Saved research evidence is retained; wait for the quota reset or configure an available model in MoonGate.",
    )
    fields["resume_after"] = task_stream_quota_reset(provider_message)
  } else if status == 401 || status == 403 {
    fields["failure_code"] = Json("provider_auth_required")
    fields["message"] = Json(
      "The model provider requires account authorization. Configure the account in MoonGate; saved evidence is retained.",
    )
  } else if status == 429 ||
    status == 408 ||
    status == 500 ||
    status == 502 ||
    status == 503 ||
    status == 504 {
    fields["failure_code"] = Json(
      if status == 429 {
        "provider_rate_limited"
      } else {
        "provider_temporarily_unavailable"
      },
    )
    fields["retryable"] = Json(true)
    fields["message"] = Json(
      "The model provider is temporarily unavailable or rate limited. Saved research evidence is retained for a paced retry.",
    )
    fields["retry_after_ms"] = task_stream_failure_field(
      details, "retry_after_ms",
    )
  } else if status == 413 ||
    normalized.contains("context_length_exceeded") ||
    normalized.contains("maximum context") {
    fields["failure_code"] = Json("provider_context_limit")
    fields["message"] = Json(
      "The model request exceeds the provider context limit. Use the saved evidence brief and paged query handles instead of embedding full source packets.",
    )
  } else {
    fields["failure_code"] = Json("provider_request_rejected")
    fields["message"] = Json(
      "The model provider rejected the request. Saved research evidence is retained; inspect the provider configuration before retrying.",
    )
  }
  Json::object(fields)
}
