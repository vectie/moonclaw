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
  number,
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
let messages_div : Ref[V] = Ref(undef())

///|
let status_div : Ref[V] = Ref(undef())

///|
let message_input : Ref[V] = Ref(undef())

///|
let send_btn : Ref[V] = Ref(undef())

///|
let cancel_btn : Ref[V] = Ref(undef())

///|
let modules_list_div : Ref[V] = Ref(undef())

///|
let refresh_modules_btn : Ref[V] = Ref(undef())

///|
let is_task_running : Ref[V] = Ref(undef())

///|
let available_tools : Ref[V] = Ref(undef())

///|
let current_todos : Ref[V] = Ref(undef())

///|
fn update_task_status(running : V) -> V {
  ({
    is_task_running.val = running
    is_task_running.val
  })
  |> ignore
  if truthy(cancel_btn.val) {
    put(cancel_btn.val, "disabled", v(!truthy(running))) |> ignore
  }
  undef()
}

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
fn load_modules() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      @host.checked(() => {
        put(
          modules_list_div.val,
          "innerHTML",
          v("<div class=\"loading\">Loading modules...</div>"),
        )
      })
      |> ignore
      let response : V = wait(() => {
        invoke(global_value("fetch"), [v("/v1/moonbit/modules")])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v("Failed to load modules: " + string(prop(response, "statusText"))),
          ]),
        )
      }
      let data : V = wait(() => call(response, "json", []))
      @host.checked(() => {
        display_modules(fallback(prop(data, "modules"), () => sequence([])))
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          put(
            modules_list_div.val,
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
              "✗ Failed to load modules: " +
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
fn display_modules(modules : V) -> V {
  if truthy(v(same(prop(modules, "length"), v(0)))) {
    put(
      modules_list_div.val,
      "innerHTML",
      v(
        "<div class=\"no-modules\">No MoonBit modules found in the current directory.</div>",
      ),
    )
    |> ignore
    return undef()
  }
  put(
    modules_list_div.val,
    "innerHTML",
    call(
      call(modules, "map", [
        v(fn(project_module : V, _index : V) -> V {
          return v(
            "\n    <div class=\"module-item\">\n      <div class=\"module-info\">\n        <div>\n          <span class=\"module-name\">" +
            string(
              escape_html(
                fallback(prop(project_module, "name"), () => v("Unknown")),
              ),
            ) +
            "</span>\n          <span class=\"module-version\">v" +
            string(
              escape_html(
                fallback(prop(project_module, "version"), () => v("0.0.0")),
              ),
            ) +
            "</span>\n        </div>\n        " +
            string(
              if truthy(prop(project_module, "description")) {
                v(
                  "<div class=\"module-description\">" +
                  string(escape_html(prop(project_module, "description"))) +
                  "</div>",
                )
              } else {
                v("")
              },
            ) +
            "\n        <div class=\"module-path\">" +
            string(
              escape_html(fallback(prop(project_module, "path"), () => v(""))),
            ) +
            "</div>\n      </div>\n      <div class=\"module-actions\">\n        <button class=\"publish-btn\">\n          Publish\n        </button>\n      </div>\n    </div>\n  ",
          )
        }),
      ]),
      "join",
      [v("")],
    ),
  )
  |> ignore
  call(
    call(modules_list_div.val, "querySelectorAll", [v(".publish-btn")]),
    "forEach",
    [
      v(fn(button : V, index : V) -> V {
        return call(button, "addEventListener", [
          v("click"),
          v(fn() -> V {
            return publish_module(prop(lookup(modules, index), "path"), index)
          }),
        ])
      }),
    ],
  )
  |> ignore
  undef()
}

///|
fn publish_module(module_path : V, module_index : V) -> V {
  promise(() => {
    let buttons : V = @host.checked(() => {
      call(global_value("document"), "querySelectorAll", [v(".publish-btn")])
    })
    let button : V = lookup(buttons, module_index)
    if truthy(v(!truthy(button))) {
      return undef()
    }
    @host.checked(() => put(button, "disabled", v(true))) |> ignore
    @host.checked(() => put(button, "textContent", v("Publishing...")))
    |> ignore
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
          add_message(
            v(
              "✓ Successfully published project_module: " +
              string(prop(prop(data, "module"), "name")) +
              "@" +
              string(prop(prop(data, "module"), "version")),
            ),
            undef(),
          )
        })
        |> ignore
        @host.checked(() => put(button, "textContent", v("✓ Published")))
        |> ignore
        @host.checked(() => {
          put(prop(button, "style"), "background", v("#45a049"))
        })
        |> ignore
        @host.checked(() => {
          invoke(global_value("setTimeout"), [
            v(fn() -> V {
              put(button, "textContent", v("Publish")) |> ignore
              put(prop(button, "style"), "background", v("")) |> ignore
              put(button, "disabled", v(false)) |> ignore
              undef()
            }),
            v(3000),
          ])
        })
        |> ignore
      } else {
        let error_msg : V = fallback(opt(prop(data, "error"), "message"), () => {
          prop(response, "statusText")
        })
        @host.checked(() => {
          add_message(
            v("✗ Failed to publish project_module: " + string(error_msg)),
            undef(),
          )
        })
        |> ignore
        if truthy(opt(opt(prop(data, "error"), "metadata"), "process")) {
          let process : V = prop(
            prop(prop(data, "error"), "metadata"),
            "process",
          )
          if truthy(prop(process, "stderr")) {
            @host.checked(() => {
              add_message(
                v("stderr: " + string(prop(process, "stderr"))),
                undef(),
              )
            })
            |> ignore
          }
        }
        @host.checked(() => put(button, "textContent", v("✗ Failed")))
        |> ignore
        @host.checked(() => {
          put(prop(button, "style"), "background", v("#f44336"))
        })
        |> ignore
        @host.checked(() => {
          invoke(global_value("setTimeout"), [
            v(fn() -> V {
              put(button, "textContent", v("Publish")) |> ignore
              put(prop(button, "style"), "background", v("")) |> ignore
              put(button, "disabled", v(false)) |> ignore
              undef()
            }),
            v(3000),
          ])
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
              "✗ Error publishing project_module: " +
              string(prop(error_value, "message")),
            ),
            undef(),
          )
        })
        |> ignore
        @host.checked(() => put(button, "textContent", v("✗ Error")))
        |> ignore
        @host.checked(() => {
          put(prop(button, "style"), "background", v("#f44336"))
        })
        |> ignore
        @host.checked(() => {
          invoke(global_value("setTimeout"), [
            v(fn() -> V {
              put(button, "textContent", v("Publish")) |> ignore
              put(prop(button, "style"), "background", v("")) |> ignore
              put(button, "disabled", v(false)) |> ignore
              undef()
            }),
            v(3000),
          ])
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn load_tools() -> V {
  promise(() => {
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
        invoke(global_value("fetch"), [v("/v1/tools")])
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
          let group_6862 : V = arg_0
          let tool_name : V = opt(group_6862, "0")
          let tool_info : V = opt(group_6862, "1")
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
          v("/v1/enabled-tools"),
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
let update_tools_btn : Ref[V] = Ref(undef())

///|
fn get_status_icon(status : V) -> V {
  let variant_code = status
  if same(variant_code, v("Pending")) {
    return v("⏳")
  } else if same(variant_code, v("InProgress")) {
    return v("🔄")
  } else if same(variant_code, v("Completed")) {
    return v("✅")
  } else {
    return v("❓")
  }
  undef()
}

///|
fn get_priority_icon(priority : V) -> V {
  let variant_code = priority
  if same(variant_code, v("High")) {
    return v("🔴")
  } else if same(variant_code, v("Medium")) {
    return v("🟡")
  } else if same(variant_code, v("Low")) {
    return v("🟢")
  } else {
    return v("⚪")
  }
  undef()
}

///|
fn get_status_class(status : V) -> V {
  let variant_code = status
  if same(variant_code, v("Pending")) {
    return v("pending")
  } else if same(variant_code, v("InProgress")) {
    return v("in-progress")
  } else if same(variant_code, v("Completed")) {
    return v("completed")
  } else {
    return v("")
  }
  undef()
}

///|
fn render_todo_list(todo_data : V) -> V {
  let todo_list_div : V = call(global_value("document"), "getElementById", [
    v("todoList"),
  ])
  if truthy(v(!truthy(todo_list_div))) {
    return undef()
  }
  let todos : V = fallback(prop(todo_data, "todos"), () => sequence([]))
  if truthy(v(same(prop(todos, "length"), v(0)))) {
    put(
      todo_list_div,
      "innerHTML",
      v("<div class=\"no-todos\">No todos yet</div>"),
    )
    |> ignore
    return undef()
  }
  let status_counts : V = obj([
    ("Pending", v(0)),
    ("InProgress", v(0)),
    ("Completed", v(0)),
  ])
  call(todos, "forEach", [
    v(fn(todo : V) -> V {
      if truthy(call(status_counts, "hasOwnProperty", [prop(todo, "status")])) {
        ({
          let prior = lookup(status_counts, prop(todo, "status"))
          put(
            status_counts,
            string(prop(todo, "status")),
            combine(lookup(status_counts, prop(todo, "status")), v(1)),
          )
          |> ignore
          prior
        })
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  let summary_parts : V = sequence([
    v("Total: " + string(prop(todos, "length"))),
  ])
  if truthy(v(number(prop(status_counts, "Completed")) > 0.0)) {
    call(summary_parts, "push", [
      v("✅ Completed: " + string(prop(status_counts, "Completed"))),
    ])
    |> ignore
  }
  if truthy(v(number(prop(status_counts, "InProgress")) > 0.0)) {
    call(summary_parts, "push", [
      v("🔄 In Progress: " + string(prop(status_counts, "InProgress"))),
    ])
    |> ignore
  }
  if truthy(v(number(prop(status_counts, "Pending")) > 0.0)) {
    call(summary_parts, "push", [
      v("⏳ Pending: " + string(prop(status_counts, "Pending"))),
    ])
    |> ignore
  }
  let summary_text : V = call(summary_parts, "join", [v(" | ")])
  let todo_items : V = call(
    call(todos, "map", [
      v(fn(todo : V, _index : V) -> V {
        return v(
          "\n    <div class=\"todo-item " +
          string(get_status_class(prop(todo, "status"))) +
          "\">\n      <div class=\"todo-header\">\n        <span class=\"todo-status-icon\">" +
          string(get_status_icon(prop(todo, "status"))) +
          "</span>\n        <span class=\"todo-priority-icon\">" +
          string(get_priority_icon(prop(todo, "priority"))) +
          "</span>\n        <span class=\"todo-id\">[" +
          string(escape_html(prop(todo, "id"))) +
          "]</span>\n        <span class=\"todo-content\">" +
          string(escape_html(prop(todo, "content"))) +
          "</span>\n      </div>\n      " +
          string(
            if truthy(prop(todo, "notes")) {
              v(
                "<div class=\"todo-notes\">📝 " +
                string(escape_html(prop(todo, "notes"))) +
                "</div>",
              )
            } else {
              v("")
            },
          ) +
          "\n    </div>\n  ",
        )
      }),
    ]),
    "join",
    [v("")],
  )
  put(
    todo_list_div,
    "innerHTML",
    v(
      "\n    " +
      string(todo_items) +
      "\n    <div class=\"todo-summary\">📊 " +
      string(summary_text) +
      "</div>\n  ",
    ),
  )
  |> ignore
  undef()
}

///|
fn update_todo_list(todo_data : V) -> V {
  ({
    current_todos.val = todo_data
    current_todos.val
  })
  |> ignore
  render_todo_list(todo_data) |> ignore
  undef()
}

///|
fn load_system_prompt() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [v("/v1/system-prompt")])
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
    let system_prompt_input : V = @host.checked(() => {
      call(global_value("document"), "getElementById", [v("systemPromptInput")])
    })
    let system_prompt : V = @host.checked(() => {
      call(prop(system_prompt_input, "value"), "trim", [])
    })
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/system-prompt"),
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
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/v1/system-prompt"),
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
let save_system_prompt_btn : Ref[V] = Ref(undef())

///|
let clear_system_prompt_btn : Ref[V] = Ref(undef())

///|
fn escape_html(text : V) -> V {
  let div : V = call(global_value("document"), "createElement", [v("div")])
  put(div, "textContent", text) |> ignore
  return prop(div, "innerHTML")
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
fn connect() -> V {
  ({
    event_source.val = make(global_value("EventSource"), [v("/v1/events")])
    event_source.val
  })
  |> ignore
  put(
    event_source.val,
    "onopen",
    v(fn() -> V {
      put(status_div.val, "textContent", v("Status: Connected")) |> ignore
      put(prop(status_div.val, "style"), "color", v("green")) |> ignore
      add_message(v("✓ Connected to server"), undef()) |> ignore
      undef()
    }),
  )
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
      call(global_value("console"), "log", [v("Received maria event:"), desc])
      |> ignore
      if truthy(v(same(prop(desc, "msg"), v("TokenCounted")))) {
        return undef()
      }
      if truthy(v(same(prop(desc, "msg"), v("PreConversation")))) {
        update_task_status(v(true)) |> ignore
      } else if truthy(
          fallback(
            fallback(v(same(prop(desc, "msg"), v("PostConversation"))), () => {
              v(same(prop(desc, "msg"), v("Failed")))
            }),
            () => v(same(prop(desc, "msg"), v("Cancelled"))),
          ),
        ) {
        update_task_status(v(false)) |> ignore
      }
      if truthy(
          then_value(
            then_value(v(same(prop(desc, "msg"), v("PostToolCall"))), () => {
              prop(desc, "tool_call")
            }),
            () => v(!truthy(prop(desc, "error"))),
          ),
        ) {
        let tool_name : V = if truthy(prop(prop(desc, "tool_call"), "function")) {
          prop(prop(prop(desc, "tool_call"), "function"), "name")
        } else {
          absent
        }
        if truthy(
            then_value(v(same(tool_name, v("todo"))), () => prop(desc, "result")),
          ) {
          if truthy(
              then_value(
                call(global_value("Array"), "isArray", [prop(desc, "result")]),
                () => v(same(prop(prop(desc, "result"), "length"), v(2))),
              ),
            ) {
            let _operation : V = lookup(prop(desc, "result"), v(0))
            let todo_data : V = lookup(prop(desc, "result"), v(1))
            if truthy(then_value(todo_data, () => prop(todo_data, "todos"))) {
              update_todo_list(todo_data) |> ignore
            }
          }
        }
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
      put(status_div.val, "textContent", v("Status: Error/Disconnected"))
      |> ignore
      put(prop(status_div.val, "style"), "color", v("red")) |> ignore
      add_message(v("✗ Connection error"), undef()) |> ignore
      undef()
    }),
  )
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  event_source.val = absent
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
  cancel_btn.val = call(global_value("document"), "getElementById", [
    v("cancelBtn"),
  ])
  modules_list_div.val = call(global_value("document"), "getElementById", [
    v("modulesList"),
  ])
  refresh_modules_btn.val = call(global_value("document"), "getElementById", [
    v("refreshModulesBtn"),
  ])
  is_task_running.val = v(false)
  available_tools.val = obj([])
  current_todos.val = obj([
    ("todos", sequence([])),
    ("created_at", absent),
    ("updated_at", absent),
  ])
  queued_messages.val = sequence([])
  call(refresh_modules_btn.val, "addEventListener", [
    v("click"),
    v(load_modules),
  ])
  |> ignore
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
  call(send_btn.val, "addEventListener", [
    v("click"),
    v(fn() -> V {
      promise(() => {
        let message : V = @host.checked(() => {
          call(prop(message_input.val, "value"), "trim", [])
        })
        if truthy(v(!truthy(message))) {
          @host.checked(() => {
            add_message(v("⚠ Please enter a message"), undef())
          })
          |> ignore
          return undef()
        }
        let attempted = wrap_async(() => {
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              v("/v1/message"),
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
              add_message(
                v(
                  "✗ Failed to send message: " +
                  string(prop(response, "statusText")),
                ),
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
                v("✗ Error: " + string(prop(error_value, "message"))),
                undef(),
              )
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
      if truthy(v(same(prop(e, "key"), v("Enter")))) {
        call(send_btn.val, "click", []) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(cancel_btn.val, "addEventListener", [
    v("click"),
    v(fn() -> V {
      promise(() => {
        if truthy(v(!truthy(is_task_running.val))) {
          return undef()
        }
        let attempted = wrap_async(() => {
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              v("/v1/cancel"),
              obj([
                ("method", v("POST")),
                ("headers", obj([("Content-Type", v("application/json"))])),
              ]),
            ])
          })
          if truthy(prop(response, "ok")) {
            @host.checked(() => {
              add_message(v("✓ Task cancellation requested"), undef())
            })
            |> ignore
            @host.checked(() => update_task_status(v(false))) |> ignore
          } else {
            let data : V = wait(() => call(response, "json", []))
            let error_msg : V = fallback(opt(prop(data, "error"), "message"), () => {
              prop(response, "statusText")
            })
            @host.checked(() => {
              add_message(
                v("✗ Failed to cancel task: " + string(error_msg)),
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
                  "✗ Error cancelling task: " +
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
    }),
  ])
  |> ignore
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
      connect() |> ignore
      load_modules() |> ignore
      load_tools() |> ignore
      load_system_prompt() |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
