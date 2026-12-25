///|
fn Daemon::mooncode_tool_execute(
  self : Daemon,
  session_id~ : StringView,
  r : @httpx.RequestReader,
  w : @httpx.ResponseWriter,
) -> Unit raise {
  ignore(self)
  ignore(session_id)
  ignore(r)
  ignore(w)
  raise json_error(503, "Service Unavailable", {
    "error": {
      "code": -1,
      "message": "direct MoonCode /tool-exec is disabled until it is bound to an approved ExecutionSandbox grant",
      "metadata": {
        "execution_sandbox_required": true,
        "execution_sandbox_configured": false,
        "execution_sandbox_policy": "fail-closed",
      },
    },
  })
}

///|
async fn mooncode_execute_tool_call(
  session_id : String,
  book_root : String,
  body : Json,
  now~ : @clock.Timestamp,
) -> Json {
  mooncode_execute_tool_call_in_runtime(None, session_id, book_root, body, now~)
}

///|
async fn mooncode_execute_tool_call_in_runtime(
  runtime : (Daemon, @async.TaskGroup[Unit])?,
  session_id : String,
  book_root : String,
  body : Json,
  now~ : @clock.Timestamp,
) -> Json {
  let tool = mooncode_json_string(body, "tool", default="")
  let command_id = mooncode_json_string(body, "command_id", default="")
  let arguments = mooncode_json_object_field_or_empty(body, "arguments")
  let scopes = mooncode_task_scope_paths(body)
  let scope_error = match
    mooncode_tool_execution_arguments_error(
      tool,
      mooncode_task_field(body, "arguments"),
    ) {
    Some(error) => Some(error)
    None =>
      mooncode_task_scope_preflight_error(book_root, scopes, tool, arguments)
  }
  let scope_before = match scope_error {
    Some(_) => None
    None => mooncode_task_scope_snapshot(book_root, scopes, tool)
  }
  let scope_error = match scope_before {
    Some({ error, .. }) if error != "" =>
      Some(
        "MoonCode could not enforce task scope before executing `\{tool}`: \{error}",
      )
    _ => scope_error
  }
  let raw_result = try {
    match scope_error {
      Some(message) => mooncode_tool_error_result(tool, message~)
      None =>
        match tool {
          "read" =>
            if mooncode_json_string(arguments, "evidence_ref", default="") != "" {
              mooncode_tool_read_result(book_root, session_id, arguments)
            } else {
              mooncode_tool_read(book_root, arguments)
            }
          "glob" => mooncode_tool_glob(book_root, arguments)
          "grep" => mooncode_tool_grep(book_root, arguments)
          "web_search" => mooncode_tool_web_search(arguments)
          "web_fetch" => mooncode_tool_web_fetch(arguments)
          "ask_user" =>
            mooncode_task_ask_user(
              session_id, book_root, command_id, arguments, now,
            )
          "view_image" => mooncode_tool_view_image(book_root, arguments)
          "read_skill" => mooncode_tool_read_skill(book_root, arguments)
          "mcp_list_tools" | "mcp_call_tool" =>
            mooncode_tool_mcp(book_root, tool, arguments)
          "write" => mooncode_tool_write(book_root, arguments)
          "edit" => mooncode_tool_edit(book_root, arguments)
          "apply_patch" => mooncode_tool_apply_patch(book_root, arguments)
          "revert_patch" => mooncode_tool_revert_patch(book_root, arguments)
          "shell" => mooncode_tool_shell(book_root, arguments)
          "moon_ide" => mooncode_tool_moon_ide(book_root, arguments)
          "moon_cmd" => mooncode_tool_moon_cmd(book_root, arguments)
          "finish" => mooncode_tool_finish(arguments)
          "spawn_workers" =>
            match runtime {
              Some((daemon, group)) =>
                daemon.mooncode_tool_spawn_workers(
                  group, session_id, book_root, command_id, arguments,
                )
              None =>
                mooncode_tool_error_result(
                  tool,
                  message="spawn_workers requires the native Daemon task-group runtime path",
                )
            }
          "wait_workers" =>
            match runtime {
              Some((daemon, _)) =>
                daemon.mooncode_tool_wait_workers(
                  session_id, book_root, command_id, arguments,
                )
              None =>
                mooncode_tool_error_result(
                  tool,
                  message="wait_workers requires the native Daemon runtime path",
                )
            }
          _ =>
            mooncode_tool_error_result(
              tool,
              message="unsupported MoonCode tool `\{tool}`",
            )
        }
    }
  } catch {
    error =>
      mooncode_tool_error_result(
        tool,
        message="MoonCode contained an unexpected `\{tool}` tool failure: \{error}",
        metadata={ "exception_contained": true },
      )
  }
  let raw_result = mooncode_task_scope_finish(
    book_root,
    scopes.unwrap_or([]),
    tool,
    raw_result,
    if scope_error is Some(_) {
      None
    } else {
      scope_before
    },
  )
  let result = mooncode_runtime_post_commit_capture(
    book_root, tool, arguments, raw_result,
  )
  mooncode_tool_execution(
    session_id,
    book_root,
    command_id,
    tool,
    arguments,
    result,
    now~,
  )
}

///|
async fn mooncode_tool_read(book_root : String, arguments : Json) -> Json {
  let path = mooncode_tool_path(book_root, arguments)
  if mooncode_json_bool(path, "ok", default=false) == false {
    return mooncode_tool_error_result(
      "read",
      message=mooncode_json_string(path, "message", default="invalid path"),
    )
  }
  let relative = mooncode_json_string(path, "relative_path", default="")
  let absolute = mooncode_json_string(path, "absolute_path", default="")
  let content = @fsx.read_file(absolute) catch {
    error =>
      return mooncode_tool_error_result(
        "read",
        message="error reading `\{relative}`: \{error}",
      )
  }
  let lines = content.split("\n").to_array()
  let range_requested = match arguments {
    Object(fields) =>
      fields.contains("start_line") || fields.contains("end_line")
    _ => false
  }
  let start_line = mooncode_json_int(arguments, "start_line", default=1)
  if start_line < 1 {
    return mooncode_tool_error_result(
      "read",
      message="start_line must be at least 1, got \{start_line}",
    )
  }
  if start_line > lines.length() {
    return mooncode_tool_error_result(
      "read",
      message="start_line \{start_line} exceeds the file's \{lines.length()} lines",
      metadata={
        "path": mooncode_json_string(path, "relative_path", default=""),
        "line_count": lines.length(),
      },
    )
  }
  let requested_end_line = mooncode_json_int(arguments, "end_line", default=0)
  if requested_end_line < 0 {
    return mooncode_tool_error_result(
      "read",
      message="end_line must be at least 1 when supplied, got \{requested_end_line}",
    )
  }
  if requested_end_line > 0 && requested_end_line < start_line {
    return mooncode_tool_error_result(
      "read",
      message="end_line \{requested_end_line} must be greater than or equal to start_line \{start_line}",
    )
  }
  let end_line = if requested_end_line == 0 ||
    requested_end_line > lines.length() {
    lines.length()
  } else {
    requested_end_line
  }
  let selected = if range_requested {
    lines[start_line - 1:end_line].join("\n")
  } else {
    content
  }
  let capped = mooncode_cap_tool_output(
    selected,
    mooncode_json_int(
      arguments,
      "max_output_chars",
      default=MOONCODE_DEFAULT_TOOL_OUTPUT_CHARS,
    ),
    maximum=mooncode_tool_output_maximum(arguments),
  )
  mooncode_tool_ok_result(
    "read",
    message=if range_requested {
      "read \{mooncode_json_string(path, "relative_path", default="")} lines \{start_line}-\{end_line}"
    } else {
      "read \{mooncode_json_string(path, "relative_path", default="")}"
    },
    output=mooncode_json_string(capped, "output", default=""),
    metadata={
      "path": mooncode_json_string(path, "relative_path", default=""),
      "absolute_path": absolute,
      "char_count": content.length(),
      "fingerprint": mooncode_tool_content_fingerprint(content, exists=true),
      "selected_char_count": selected.length(),
      "line_count": lines.length(),
      "start_line": start_line,
      "end_line": end_line,
      "range_requested": range_requested,
      "truncated": mooncode_json_bool(capped, "truncated", default=false),
    },
  )
}

///|
async fn mooncode_tool_glob(book_root : String, arguments : Json) -> Json {
  let pattern = mooncode_json_string(arguments, "pattern", default="")
    .trim()
    .to_owned()
  if pattern == "" {
    return mooncode_tool_error_result("glob", message="pattern is required")
  }
  let raw_path = mooncode_json_string(arguments, "path", default=".")
    .trim()
    .to_owned()
  let path = if raw_path == "" { "." } else { raw_path }
  let scoped = mooncode_workspace_path(book_root, path)
  if !mooncode_json_bool(scoped, "ok", default=false) {
    return mooncode_tool_error_result(
      "glob",
      message=mooncode_json_string(scoped, "message", default="invalid path"),
    )
  }
  let tool_args : Map[String, Json] = {
    "pattern": Json(pattern),
    "path": Json(mooncode_json_string(scoped, "relative_path", default=".")),
  }
  if arguments is Object(fields) {
    for
      key in [
        "max_results", "respect_gitignore", "include_hidden", "include_directories",
      ] {
      match fields.get(key) {
        Some(value) => tool_args[key] = value
        None => ()
      }
    }
  }
  match @glob_files.new(book_root).call(Json::object(tool_args)) {
    Ok(result) => {
      let capped = mooncode_cap_tool_output(
        result.to_string(),
        MOONCODE_DEFAULT_TOOL_OUTPUT_CHARS,
      )
      mooncode_tool_ok_result(
        "glob",
        message="found \{result.total_matches} file(s) matching \{pattern}",
        output=mooncode_json_string(capped, "output", default=""),
        metadata={
          "pattern": pattern,
          "path": pattern,
          "root": result.root,
          "match_count": result.total_matches,
          "truncated": result.truncated ||
          mooncode_json_bool(capped, "truncated", default=false),
        },
      )
    }
    Error(_, message) => mooncode_tool_error_result("glob", message~)
  }
}

