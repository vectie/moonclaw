///|
// Public task streams expose a stable recovery class, never raw provider
// response bodies, credentials, request identifiers or private diagnostics.
fn failure_field(value : Json, key : String) -> Json {
  match value {
    Object(fields) => fields.get(key).unwrap_or(Json::null())
    _ => Json::null()
  }
}

///|
fn failure_text(value : Json) -> String {
  match value {
    String(text) => text
    _ => ""
  }
}

///|
fn quota_reset(message : String) -> Json {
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
  let number = (start : Int32, end : Int32) => {
    @string.parse_int(value[start:end]) catch {
      _ => -1
    }
  }
  ignore(
    @time.PlainDateTime::of(
      number(0, 4),
      number(5, 7),
      number(8, 10),
      hour=number(11, 13),
      minute=number(14, 16),
      second=number(17, 19),
    ) catch {
      _ => return Json::null()
    },
  )
  if number(21, 23) > 23 || number(23, 25) > 59 {
    return Json::null()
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
/// Classify a saved or live transport error without returning its raw body.
pub fn provider_failure(error : Json) -> Json {
  let fields : Map[String, Json] = {
    "failure_code": Json("agent_failed"),
    "retryable": Json(false),
    "message": Json("The general agent could not complete this turn."),
  }
  guard error is Array([String(kind), details]) &&
    ["HttpError", "HttpRetryError"].contains(kind) else {
    return Json::object(fields)
  }
  let status = failure_field(details, "code")
  let body = failure_text(failure_field(details, "body"))
  guard body.length() <= 65536 else { return Json::object(fields) }
  guard status is Number(n, ..) &&
    n >= 100 &&
    n <= 599 &&
    n.to_int().to_double() == n else {
    return Json::object(fields)
  }
  let packet = @json.parse(body) catch { _ => Json::null() }
  let provider_error = failure_field(packet, "error")
  let class = http_error_class(n.to_int(), body)
  let provider_message = failure_text(failure_field(provider_error, "message"))
  let normalized = body.to_lower()
  fields["http_status"] = status
  if class == "quota_exhausted" {
    fields["failure_code"] = Json("provider_quota_exhausted")
    fields["message"] = Json(
      "The model provider account has exhausted its quota. Wait for the quota reset or configure an available model in MoonGate.",
    )
    fields["resume_after"] = quota_reset(provider_message)
  } else if status == 401 || status == 403 {
    fields["failure_code"] = Json("provider_auth_required")
    fields["message"] = Json(
      "The model provider requires account authorization. Configure the account in MoonGate.",
    )
  } else if transient_class(class) {
    fields["failure_code"] = Json(
      if status == 429 {
        "provider_rate_limited"
      } else {
        "provider_temporarily_unavailable"
      },
    )
    fields["retryable"] = Json(true)
    fields["message"] = Json(
      "The model provider is temporarily unavailable or rate limited.",
    )
    // Typed MoonBit errors can store optional delays as singleton arrays.
    let delay_value = match failure_field(details, "retry_after_ms") {
      [value] => value
      value => value
    }
    if delay_value is Number(delay, ..) &&
      delay >= 0 &&
      delay <= 2147483647 &&
      delay.to_int().to_double() == delay {
      fields["retry_after_ms"] = Json(delay.to_int())
    }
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
      "The model provider rejected the request. Inspect the provider configuration before retrying.",
    )
  }
  Json::object(fields)
}
