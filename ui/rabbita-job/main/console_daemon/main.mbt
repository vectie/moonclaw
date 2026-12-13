///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  put,
  lookup,
  truthy,
  string,
  same,
  combine,
  obj,
  sequence,
  fallback,
  then_value,
  default_value,
  type_name,
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
  absent,
}

///|
let event_source : Ref[V] = Ref(undef())

///|
let current_task_id : Ref[V] = Ref(undef())

///|
let tasks : Ref[V] = Ref(undef())

///|
let models : Ref[V] = Ref(undef())

///|
let available_tools : Ref[V] = Ref(undef())

///|
let queued_messages : Ref[V] = Ref(undef())

///|
let queue_panel : Ref[V] = Ref(undef())

///|
let queue_header : Ref[V] = Ref(undef())

///|
let queue_list : Ref[V] = Ref(undef())

///|
let queue_count : Ref[V] = Ref(undef())

///|
let queue_toggle : Ref[V] = Ref(undef())

///|
let auth_status : Ref[V] = Ref(undef())

///|
let task_list_div : Ref[V] = Ref(undef())

///|
let messages_div : Ref[V] = Ref(undef())

///|
let status_div : Ref[V] = Ref(undef())

///|
let message_input : Ref[V] = Ref(undef())

///|
let send_btn : Ref[V] = Ref(undef())

///|
let create_task_btn : Ref[V] = Ref(undef())

///|
let create_task_modal : Ref[V] = Ref(undef())

///|
let confirm_create_btn : Ref[V] = Ref(undef())

///|
let cancel_create_btn : Ref[V] = Ref(undef())

///|
let task_view : Ref[V] = Ref(undef())

///|
let no_task_selected : Ref[V] = Ref(undef())

///|
let cancel_btn : Ref[V] = Ref(undef())

///|
let modules_btn : Ref[V] = Ref(undef())

///|
let modules_modal : Ref[V] = Ref(undef())

///|
let close_modules_btn : Ref[V] = Ref(undef())

///|
let modules_list : Ref[V] = Ref(undef())

///|
fn toggle_section(section_name : V) -> V {
  let content : V = call(global_value("document"), "getElementById", [
    v(string(section_name) + "Content"),
  ])
  let toggle : V = call(global_value("document"), "getElementById", [
    v(string(section_name) + "Toggle"),
  ])
  if truthy(then_value(content, () => toggle)) {
    call(prop(content, "classList"), "toggle", [v("expanded")]) |> ignore
    put(
      toggle,
      "textContent",
      if truthy(call(prop(content, "classList"), "contains", [v("expanded")])) {
        v("▲")
      } else {
        v("▼")
      },
    )
    |> ignore
  }
  undef()
}

///|
fn toggle_queue_panel() -> V {
  call(prop(queue_panel.val, "classList"), "toggle", [v("expanded")]) |> ignore
  put(
    queue_toggle.val,
    "textContent",
    if truthy(
        call(prop(queue_panel.val, "classList"), "contains", [v("expanded")]),
      ) {
      v("▲")
    } else {
      v("▼")
    },
  )
  |> ignore
  undef()
}

///|
fn update_queue_display() -> V {
  if truthy(
      fallback(
        fallback(v(!truthy(queue_count.val)), () => v(!truthy(queue_list.val))),
        () => v(!truthy(queue_panel.val)),
      ),
    ) {
    return undef()
  }
  put(queue_count.val, "textContent", prop(queued_messages.val, "length"))
  |> ignore
  if truthy(v(same(prop(queued_messages.val, "length"), v(0)))) {
    put(
      queue_list.val,
      "innerHTML",
      v("<div class=\"no-queue-items\">No queued messages</div>"),
    )
    |> ignore
  } else {
    put(
      queue_list.val,
      "innerHTML",
      call(
        call(queued_messages.val, "map", [
          v(fn(item : V) -> V {
            let content : V = extract_message_content(prop(item, "message"))
            let preview : V = if truthy(v(scalar(content, "length") > 100.0)) {
              combine(call(content, "substring", [v(0), v(100)]), v("..."))
            } else {
              content
            }
            return v(
              "\n          <div class=\"queue-item\">\n            <div class=\"queue-item-id\">ID: " +
              string(escape_html(prop(item, "id"))) +
              "</div>\n            <div class=\"queue-item-content\">" +
              string(escape_html(preview)) +
              "</div>\n          </div>\n        ",
            )
          }),
        ]),
        "join",
        [v("")],
      ),
    )
    |> ignore
  }
  if truthy(
      then_value(v(scalar(queued_messages.val, "length") > 0.0), () => {
        v(
          !truthy(
            call(prop(queue_panel.val, "classList"), "contains", [v("expanded")]),
          ),
        )
      }),
    ) {
    toggle_queue_panel() |> ignore
  }
  undef()
}

///|
fn escape_html(text : V) -> V {
  let div : V = call(global_value("document"), "createElement", [v("div")])
  put(div, "textContent", text) |> ignore
  return prop(div, "innerHTML")
}

///|
fn get_status_badge(status : V) -> V {
  if truthy(v(same(status, v("generating")))) {
    return v(
      "<span style=\"display: inline-block; width: 8px; height: 8px; border-radius: 50%; background: #f39c12; margin-left: 8px;\" title=\"Busy\"></span>",
    )
  } else if truthy(v(same(status, v("idle")))) {
    return v(
      "<span style=\"display: inline-block; width: 8px; height: 8px; border-radius: 50%; background: #27ae60; margin-left: 8px;\" title=\"Idle\"></span>",
    )
  }
  return v("")
}

///|
fn format_timestamp(timestamp : V) -> V {
  if truthy(v(!truthy(timestamp))) {
    return v("")
  }
  let date : V = make(global_value("Date"), [timestamp])
  return call(date, "toLocaleTimeString", [])
}

///|
fn format_tool_call_arguments(name : V, args : V) -> V {
  if truthy(prop(args, "path")) {
    return v(
      "<span class=\"tool-name\">&lt;" +
      string(name) +
      " path=\"" +
      string(escape_html(prop(args, "path"))) +
      "\"&gt;</span>",
    )
  } else if truthy(prop(args, "command")) {
    return v(
      "<span class=\"tool-name\">&lt;" +
      string(name) +
      " command=\"" +
      string(escape_html(prop(args, "command"))) +
      "\"&gt;</span>",
    )
  } else {
    return v("<span class=\"tool-name\">&lt;" + string(name) + "&gt;</span>")
  }
}

///|
fn _format_message_role(message : V) -> V {
  if truthy(v(same(prop(message, "role"), v("user")))) {
    return v("User")
  }
  if truthy(v(same(prop(message, "role"), v("assistant")))) {
    return v("Assistant")
  }
  if truthy(v(same(prop(message, "role"), v("system")))) {
    return v("System")
  }
  if truthy(v(same(prop(message, "role"), v("tool")))) {
    return v("Tool")
  }
  return prop(message, "role")
}

///|
fn extract_message_content(message : V) -> V {
  if truthy(v(same(v(type_name(prop(message, "content"))), v("string")))) {
    return prop(message, "content")
  }
  if truthy(call(global_value("Array"), "isArray", [prop(message, "content")])) {
    return call(
      call(
        call(prop(message, "content"), "filter", [
          v(fn(part : V) -> V { return v(same(prop(part, "type"), v("text"))) }),
        ]),
        "map",
        [v(fn(part : V) -> V { return prop(part, "text") })],
      ),
      "join",
      [v("")],
    )
  }
  return v("")
}