///|
async fn mooncode_tool_grep(book_root : String, arguments : Json) -> Json {
  let pattern = mooncode_json_string(arguments, "pattern", default="")
    .trim()
    .to_owned()
  if pattern == "" {
    return mooncode_tool_error_result("grep", message="pattern is required")
  }
  let raw_path = mooncode_json_string(arguments, "path", default=".")
    .trim()
    .to_owned()
  let path = if raw_path == "" { "." } else { raw_path }
  let scoped = mooncode_workspace_path(book_root, path)
  if !mooncode_json_bool(scoped, "ok", default=false) {
    return mooncode_tool_error_result(
      "grep",
      message=mooncode_json_string(scoped, "message", default="invalid path"),
    )
  }
  let search_kind = mooncode_json_string(arguments, "kind", default="regex")
  let tool_args : Map[String, Json] = {
    "regex": Json(pattern),
    "kind": Json(search_kind),
    "path": Json(mooncode_json_string(scoped, "relative_path", default=".")),
  }
  if arguments is Object(fields) {
    for key in ["file_pattern", "context_lines", "respect_gitignore"] {
      match fields.get(key) {
        Some(value) => tool_args[key] = value
        None => ()
      }
    }
  }
  match @search_files.new(book_root).call(Json::object(tool_args)) {
    Ok(result) => {
      let capped = mooncode_cap_tool_output(
        result.to_string(),
        MOONCODE_DEFAULT_TOOL_OUTPUT_CHARS,
      )
      mooncode_tool_ok_result(
        "grep",
        message="searched workspace for \{pattern}",
        output=mooncode_json_string(capped, "output", default=""),
        metadata={
          "pattern": pattern,
          "path": mooncode_json_string(scoped, "relative_path", default="."),
          "search_kind": search_kind,
          "truncated": mooncode_json_bool(capped, "truncated", default=false),
        },
      )
    }
    Error(_, message) => mooncode_tool_error_result("grep", message~)
  }
}

///|
async fn mooncode_tool_web_search(arguments : Json) -> Json {
  let query = mooncode_json_string(arguments, "query", default="")
    .trim()
    .to_owned()
  if query == "" {
    return mooncode_tool_error_result("web_search", message="query is required")
  }
  let tool_args : Map[String, Json] = { "query": Json(query) }
  if arguments is Object(fields) {
    match fields.get("max_results") {
      Some(value) => tool_args["max_results"] = value
      None => ()
    }
  }
  match @web_search.new().call(Json::object(tool_args)) {
    Ok(result) => {
      let lines : Array[String] = []
      match result.answer {
        Some(answer) if !answer.trim().is_empty() => {
          lines.push("Summary: " + answer.trim().to_owned())
          lines.push("")
        }
        _ => ()
      }
      for item in result.results {
        let title = if item.title.trim().is_empty() {
          item.url
        } else {
          item.title.trim().to_owned()
        }
        lines.push("\{item.rank}. \{title}")
        lines.push("   \{item.url}")
        if !item.snippet.trim().is_empty() {
          lines.push("   " + item.snippet.trim().to_owned())
        }
      }
      let raw_output = if lines.is_empty() {
        "No web search results found for `\{query}`."
      } else {
        lines.join("\n")
      }
      let capped = mooncode_cap_tool_output(
        raw_output,
        MOONCODE_DEFAULT_TOOL_OUTPUT_CHARS,
      )
      mooncode_tool_ok_result(
        "web_search",
        message="searched web for \{query} (\{result.results.length()} result(s))",
        output=mooncode_json_string(capped, "output", default=""),
        metadata={
          "query": query,
          "path": query,
          "result_count": result.results.length(),
          "search_url": result.search_url,
          "truncated": mooncode_json_bool(capped, "truncated", default=false),
        },
      )
    }
    Error(_, message) => mooncode_tool_error_result("web_search", message~)
  }
}

///|
async fn mooncode_tool_web_fetch(arguments : Json) -> Json {
  let url = mooncode_json_string(arguments, "url", default="").trim().to_owned()
  if url == "" {
    return mooncode_tool_error_result("web_fetch", message="url is required")
  }
  let tool_args : Map[String, Json] = { "url": Json(url) }
  if arguments is Object(fields) {
    match fields.get("max_chars") {
      Some(value) => tool_args["max_chars"] = value
      None => ()
    }
  }
  match @web_fetch.new().call(Json::object(tool_args)) {
    Ok(result) => {
      let header = match result.title {
        Some(title) if !title.trim().is_empty() =>
          "Title: \{title.trim().to_owned()}\nURL: \{result.final_url}\n\n"
        _ => "URL: \{result.final_url}\n\n"
      }
      let capped = mooncode_cap_tool_output(
        header + result.text,
        MOONCODE_DEFAULT_TOOL_OUTPUT_CHARS,
      )
      mooncode_tool_ok_result(
        "web_fetch",
        message="fetched \{result.final_url} (HTTP \{result.status_code})",
        output=mooncode_json_string(capped, "output", default=""),
        metadata={
          "url": result.final_url,
          "path": result.final_url,
          "domain": result.domain,
          "status_code": result.status_code,
          "truncated": result.truncated ||
          mooncode_json_bool(capped, "truncated", default=false),
        },
      )
    }
    Error(_, message) => mooncode_tool_error_result("web_fetch", message~)
  }
}

///|
async fn mooncode_tool_view_image(book_root : String, arguments : Json) -> Json {
  let path = mooncode_tool_path(book_root, arguments)
  if !mooncode_json_bool(path, "ok", default=false) {
    return mooncode_tool_error_result(
      "view_image",
      message=mooncode_json_string(path, "message", default="invalid path"),
    )
  }
  let absolute = mooncode_json_string(path, "absolute_path", default="")
  let relative = mooncode_json_string(path, "relative_path", default="")
  let lower = @pathx.basename(relative).to_lower().to_owned()
  let mime_type = if lower.has_suffix(".png") {
    "image/png"
  } else if lower.has_suffix(".jpg") || lower.has_suffix(".jpeg") {
    "image/jpeg"
  } else if lower.has_suffix(".webp") {
    "image/webp"
  } else if lower.has_suffix(".gif") {
    "image/gif"
  } else {
    return mooncode_tool_error_result(
      "view_image",
      message="unsupported image type for `\{relative}`; use PNG, JPEG, WebP, or GIF",
    )
  }
  let bytes = @fs.read_file(absolute).binary() catch {
    error =>
      return mooncode_tool_error_result(
        "view_image",
        message="error reading image `\{relative}`: \{error}",
      )
  }
  let max_bytes = 8 * 1024 * 1024
  if bytes.length() == 0 || bytes.length() > max_bytes {
    return mooncode_tool_error_result(
      "view_image",
      message=if bytes.length() == 0 {
        "image `\{relative}` is empty"
      } else {
        "image `\{relative}` exceeds the 8 MiB model-evidence limit"
      },
      metadata={ "path": relative, "size_bytes": bytes.length() },
    )
  }
  mooncode_tool_ok_result(
    "view_image",
    message="image evidence ready for the next model turn: \{relative}",
    output="",
    metadata={
      "path": relative,
      "absolute_path": absolute,
      "mime_type": mime_type,
      "size_bytes": bytes.length(),
      "model_image_evidence": true,
    },
  )
}

///|
async fn mooncode_tool_write(book_root : String, arguments : Json) -> Json {
  let path = mooncode_tool_path(book_root, arguments)
  if mooncode_json_bool(path, "ok", default=false) == false {
    return mooncode_tool_error_result(
      "write",
      message=mooncode_json_string(path, "message", default="invalid path"),
    )
  }
  let absolute = mooncode_json_string(path, "absolute_path", default="")
  let relative = mooncode_json_string(path, "relative_path", default="")
  let content = mooncode_json_string(arguments, "content", default="")
  let existed = @fsx.exists(absolute)
  let before = if existed { @fsx.read_file(absolute) } else { "" }
  let expected = mooncode_json_string(
    arguments,
    "expected_fingerprint",
    default="",
  )
  if expected != "" &&
    expected != mooncode_tool_content_fingerprint(before, exists=existed) {
    return mooncode_tool_error_result(
      "write",
      message="workspace file version changed: \{relative}",
    )
  }
  mooncode_workspace_replace(
    book_root,
    absolute,
    if existed {
      Some(before)
    } else {
      None
    },
    Some(content),
  ) catch {
    error =>
      return mooncode_tool_error_result(
        "write",
        message="error writing \{absolute}: \{error}",
      )
  }
  mooncode_tool_ok_result(
    "write",
    message="wrote \{content.length()} chars to \{relative}",
    output="",
    metadata={
      "path": relative,
      "absolute_path": absolute,
      "char_count": content.length(),
      "changed": before != content,
      "before_fingerprint": mooncode_tool_content_fingerprint(
        before,
        exists=existed,
      ),
      "after_fingerprint": mooncode_tool_content_fingerprint(
        content,
        exists=true,
      ),
      "diff": mooncode_tool_unified_diff(relative, before, content, existed~),
    },
  )
}

///|
async fn mooncode_tool_edit(book_root : String, arguments : Json) -> Json {
  let path = mooncode_tool_path(book_root, arguments)
  if mooncode_json_bool(path, "ok", default=false) == false {
    return mooncode_tool_error_result(
      "edit",
      message=mooncode_json_string(path, "message", default="invalid path"),
    )
  }
  let absolute = mooncode_json_string(path, "absolute_path", default="")
  let relative = mooncode_json_string(path, "relative_path", default="")
  let edits = mooncode_json_array_items(arguments, "edits")
  if edits.length() == 0 {
    return mooncode_tool_error_result(
      "edit",
      message="edits must contain at least one replacement",
    )
  }
  let content = @fsx.read_file(absolute) catch {
    error =>
      return mooncode_tool_error_result(
        "edit",
        message="error reading `\{relative}`: \{error}",
      )
  }
  let mut new_content = content
  let mut replacement_count = 0
  for edit_index, edit in edits {
    let old_string = mooncode_json_string(edit, "old_string", default="")
    let new_string = mooncode_json_string(edit, "new_string", default="")
    let replace_all = mooncode_json_bool(edit, "replace_all", default=false)
    if old_string == "" {
      return mooncode_tool_error_result(
        "edit",
        message="edit \{edit_index}: old_string must be non-empty",
        metadata={
          "path": relative,
          "absolute_path": absolute,
          "edit_index": edit_index,
          "atomic": true,
        },
      )
    }
    if old_string == new_string {
      return mooncode_tool_error_result(
        "edit",
        message="edit \{edit_index}: old_string and new_string are identical",
        metadata={
          "path": relative,
          "absolute_path": absolute,
          "edit_index": edit_index,
          "atomic": true,
        },
      )
    }
    let occurrences = new_content.split(old_string).count() - 1
    if occurrences == 0 {
      return mooncode_tool_error_result(
        "edit",
        message="edit \{edit_index}: old_string not found",
        metadata={
          "path": relative,
          "absolute_path": absolute,
          "edit_index": edit_index,
          "context_mismatch": true,
          "atomic": true,
        },
      )
    }
    if occurrences > 1 && !replace_all {
      return mooncode_tool_error_result(
        "edit",
        message="edit \{edit_index}: old_string matched \{occurrences} times; set replace_all=true to replace all occurrences",
        metadata={
          "path": relative,
          "absolute_path": absolute,
          "edit_index": edit_index,
          "context_mismatch": true,
          "atomic": true,
        },
      )
    }
    replacement_count += if replace_all { occurrences } else { 1 }
    new_content = if replace_all {
      new_content
      .split(old_string)
      .map(part => part.to_owned())
      .collect()
      .join(new_string)
    } else {
      new_content.replace(old=old_string, new=new_string)
    }
  }
  mooncode_workspace_replace(
    book_root,
    absolute,
    Some(content),
    Some(new_content),
  ) catch {
    error =>
      return mooncode_tool_error_result(
        "edit",
        message="error writing \{absolute}: \{error}",
      )
  }
  mooncode_tool_ok_result(
    "edit",
    message="applied \{edits.length()} atomic edit(s), replacing \{replacement_count} occurrence(s) in \{relative}",
    output="",
    metadata={
      "path": relative,
      "absolute_path": absolute,
      "edit_count": edits.length(),
      "replacement_count": replacement_count,
      "atomic": true,
      "changed": content != new_content,
      "before_fingerprint": mooncode_tool_content_fingerprint(
        content,
        exists=true,
      ),
      "after_fingerprint": mooncode_tool_content_fingerprint(
        new_content,
        exists=true,
      ),
      "diff": mooncode_tool_unified_diff(
        relative,
        content,
        new_content,
        existed=true,
      ),
    },
  )
}

///|
async fn mooncode_tool_apply_patch(
  book_root : String,
  arguments : Json,
) -> Json {
  mooncode_tool_patch_replace(
    "apply_patch",
    book_root,
    arguments,
    reverse=false,
  )
}

///|
async fn mooncode_tool_revert_patch(
  book_root : String,
  arguments : Json,
) -> Json {
  mooncode_tool_patch_replace(
    "revert_patch",
    book_root,
    arguments,
    reverse=true,
  )
}

///|
async fn mooncode_tool_patch_replace(
  tool : String,
  book_root : String,
  arguments : Json,
  reverse~ : Bool,
) -> Json {
  let before_string = mooncode_json_string(arguments, "before", default="")
  let after_string = mooncode_json_string(arguments, "after", default="")
  let diff_text = mooncode_tool_patch_diff_text(arguments)
  let patch_files = if diff_text != "" {
    mooncode_tool_patch_files_from_unified_diff(diff_text)
  } else {
    []
  }
  if diff_text != "" {
    if !patch_files.is_empty() {
      return mooncode_tool_apply_unified_patchset(
        tool,
        book_root,
        arguments,
        patch_files,
        diff_text,
        reverse~,
      )
    }
    if patch_files.is_empty() && before_string == "" && after_string == "" {
      return mooncode_tool_error_result(
        tool,
        message="patch diff must use unified diff syntax with `--- a/path` and `+++ b/path`; `*** Begin Patch` envelopes are not supported",
      )
    }
  }
  let path = mooncode_tool_patch_path(book_root, arguments)

  if mooncode_json_bool(path, "ok", default=false) == false {
    return mooncode_tool_error_result(
      tool,
      message=mooncode_json_string(path, "message", default="invalid path"),
    )
  }
  let absolute = mooncode_json_string(path, "absolute_path", default="")
  let relative = mooncode_json_string(path, "relative_path", default="")
  let existed = @fsx.exists(absolute)
  let content = if existed {
    @fsx.read_file(absolute) catch {
      error =>
        return mooncode_tool_error_result(
          tool,
          message="error reading \{absolute}: \{error}",
          metadata={ "path": relative, "absolute_path": absolute },
        )
    }
  } else {
    ""
  }
  let old_string = if reverse { after_string } else { before_string }
  let new_string = if reverse { before_string } else { after_string }
  if old_string == new_string {
    return mooncode_tool_error_result(
      tool,
      message="patch before/after content must differ",
      metadata={ "path": relative, "absolute_path": absolute },
    )
  }
  if content == new_string {
    return mooncode_tool_ok_result(
      tool,
      message="\{tool} already reflected in \{relative}",
      output="",
      metadata={
        "path": relative,
        "absolute_path": absolute,
        "changed": false,
        "diff": "",
        "proof_event": mooncode_tool_patch_proof_event(tool),
      },
    )
  }
  let patched = if old_string == "" {
    if existed && content != "" {
      return mooncode_tool_error_result(
        tool,
        message="empty patch before-content can only create or replace an empty file",
        metadata={ "path": relative, "absolute_path": absolute },
      )
    }
    new_string
  } else {
    let occurrences = content.split(old_string).count() - 1
    if occurrences == 0 {
      return mooncode_tool_error_result(
        tool,
        message="patch before-content not found in \{relative}",
        metadata={
          "path": relative,
          "absolute_path": absolute,
          "context_mismatch": true,
        },
      )
    }
    let replace_all = mooncode_json_bool(
      arguments,
      "replace_all",
      default=false,
    )
    if occurrences > 1 && !replace_all {
      return mooncode_tool_error_result(
        tool,
        message="patch before-content matched \{occurrences} times; set replace_all=true to replace all occurrences",
        metadata={
          "path": relative,
          "absolute_path": absolute,
          "context_mismatch": true,
        },
      )
    }
    if replace_all {
      content
      .split(old_string)
      .map(part => part.to_owned())
      .collect()
      .join(new_string)
    } else {
      content.replace(old=old_string, new=new_string)
    }
  }
  mooncode_workspace_replace(
    book_root,
    absolute,
    if existed {
      Some(content)
    } else {
      None
    },
    Some(patched),
  ) catch {
    error =>
      return mooncode_tool_error_result(
        tool,
        message="error writing \{absolute}: \{error}",
        metadata={ "path": relative, "absolute_path": absolute },
      )
  }
  mooncode_tool_ok_result(
    tool,
    message="\{tool} updated \{relative}",
    output="",
    metadata={
      "path": relative,
      "absolute_path": absolute,
      "changed": content != patched,
      "before_fingerprint": mooncode_tool_content_fingerprint(
        content,
        exists=existed,
      ),
      "after_fingerprint": mooncode_tool_content_fingerprint(
        patched,
        exists=true,
      ),
      "diff": mooncode_tool_unified_diff(relative, content, patched, existed~),
      "proof_event": mooncode_tool_patch_proof_event(tool),
    },
  )
}

///|
async fn mooncode_tool_patch_path(book_root : String, arguments : Json) -> Json {
  let target = mooncode_tool_patch_explicit_file_target(arguments)
  if target != "" {
    return mooncode_workspace_path(book_root, target)
  }
  { "ok": false, "message": "patch path, context_path or target is required" }
}

///|
fn mooncode_tool_patch_diff_text(arguments : Json) -> String {
  mooncode_json_string(arguments, "diff", default="")
}

///|
fn mooncode_tool_patch_clean_diff_path(raw : StringView) -> String {
  let trimmed = raw.trim().to_owned()
  let first = mooncode_tool_first_split_piece(trimmed, "\t")
  let without_timestamp = mooncode_tool_first_split_piece(first, " ")
  if without_timestamp.has_prefix("a/") || without_timestamp.has_prefix("b/") {
    without_timestamp[2:].to_owned()
  } else {
    without_timestamp
  }
}

///|
fn mooncode_tool_first_split_piece(text : String, separator : String) -> String {
  for piece in text.split(separator) {
    return piece.to_owned()
  }
  text
}

///|
fn mooncode_tool_patch_files_from_unified_diff(diff : String) -> Array[Json] {
  let files : Array[Json] = []
  let lines : Array[String] = []
  let mut old_path = ""
  let mut new_path = ""
  let mut collecting = false
  for line_view in diff.split("\n") {
    let line = line_view.to_owned()
    if line.has_prefix("--- ") {
      mooncode_tool_patch_flush_file(files, old_path, new_path, lines)
      old_path = mooncode_tool_patch_clean_diff_path(line[4:])
      new_path = ""
      lines.push(line)
      collecting = true
    } else if collecting {
      if line.has_prefix("+++ ") && new_path == "" {
        new_path = mooncode_tool_patch_clean_diff_path(line[4:])
      }
      lines.push(line)
    }
  }
  mooncode_tool_patch_flush_file(files, old_path, new_path, lines)
  files
}