///|
fn format_log_entry(data : V) -> V {
  let desc : V = fallback(prop(data, "desc"), () => obj([]))
  let timestamp : V = if truthy(prop(data, "time")) {
    format_timestamp(prop(data, "time"))
  } else {
    v("")
  }
  let variant_code = prop(desc, "msg")
  if same(variant_code, v("ModelLoaded")) {
    let model_name : V = if truthy(
        call(global_value("Array"), "isArray", [prop(desc, "name")]),
      ) {
      lookup(prop(desc, "name"), v(0))
    } else {
      prop(desc, "name")
    }
    return v(
      "\n        <div class=\"log-entry model-loaded\">\n          <div class=\"log-header\">\n            <span class=\"log-type\">System Information</span>\n            " +
      string(
        if truthy(timestamp) {
          v("<span class=\"timestamp\">" + string(timestamp) + "</span>")
        } else {
          v("")
        },
      ) +
      "\n          </div>\n          <div class=\"log-content\">Model: " +
      string(escape_html(model_name)) +
      "</div>\n        </div>\n      ",
    )
  } else if same(variant_code, v("UserMessage")) {
    let content : V = call(prop(desc, "content"), "trim", [])
    let first_line : V = call(call(content, "split", [v("\n")]), "find", [
      v(fn(line : V) -> V { return call(line, "trim", []) }),
    ])
    let title : V = if truthy(first_line) {
      v("User: " + string(first_line))
    } else {
      v("User")
    }
    return v(
      "\n        <div class=\"log-entry message-added\">\n          <div class=\"log-header\">\n            <span class=\"log-type\">" +
      string(escape_html(title)) +
      "</span>\n            " +
      string(
        if truthy(timestamp) {
          v("<span class=\"timestamp\">" + string(timestamp) + "</span>")
        } else {
          v("")
        },
      ) +
      "\n          </div>\n          <div class=\"log-content\">\n            <details open>\n              <summary>Show content</summary>\n              <pre>" +
      string(escape_html(content)) +
      "</pre>\n            </details>\n          </div>\n        </div>\n      ",
    )
  } else if same(variant_code, v("SystemPromptSet")) {
    return v("")
  } else if same(variant_code, v("AssistantMessage")) {
    let content : V = call(
      fallback(prop(desc, "content"), () => v("")),
      "trim",
      [],
    )
    let first_line : V = call(call(content, "split", [v("\n")]), "find", [
      v(fn(line : V) -> V { return call(line, "trim", []) }),
    ])
    let title : V = if truthy(first_line) {
      v("Assistant: " + string(first_line))
    } else {
      v("Assistant")
    }
    let mut tool_calls_html : V = v("")
    if truthy(
        then_value(prop(desc, "tool_calls"), () => {
          v(scalar(prop(desc, "tool_calls"), "length") > 0.0)
        }),
      ) {
      ({
        tool_calls_html = call(
          call(prop(desc, "tool_calls"), "map", [
            v(fn(tool_call : V) -> V {
              let args : V = call(global_value("JSON"), "parse", [
                fallback(prop(prop(tool_call, "function"), "arguments"), () => {
                  v("{}")
                }),
              ])
              return v(
                "\n            <div class=\"tool-call\">\n              <div class=\"tool-header\">\n                " +
                string(
                  format_tool_call_arguments(
                    prop(prop(tool_call, "function"), "name"),
                    args,
                  ),
                ) +
                "\n              </div>\n              <details>\n                <summary>Show arguments</summary>\n                <pre class=\"tool-args\">" +
                string(
                  escape_html(
                    call(global_value("JSON"), "stringify", [args, absent, v(2)]),
                  ),
                ) +
                "</pre>\n              </details>\n            </div>\n          ",
              )
            }),
          ]),
          "join",
          [v("")],
        )
        tool_calls_html
      })
      |> ignore
    }
    return v(
      "\n        <div class=\"log-entry request-completed\">\n          <div class=\"log-header\">\n            <span class=\"log-type\">" +
      string(escape_html(title)) +
      "</span>\n            " +
      string(
        if truthy(timestamp) {
          v("<span class=\"timestamp\">" + string(timestamp) + "</span>")
        } else {
          v("")
        },
      ) +
      "\n          </div>\n          " +
      string(
        if truthy(content) {
          v(
            "<div class=\"log-content\">\n                  <details open>\n                    <summary>Show content</summary>\n                    <pre>" +
            string(escape_html(content)) +
            "</pre>\n                  </details>\n                </div>",
          )
        } else {
          v("")
        },
      ) +
      "\n          " +
      string(tool_calls_html) +
      "\n        </div>\n      ",
    )
  } else if same(variant_code, v("PostToolCall")) {
    let tool_call : V = prop(desc, "tool_call")
    let name : V = if truthy(
        then_value(tool_call, () => prop(tool_call, "function")),
      ) {
      prop(prop(tool_call, "function"), "name")
    } else {
      fallback(prop(desc, "name"), () => v("unknown"))
    }
    let text : V = fallback(
      fallback(prop(desc, "rendered"), () => prop(desc, "text")),
      () => v(""),
    )
    let has_error : V = v(!same(prop(desc, "error"), undef()))
    let has_result : V = v(!same(prop(desc, "result"), undef()))
    let mut title_prefix : V = v("Tool call result")
    if truthy(has_error) {
      ({
        title_prefix = v("❌ Tool call error")
        title_prefix
      })
      |> ignore
    }
    let mut title_suffix : V = v("&lt;" + string(name) + "&gt;")
    if truthy(then_value(has_result, () => prop(desc, "result"))) {
      let result_value : V = prop(desc, "result")
      let result_value : V = if truthy(
          then_value(call(global_value("Array"), "isArray", [result_value]), () => {
            v(scalar(result_value, "length") > 1.0)
          }),
        ) {
        lookup(result_value, v(1))
      } else {
        result_value
      }
      if truthy(
          then_value(
            then_value(v(same(name, v("execute_command"))), () => result_value),
            () => prop(result_value, "command"),
          ),
        ) {
        ({
          title_suffix = v(
            "&lt;" +
            string(name) +
            " command=\"" +
            string(escape_html(prop(result_value, "command"))) +
            "\"&gt;",
          )
          title_suffix
        })
        |> ignore
        if truthy(v(!same(prop(result_value, "status"), v(0)))) {
          ({
            title_prefix = v("❌ Tool call error")
            title_prefix
          })
          |> ignore
        }
      } else if truthy(
          then_value(result_value, () => prop(result_value, "path")),
        ) {
        ({
          title_suffix = v(
            "&lt;" +
            string(name) +
            " path=\"" +
            string(escape_html(prop(result_value, "path"))) +
            "\"&gt;",
          )
          title_suffix
        })
        |> ignore
      }
    } else if truthy(then_value(has_error, () => prop(desc, "error"))) {
      let _error_value : V = if truthy(
          then_value(
            call(global_value("Array"), "isArray", [prop(desc, "error")]),
            () => v(scalar(prop(desc, "error"), "length") > 1.0),
          ),
        ) {
        lookup(prop(desc, "error"), v(1))
      } else {
        prop(desc, "error")
      }
    }
    return v(
      "\n        <div class=\"log-entry post-tool-call " +
      string(if truthy(has_error) { v("error") } else { v("") }) +
      "\">\n          <div class=\"log-header\">\n            <span class=\"log-type\">" +
      string(title_prefix) +
      ": " +
      string(title_suffix) +
      "</span>\n            " +
      string(
        if truthy(timestamp) {
          v("<span class=\"timestamp\">" + string(timestamp) + "</span>")
        } else {
          v("")
        },
      ) +
      "\n          </div>\n          <div class=\"log-content\">\n            <details open>\n              <summary>Output</summary>\n              <pre class=\"tool-output\">" +
      string(escape_html(text)) +
      "</pre>\n            </details>\n          </div>\n        </div>\n      ",
    )
  } else {
    return v(
      "\n        <div class=\"log-entry generic\">\n          <div class=\"log-header\">\n            <span class=\"log-type\">" +
      string(escape_html(fallback(prop(desc, "msg"), () => v("Unknown")))) +
      "</span>\n            " +
      string(
        if truthy(timestamp) {
          v("<span class=\"timestamp\">" + string(timestamp) + "</span>")
        } else {
          v("")
        },
      ) +
      "\n          </div>\n          <div class=\"log-content\">\n            <details>\n              <summary>Show details</summary>\n              <pre>" +
      string(
        escape_html(
          call(global_value("JSON"), "stringify", [desc, absent, v(2)]),
        ),
      ) +
      "</pre>\n            </details>\n          </div>\n        </div>\n      ",
    )
  }
  undef()
}

///|
fn add_message(text : V, arg_1 : V) -> V {
  let _type_value : V = default_value(arg_1, () => v("info"))
  let msg : V = call(global_value("document"), "createElement", [v("div")])
  put(msg, "className", v("message")) |> ignore
  let time : V = call(make(global_value("Date"), []), "toLocaleTimeString", [])
  put(
    msg,
    "innerHTML",
    v("<span class=\"time\">[" + string(time) + "]</span> " + string(text)),
  )
  |> ignore
  call(messages_div.val, "appendChild", [msg]) |> ignore
  put(messages_div.val, "scrollTop", prop(messages_div.val, "scrollHeight"))
  |> ignore
  undef()
}