///|
fn mooncode_tool_patch_flush_file(
  files : Array[Json],
  old_path : String,
  new_path : String,
  lines : Array[String],
) -> Unit {
  if lines.length() == 0 {
    return
  }
  let path = mooncode_tool_patch_file_path(old_path, new_path)
  if path != "" {
    files.push({
      "path": path,
      "old_path": old_path,
      "new_path": new_path,
      "diff": lines.join("\n") + "\n",
    })
  }
  lines.clear()
}

///|
fn mooncode_tool_patch_file_path(
  old_path : String,
  new_path : String,
) -> String {
  if new_path != "" && new_path != "/dev/null" {
    new_path
  } else if old_path != "" && old_path != "/dev/null" {
    old_path
  } else {
    ""
  }
}

///|
fn mooncode_tool_patch_explicit_file_target(arguments : Json) -> String {
  let path = mooncode_json_string(arguments, "path", default="")
  if path != "" {
    return mooncode_tool_patch_file_target(path)
  }
  let context_path = mooncode_json_string(arguments, "context_path", default="")
  if context_path != "" {
    return mooncode_tool_patch_file_target(context_path)
  }
  let target = mooncode_json_string(arguments, "target", default="")
  if target != "" {
    return mooncode_tool_patch_file_target(target)
  }
  ""
}

///|
fn mooncode_tool_patch_file_target(target : String) -> String {
  let file = mooncode_tool_first_split_piece(target, "#hunk-")
  mooncode_tool_patch_clean_diff_path(file)
}

///|
fn mooncode_tool_patch_selected_hunk_index(arguments : Json) -> Int32 {
  let hunk_index = mooncode_json_int(arguments, "hunk_index", default=0)
  if hunk_index > 0 {
    return hunk_index
  }
  let selected_hunk_index = mooncode_json_int(
    arguments,
    "selected_hunk_index",
    default=0,
  )
  if selected_hunk_index > 0 {
    return selected_hunk_index
  }
  let hunk_id = mooncode_json_string(arguments, "hunk_id", default="")
  if hunk_id != "" {
    return mooncode_tool_patch_hunk_index_from_text(hunk_id)
  }
  let selected_hunk_id = mooncode_json_string(
    arguments,
    "selected_hunk_id",
    default="",
  )
  if selected_hunk_id != "" {
    return mooncode_tool_patch_hunk_index_from_text(selected_hunk_id)
  }
  let path = mooncode_json_string(arguments, "path", default="")
  if path != "" {
    let index = mooncode_tool_patch_hunk_index_from_target(path)
    if index > 0 {
      return index
    }
  }
  let context_path = mooncode_json_string(arguments, "context_path", default="")
  if context_path != "" {
    let index = mooncode_tool_patch_hunk_index_from_target(context_path)
    if index > 0 {
      return index
    }
  }
  let target = mooncode_json_string(arguments, "target", default="")
  if target != "" {
    return mooncode_tool_patch_hunk_index_from_target(target)
  }
  0
}

///|
fn mooncode_tool_patch_hunk_index_from_target(target : String) -> Int32 {
  let mut seen_marker = false
  for piece in target.split("#hunk-") {
    if seen_marker {
      return mooncode_tool_patch_hunk_index_from_text(piece.to_owned())
    }
    seen_marker = true
  }
  0
}

///|
fn mooncode_tool_patch_hunk_index_from_text(text : String) -> Int32 {
  let raw = if text.has_prefix("hunk-") {
    text[5:].to_owned()
  } else {
    mooncode_tool_first_split_piece(text, "#")
  }
  @string.parse_int(raw) catch {
    _ => 0
  }
}

///|
fn mooncode_tool_patch_hunk_target(
  relative : String,
  selected_hunk_index : Int32,
) -> String {
  if selected_hunk_index > 0 {
    "\{relative}#hunk-\{selected_hunk_index}"
  } else {
    relative
  }
}

///|
async fn mooncode_tool_apply_unified_patchset(
  tool : String,
  book_root : String,
  arguments : Json,
  files : Array[Json],
  diff_text : String,
  reverse~ : Bool,
) -> Json {
  let plans : Array[Json] = []
  let file_results : Array[Json] = []
  let output_diffs : Array[String] = []
  let selected_hunk_index = mooncode_tool_patch_selected_hunk_index(arguments)
  let selected_file_target = mooncode_tool_patch_explicit_file_target(arguments)
  if selected_hunk_index > 0 && selected_file_target == "" && files.length() > 1 {
    return mooncode_tool_error_result(
      tool,
      message="selected hunk patchsets require path, context_path, or target",
      metadata={
        "path": "patchset",
        "selected_hunk_index": selected_hunk_index,
        "available_file_count": files.length(),
      },
    )
  }
  let mut total_hunks = 0
  let mut changed = false
  let mut matched_selected_file = selected_hunk_index == 0
  let selected_absolute = if selected_file_target == "" {
    ""
  } else {
    let selected = mooncode_workspace_path(book_root, selected_file_target)
    if !mooncode_json_bool(selected, "ok", default=false) {
      return mooncode_tool_error_result(
        tool,
        message="invalid selected patch file",
      )
    }
    mooncode_json_string(selected, "absolute_path", default="")
  }
  for file in files {
    let path_text = mooncode_json_string(file, "path", default="")
    let resolved = mooncode_workspace_path(book_root, path_text)
    if mooncode_json_bool(resolved, "ok", default=false) == false {
      return mooncode_tool_error_result(
        tool,
        message=mooncode_json_string(
          resolved,
          "message",
          default="invalid patchset path",
        ),
        metadata={ "path": path_text, "patch_file": file },
      )
    }
    let absolute = mooncode_json_string(resolved, "absolute_path", default="")
    let relative = mooncode_json_string(resolved, "relative_path", default="")
    if selected_hunk_index > 0 &&
      selected_absolute != "" &&
      absolute != selected_absolute {
      continue
    }
    matched_selected_file = true
    if plans.any(plan => {
        mooncode_json_string(plan, "absolute_path", default="") == absolute
      }) {
      return mooncode_tool_error_result(
        tool,
        message="patch names the same workspace resource more than once: \{relative}",
      )
    }
    let existed = @fsx.exists(absolute)
    let content = if existed {
      @fsx.read_file(absolute) catch {
        error =>
          return mooncode_tool_error_result(
            tool,
            message="error reading \{absolute}: \{error}",
            metadata={ "path": relative, "absolute_path": absolute },
          )
      }
    } else {
      ""
    }
    let file_diff = mooncode_json_string(file, "diff", default="")
    let chunks = mooncode_tool_patch_chunks_from_unified_diff(file_diff)
    let available_hunk_count = chunks.length()
    if chunks.length() == 0 {
      return mooncode_tool_error_result(
        tool,
        message="unified patchset file contains no applicable hunks: \{relative}",
        metadata={ "path": relative, "absolute_path": absolute },
      )
    }
    if selected_hunk_index > available_hunk_count {
      return mooncode_tool_error_result(
        tool,
        message="selected hunk \{selected_hunk_index} is outside \{relative}'s \{available_hunk_count} hunk(s)",
        metadata={
          "path": mooncode_tool_patch_hunk_target(relative, selected_hunk_index),
          "file_path": relative,
          "absolute_path": absolute,
          "selected_hunk_index": selected_hunk_index,
          "available_hunk_count": available_hunk_count,
        },
      )
    }
    let selected_chunks : Array[Json] = []
    if selected_hunk_index > 0 {
      selected_chunks.push(chunks[selected_hunk_index - 1])
    } else {
      for chunk in chunks {
        selected_chunks.push(chunk)
      }
    }
    let proof_path = mooncode_tool_patch_hunk_target(
      relative, selected_hunk_index,
    )
    let patched_result = mooncode_tool_apply_unified_chunks_to_content(
      tool,
      proof_path,
      absolute,
      content,
      selected_chunks,
      reverse~,
    )
    if mooncode_json_bool(patched_result, "ok", default=false) == false {
      return patched_result
    }
    let patched = mooncode_json_string(
      patched_result,
      "patched",
      default=content,
    )
    let applied_count = mooncode_json_int(
      patched_result,
      "applied_hunk_count",
      default=0,
    )
    let old_path = mooncode_json_string(file, "old_path", default="")
    let new_path = mooncode_json_string(file, "new_path", default="")
    let delete_file = (new_path == "/dev/null" && !reverse) ||
      (old_path == "/dev/null" && reverse)
    if delete_file && (!existed || patched != "") {
      return mooncode_tool_error_result(
        tool,
        message=if !existed {
          "deletion patch targets a file that does not exist: \{relative}"
        } else {
          "deletion patch leaves content in \{relative}; refusing to delete the whole file"
        },
        metadata={ "path": relative, "absolute_path": absolute },
      )
    }
    let file_changed = content != patched || (delete_file && existed)
    total_hunks += applied_count
    changed = changed || file_changed
    let output_diff = mooncode_tool_unified_diff(
      relative,
      content,
      patched,
      existed~,
    )
    output_diffs.push(output_diff)
    plans.push({
      "path": relative,
      "proof_path": proof_path,
      "absolute_path": absolute,
      "existed": existed,
      "original": content,
      "patched": patched,
      "delete_file": delete_file,
    })
    file_results.push({
      "path": proof_path,
      "file_path": relative,
      "absolute_path": absolute,
      "changed": file_changed,
      "delete_file": delete_file,
      "before_fingerprint": mooncode_tool_content_fingerprint(
        content,
        exists=existed,
      ),
      "after_fingerprint": mooncode_tool_content_fingerprint(
        patched,
        exists=!delete_file,
      ),
      "applied_hunk_count": applied_count,
      "available_hunk_count": available_hunk_count,
      "selected_hunk_index": selected_hunk_index,
      "selected_hunk_id": if selected_hunk_index > 0 {
        "hunk-\{selected_hunk_index}"
      } else {
        ""
      },
      "hunk_control_scope": if selected_hunk_index > 0 {
        "selected-hunk"
      } else {
        "all-hunks"
      },
      "diff": output_diff,
    })
  }
  if selected_hunk_index > 0 && !matched_selected_file {
    return mooncode_tool_error_result(
      tool,
      message="selected patchset file not found: \{selected_file_target}",
      metadata={
        "path": selected_file_target,
        "selected_hunk_index": selected_hunk_index,
        "available_file_count": files.length(),
      },
    )
  }
  let mut commit_error : String? = None
  let committed : Array[Json] = []
  for plan in plans {
    if commit_error is Some(_) {
      break
    }
    let absolute = mooncode_json_string(plan, "absolute_path", default="")
    try {
      let before = if mooncode_json_bool(plan, "existed", default=false) {
        Some(mooncode_json_string(plan, "original", default=""))
      } else {
        None
      }
      let after = if mooncode_json_bool(plan, "delete_file", default=false) {
        None
      } else {
        Some(mooncode_json_string(plan, "patched", default=""))
      }
      mooncode_workspace_replace(book_root, absolute, before, after)
      committed.push(plan)
    } catch {
      error => commit_error = Some("error committing \{absolute}: \{error}")
    }
  }
  match commit_error {
    Some(error) => {
      let mut rollback_error : String? = None
      for plan in committed.rev() {
        let absolute = mooncode_json_string(plan, "absolute_path", default="")
        try {
          let after = if mooncode_json_bool(plan, "delete_file", default=false) {
            None
          } else {
            Some(mooncode_json_string(plan, "patched", default=""))
          }
          let before = if mooncode_json_bool(plan, "existed", default=false) {
            Some(mooncode_json_string(plan, "original", default=""))
          } else {
            None
          }
          mooncode_workspace_replace(book_root, absolute, after, before)
        } catch {
          rollback =>
            rollback_error = Some(
              "; rollback failed for \{absolute}: \{rollback}",
            )
        }
      }
      return mooncode_tool_error_result(
        tool,
        message=error + rollback_error.unwrap_or(""),
        metadata={
          "path": "patchset",
          "atomic": rollback_error is None,
          "rolled_back": rollback_error is None,
          "outcome_unknown": rollback_error is Some(_),
          "committed_file_count": committed.length(),
          "patched_file_count": file_results.length(),
        },
      )
    }
    None => ()
  }
  let metadata : Json = {
    "path": if selected_hunk_index > 0 && file_results.length() == 1 {
      mooncode_json_string(file_results[0], "path", default="patchset")
    } else {
      "patchset"
    },
    "changed": changed,
    "diff": output_diffs.join(""),
    "proof_event": mooncode_tool_patch_proof_event(tool),
    "applied_hunk_count": total_hunks,
    "available_hunk_count": if selected_hunk_index > 0 &&
      file_results.length() == 1 {
      mooncode_json_int(
        file_results[0],
        "available_hunk_count",
        default=total_hunks,
      )
    } else {
      total_hunks
    },
    "selected_hunk_index": selected_hunk_index,
    "selected_hunk_id": if selected_hunk_index > 0 {
      "hunk-\{selected_hunk_index}"
    } else {
      ""
    },
    "hunk_control_scope": if selected_hunk_index > 0 {
      "selected-hunk"
    } else {
      "all-hunks"
    },
    "patched_file_count": file_results.length(),
    "files": Json::array(file_results),
    "input_diff": diff_text,
  }
  if file_results.length() == 1 &&
    metadata is Object(fields) &&
    file_results[0] is Object(file_fields) {
    for key, value in file_fields {
      fields[key] = value
    }
  }

  mooncode_tool_ok_result(
    tool,
    message="\{tool} applied \{total_hunks} unified diff hunk(s) across \{file_results.length()} file(s)",
    output="",
    metadata~,
  )
}

///|
fn mooncode_tool_apply_unified_chunks_to_content(
  tool : String,
  relative : String,
  absolute : String,
  content : String,
  chunks : Array[Json],
  reverse~ : Bool,
) -> Json {
  let mut patched = content
  let mut applied_count = 0
  for chunk in chunks {
    let forward_old = mooncode_json_string(chunk, "old_text", default="")
    let forward_new = mooncode_json_string(chunk, "new_text", default="")
    let old_text = if reverse { forward_new } else { forward_old }
    let new_text = if reverse { forward_old } else { forward_new }
    if old_text == new_text {
      continue
    }
    if old_text == "" {
      if patched != "" {
        return mooncode_tool_error_result(
          tool,
          message="creation hunk can only apply to an empty or missing file",
          metadata={ "path": relative, "absolute_path": absolute },
        )
      }
      patched = new_text
      applied_count += 1
    } else {
      let occurrences = patched.split(old_text).count() - 1
      if occurrences == 0 {
        return mooncode_tool_error_result(
          tool,
          message="unified diff hunk did not match \{relative}. `@@ ... @@` hunk labels are descriptive, not match anchors; matching uses unchanged hunk body context. Retry with unique unchanged lines from \{relative}, or use `edit`/`write` with exact content.",
          metadata={
            "path": relative,
            "absolute_path": absolute,
            "hunk": chunk,
            "context_mismatch": true,
          },
        )
      }
      if occurrences > 1 {
        return mooncode_tool_error_result(
          tool,
          message="unified diff hunk matched \{occurrences} times in \{relative}; refusing ambiguous patch. `@@ ... @@` hunk labels are descriptive, not match anchors; matching uses unchanged hunk body context. Retry with unique unchanged lines from \{relative}, or use `edit`/`write` with exact content.",
          metadata={
            "path": relative,
            "absolute_path": absolute,
            "hunk": chunk,
            "context_mismatch": true,
          },
        )
      }
      patched = patched.replace(old=old_text, new=new_text)
      applied_count += 1
    }
  }
  { "ok": true, "patched": patched, "applied_hunk_count": applied_count }
}

///|
fn mooncode_tool_patch_chunks_from_unified_diff(diff : String) -> Array[Json] {
  let chunks : Array[Json] = []
  let old_lines : Array[String] = []
  let new_lines : Array[String] = []
  let mut in_hunk = false
  for line_view in diff.split("\n") {
    let line = line_view.to_owned()
    if line.has_prefix("@@") {
      mooncode_tool_patch_flush_chunk(chunks, old_lines, new_lines)
      in_hunk = true
      continue
    }
    if !in_hunk {
      continue
    }
    if line.has_prefix("\\ No newline") {
      continue
    } else if line.has_prefix("-") && !line.has_prefix("---") {
      old_lines.push(line[1:].to_owned())
    } else if line.has_prefix("+") && !line.has_prefix("+++") {
      new_lines.push(line[1:].to_owned())
    } else if line.has_prefix(" ") {
      let context = line[1:].to_owned()
      old_lines.push(context)
      new_lines.push(context)
    }
  }
  mooncode_tool_patch_flush_chunk(chunks, old_lines, new_lines)
  chunks
}

///|
fn mooncode_tool_patch_flush_chunk(
  chunks : Array[Json],
  old_lines : Array[String],
  new_lines : Array[String],
) -> Unit {
  if old_lines.length() == 0 && new_lines.length() == 0 {
    return
  }
  chunks.push({
    "old_text": mooncode_tool_patch_join_hunk_lines(old_lines),
    "new_text": mooncode_tool_patch_join_hunk_lines(new_lines),
    "old_line_count": old_lines.length(),
    "new_line_count": new_lines.length(),
  })
  old_lines.clear()
  new_lines.clear()
}

///|
fn mooncode_tool_patch_join_hunk_lines(lines : Array[String]) -> String {
  if lines.length() == 0 {
    ""
  } else {
    lines.join("\n") + "\n"
  }
}

///|
fn mooncode_tool_patch_proof_event(tool : String) -> String {
  if tool == "revert_patch" {
    "patch_reverted"
  } else {
    "patch_applied"
  }
}

///|
fn mooncode_json_object_with_field(
  json : Json,
  key : String,
  value : Json,
) -> Json {
  let object : Map[String, Json] = Map([])
  match json {
    Object(existing) =>
      for name, field in existing.iter2() {
        object[name] = field
      }
    _ => ()
  }
  object[key] = value
  Json(object)
}

///|
fn mooncode_tool_finish(arguments : Json) -> Json {
  let answer = mooncode_json_string(arguments, "answer", default="")
  if answer.trim().is_empty() {
    return mooncode_tool_error_result(
      "finish",
      message="Provide the completed deliverable or a concise summary with its output references.",
    )
  }
  mooncode_tool_ok_result("finish", message="finished", output=answer, metadata={
    "answer": answer,
  })
}

///|
async fn mooncode_tool_path(book_root : String, arguments : Json) -> Json {
  let relative = mooncode_json_string(arguments, "path", default="")
  if relative == "" {
    return { "ok": false, "message": "path must be non-empty" }
  }
  mooncode_workspace_path(book_root, relative)
}

///|
async fn mooncode_tool_cwd(book_root : String, arguments : Json) -> Json {
  let cwd = mooncode_json_string(arguments, "cwd", default="")
  mooncode_workspace_path(book_root, if cwd == "" { "." } else { cwd })
}

///|
fn mooncode_resolve_book_path(book_root : String, path : String) -> Json {
  let root = @pathx.normalize(book_root)
  let absolute = if @pathx.is_absolute(path) {
    @pathx.normalize(path)
  } else {
    @pathx.join(root, path)
  }
  if absolute != root && !absolute.has_prefix(root + "/") {
    {
      "ok": false,
      "message": "path escapes MoonBook root: \{path}",
      "book_root": root,
      "absolute_path": absolute,
    }
  } else {
    {
      "ok": true,
      "book_root": root,
      "relative_path": if absolute == root {
        "."
      } else {
        absolute[root.length() + 1:].to_owned()
      },
      "absolute_path": absolute,
    }
  }
}