///|
fn load_models() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [v("/v1/models")])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v("Failed to load models: " + string(prop(response, "statusText"))),
          ]),
        )
      }
      let data : V = wait(() => call(response, "json", []))
      @host.checked(() => {
        models.val = fallback(prop(data, "models"), () => sequence([]))
        models.val
      })
      |> ignore
      @host.checked(() => populate_model_select()) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          call(global_value("console"), "error", [
            v("Error loading models:"),
            error_value,
          ])
        })
        |> ignore
        @host.checked(() => {
          models.val = sequence([])
          models.val
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn populate_model_select() -> V {
  let model_select : V = call(global_value("document"), "getElementById", [
    v("taskModel"),
  ])
  if truthy(v(!truthy(model_select))) {
    return undef()
  }
  put(model_select, "innerHTML", v("")) |> ignore
  let default_option : V = call(global_value("document"), "createElement", [
    v("option"),
  ])
  put(default_option, "value", v("")) |> ignore
  put(default_option, "textContent", v("Default")) |> ignore
  call(model_select, "appendChild", [default_option]) |> ignore
  if truthy(v(same(prop(models.val, "length"), v(0)))) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", v("anthropic/claude-sonnet-4.5")) |> ignore
    put(option, "textContent", v("anthropic/claude-sonnet-4.5")) |> ignore
    call(model_select, "appendChild", [option]) |> ignore
    return undef()
  }
  call(models.val, "forEach", [
    v(fn(model : V) -> V {
      let option : V = call(global_value("document"), "createElement", [
        v("option"),
      ])
      put(option, "value", prop(model, "name")) |> ignore
      put(option, "textContent", prop(model, "name")) |> ignore
      call(model_select, "appendChild", [option]) |> ignore
      undef()
    }),
  ])
  |> ignore
  undef()
}

///|
fn load_tasks() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [v("/v1/tasks")])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v("Failed to load tasks: " + string(prop(response, "statusText"))),
          ]),
        )
      }
      let data : V = wait(() => call(response, "json", []))
      @host.checked(() => {
        tasks.val = fallback(prop(data, "tasks"), () => sequence([]))
        tasks.val
      })
      |> ignore
      @host.checked(() => render_task_list()) |> ignore
      if truthy(
          then_value(v(scalar(tasks.val, "length") > 0.0), () => {
            v(!truthy(current_task_id.val))
          }),
        ) {
        @host.checked(() => select_task(prop(lookup(tasks.val, v(0)), "id")))
        |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          call(global_value("console"), "error", [
            v("Error loading tasks:"),
            error_value,
          ])
        })
        |> ignore
        @host.checked(() => {
          show_error(
            combine(v("Failed to load tasks: "), prop(error_value, "message")),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn render_task_list() -> V {
  put(task_list_div.val, "innerHTML", v("")) |> ignore
  if truthy(v(same(prop(tasks.val, "length"), v(0)))) {
    let empty_msg : V = call(global_value("document"), "createElement", [
      v("div"),
    ])
    put(prop(empty_msg, "style"), "padding", v("20px")) |> ignore
    put(prop(empty_msg, "style"), "color", v("#95a5a6")) |> ignore
    put(prop(empty_msg, "style"), "textAlign", v("center")) |> ignore
    put(empty_msg, "textContent", v("No tasks yet")) |> ignore
    call(task_list_div.val, "appendChild", [empty_msg]) |> ignore
    return undef()
  }
  call(tasks.val, "forEach", [
    v(fn(task : V) -> V {
      let task_item : V = call(global_value("document"), "createElement", [
        v("div"),
      ])
      put(task_item, "className", v("task-item")) |> ignore
      put(prop(task_item, "dataset"), "taskId", prop(task, "id")) |> ignore
      if truthy(v(same(prop(task, "id"), current_task_id.val))) {
        call(prop(task_item, "classList"), "add", [v("active")]) |> ignore
      }
      let status_badge : V = get_status_badge(prop(task, "status"))
      put(
        task_item,
        "innerHTML",
        v(
          "\n      <div class=\"task-name\">" +
          string(escape_html(prop(task, "name"))) +
          " " +
          string(status_badge) +
          "</div>\n      <div class=\"task-cwd\">" +
          string(escape_html(prop(task, "cwd"))) +
          "</div>\n    ",
        ),
      )
      |> ignore
      call(task_item, "addEventListener", [
        v("click"),
        v(fn() -> V { return select_task(prop(task, "id")) }),
      ])
      |> ignore
      call(task_list_div.val, "appendChild", [task_item]) |> ignore
      undef()
    }),
  ])
  |> ignore
  undef()
}

///|
fn select_task(task_id : V) -> V {
  if truthy(v(same(current_task_id.val, task_id))) {
    return undef()
  }
  if truthy(event_source.val) {
    call(event_source.val, "close", []) |> ignore
    ({
      event_source.val = absent
      event_source.val
    })
    |> ignore
  }
  ({
    current_task_id.val = task_id
    current_task_id.val
  })
  |> ignore
  put(messages_div.val, "innerHTML", v("")) |> ignore
  ({
    queued_messages.val = sequence([])
    queued_messages.val
  })
  |> ignore
  update_queue_display() |> ignore
  render_task_list() |> ignore
  put(prop(no_task_selected.val, "style"), "display", v("none")) |> ignore
  call(prop(task_view.val, "classList"), "add", [v("active")]) |> ignore
  load_tools() |> ignore
  load_system_prompt() |> ignore
  connect_to_task(task_id) |> ignore
  undef()
}

///|
fn connect_to_task(task_id : V) -> V {
  let task : V = call(tasks.val, "find", [
    v(fn(t : V) -> V { return v(same(prop(t, "id"), task_id)) }),
  ])
  if truthy(v(!truthy(task))) {
    return undef()
  }
  ({
    event_source.val = make(global_value("EventSource"), [
      v("/v1/task/" + string(task_id) + "/events"),
    ])
    event_source.val
  })
  |> ignore
  put(
    event_source.val,
    "onopen",
    v(fn() -> V {
      put(
        status_div.val,
        "textContent",
        v("Status: Connected to " + string(prop(task, "name"))),
      )
      |> ignore
      put(prop(status_div.val, "style"), "color", v("#1abc9c")) |> ignore
      add_message(
        v("✓ Connected to task: " + string(prop(task, "name"))),
        undef(),
      )
      |> ignore
      undef()
    }),
  )
  |> ignore
  call(event_source.val, "addEventListener", [
    v("maria.history"),
    v(fn(event : V) -> V {
      let history_data : V = call(global_value("JSON"), "parse", [
        prop(event, "data"),
      ])
      if truthy(
          v(!truthy(call(global_value("Array"), "isArray", [history_data]))),
        ) {
        call(global_value("console"), "error", [
          v("Expected array for maria.history event, got:"),
          history_data,
        ])
        |> ignore
        return undef()
      }
      put(messages_div.val, "innerHTML", v("")) |> ignore
      call(history_data, "forEach", [
        v(fn(data : V) -> V {
          let desc : V = fallback(prop(data, "desc"), () => obj([]))
          if truthy(v(same(prop(desc, "msg"), v("TokenCounted")))) {
            return undef()
          }
          let formatted_html : V = format_log_entry(data)
          let log_div : V = call(global_value("document"), "createElement", [
            v("div"),
          ])
          put(log_div, "innerHTML", formatted_html) |> ignore
          call(messages_div.val, "appendChild", [log_div]) |> ignore
          undef()
        }),
      ])
      |> ignore
      put(messages_div.val, "scrollTop", prop(messages_div.val, "scrollHeight"))
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(event_source.val, "addEventListener", [
    v("maria.queued_messages.synchronized"),
    v(fn(event : V) -> V {
      let data : V = call(global_value("JSON"), "parse", [prop(event, "data")])
      if truthy(v(!truthy(call(global_value("Array"), "isArray", [data])))) {
        call(global_value("console"), "error", [
          v("Expected array for maria.queued_messages.synchronized event, got:"),
          data,
        ])
        |> ignore
        return undef()
      }
      ({
        queued_messages.val = data
        queued_messages.val
      })
      |> ignore
      update_queue_display() |> ignore
      add_message(
        v(
          "✓ Queue synchronized: " +
          string(prop(queued_messages.val, "length")) +
          " message(s)",
        ),
        undef(),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(event_source.val, "addEventListener", [
    v("maria"),
    v(fn(event : V) -> V {
      let data : V = call(global_value("JSON"), "parse", [prop(event, "data")])
      let desc : V = fallback(prop(data, "desc"), () => obj([]))
      if truthy(v(same(prop(desc, "msg"), v("TokenCounted")))) {
        return undef()
      }
      if truthy(v(same(prop(desc, "msg"), v("MessageQueued")))) {
        call(queued_messages.val, "push", [
          obj([
            (
              "id",
              if truthy(prop(desc, "message")) {
                prop(prop(desc, "message"), "id")
              } else {
                prop(data, "id")
              },
            ),
            ("message", prop(desc, "message")),
          ]),
        ])
        |> ignore
        update_queue_display() |> ignore
      } else if truthy(v(same(prop(desc, "msg"), v("MessageUnqueued")))) {
        let unqueued_id : V = if truthy(prop(desc, "message")) {
          prop(prop(desc, "message"), "id")
        } else {
          prop(data, "id")
        }
        ({
          queued_messages.val = call(queued_messages.val, "filter", [
            v(fn(item : V) -> V {
              return v(!same(prop(item, "id"), unqueued_id))
            }),
          ])
          queued_messages.val
        })
        |> ignore
        update_queue_display() |> ignore
      }
      let formatted_html : V = format_log_entry(data)
      let log_div : V = call(global_value("document"), "createElement", [
        v("div"),
      ])
      put(log_div, "innerHTML", formatted_html) |> ignore
      call(messages_div.val, "appendChild", [log_div]) |> ignore
      put(messages_div.val, "scrollTop", prop(messages_div.val, "scrollHeight"))
      |> ignore
      undef()
    }),
  ])
  |> ignore
  put(
    event_source.val,
    "onerror",
    v(fn(_error_value : V) -> V {
      put(
        status_div.val,
        "textContent",
        v("Status: Error/Disconnected from " + string(prop(task, "name"))),
      )
      |> ignore
      put(prop(status_div.val, "style"), "color", v("#e74c3c")) |> ignore
      add_message(v("✗ Connection error"), undef()) |> ignore
      undef()
    }),
  )
  |> ignore
  undef()
}

///|
fn create_task(name : V, model : V, cwd : V, message : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let body : V = obj([])
      if truthy(name) {
        @host.checked(() => put(body, "name", name)) |> ignore
      }
      if truthy(model) {
        @host.checked(() => put(body, "model", model)) |> ignore
      }
      if truthy(cwd) {
        @host.checked(() => put(body, "cwd", cwd)) |> ignore
      }
      if truthy(message) {
        @host.checked(() => {
          put(body, "message", obj([("role", v("user")), ("content", message)]))
        })
        |> ignore
      }
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/task"),
          obj([
            ("method", v("POST")),
            ("headers", obj([("Content-Type", v("application/json"))])),
            ("body", call(global_value("JSON"), "stringify", [body])),
          ]),
        ])
      })
      if truthy(
          then_value(v(!truthy(prop(response, "ok"))), () => {
            v(!same(prop(response, "status"), v(409)))
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [
            v("Failed to create task: " + string(prop(response, "statusText"))),
          ]),
        )
      }
      let data : V = wait(() => call(response, "json", []))
      let task : V = prop(data, "task")
      if truthy(v(same(prop(response, "status"), v(409)))) {
        wait(() => load_tasks()) |> ignore
        @host.checked(() => select_task(prop(task, "id"))) |> ignore
        return obj([
          ("success", v(true)),
          (
            "message",
            v("Connected to existing task: " + string(prop(task, "name"))),
          ),
        ])
      } else {
        wait(() => load_tasks()) |> ignore
        @host.checked(() => select_task(prop(task, "id"))) |> ignore
        return obj([
          ("success", v(true)),
          ("message", v("Task created: " + string(prop(task, "name")))),
        ])
      }
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          call(global_value("console"), "error", [
            v("Error creating task:"),
            error_value,
          ])
        })
        |> ignore
        return obj([
          ("success", v(false)),
          ("message", prop(error_value, "message")),
        ])
      }
    }
  })
}

///|
fn show_error(message : V) -> V {
  let error_div : V = call(global_value("document"), "createElement", [v("div")])
  put(error_div, "className", v("error-message")) |> ignore
  put(error_div, "textContent", message) |> ignore
  call(messages_div.val, "appendChild", [error_div]) |> ignore
  put(messages_div.val, "scrollTop", prop(messages_div.val, "scrollHeight"))
  |> ignore
  invoke(global_value("setTimeout"), [
    v(fn() -> V {
      call(error_div, "remove", []) |> ignore
      undef()
    }),
    v(5000),
  ])
  |> ignore
  undef()
}

///|
fn show_create_task_modal() -> V {
  call(prop(create_task_modal.val, "classList"), "add", [v("show")]) |> ignore
  put(
    call(global_value("document"), "getElementById", [v("taskName")]),
    "value",
    v(""),
  )
  |> ignore
  put(
    call(global_value("document"), "getElementById", [v("taskModel")]),
    "value",
    v(""),
  )
  |> ignore
  put(
    call(global_value("document"), "getElementById", [v("taskCwd")]),
    "value",
    v(""),
  )
  |> ignore
  put(
    call(global_value("document"), "getElementById", [v("taskPrompt")]),
    "value",
    v(""),
  )
  |> ignore
  if truthy(v(same(prop(models.val, "length"), v(0)))) {
    load_models() |> ignore
  }
  call(
    call(global_value("document"), "getElementById", [v("taskName")]),
    "focus",
    [],
  )
  |> ignore
  undef()
}

///|
fn hide_create_task_modal() -> V {
  call(prop(create_task_modal.val, "classList"), "remove", [v("show")])
  |> ignore
  undef()
}

///|
fn load_modules() -> V {
  promise(() => {
    if truthy(v(!truthy(current_task_id.val))) {
      @host.checked(() => show_error(v("Please select a task first"))) |> ignore
      return undef()
    }
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/task/" + string(current_task_id.val) + "/moonbit/modules"),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v("Failed to load modules: " + string(prop(response, "statusText"))),
          ]),
        )
      }
      let data : V = wait(() => call(response, "json", []))
      let modules : V = fallback(prop(data, "modules"), () => sequence([]))
      @host.checked(() => display_modules(modules)) |> ignore
      @host.checked(() => show_modules_modal()) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          call(global_value("console"), "error", [
            v("Error loading modules:"),
            error_value,
          ])
        })
        |> ignore
        @host.checked(() => {
          show_error(
            combine(v("Failed to load modules: "), prop(error_value, "message")),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn display_modules(modules : V) -> V {
  put(modules_list.val, "innerHTML", v("")) |> ignore
  if truthy(v(same(prop(modules, "length"), v(0)))) {
    let empty_msg : V = call(global_value("document"), "createElement", [
      v("div"),
    ])
    put(prop(empty_msg, "style"), "padding", v("20px")) |> ignore
    put(prop(empty_msg, "style"), "color", v("#95a5a6")) |> ignore
    put(prop(empty_msg, "style"), "textAlign", v("center")) |> ignore
    put(empty_msg, "textContent", v("No MoonBit modules found")) |> ignore
    call(modules_list.val, "appendChild", [empty_msg]) |> ignore
    return undef()
  }
  call(modules, "forEach", [
    v(fn(project_module : V) -> V {
      let module_item : V = call(global_value("document"), "createElement", [
        v("div"),
      ])
      put(module_item, "className", v("module-item")) |> ignore
      put(
        module_item,
        "id",
        v("module-" + string(escape_html(prop(project_module, "path")))),
      )
      |> ignore
      let header : V = call(global_value("document"), "createElement", [
        v("div"),
      ])
      put(header, "className", v("module-header")) |> ignore
      let name_version : V = call(global_value("document"), "createElement", [
        v("div"),
      ])
      put(
        name_version,
        "innerHTML",
        v(
          "\n      <span class=\"module-name\">" +
          string(
            escape_html(
              fallback(prop(project_module, "name"), () => v("Unknown")),
            ),
          ) +
          "</span>\n      " +
          string(
            if truthy(prop(project_module, "version")) {
              v(
                "<span class=\"module-version\">v" +
                string(escape_html(prop(project_module, "version"))) +
                "</span>",
              )
            } else {
              v("")
            },
          ) +
          "\n    ",
        ),
      )
      |> ignore
      let publish_btn : V = call(global_value("document"), "createElement", [
        v("button"),
      ])
      put(publish_btn, "className", v("publish-btn")) |> ignore
      put(publish_btn, "textContent", v("Publish")) |> ignore
      put(
        publish_btn,
        "onclick",
        v(fn() -> V {
          return publish_module(prop(project_module, "path"), module_item)
        }),
      )
      |> ignore
      call(header, "appendChild", [name_version]) |> ignore
      call(header, "appendChild", [publish_btn]) |> ignore
      let path : V = call(global_value("document"), "createElement", [v("div")])
      put(path, "className", v("module-path")) |> ignore
      put(path, "textContent", prop(project_module, "path")) |> ignore
      call(module_item, "appendChild", [header]) |> ignore
      call(module_item, "appendChild", [path]) |> ignore
      if truthy(prop(project_module, "description")) {
        let description : V = call(global_value("document"), "createElement", [
          v("div"),
        ])
        put(description, "className", v("module-description")) |> ignore
        put(description, "textContent", prop(project_module, "description"))
        |> ignore
        call(module_item, "appendChild", [description]) |> ignore
      }
      call(modules_list.val, "appendChild", [module_item]) |> ignore
      undef()
    }),
  ])
  |> ignore
  undef()
}

///|
fn publish_module(module_path : V, module_item : V) -> V {
  promise(() => {
    let publish_btn : V = @host.checked(() => {
      call(module_item, "querySelector", [v(".publish-btn")])
    })
    let existing_status : V = @host.checked(() => {
      call(module_item, "querySelector", [v(".publish-status")])
    })
    if truthy(existing_status) {
      @host.checked(() => call(existing_status, "remove", [])) |> ignore
    }
    let status_div : V = @host.checked(() => {
      call(global_value("document"), "createElement", [v("div")])
    })
    @host.checked(() => {
      put(status_div, "className", v("publish-status loading"))
    })
    |> ignore
    @host.checked(() => put(status_div, "textContent", v("Publishing...")))
    |> ignore
    @host.checked(() => call(module_item, "appendChild", [status_div]))
    |> ignore
    @host.checked(() => put(publish_btn, "disabled", v(true))) |> ignore
    let finalized = wrap_async(() => {
      let attempted = wrap_async(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            v("/v1/moonbit/publish"),
            obj([
              ("method", v("POST")),
              ("headers", obj([("Content-Type", v("application/json"))])),
              (
                "body",
                call(global_value("JSON"), "stringify", [
                  obj([("module", obj([("path", module_path)]))]),
                ]),
              ),
            ]),
          ])
        })
        let data : V = wait(() => call(response, "json", []))
        if truthy(prop(response, "ok")) {
          @host.checked(() => {
            put(status_div, "className", v("publish-status success"))
          })
          |> ignore
          @host.checked(() => {
            put(status_div, "textContent", v("✓ Published successfully"))
          })
          |> ignore
          if truthy(
              then_value(prop(data, "process"), () => {
                prop(prop(data, "process"), "stdout")
              }),
            ) {
            let output : V = @host.checked(() => {
              call(global_value("document"), "createElement", [v("pre")])
            })
            @host.checked(() => {
              put(prop(output, "style"), "fontSize", v("0.8em"))
            })
            |> ignore
            @host.checked(() => {
              put(prop(output, "style"), "marginTop", v("5px"))
            })
            |> ignore
            @host.checked(() => {
              put(prop(output, "style"), "whiteSpace", v("pre-wrap"))
            })
            |> ignore
            @host.checked(() => {
              put(output, "textContent", prop(prop(data, "process"), "stdout"))
            })
            |> ignore
            @host.checked(() => call(status_div, "appendChild", [output]))
            |> ignore
          }
        } else {
          @host.checked(() => {
            put(status_div, "className", v("publish-status error"))
          })
          |> ignore
          @host.checked(() => {
            put(status_div, "textContent", v("✗ Publish failed"))
          })
          |> ignore
          if truthy(
              then_value(
                then_value(prop(data, "error"), () => {
                  prop(prop(data, "error"), "metadata")
                }),
                () => prop(prop(prop(data, "error"), "metadata"), "process"),
              ),
            ) {
            let stderr : V = prop(
              prop(prop(prop(data, "error"), "metadata"), "process"),
              "stderr",
            )
            if truthy(stderr) {
              let error_output : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("pre")])
              })
              @host.checked(() => {
                put(prop(error_output, "style"), "fontSize", v("0.8em"))
              })
              |> ignore
              @host.checked(() => {
                put(prop(error_output, "style"), "marginTop", v("5px"))
              })
              |> ignore
              @host.checked(() => {
                put(prop(error_output, "style"), "whiteSpace", v("pre-wrap"))
              })
              |> ignore
              @host.checked(() => put(error_output, "textContent", stderr))
              |> ignore
              @host.checked(() => {
                call(status_div, "appendChild", [error_output])
              })
              |> ignore
            }
          }
        }
        fallthrough
      })
      match attempted {
        Ok(value) => value
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            put(status_div, "className", v("publish-status error"))
          })
          |> ignore
          @host.checked(() => {
            put(
              status_div,
              "textContent",
              combine(v("✗ Error: "), prop(error_value, "message")),
            )
          })
          |> ignore
          fallthrough
        }
      }
    })
    @host.checked(() => put(publish_btn, "disabled", v(false))) |> ignore
    match finalized {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => return @host.reject(thrown)
    }
    undef()
  })
}