///|
fn mooncode_cap_tool_output(
  text : String,
  limit : Int32,
  maximum~ : Int32 = MOONCODE_DEFAULT_TOOL_OUTPUT_MAX_CHARS,
) -> Json {
  let limit = mooncode_normalize_tool_output_chars(limit, maximum~)
  if text.length() > limit {
    {
      "output": mooncode_utf8_prefix_within(text, limit),
      "truncated": true,
      "max_output_chars": limit,
      "char_count": text.length(),
    }
  } else {
    {
      "output": text,
      "truncated": false,
      "max_output_chars": limit,
      "char_count": text.length(),
    }
  }
}

///|
/// Preserve both the command preamble and the diagnostic tail when a process
/// fails. Compiler and test runners commonly print warnings first and the
/// actionable error last, so prefix-only truncation hides the reason for the
/// failure and forces an agent to rerun the command.
fn mooncode_cap_failed_process_output(text : String, limit : Int32) -> Json {
  let capped = mooncode_cap_tool_output(text, limit)
  if !mooncode_json_bool(capped, "truncated", default=false) {
    return capped
  }
  let max_output_chars = mooncode_json_int(
    capped,
    "max_output_chars",
    default=MOONCODE_DEFAULT_TOOL_OUTPUT_CHARS,
  )
  let marker = "\n... output omitted; tail preserved ...\n"
  if marker.length() >= max_output_chars {
    return {
      "output": mooncode_utf8_suffix_within(text, max_output_chars),
      "truncated": true,
      "truncation_mode": "tail",
      "max_output_chars": max_output_chars,
      "char_count": text.length(),
    }
  }
  let available = max_output_chars - marker.length()
  let head_chars = available / 4
  let tail_chars = available - head_chars
  {
    "output": mooncode_utf8_prefix_within(text, head_chars) +
    marker +
    mooncode_utf8_suffix_within(text, tail_chars),
    "truncated": true,
    "truncation_mode": "head_tail",
    "max_output_chars": max_output_chars,
    "char_count": text.length(),
  }
}

///|
fn mooncode_tool_unified_diff(
  path : String,
  before : String,
  after : String,
  existed~ : Bool,
) -> String {
  if before == after {
    return ""
  }
  let from_path = if existed { "a/\{path}" } else { "/dev/null" }
  let to_path = "b/\{path}"
  let before_lines = if before == "" {
    []
  } else {
    before.split("\n").map(part => part.to_owned()).to_array()
  }
  let after_lines = if after == "" {
    []
  } else {
    after.split("\n").map(part => part.to_owned()).to_array()
  }
  let mut prefix = 0
  let min_len = before_lines.length().min(after_lines.length())
  while prefix < min_len && before_lines[prefix] == after_lines[prefix] {
    prefix += 1
  }
  let mut before_end = before_lines.length()
  let mut after_end = after_lines.length()
  while before_end > prefix &&
        after_end > prefix &&
        before_lines[before_end - 1] == after_lines[after_end - 1] {
    before_end -= 1
    after_end -= 1
  }
  let context = 3
  let ctx_start = (prefix - context).max(0)
  let ctx_before_end = (before_end + context).min(before_lines.length())
  let ctx_after_end = (after_end + context).min(after_lines.length())
  let old_start = ctx_start + 1
  let old_count = ctx_before_end - ctx_start
  let new_start = ctx_start + 1
  let new_count = ctx_after_end - ctx_start
  let lines : Array[String] = [
    "--- \{from_path}",
    "+++ \{to_path}",
    "@@ -\{old_start},\{old_count} +\{new_start},\{new_count} @@",
  ]
  let max_hunk_lines = 80
  let mut emitted = 0
  let mut truncated = false
  for i in ctx_start..<prefix {
    if emitted < max_hunk_lines {
      lines.push(" " + before_lines[i])
      emitted += 1
    } else {
      truncated = true
    }
  }
  for i in prefix..<before_end {
    if emitted < max_hunk_lines {
      lines.push("-" + before_lines[i])
      emitted += 1
    } else {
      truncated = true
    }
  }
  for i in prefix..<after_end {
    if emitted < max_hunk_lines {
      lines.push("+" + after_lines[i])
      emitted += 1
    } else {
      truncated = true
    }
  }
  for i in before_end..<ctx_before_end {
    if emitted < max_hunk_lines {
      lines.push(" " + before_lines[i])
      emitted += 1
    } else {
      truncated = true
    }
  }
  if truncated {
    lines.push(" ... diff truncated after \{max_hunk_lines} lines")
  }
  lines.join("\n") + "\n"
}

///|
fn mooncode_tool_content_fingerprint(
  content : String,
  exists~ : Bool,
) -> String {
  if exists {
    "present:\{mooncode_runtime_turn_sha256_base64(content)}"
  } else {
    "absent"
  }
}

///|
fn mooncode_tool_ok_result(
  tool : String,
  message~ : String,
  output~ : String,
  metadata~ : Json,
) -> Json {
  {
    "tool": tool,
    "ok": true,
    "is_error": false,
    "message": message,
    "output": output,
    "metadata": metadata,
  }
}

///|
fn mooncode_tool_error_result(
  tool : String,
  message~ : String,
  output~ : String = "",
  metadata~ : Json = {},
) -> Json {
  {
    "tool": tool,
    "ok": false,
    "is_error": true,
    "message": message,
    "output": output,
    "metadata": metadata,
  }
}

///|
fn mooncode_tool_result_event(
  session_id : String,
  book_root : String,
  command_id : String,
  tool : String,
  result : Json,
  now~ : @clock.Timestamp,
) -> Json {
  let ok = mooncode_json_bool(result, "ok", default=false)
  let metadata = mooncode_json_object_field_or_empty(result, "metadata")
  let path = mooncode_json_string(metadata, "path", default="")
  let diff = mooncode_json_string(metadata, "diff", default="")
  let changed_paths = mooncode_json_array_string_items(
    metadata, "changed_paths",
  )
  {
    "id": "moonclaw-\{mooncode_safe_session_id(session_id)}-\{command_id}-tool-\{tool}-\{now}",
    "protocol": mooncode_protocol_version(),
    "session_id": session_id,
    "book_root": book_root,
    "command_id": command_id,
    "lane": mooncode_tool_event_lane(tool, path~, diff~),
    "kind": mooncode_tool_event_kind(tool),
    "event": mooncode_tool_event_name(tool),
    "title": "MoonCode tool `\{tool}` \{if ok { "completed" } else { "failed" }}",
    "status": if ok {
      "done"
    } else {
      "failed"
    },
    "detail": mooncode_json_string(result, "message", default=""),
    "path": path,
    "changed_paths": Json::array(changed_paths.map(path => Json(path))),
    "diff": diff,
    "tool": tool,
    "tool_result": result,
    "created_at": now,
    "source": "moonclaw-native-tool-exec",
  }
}

///|
fn mooncode_tool_event_lane(
  tool : String,
  path~ : String,
  diff~ : String,
) -> String {
  match tool {
    "moon_cmd" => "test"
    "finish" => "review"
    "apply_patch" | "revert_patch" => "review"
    "write" | "edit" => "diff"
    "read"
    | "glob"
    | "grep"
    | "web_search"
    | "web_fetch"
    | "read_skill"
    | "view_image" => "tool"
    _ if diff != "" || path != "" => "diff"
    _ => "tool"
  }
}

///|
fn mooncode_tool_event_kind(tool : String) -> String {
  match tool {
    "moon_ide" => "moon_ide.finished"
    "moon_cmd" => "moon_cmd.finished"
    "finish" => "finish"
    "apply_patch" => "runtime.patch_applied"
    "revert_patch" => "runtime.patch_reverted"
    _ => "tool_result"
  }
}

///|
fn mooncode_tool_event_name(tool : String) -> String {
  match tool {
    "apply_patch" => "patch_applied"
    "revert_patch" => "patch_reverted"
    "moon_cmd" => "tool_result"
    "finish" => "finish"
    _ => "tool_result"
  }
}

///|
fn mooncode_json_int(json : Json, key : String, default~ : Int32) -> Int32 {
  match json {
    Object(object) =>
      match object.get(key) {
        Some(value) => @json.from_json(value) catch { _ => default }
        None => default
      }
    _ => default
  }
}

///|
test "mooncode tool paths stay under book root" {
  let ok = mooncode_resolve_book_path("/tmp/book", "wiki/index.md")
  assert_true(mooncode_json_bool(ok, "ok", default=false))
  assert_eq(
    mooncode_json_string(ok, "absolute_path", default=""),
    "/tmp/book/wiki/index.md",
  )
  let escaped = mooncode_resolve_book_path("/tmp/book", "../outside.md")
  assert_false(mooncode_json_bool(escaped, "ok", default=true))
}

///|
async test "mooncode native tool execution writes edits and reads book files" (
  t : @test.Test,
) {
  ignore(t)
  let book_root = @fsx.mkdtemp(
    @pathx.join(@os.tmpdir(), "moonclaw-mooncode-tools-XXXXXX"),
  )
  let write = mooncode_execute_tool_call(
    "session-tools",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-tools",
      "book_root": book_root,
      "tool": "write",
      "command_id": "cmd-write",
      "arguments": { "path": "tools/demo.txt", "content": "hello mooncode" },
    },
    now=@clock.Timestamp::from_ms(42L),
  )
  assert_true(
    mooncode_json_bool(
      mooncode_json_object_field_or_empty(write, "result"),
      "ok",
      default=false,
    ),
  )
  let edit = mooncode_execute_tool_call(
    "session-tools",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-tools",
      "book_root": book_root,
      "tool": "edit",
      "command_id": "cmd-edit",
      "arguments": {
        "path": "tools/demo.txt",
        "edits": [{ "old_string": "mooncode", "new_string": "MoonCode" }],
      },
    },
    now=@clock.Timestamp::from_ms(43L),
  )
  assert_true(
    mooncode_json_bool(
      mooncode_json_object_field_or_empty(edit, "result"),
      "ok",
      default=false,
    ),
  )
  let read = mooncode_execute_tool_call(
    "session-tools",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-tools",
      "book_root": book_root,
      "tool": "read",
      "command_id": "cmd-read",
      "arguments": { "path": "tools/demo.txt" },
    },
    now=@clock.Timestamp::from_ms(44L),
  )
  let result = mooncode_json_object_field_or_empty(read, "result")
  assert_eq(
    mooncode_json_string(result, "output", default=""),
    "hello MoonCode",
  )
  let event = mooncode_json_object_field_or_empty(read, "event")
  assert_eq(mooncode_json_string(event, "kind", default=""), "tool_result")
  let write_event = mooncode_json_object_field_or_empty(write, "event")
  assert_eq(mooncode_json_string(write_event, "lane", default=""), "diff")
  assert_eq(
    mooncode_json_string(write_event, "path", default=""),
    "tools/demo.txt",
  )
  assert_true(
    mooncode_json_string(write_event, "diff", default="").contains(
      "+++ b/tools/demo.txt",
    ),
  )
  let edit_event = mooncode_json_object_field_or_empty(edit, "event")
  assert_eq(mooncode_json_string(edit_event, "lane", default=""), "diff")
  assert_true(
    mooncode_json_string(edit_event, "diff", default="").contains(
      "-hello mooncode",
    ),
  )
}

///|
async test "mooncode native read supports inclusive line ranges" (
  t : @test.Test,
) {
  ignore(t)
  let book_root = @fsx.mkdtemp(
    @pathx.join(@os.tmpdir(), "moonclaw-mooncode-read-range-XXXXXX"),
  )
  @fsx.write_to_file(
    @pathx.join(book_root, "source.mbt"),
    "line one\nline two\nline three\nline four",
  )
  let read = mooncode_execute_tool_call(
    "session-read-range",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-read-range",
      "book_root": book_root,
      "tool": "read",
      "command_id": "cmd-read-range",
      "arguments": { "path": "source.mbt", "start_line": 2, "end_line": 3 },
    },
    now=@clock.Timestamp::from_ms(45L),
  )
  let result = mooncode_json_object_field_or_empty(read, "result")
  let metadata = mooncode_json_object_field_or_empty(result, "metadata")
  assert_eq(
    mooncode_json_string(result, "output", default=""),
    "line two\nline three",
  )
  assert_eq(mooncode_json_int(metadata, "start_line", default=0), 2)
  assert_eq(mooncode_json_int(metadata, "end_line", default=0), 3)
  assert_eq(mooncode_json_int(metadata, "line_count", default=0), 4)
  assert_true(mooncode_json_bool(metadata, "range_requested", default=false))
}

///|
async test "mooncode native patch tools apply and revert reviewed replacements" (
  t : @test.Test,
) {
  ignore(t)
  let book_root = @fsx.mkdtemp(
    @pathx.join(@os.tmpdir(), "moonclaw-mooncode-patch-tools-XXXXXX"),
  )
  @fsx.make_directory(
    @pathx.join(book_root, "tools"),
    recursive=true,
    exists_ok=true,
  )
  @fsx.write_to_file(
    @pathx.join(book_root, "tools/demo.txt"),
    "hello mooncode\n",
  )
  let apply = mooncode_execute_tool_call(
    "session-patch",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-patch",
      "book_root": book_root,
      "tool": "apply_patch",
      "command_id": "cmd-apply",
      "arguments": {
        "path": "tools/demo.txt",
        "before": "hello mooncode",
        "after": "hello MoonCode",
      },
    },
    now=@clock.Timestamp::from_ms(46L),
  )
  let apply_result = mooncode_json_object_field_or_empty(apply, "result")
  assert_true(mooncode_json_bool(apply_result, "ok", default=false))
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/demo.txt")),
    "hello MoonCode\n",
  )
  let apply_event = mooncode_json_object_field_or_empty(apply, "event")
  assert_eq(
    mooncode_json_string(apply_event, "kind", default=""),
    "runtime.patch_applied",
  )
  assert_eq(
    mooncode_json_string(apply_event, "event", default=""),
    "patch_applied",
  )
  assert_eq(mooncode_json_string(apply_event, "lane", default=""), "review")
  assert_true(
    mooncode_json_string(apply_event, "diff", default="").contains(
      "+hello MoonCode",
    ),
  )
  let revert = mooncode_execute_tool_call(
    "session-patch",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-patch",
      "book_root": book_root,
      "tool": "revert_patch",
      "command_id": "cmd-revert",
      "arguments": {
        "path": "tools/demo.txt",
        "before": "hello mooncode",
        "after": "hello MoonCode",
      },
    },
    now=@clock.Timestamp::from_ms(47L),
  )
  let revert_result = mooncode_json_object_field_or_empty(revert, "result")
  assert_true(mooncode_json_bool(revert_result, "ok", default=false))
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/demo.txt")),
    "hello mooncode\n",
  )
  let revert_event = mooncode_json_object_field_or_empty(revert, "event")
  assert_eq(
    mooncode_json_string(revert_event, "kind", default=""),
    "runtime.patch_reverted",
  )
  assert_eq(
    mooncode_json_string(revert_event, "event", default=""),
    "patch_reverted",
  )
}

///|
async test "mooncode native patch tools apply and revert unified diffs" (
  t : @test.Test,
) {
  ignore(t)
  let book_root = @fsx.mkdtemp(
    @pathx.join(@os.tmpdir(), "moonclaw-mooncode-unified-patch-XXXXXX"),
  )
  @fsx.make_directory(
    @pathx.join(book_root, "tools"),
    recursive=true,
    exists_ok=true,
  )
  @fsx.write_to_file(
    @pathx.join(book_root, "tools/diff.txt"),
    "alpha\nbeta\ngamma\n",
  )
  let diff = "--- a/tools/diff.txt\n+++ b/tools/diff.txt\n@@\n alpha\n-beta\n+Beta\n gamma\n"
  let apply = mooncode_execute_tool_call(
    "session-unified-patch",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-unified-patch",
      "book_root": book_root,
      "tool": "apply_patch",
      "command_id": "cmd-apply-unified",
      "arguments": { "path": ".", "diff": diff },
    },
    now=@clock.Timestamp::from_ms(48L),
  )
  let apply_result = mooncode_json_object_field_or_empty(apply, "result")
  assert_true(mooncode_json_bool(apply_result, "ok", default=false))
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/diff.txt")),
    "alpha\nBeta\ngamma\n",
  )
  let apply_event = mooncode_json_object_field_or_empty(apply, "event")
  assert_eq(
    mooncode_json_string(apply_event, "path", default=""),
    "tools/diff.txt",
  )
  assert_eq(
    mooncode_json_string(apply_event, "kind", default=""),
    "runtime.patch_applied",
  )
  let apply_metadata = mooncode_json_object_field_or_empty(
    mooncode_json_object_field_or_empty(apply_event, "tool_result"),
    "metadata",
  )
  assert_eq(
    mooncode_json_int(apply_metadata, "applied_hunk_count", default=0),
    1,
  )
  let revert = mooncode_execute_tool_call(
    "session-unified-patch",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-unified-patch",
      "book_root": book_root,
      "tool": "revert_patch",
      "command_id": "cmd-revert-unified",
      "arguments": { "diff": diff },
    },
    now=@clock.Timestamp::from_ms(49L),
  )
  let revert_result = mooncode_json_object_field_or_empty(revert, "result")
  assert_true(mooncode_json_bool(revert_result, "ok", default=false))
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/diff.txt")),
    "alpha\nbeta\ngamma\n",
  )
  let revert_event = mooncode_json_object_field_or_empty(revert, "event")
  assert_eq(
    mooncode_json_string(revert_event, "kind", default=""),
    "runtime.patch_reverted",
  )
}

///|
async test "mooncode native patch tools runs selected unified diff hunks" (
  t : @test.Test,
) {
  ignore(t)
  let book_root = @fsx.mkdtemp(
    @pathx.join(@os.tmpdir(), "moonclaw-mooncode-selected-hunk-XXXXXX"),
  )
  @fsx.make_directory(
    @pathx.join(book_root, "tools"),
    recursive=true,
    exists_ok=true,
  )
  @fsx.write_to_file(
    @pathx.join(book_root, "tools/hunks.txt"),
    "one\nalpha\n\nsecond\nbeta\n",
  )
  let diff = "--- a/tools/hunks.txt\n+++ b/tools/hunks.txt\n@@\n one\n-alpha\n+Alpha\n \n@@\n second\n-beta\n+Beta\n"
  let apply = mooncode_execute_tool_call(
    "session-selected-hunk",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-selected-hunk",
      "book_root": book_root,
      "tool": "apply_patch",
      "command_id": "cmd-apply-hunk-2",
      "arguments": { "context_path": "tools/hunks.txt#hunk-2", "diff": diff },
    },
    now=@clock.Timestamp::from_ms(54L),
  )
  let apply_result = mooncode_json_object_field_or_empty(apply, "result")
  assert_true(mooncode_json_bool(apply_result, "ok", default=false))
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/hunks.txt")),
    "one\nalpha\n\nsecond\nBeta\n",
  )
  let apply_event = mooncode_json_object_field_or_empty(apply, "event")
  assert_eq(
    mooncode_json_string(apply_event, "path", default=""),
    "tools/hunks.txt#hunk-2",
  )
  let apply_metadata = mooncode_json_object_field_or_empty(
    mooncode_json_object_field_or_empty(apply_event, "tool_result"),
    "metadata",
  )
  assert_eq(
    mooncode_json_string(apply_metadata, "file_path", default=""),
    "tools/hunks.txt",
  )
  assert_eq(
    mooncode_json_string(apply_metadata, "hunk_control_scope", default=""),
    "selected-hunk",
  )
  assert_eq(
    mooncode_json_int(apply_metadata, "selected_hunk_index", default=0),
    2,
  )
  assert_eq(
    mooncode_json_int(apply_metadata, "applied_hunk_count", default=0),
    1,
  )
  assert_eq(
    mooncode_json_int(apply_metadata, "available_hunk_count", default=0),
    2,
  )
  let revert = mooncode_execute_tool_call(
    "session-selected-hunk",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-selected-hunk",
      "book_root": book_root,
      "tool": "revert_patch",
      "command_id": "cmd-revert-hunk-2",
      "arguments": { "context_path": "tools/hunks.txt#hunk-2", "diff": diff },
    },
    now=@clock.Timestamp::from_ms(55L),
  )
  let revert_result = mooncode_json_object_field_or_empty(revert, "result")
  assert_true(mooncode_json_bool(revert_result, "ok", default=false))
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/hunks.txt")),
    "one\nalpha\n\nsecond\nbeta\n",
  )
  let revert_event = mooncode_json_object_field_or_empty(revert, "event")
  assert_eq(
    mooncode_json_string(revert_event, "path", default=""),
    "tools/hunks.txt#hunk-2",
  )
  assert_eq(
    mooncode_json_string(revert_event, "kind", default=""),
    "runtime.patch_reverted",
  )
}