///|
fn show_modules_modal() -> V {
  call(prop(modules_modal.val, "classList"), "add", [v("show")]) |> ignore
  undef()
}

///|
fn hide_modules_modal() -> V {
  call(prop(modules_modal.val, "classList"), "remove", [v("show")]) |> ignore
  undef()
}

///|
fn load_tools() -> V {
  promise(() => {
    if truthy(v(!truthy(current_task_id.val))) {
      let tools_list_div : V = @host.checked(() => {
        call(global_value("document"), "getElementById", [v("toolsList")])
      })
      @host.checked(() => {
        put(
          tools_list_div,
          "innerHTML",
          v("<div class=\"loading\">Select a task to load tools...</div>"),
        )
      })
      |> ignore
      return undef()
    }
    let attempted = wrap_async(() => {
      let tools_list_div : V = @host.checked(() => {
        call(global_value("document"), "getElementById", [v("toolsList")])
      })
      @host.checked(() => {
        put(
          tools_list_div,
          "innerHTML",
          v("<div class=\"loading\">Loading tools...</div>"),
        )
      })
      |> ignore
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/task/" + string(current_task_id.val) + "/tools"),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v("Failed to load tools: " + string(prop(response, "statusText"))),
          ]),
        )
      }
      let data : V = wait(() => call(response, "json", []))
      @host.checked(() => {
        available_tools.val = data
        available_tools.val
      })
      |> ignore
      @host.checked(() => display_tools(data)) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        let tools_list_div : V = @host.checked(() => {
          call(global_value("document"), "getElementById", [v("toolsList")])
        })
        @host.checked(() => {
          put(
            tools_list_div,
            "innerHTML",
            v(
              "<div class=\"no-modules\">Error: " +
              string(escape_html(prop(error_value, "message"))) +
              "</div>",
            ),
          )
        })
        |> ignore
        @host.checked(() => {
          add_message(
            v(
              "✗ Failed to load tools: " +
              string(prop(error_value, "message")),
            ),
            undef(),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn display_tools(tools : V) -> V {
  let tools_list_div : V = call(global_value("document"), "getElementById", [
    v("toolsList"),
  ])
  let tool_entries : V = call(global_value("Object"), "entries", [tools])
  if truthy(v(same(prop(tool_entries, "length"), v(0)))) {
    put(
      tools_list_div,
      "innerHTML",
      v("<div class=\"no-modules\">No tools available.</div>"),
    )
    |> ignore
    return undef()
  }
  put(
    tools_list_div,
    "innerHTML",
    call(
      call(tool_entries, "map", [
        v(fn(arg_0 : V) -> V {
          let group_24578 : V = arg_0
          let tool_name : V = opt(group_24578, "0")
          let tool_info : V = opt(group_24578, "1")
          return v(
            "\n    <div class=\"tool-item\">\n      <input\n        type=\"checkbox\"\n        id=\"tool-" +
            string(escape_html(tool_name)) +
            "\"\n        data-tool-name=\"" +
            string(escape_html(tool_name)) +
            "\"\n        " +
            string(
              if truthy(prop(tool_info, "enabled")) {
                v("checked")
              } else {
                v("")
              },
            ) +
            "\n      />\n      <label for=\"tool-" +
            string(escape_html(tool_name)) +
            "\">" +
            string(escape_html(tool_name)) +
            "</label>\n    </div>\n  ",
          )
        }),
      ]),
      "join",
      [v("")],
    ),
  )
  |> ignore
  undef()
}

///|
fn update_enabled_tools() -> V {
  promise(() => {
    if truthy(v(!truthy(current_task_id.val))) {
      @host.checked(() => show_error(v("Please select a task first"))) |> ignore
      return undef()
    }
    let checkboxes : V = @host.checked(() => {
      call(global_value("document"), "querySelectorAll", [
        v(".tool-item input[type=\"checkbox\"]"),
      ])
    })
    let enabled_tools : V = @host.checked(() => {
      call(
        call(call(global_value("Array"), "from", [checkboxes]), "filter", [
          v(fn(cb : V) -> V { return prop(cb, "checked") }),
        ]),
        "map",
        [
          v(fn(cb : V) -> V {
            return call(cb, "getAttribute", [v("data-tool-name")])
          }),
        ],
      )
    })
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/task/" + string(current_task_id.val) + "/enabled-tools"),
          obj([
            ("method", v("POST")),
            ("headers", obj([("Content-Type", v("application/json"))])),
            ("body", call(global_value("JSON"), "stringify", [enabled_tools])),
          ]),
        ])
      })
      if truthy(prop(response, "ok")) {
        @host.checked(() => {
          add_message(v("✓ Successfully updated enabled tools"), undef())
        })
        |> ignore
        wait(() => load_tools()) |> ignore
      } else {
        let data : V = wait(() => call(response, "json", []))
        let error_msg : V = fallback(opt(prop(data, "error"), "message"), () => {
          prop(response, "statusText")
        })
        @host.checked(() => {
          add_message(
            v("✗ Failed to update tools: " + string(error_msg)),
            undef(),
          )
        })
        |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          add_message(
            v(
              "✗ Error updating tools: " +
              string(prop(error_value, "message")),
            ),
            undef(),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn load_system_prompt() -> V {
  promise(() => {
    if truthy(v(!truthy(current_task_id.val))) {
      let system_prompt_input : V = @host.checked(() => {
        call(global_value("document"), "getElementById", [
          v("systemPromptInput"),
        ])
      })
      if truthy(system_prompt_input) {
        @host.checked(() => put(system_prompt_input, "value", v(""))) |> ignore
        @host.checked(() => {
          put(
            system_prompt_input,
            "placeholder",
            v("Select a task to load system prompt..."),
          )
        })
        |> ignore
      }
      return undef()
    }
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/task/" + string(current_task_id.val) + "/system-prompt"),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v(
              "Failed to load system prompt: " +
              string(prop(response, "statusText")),
            ),
          ]),
        )
      }
      let system_prompt : V = wait(() => call(response, "json", []))
      let system_prompt_input : V = @host.checked(() => {
        call(global_value("document"), "getElementById", [
          v("systemPromptInput"),
        ])
      })
      if truthy(system_prompt_input) {
        @host.checked(() => {
          put(
            system_prompt_input,
            "value",
            fallback(system_prompt, () => v("")),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            system_prompt_input,
            "placeholder",
            v("Enter system prompt (leave empty for default)..."),
          )
        })
        |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          add_message(
            v(
              "✗ Failed to load system prompt: " +
              string(prop(error_value, "message")),
            ),
            undef(),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn save_system_prompt() -> V {
  promise(() => {
    if truthy(v(!truthy(current_task_id.val))) {
      @host.checked(() => show_error(v("Please select a task first"))) |> ignore
      return undef()
    }
    let system_prompt_input : V = @host.checked(() => {
      call(global_value("document"), "getElementById", [v("systemPromptInput")])
    })
    let system_prompt : V = @host.checked(() => {
      call(prop(system_prompt_input, "value"), "trim", [])
    })
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/task/" + string(current_task_id.val) + "/system-prompt"),
          obj([
            ("method", v("POST")),
            ("headers", obj([("Content-Type", v("application/json"))])),
            (
              "body",
              call(global_value("JSON"), "stringify", [
                fallback(system_prompt, () => absent),
              ]),
            ),
          ]),
        ])
      })
      if truthy(prop(response, "ok")) {
        @host.checked(() => {
          add_message(v("✓ Successfully saved system prompt"), undef())
        })
        |> ignore
      } else {
        let data : V = wait(() => call(response, "json", []))
        let error_msg : V = fallback(opt(prop(data, "error"), "message"), () => {
          prop(response, "statusText")
        })
        @host.checked(() => {
          add_message(
            v("✗ Failed to save system prompt: " + string(error_msg)),
            undef(),
          )
        })
        |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          add_message(
            v(
              "✗ Error saving system prompt: " +
              string(prop(error_value, "message")),
            ),
            undef(),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn clear_system_prompt() -> V {
  promise(() => {
    if truthy(v(!truthy(current_task_id.val))) {
      @host.checked(() => show_error(v("Please select a task first"))) |> ignore
      return undef()
    }
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/task/" + string(current_task_id.val) + "/system-prompt"),
          obj([
            ("method", v("POST")),
            ("headers", obj([("Content-Type", v("application/json"))])),
            ("body", call(global_value("JSON"), "stringify", [absent])),
          ]),
        ])
      })
      if truthy(prop(response, "ok")) {
        let system_prompt_input : V = @host.checked(() => {
          call(global_value("document"), "getElementById", [
            v("systemPromptInput"),
          ])
        })
        if truthy(system_prompt_input) {
          @host.checked(() => put(system_prompt_input, "value", v("")))
          |> ignore
        }
        @host.checked(() => {
          add_message(v("✓ Successfully cleared system prompt"), undef())
        })
        |> ignore
      } else {
        let data : V = wait(() => call(response, "json", []))
        let error_msg : V = fallback(opt(prop(data, "error"), "message"), () => {
          prop(response, "statusText")
        })
        @host.checked(() => {
          add_message(
            v("✗ Failed to clear system prompt: " + string(error_msg)),
            undef(),
          )
        })
        |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          add_message(
            v(
              "✗ Error clearing system prompt: " +
              string(prop(error_value, "message")),
            ),
            undef(),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
let daemon_event_source : Ref[V] = Ref(undef())

///|
fn connect_to_daemon() -> V {
  ({
    daemon_event_source.val = make(global_value("EventSource"), [
      v("/v1/events"),
    ])
    daemon_event_source.val
  })
  |> ignore
  put(
    daemon_event_source.val,
    "onopen",
    v(fn() -> V {
      call(global_value("console"), "log", [
        v("✓ Connected to daemon event stream"),
      ])
      |> ignore
      undef()
    }),
  )
  |> ignore
  call(daemon_event_source.val, "addEventListener", [
    v("daemon.tasks.synchronized"),
    v(fn(event : V) -> V {
      let data : V = call(global_value("JSON"), "parse", [prop(event, "data")])
      if truthy(
          then_value(prop(data, "tasks"), () => {
            call(global_value("Array"), "isArray", [prop(data, "tasks")])
          }),
        ) {
        ({
          tasks.val = prop(data, "tasks")
          tasks.val
        })
        |> ignore
        render_task_list() |> ignore
        call(global_value("console"), "log", [
          v(
            "✓ Synchronized " +
            string(prop(tasks.val, "length")) +
            " tasks from daemon",
          ),
        ])
        |> ignore
        if truthy(
            then_value(v(scalar(tasks.val, "length") > 0.0), () => {
              v(!truthy(current_task_id.val))
            }),
          ) {
          select_task(prop(lookup(tasks.val, v(0)), "id")) |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  call(daemon_event_source.val, "addEventListener", [
    v("daemon.task.changed"),
    v(fn(event : V) -> V {
      let data : V = call(global_value("JSON"), "parse", [prop(event, "data")])
      if truthy(prop(data, "task")) {
        let updated_task : V = prop(data, "task")
        let task_index : V = call(tasks.val, "findIndex", [
          v(fn(t : V) -> V {
            return v(same(prop(t, "id"), prop(updated_task, "id")))
          }),
        ])
        if truthy(v(!same(task_index, v(-1.0)))) {
          put(tasks.val, string(task_index), updated_task) |> ignore
        } else {
          call(tasks.val, "push", [updated_task]) |> ignore
        }
        update_task_in_list(updated_task) |> ignore
        call(global_value("console"), "log", [
          v(
            "✓ Task " +
            string(prop(updated_task, "id")) +
            " status changed to " +
            string(prop(updated_task, "status")),
          ),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(daemon_event_source.val, "addEventListener", [
    v("auth.status.changed"),
    v(fn(event : V) -> V {
      let data : V = call(global_value("JSON"), "parse", [prop(event, "data")])
      if truthy(v(same(prop(data, "provider"), v("codex")))) {
        put(
          prop(auth_status.val, "codex"),
          "authenticated",
          prop(data, "authenticated"),
        )
        |> ignore
        if truthy(v(!truthy(prop(data, "authenticated")))) {
          put(prop(auth_status.val, "codex"), "email", absent) |> ignore
          put(prop(auth_status.val, "codex"), "plan", absent) |> ignore
        }
      } else if truthy(v(same(prop(data, "provider"), v("copilot")))) {
        put(
          prop(auth_status.val, "copilot"),
          "authenticated",
          prop(data, "authenticated"),
        )
        |> ignore
      }
      update_auth_u_i() |> ignore
      call(global_value("console"), "log", [
        v(
          "✓ Auth status changed: " +
          string(prop(data, "provider")) +
          " = " +
          string(prop(data, "authenticated")),
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(daemon_event_source.val, "addEventListener", [
    v("auth.login.completed"),
    v(fn(event : V) -> V {
      let data : V = call(global_value("JSON"), "parse", [prop(event, "data")])
      add_message(
        v("Login completed for " + string(prop(data, "provider"))),
        undef(),
      )
      |> ignore
      if truthy(v(same(prop(data, "provider"), v("copilot")))) {
        let modal : V = call(global_value("document"), "getElementById", [
          v("deviceCodeModal"),
        ])
        call(prop(modal, "classList"), "remove", [v("show")]) |> ignore
        let btn : V = call(global_value("document"), "getElementById", [
          v("copilotLoginBtn"),
        ])
        put(btn, "disabled", v(false)) |> ignore
      }
      load_auth_status() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(daemon_event_source.val, "addEventListener", [
    v("auth.login.failed"),
    v(fn(event : V) -> V {
      let data : V = call(global_value("JSON"), "parse", [prop(event, "data")])
      add_message(
        v(
          "Login failed for " +
          string(prop(data, "provider")) +
          ": " +
          string(prop(data, "message")),
        ),
        undef(),
      )
      |> ignore
      if truthy(v(same(prop(data, "provider"), v("copilot")))) {
        let modal : V = call(global_value("document"), "getElementById", [
          v("deviceCodeModal"),
        ])
        call(prop(modal, "classList"), "remove", [v("show")]) |> ignore
        let btn : V = call(global_value("document"), "getElementById", [
          v("copilotLoginBtn"),
        ])
        put(btn, "disabled", v(false)) |> ignore
      }
      update_auth_u_i() |> ignore
      undef()
    }),
  ])
  |> ignore
  put(
    daemon_event_source.val,
    "onerror",
    v(fn() -> V {
      call(global_value("console"), "error", [v("✗ Daemon connection error")])
      |> ignore
      undef()
    }),
  )
  |> ignore
  undef()
}

///|
fn update_task_in_list(task : V) -> V {
  let task_item : V = call(task_list_div.val, "querySelector", [
    v("[data-task-id=\"" + string(prop(task, "id")) + "\"]"),
  ])
  if truthy(task_item) {
    let status_badge : V = get_status_badge(prop(task, "status"))
    put(
      task_item,
      "innerHTML",
      v(
        "\n      <div class=\"task-name\">" +
        string(escape_html(prop(task, "name"))) +
        " " +
        string(status_badge) +
        "</div>\n      <div class=\"task-cwd\">" +
        string(escape_html(prop(task, "cwd"))) +
        "</div>\n    ",
      ),
    )
    |> ignore
    call(task_item, "addEventListener", [
      v("click"),
      v(fn() -> V { return select_task(prop(task, "id")) }),
    ])
    |> ignore
  } else {
    render_task_list() |> ignore
  }
  undef()
}

///|
let save_system_prompt_btn : Ref[V] = Ref(undef())

///|
let clear_system_prompt_btn : Ref[V] = Ref(undef())

///|
let update_tools_btn : Ref[V] = Ref(undef())

///|
fn load_auth_status() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [v("/v1/auth/status")])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v(
              "Failed to load auth status: " +
              string(prop(response, "statusText")),
            ),
          ]),
        )
      }
      ({
        auth_status.val = wait(() => call(response, "json", []))
        auth_status.val
      })
      |> ignore
      @host.checked(() => update_auth_u_i()) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          call(global_value("console"), "error", [
            v("Error loading auth status:"),
            error_value,
          ])
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn update_auth_u_i() -> V {
  let codex_status : V = call(global_value("document"), "getElementById", [
    v("codexStatus"),
  ])
  let codex_email : V = call(global_value("document"), "getElementById", [
    v("codexEmail"),
  ])
  let codex_login_btn : V = call(global_value("document"), "getElementById", [
    v("codexLoginBtn"),
  ])
  if truthy(
      then_value(prop(auth_status.val, "codex"), () => {
        prop(prop(auth_status.val, "codex"), "authenticated")
      }),
    ) {
    put(codex_status, "textContent", v("Logged in")) |> ignore
    put(codex_status, "className", v("auth-provider-status authenticated"))
    |> ignore
    put(
      codex_email,
      "textContent",
      fallback(prop(prop(auth_status.val, "codex"), "email"), () => v("")),
    )
    |> ignore
    put(codex_login_btn, "textContent", v("Logout")) |> ignore
    put(codex_login_btn, "className", v("auth-btn logout")) |> ignore
    put(codex_login_btn, "onclick", v(logout_codex)) |> ignore
  } else {
    put(codex_status, "textContent", v("Not logged in")) |> ignore
    put(codex_status, "className", v("auth-provider-status not-authenticated"))
    |> ignore
    put(codex_email, "textContent", v("")) |> ignore
    put(codex_login_btn, "textContent", v("Login")) |> ignore
    put(codex_login_btn, "className", v("auth-btn login")) |> ignore
    put(codex_login_btn, "onclick", v(login_codex)) |> ignore
  }
  let copilot_status : V = call(global_value("document"), "getElementById", [
    v("copilotStatus"),
  ])
  let copilot_login_btn : V = call(global_value("document"), "getElementById", [
    v("copilotLoginBtn"),
  ])
  if truthy(
      then_value(prop(auth_status.val, "copilot"), () => {
        prop(prop(auth_status.val, "copilot"), "authenticated")
      }),
    ) {
    put(copilot_status, "textContent", v("Logged in")) |> ignore
    put(copilot_status, "className", v("auth-provider-status authenticated"))
    |> ignore
    put(copilot_login_btn, "textContent", v("Logout")) |> ignore
    put(copilot_login_btn, "className", v("auth-btn logout")) |> ignore
    put(copilot_login_btn, "onclick", v(logout_copilot)) |> ignore
  } else {
    put(copilot_status, "textContent", v("Not logged in")) |> ignore
    put(
      copilot_status,
      "className",
      v("auth-provider-status not-authenticated"),
    )
    |> ignore
    put(copilot_login_btn, "textContent", v("Login")) |> ignore
    put(copilot_login_btn, "className", v("auth-btn login")) |> ignore
    put(copilot_login_btn, "onclick", v(login_copilot)) |> ignore
  }
  undef()
}

///|
fn login_codex() -> V {
  promise(() => {
    let btn : V = @host.checked(() => {
      call(global_value("document"), "getElementById", [v("codexLoginBtn")])
    })
    @host.checked(() => put(btn, "disabled", v(true))) |> ignore
    @host.checked(() => put(btn, "textContent", v("Starting..."))) |> ignore
    let finalized = wrap_async(() => {
      let attempted = wrap_async(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            v("/v1/auth/codex/start"),
            obj([("method", v("POST"))]),
          ])
        })
        if truthy(v(!truthy(prop(response, "ok")))) {
          return @host.reject(
            make(global_value("Error"), [
              v(
                "Failed to start login: " + string(prop(response, "statusText")),
              ),
            ]),
          )
        }
        let data : V = wait(() => call(response, "json", []))
        let auth_window : V = @host.checked(() => {
          call(global_value("window"), "open", [
            prop(data, "auth_url"),
            v("_blank"),
            v("width=600,height=700"),
          ])
        })
        let mut message_handler : V = undef()
        message_handler = v(fn(event : V) -> V {
          if truthy(
              then_value(
                then_value(prop(event, "data"), () => {
                  v(same(prop(prop(event, "data"), "type"), v("oauth-success")))
                }),
                () => v(same(prop(prop(event, "data"), "provider"), v("codex"))),
              ),
            ) {
            call(global_value("window"), "removeEventListener", [
              v("message"),
              message_handler,
            ])
            |> ignore
            if truthy(
                then_value(auth_window, () => {
                  v(!truthy(prop(auth_window, "closed")))
                }),
              ) {
              call(auth_window, "close", []) |> ignore
            }
            load_auth_status() |> ignore
            add_message(v("Codex login successful!"), undef()) |> ignore
          }
          undef()
        })
        @host.checked(() => {
          call(global_value("window"), "addEventListener", [
            v("message"),
            message_handler,
          ])
        })
        |> ignore
        @host.checked(() => {
          add_message(
            v("Codex login started - complete in the popup window"),
            undef(),
          )
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => value
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            call(global_value("console"), "error", [
              v("Error starting Codex login:"),
              error_value,
            ])
          })
          |> ignore
          @host.checked(() => {
            add_message(
              combine(
                v("Failed to start Codex login: "),
                prop(error_value, "message"),
              ),
              undef(),
            )
          })
          |> ignore
          fallthrough
        }
      }
    })
    @host.checked(() => put(btn, "disabled", v(false))) |> ignore
    @host.checked(() => update_auth_u_i()) |> ignore
    match finalized {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => return @host.reject(thrown)
    }
    undef()
  })
}

///|
fn logout_codex() -> V {
  promise(() => {
    let btn : V = @host.checked(() => {
      call(global_value("document"), "getElementById", [v("codexLoginBtn")])
    })
    @host.checked(() => put(btn, "disabled", v(true))) |> ignore
    let finalized = wrap_async(() => {
      let attempted = wrap_async(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            v("/v1/auth/codex/logout"),
            obj([("method", v("POST"))]),
          ])
        })
        if truthy(v(!truthy(prop(response, "ok")))) {
          return @host.reject(
            make(global_value("Error"), [
              v("Failed to logout: " + string(prop(response, "statusText"))),
            ]),
          )
        }
        @host.checked(() => {
          put(
            auth_status.val,
            "codex",
            obj([
              ("authenticated", v(false)),
              ("email", absent),
              ("plan", absent),
            ]),
          )
        })
        |> ignore
        @host.checked(() => update_auth_u_i()) |> ignore
        @host.checked(() => add_message(v("Logged out from Codex"), undef()))
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => value
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            call(global_value("console"), "error", [
              v("Error logging out from Codex:"),
              error_value,
            ])
          })
          |> ignore
          @host.checked(() => {
            add_message(
              combine(
                v("Failed to logout from Codex: "),
                prop(error_value, "message"),
              ),
              undef(),
            )
          })
          |> ignore
          fallthrough
        }
      }
    })
    @host.checked(() => put(btn, "disabled", v(false))) |> ignore
    match finalized {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => return @host.reject(thrown)
    }
    undef()
  })
}

///|
fn login_copilot() -> V {
  promise(() => {
    let btn : V = @host.checked(() => {
      call(global_value("document"), "getElementById", [v("copilotLoginBtn")])
    })
    @host.checked(() => put(btn, "disabled", v(true))) |> ignore
    @host.checked(() => put(btn, "textContent", v("Starting..."))) |> ignore
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/auth/copilot/start"),
          obj([("method", v("POST"))]),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v("Failed to start login: " + string(prop(response, "statusText"))),
          ]),
        )
      }
      let data : V = wait(() => call(response, "json", []))
      let modal : V = @host.checked(() => {
        call(global_value("document"), "getElementById", [v("deviceCodeModal")])
      })
      let user_code_el : V = @host.checked(() => {
        call(global_value("document"), "getElementById", [v("userCode")])
      })
      let verification_uri_el : V = @host.checked(() => {
        call(global_value("document"), "getElementById", [v("verificationUri")])
      })
      @host.checked(() => {
        put(user_code_el, "textContent", prop(data, "user_code"))
      })
      |> ignore
      @host.checked(() => {
        put(verification_uri_el, "textContent", prop(data, "verification_uri"))
      })
      |> ignore
      @host.checked(() => {
        put(verification_uri_el, "href", prop(data, "verification_uri"))
      })
      |> ignore
      @host.checked(() => call(prop(modal, "classList"), "add", [v("show")]))
      |> ignore
      @host.checked(() => {
        put(
          call(global_value("document"), "getElementById", [
            v("cancelDeviceCodeBtn"),
          ]),
          "onclick",
          v(fn() -> V {
            call(prop(modal, "classList"), "remove", [v("show")]) |> ignore
            put(btn, "disabled", v(false)) |> ignore
            update_auth_u_i() |> ignore
            undef()
          }),
        )
      })
      |> ignore
      @host.checked(() => {
        add_message(
          v(
            "Copilot login started - enter code " +
            string(prop(data, "user_code")) +
            " at " +
            string(prop(data, "verification_uri")),
          ),
          undef(),
        )
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          call(global_value("console"), "error", [
            v("Error starting Copilot login:"),
            error_value,
          ])
        })
        |> ignore
        @host.checked(() => {
          add_message(
            combine(
              v("Failed to start Copilot login: "),
              prop(error_value, "message"),
            ),
            undef(),
          )
        })
        |> ignore
        @host.checked(() => put(btn, "disabled", v(false))) |> ignore
        @host.checked(() => update_auth_u_i()) |> ignore
      }
    }
    undef()
  })
}

///|
fn logout_copilot() -> V {
  promise(() => {
    let btn : V = @host.checked(() => {
      call(global_value("document"), "getElementById", [v("copilotLoginBtn")])
    })
    @host.checked(() => put(btn, "disabled", v(true))) |> ignore
    let finalized = wrap_async(() => {
      let attempted = wrap_async(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            v("/v1/auth/copilot/logout"),
            obj([("method", v("POST"))]),
          ])
        })
        if truthy(v(!truthy(prop(response, "ok")))) {
          return @host.reject(
            make(global_value("Error"), [
              v("Failed to logout: " + string(prop(response, "statusText"))),
            ]),
          )
        }
        @host.checked(() => {
          put(auth_status.val, "copilot", obj([("authenticated", v(false))]))
        })
        |> ignore
        @host.checked(() => update_auth_u_i()) |> ignore
        @host.checked(() => add_message(v("Logged out from Copilot"), undef()))
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => value
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            call(global_value("console"), "error", [
              v("Error logging out from Copilot:"),
              error_value,
            ])
          })
          |> ignore
          @host.checked(() => {
            add_message(
              combine(
                v("Failed to logout from Copilot: "),
                prop(error_value, "message"),
              ),
              undef(),
            )
          })
          |> ignore
          fallthrough
        }
      }
    })
    @host.checked(() => put(btn, "disabled", v(false))) |> ignore
    match finalized {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => return @host.reject(thrown)
    }
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  event_source.val = absent
  current_task_id.val = absent
  tasks.val = sequence([])
  models.val = sequence([])
  available_tools.val = obj([])
  queued_messages.val = sequence([])
  auth_status.val = obj([
    (
      "codex",
      obj([("authenticated", v(false)), ("email", absent), ("plan", absent)]),
    ),
    ("copilot", obj([("authenticated", v(false))])),
  ])
  task_list_div.val = call(global_value("document"), "getElementById", [
    v("taskList"),
  ])
  messages_div.val = call(global_value("document"), "getElementById", [
    v("messages"),
  ])
  status_div.val = call(global_value("document"), "getElementById", [
    v("status"),
  ])
  message_input.val = call(global_value("document"), "getElementById", [
    v("messageInput"),
  ])
  send_btn.val = call(global_value("document"), "getElementById", [v("sendBtn")])
  create_task_btn.val = call(global_value("document"), "getElementById", [
    v("createTaskBtn"),
  ])
  create_task_modal.val = call(global_value("document"), "getElementById", [
    v("createTaskModal"),
  ])
  confirm_create_btn.val = call(global_value("document"), "getElementById", [
    v("confirmCreateBtn"),
  ])
  cancel_create_btn.val = call(global_value("document"), "getElementById", [
    v("cancelCreateBtn"),
  ])
  task_view.val = call(global_value("document"), "getElementById", [
    v("taskView"),
  ])
  no_task_selected.val = call(global_value("document"), "getElementById", [
    v("noTaskSelected"),
  ])
  cancel_btn.val = call(global_value("document"), "getElementById", [
    v("cancelBtn"),
  ])
  modules_btn.val = call(global_value("document"), "getElementById", [
    v("modulesBtn"),
  ])
  modules_modal.val = call(global_value("document"), "getElementById", [
    v("modulesModal"),
  ])
  close_modules_btn.val = call(global_value("document"), "getElementById", [
    v("closeModulesBtn"),
  ])
  modules_list.val = call(global_value("document"), "getElementById", [
    v("modulesList"),
  ])
  call(create_task_btn.val, "addEventListener", [
    v("click"),
    v(show_create_task_modal),
  ])
  |> ignore
  call(cancel_create_btn.val, "addEventListener", [
    v("click"),
    v(hide_create_task_modal),
  ])
  |> ignore
  call(cancel_btn.val, "addEventListener", [
    v("click"),
    v(fn() -> V {
      promise(() => {
        if truthy(v(!truthy(current_task_id.val))) {
          @host.checked(() => show_error(v("Please select a task first")))
          |> ignore
          return undef()
        }
        let attempted = wrap_async(() => {
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              v("/v1/task/" + string(current_task_id.val) + "/cancel"),
              obj([
                ("method", v("POST")),
                ("headers", obj([("Content-Type", v("application/json"))])),
              ]),
            ])
          })
          if truthy(prop(response, "ok")) {
            @host.checked(() => add_message(v("✓ Task cancelled"), undef()))
            |> ignore
          } else if truthy(v(same(prop(response, "status"), v(404)))) {
            let data : V = wait(() => call(response, "json", []))
            @host.checked(() => {
              show_error(
                fallback(opt(prop(data, "error"), "message"), () => {
                  v("No ongoing task to cancel")
                }),
              )
            })
            |> ignore
          } else {
            @host.checked(() => {
              show_error(
                v(
                  "Failed to cancel task: " +
                  string(prop(response, "statusText")),
                ),
              )
            })
            |> ignore
          }
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            @host.checked(() => {
              show_error(v("Error: " + string(prop(error_value, "message"))))
            })
            |> ignore
          }
        }
        undef()
      })
    }),
  ])
  |> ignore
  call(modules_btn.val, "addEventListener", [v("click"), v(load_modules)])
  |> ignore
  call(close_modules_btn.val, "addEventListener", [
    v("click"),
    v(hide_modules_modal),
  ])
  |> ignore
  call(confirm_create_btn.val, "addEventListener", [
    v("click"),
    v(fn() -> V {
      promise(() => {
        let name : V = @host.checked(() => {
          call(
            prop(
              call(global_value("document"), "getElementById", [v("taskName")]),
              "value",
            ),
            "trim",
            [],
          )
        })
        let model : V = @host.checked(() => {
          call(
            prop(
              call(global_value("document"), "getElementById", [v("taskModel")]),
              "value",
            ),
            "trim",
            [],
          )
        })
        let cwd : V = @host.checked(() => {
          call(
            prop(
              call(global_value("document"), "getElementById", [v("taskCwd")]),
              "value",
            ),
            "trim",
            [],
          )
        })
        let prompt : V = @host.checked(() => {
          call(
            prop(
              call(global_value("document"), "getElementById", [v("taskPrompt")]),
              "value",
            ),
            "trim",
            [],
          )
        })
        @host.checked(() => hide_create_task_modal()) |> ignore
        let result_value : V = wait(() => create_task(name, model, cwd, prompt))
        if truthy(prop(result_value, "success")) {
          @host.checked(() => {
            add_message(
              v("✓ " + string(prop(result_value, "message"))),
              undef(),
            )
          })
          |> ignore
        } else {
          @host.checked(() => show_error(prop(result_value, "message")))
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  call(create_task_modal.val, "addEventListener", [
    v("click"),
    v(fn(e : V) -> V {
      if truthy(v(same(prop(e, "target"), create_task_modal.val))) {
        hide_create_task_modal() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(modules_modal.val, "addEventListener", [
    v("click"),
    v(fn(e : V) -> V {
      if truthy(v(same(prop(e, "target"), modules_modal.val))) {
        hide_modules_modal() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  daemon_event_source.val = absent
  call(send_btn.val, "addEventListener", [
    v("click"),
    v(fn() -> V {
      promise(() => {
        if truthy(v(!truthy(current_task_id.val))) {
          @host.checked(() => show_error(v("Please select a task first")))
          |> ignore
          return undef()
        }
        let message : V = @host.checked(() => {
          call(prop(message_input.val, "value"), "trim", [])
        })
        if truthy(v(!truthy(message))) {
          @host.checked(() => show_error(v("Please enter a message"))) |> ignore
          return undef()
        }
        let attempted = wrap_async(() => {
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              v("/v1/task/" + string(current_task_id.val) + "/message"),
              obj([
                ("method", v("POST")),
                ("headers", obj([("Content-Type", v("application/json"))])),
                (
                  "body",
                  call(global_value("JSON"), "stringify", [
                    obj([
                      (
                        "message",
                        obj([("role", v("user")), ("content", message)]),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ])
          })
          if truthy(prop(response, "ok")) {
            @host.checked(() => {
              add_message(v("✓ Sent: " + string(message)), undef())
            })
            |> ignore
            @host.checked(() => put(message_input.val, "value", v("")))
            |> ignore
          } else {
            @host.checked(() => {
              show_error(
                v(
                  "Failed to send message: " +
                  string(prop(response, "statusText")),
                ),
              )
            })
            |> ignore
          }
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            @host.checked(() => {
              show_error(v("Error: " + string(prop(error_value, "message"))))
            })
            |> ignore
          }
        }
        undef()
      })
    }),
  ])
  |> ignore
  call(message_input.val, "addEventListener", [
    v("keypress"),
    v(fn(e : V) -> V {
      if truthy(prop(e, "isComposing")) {
        return undef()
      }
      if truthy(
          then_value(v(same(prop(e, "key"), v("Enter"))), () => {
            v(!truthy(prop(e, "shiftKey")))
          }),
        ) {
        call(e, "preventDefault", []) |> ignore
        call(send_btn.val, "click", []) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  save_system_prompt_btn.val = call(
    global_value("document"),
    "getElementById",
    [v("saveSystemPromptBtn")],
  )
  if truthy(save_system_prompt_btn.val) {
    call(save_system_prompt_btn.val, "addEventListener", [
      v("click"),
      v(save_system_prompt),
    ])
    |> ignore
  }
  clear_system_prompt_btn.val = call(
    global_value("document"),
    "getElementById",
    [v("clearSystemPromptBtn")],
  )
  if truthy(clear_system_prompt_btn.val) {
    call(clear_system_prompt_btn.val, "addEventListener", [
      v("click"),
      v(clear_system_prompt),
    ])
    |> ignore
  }
  update_tools_btn.val = call(global_value("document"), "getElementById", [
    v("updateToolsBtn"),
  ])
  if truthy(update_tools_btn.val) {
    call(update_tools_btn.val, "addEventListener", [
      v("click"),
      v(update_enabled_tools),
    ])
    |> ignore
  }
  call(global_value("document"), "addEventListener", [
    v("DOMContentLoaded"),
    v(fn() -> V {
      ({
        queue_panel.val = call(global_value("document"), "getElementById", [
          v("queuePanel"),
        ])
        queue_panel.val
      })
      |> ignore
      ({
        queue_header.val = call(global_value("document"), "getElementById", [
          v("queueHeader"),
        ])
        queue_header.val
      })
      |> ignore
      ({
        queue_list.val = call(global_value("document"), "getElementById", [
          v("queueList"),
        ])
        queue_list.val
      })
      |> ignore
      ({
        queue_count.val = call(global_value("document"), "getElementById", [
          v("queueCount"),
        ])
        queue_count.val
      })
      |> ignore
      ({
        queue_toggle.val = call(global_value("document"), "getElementById", [
          v("queueToggle"),
        ])
        queue_toggle.val
      })
      |> ignore
      if truthy(queue_header.val) {
        call(queue_header.val, "addEventListener", [
          v("click"),
          v(toggle_queue_panel),
        ])
        |> ignore
      }
      load_models() |> ignore
      load_auth_status() |> ignore
      connect_to_daemon() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(
    call(global_value("document"), "getElementById", [v("codexLoginBtn")]),
    "addEventListener",
    [
      v("click"),
      v(fn() -> V {
        if truthy(
            v(
              !truthy(
                prop(
                  call(global_value("document"), "getElementById", [
                    v("codexLoginBtn"),
                  ]),
                  "onclick",
                ),
              ),
            ),
          ) {
          login_codex() |> ignore
        }
        undef()
      }),
    ],
  )
  |> ignore
  call(
    call(global_value("document"), "getElementById", [v("copilotLoginBtn")]),
    "addEventListener",
    [
      v("click"),
      v(fn() -> V {
        if truthy(
            v(
              !truthy(
                prop(
                  call(global_value("document"), "getElementById", [
                    v("copilotLoginBtn"),
                  ]),
                  "onclick",
                ),
              ),
            ),
          ) {
          login_copilot() |> ignore
        }
        undef()
      }),
    ],
  )
  |> ignore
  call(
    call(global_value("document"), "querySelectorAll", [
      v("[data-toggle-section]"),
    ]),
    "forEach",
    [
      v(fn(section : V) -> V {
        return call(section, "addEventListener", [
          v("click"),
          v(fn() -> V {
            return toggle_section(
              prop(prop(section, "dataset"), "toggleSection"),
            )
          }),
        ])
      }),
    ],
  )
  |> ignore
  obj([])
}