///|
async test "mooncode native patch tools apply and revert unified patchsets" (
  t : @test.Test,
) {
  ignore(t)
  let book_root = @fsx.mkdtemp(
    @pathx.join(@os.tmpdir(), "moonclaw-mooncode-patchset-XXXXXX"),
  )
  @fsx.make_directory(
    @pathx.join(book_root, "tools"),
    recursive=true,
    exists_ok=true,
  )
  @fsx.write_to_file(@pathx.join(book_root, "tools/one.txt"), "one\nalpha\n")
  @fsx.write_to_file(@pathx.join(book_root, "tools/two.txt"), "two\nbeta\n")
  let diff = "--- a/tools/one.txt\n+++ b/tools/one.txt\n@@\n one\n-alpha\n+Alpha\n--- a/tools/two.txt\n+++ b/tools/two.txt\n@@\n two\n-beta\n+Beta\n"
  let apply = mooncode_execute_tool_call(
    "session-patchset",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-patchset",
      "book_root": book_root,
      "tool": "apply_patch",
      "command_id": "cmd-apply-patchset",
      "arguments": {
        "path": "tools/one.txt",
        "before": "one\nalpha\n",
        "after": "one\nAlpha\n",
        "diff": diff,
      },
    },
    now=@clock.Timestamp::from_ms(50L),
  )
  let apply_result = mooncode_json_object_field_or_empty(apply, "result")
  assert_true(mooncode_json_bool(apply_result, "ok", default=false))
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/one.txt")),
    "one\nAlpha\n",
  )
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/two.txt")),
    "two\nBeta\n",
  )
  let apply_event = mooncode_json_object_field_or_empty(apply, "event")
  assert_eq(mooncode_json_string(apply_event, "path", default=""), "patchset")
  assert_eq(
    mooncode_json_string(apply_event, "kind", default=""),
    "runtime.patch_applied",
  )
  let apply_metadata = mooncode_json_object_field_or_empty(
    mooncode_json_object_field_or_empty(apply_event, "tool_result"),
    "metadata",
  )
  assert_eq(
    mooncode_json_int(apply_metadata, "patched_file_count", default=0),
    2,
  )
  assert_eq(
    mooncode_json_int(apply_metadata, "applied_hunk_count", default=0),
    2,
  )
  let revert = mooncode_execute_tool_call(
    "session-patchset",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-patchset",
      "book_root": book_root,
      "tool": "revert_patch",
      "command_id": "cmd-revert-patchset",
      "arguments": { "diff": diff },
    },
    now=@clock.Timestamp::from_ms(51L),
  )
  let revert_result = mooncode_json_object_field_or_empty(revert, "result")
  assert_true(mooncode_json_bool(revert_result, "ok", default=false))
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/one.txt")),
    "one\nalpha\n",
  )
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/two.txt")),
    "two\nbeta\n",
  )
  let revert_event = mooncode_json_object_field_or_empty(revert, "event")
  assert_eq(
    mooncode_json_string(revert_event, "kind", default=""),
    "runtime.patch_reverted",
  )
}

///|
/// Validate every file before committing any member of a multi-file patchset.
async test "mooncode patchset validation is atomic across files" (
  t : @test.Test,
) {
  ignore(t)
  let book_root = @fsx.mkdtemp(
    @pathx.join(@os.tmpdir(), "moonclaw-mooncode-patchset-atomic-XXXXXX"),
  )
  @fsx.make_directory(
    @pathx.join(book_root, "tools"),
    recursive=true,
    exists_ok=true,
  )
  let one = @pathx.join(book_root, "tools/one.txt")
  let two = @pathx.join(book_root, "tools/two.txt")
  @fsx.write_to_file(one, "one\nalpha\n")
  @fsx.write_to_file(two, "two\nbeta\n")
  let diff = "--- a/tools/one.txt\n+++ b/tools/one.txt\n@@\n one\n-alpha\n+Alpha\n--- a/tools/two.txt\n+++ b/tools/two.txt\n@@\n two\n-missing\n+Beta\n"
  let execution = mooncode_execute_tool_call(
    "session-patchset-atomic",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-patchset-atomic",
      "book_root": book_root,
      "tool": "apply_patch",
      "command_id": "cmd-apply-patchset-atomic",
      "arguments": { "diff": diff },
    },
    now=@clock.Timestamp::from_ms(52L),
  )
  let result = mooncode_json_object_field_or_empty(execution, "result")
  assert_false(mooncode_json_bool(result, "ok", default=true))
  assert_eq(@fsx.read_file(one), "one\nalpha\n")
  assert_eq(@fsx.read_file(two), "two\nbeta\n")
}

///|
async test "mooncode unified patch rejects apply-patch envelopes before reading path" (
  t : @test.Test,
) {
  ignore(t)
  let book_root = @fsx.mkdtemp(
    @pathx.join(@os.tmpdir(), "moonclaw-mooncode-patch-envelope-XXXXXX"),
  )
  let execution = mooncode_execute_tool_call(
    "session-patch-envelope",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-patch-envelope",
      "book_root": book_root,
      "tool": "apply_patch",
      "command_id": "cmd-patch-envelope",
      "arguments": {
        "path": ".",
        "diff": "*** Begin Patch\n*** Update File: demo.txt\n@@\n-old\n+new\n*** End Patch",
      },
    },
    now=@clock.Timestamp::from_ms(4901L),
  )
  let result = mooncode_json_object_field_or_empty(execution, "result")
  assert_false(mooncode_json_bool(result, "ok", default=true))
  assert_true(
    mooncode_json_string(result, "message", default="").contains(
      "must use unified diff syntax",
    ),
  )
}

///|
async test "mooncode native patchsets runs selected file hunks" (t : @test.Test) {
  ignore(t)
  let book_root = @fsx.mkdtemp(
    @pathx.join(@os.tmpdir(), "moonclaw-mooncode-patchset-hunk-XXXXXX"),
  )
  @fsx.make_directory(
    @pathx.join(book_root, "tools"),
    recursive=true,
    exists_ok=true,
  )
  @fsx.write_to_file(@pathx.join(book_root, "tools/one.txt"), "one\nalpha\n")
  @fsx.write_to_file(
    @pathx.join(book_root, "tools/two.txt"),
    "first\nbeta\n\nsecond\ngamma\n",
  )
  let diff = "--- a/tools/one.txt\n+++ b/tools/one.txt\n@@\n one\n-alpha\n+Alpha\n--- a/tools/two.txt\n+++ b/tools/two.txt\n@@\n first\n-beta\n+Beta\n \n@@\n second\n-gamma\n+Gamma\n"
  let apply = mooncode_execute_tool_call(
    "session-patchset-hunk",
    book_root,
    {
      "protocol": mooncode_protocol_version(),
      "session_id": "session-patchset-hunk",
      "book_root": book_root,
      "tool": "apply_patch",
      "command_id": "cmd-apply-patchset-hunk",
      "arguments": { "context_path": "tools/two.txt#hunk-2", "diff": diff },
    },
    now=@clock.Timestamp::from_ms(56L),
  )
  let apply_result = mooncode_json_object_field_or_empty(apply, "result")
  assert_true(mooncode_json_bool(apply_result, "ok", default=false))
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/one.txt")),
    "one\nalpha\n",
  )
  assert_eq(
    @fsx.read_file(@pathx.join(book_root, "tools/two.txt")),
    "first\nbeta\n\nsecond\nGamma\n",
  )
  let apply_event = mooncode_json_object_field_or_empty(apply, "event")
  assert_eq(
    mooncode_json_string(apply_event, "path", default=""),
    "tools/two.txt#hunk-2",
  )
  let apply_metadata = mooncode_json_object_field_or_empty(
    mooncode_json_object_field_or_empty(apply_event, "tool_result"),
    "metadata",
  )
  assert_eq(
    mooncode_json_int(apply_metadata, "patched_file_count", default=0),
    1,
  )
  assert_eq(
    mooncode_json_int(apply_metadata, "applied_hunk_count", default=0),
    1,
  )
  assert_eq(
    mooncode_json_string(apply_metadata, "hunk_control_scope", default=""),
    "selected-hunk",
  )
}

///|
fn mooncode_runtime_tool_policy(call : Json) -> @mooncode_tools.Policy {
  @mooncode_tools.classify(
    mooncode_json_string(call, "tool", default=""),
    mooncode_json_object_field_or_empty(call, "arguments"),
  )
}
