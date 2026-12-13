///|
using @host {
  type V,
  v,
  prop,
  undef,
  opt,
  call,
  invoke,
  put,
  truthy,
  same,
  obj,
  merge,
  sequence,
  then_value,
  default_value,
  optional_method,
}

///|
let api_bindings : V = obj([])

///|
fn compute_disabled(chat_status : V, value : V) -> V {
  return then_value(v(same(chat_status, v("ready"))), () => {
    v(same(prop(call(value, "trim", []), "length"), v(0)))
  })
}

///|
fn clear(editor : V) -> V {
  let model : V = call(editor, "getModel", [])
  if truthy(model) {
    call(model, "setValue", [v("")]) |> ignore
  }
  undef()
}

///|
fn task_prompt_input(arg_0 : V) -> V {
  let group_698 : V = arg_0
  let on_change : V = prop(group_698, "onChange")
  let on_submit : V = prop(group_698, "onSubmit")
  let on_add_dynamic_variable : V = prop(group_698, "onAddDynamicVariable")
  let on_update_dynamic_variable_ranges : V = prop(
    group_698, "onUpdateDynamicVariableRanges",
  )
  let dynamic_variables : V = prop(group_698, "dynamicVariables")
  let class_name : V = default_value(prop(group_698, "className"), () => v(""))
  let input_tools : V = prop(group_698, "inputTools")
  let placeholder : V = prop(group_698, "placeholder")
  let chat_status : V = default_value(prop(group_698, "chatStatus"), () => {
    v("ready")
  })
  let ref_value : V = prop(group_698, "ref")
  let tools : V = if truthy(input_tools) {
    input_tools
  } else {
    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_6"), "PromptInputTools"),
      obj([]),
    ])
  }
  let editor_ref : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "useRef"),
    [
      {
        v(0) |> ignore
        undef()
      },
    ],
  )
  let group_1012 : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "useState"),
    [v(true)],
  )
  let disabled : V = opt(group_1012, "0")
  let set_disabled : V = opt(group_1012, "1")
  invoke(prop(prop(api_bindings, "dependency_2"), "useImperativeHandle"), [
    ref_value,
    v(fn() -> V {
      return obj([
        (
          "clear",
          v(fn() -> V {
            if truthy(prop(editor_ref, "current")) {
              clear(prop(editor_ref, "current")) |> ignore
            }
            undef()
          }),
        ),
        (
          "focus",
          v(fn() -> V {
            if truthy(prop(editor_ref, "current")) {
              call(prop(editor_ref, "current"), "focus", []) |> ignore
            }
            undef()
          }),
        ),
      ])
    }),
    sequence([]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      if truthy(v(!truthy(prop(editor_ref, "current")))) {
        return undef()
      }
      let d : V = call(
        prop(prop(api_bindings, "dependency_1"), "editor"),
        "registerCommand",
        [
          v("chat/send"),
          v(fn() -> V {
            let model : V = optional_method(
              prop(editor_ref, "current"),
              "getModel",
              [],
            )
            if truthy(v(!truthy(model))) {
              return undef()
            }
            let value : V = call(model, "getValue", [])
            let is_disabled : V = compute_disabled(chat_status, value)
            if truthy(is_disabled) {
              return undef()
            }
            invoke(on_submit, []) |> ignore
            undef()
          }),
        ],
      )
      return v(fn() -> V {
        call(d, "dispose", []) |> ignore
        undef()
      })
    }),
    sequence([chat_status, on_submit]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      let d : V = call(
        prop(prop(api_bindings, "dependency_1"), "editor"),
        "registerCommand",
        [
          v("chat/add-dynamic-variable"),
          v(fn(__value : V, arg : V) -> V {
            invoke(on_add_dynamic_variable, [arg]) |> ignore
            undef()
          }),
        ],
      )
      return v(fn() -> V {
        call(d, "dispose", []) |> ignore
        undef()
      })
    }),
    sequence([on_add_dynamic_variable]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      let d : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "registerCommand"),
        [
          v("chat/get-dynamic-variables"),
          v(fn() -> V { return dynamic_variables }),
        ],
      )
      return v(fn() -> V {
        call(d, "dispose", []) |> ignore
        undef()
      })
    }),
    sequence([dynamic_variables]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      invoke(prop(prop(api_bindings, "dependency_4"), "executeCommand"), [
        v("chat/did-change-dynamic-variables"),
      ])
      |> ignore
      undef()
    }),
    sequence([dynamic_variables]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      let d : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "registerCommand"),
        [
          v("chat/update-dynamic-variable-ranges"),
          v(fn(arg : V) -> V {
            invoke(on_update_dynamic_variable_ranges, [prop(arg, "ranges")])
            |> ignore
            undef()
          }),
        ],
      )
      return v(fn() -> V {
        call(d, "dispose", []) |> ignore
        undef()
      })
    }),
    sequence([on_update_dynamic_variable_ranges]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      if truthy(v(!truthy(prop(editor_ref, "current")))) {
        return undef()
      }
      let model : V = call(prop(editor_ref, "current"), "getModel", [])
      if truthy(v(!truthy(model))) {
        return undef()
      }
      let value : V = call(model, "getValue", [])
      invoke(set_disabled, [compute_disabled(chat_status, value)]) |> ignore
      let d : V = call(model, "onDidChangeContent", [
        v(fn() -> V {
          let value2 : V = call(model, "getValue", [])
          invoke(set_disabled, [compute_disabled(chat_status, value2)])
          |> ignore
          invoke(on_change, [value2]) |> ignore
          undef()
        }),
      ])
      return v(fn() -> V {
        call(d, "dispose", []) |> ignore
        undef()
      })
    }),
    sequence([chat_status, on_change]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      if truthy(v(!truthy(prop(editor_ref, "current")))) {
        return undef()
      }
      call(prop(editor_ref, "current"), "updateOptions", [
        obj([("placeholder", placeholder)]),
      ])
      |> ignore
      undef()
    }),
    sequence([placeholder]),
  ])
  |> ignore
  let editor_did_mount : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "useCallback"),
    [
      v(fn(editor : V, monaco2 : V) -> V {
        put(editor_ref, "current", editor) |> ignore
        let d : V = call(prop(monaco2, "editor"), "addKeybindingRules", [
          sequence([
            obj([
              ("keybinding", prop(prop(monaco2, "KeyCode"), "Enter")),
              ("command", v("chat/send")),
              ("when", v("editorTextFocus && !suggestWidgetVisible")),
            ]),
          ]),
        ])
        return d
      }),
      sequence([]),
    ],
  )
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_6"), "PromptInput"),
    obj([
      (
        "className",
        invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
          v("mx-auto max-w-4xl shadow-lg transition-shadow hover:shadow-xl"),
          class_name,
        ]),
      ),
      (
        "onSubmit",
        v(fn(e : V) -> V {
          call(e, "preventDefault", []) |> ignore
          if truthy(prop(editor_ref, "current")) {
            clear(prop(editor_ref, "current")) |> ignore
            invoke(on_submit, []) |> ignore
          }
          undef()
        }),
      ),
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("div"),
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                  v(
                    "w-full resize-none rounded-none border-none p-3 shadow-none ring-0 outline-none",
                  ),
                  v(
                    "field-sizing-content max-h-[6lh] bg-transparent dark:bg-transparent",
                  ),
                  v("focus-visible:ring-0"),
                ]),
              ),
              (
                "children",
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  obj([("editorDidMount", editor_did_mount)]),
                ]),
              ),
            ]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            prop(prop(api_bindings, "dependency_6"), "PromptInputToolbar"),
            obj([
              (
                "children",
                sequence([
                  tools,
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "PromptInputSubmit",
                    ),
                    obj([
                      ("disabled", disabled),
                      ("status", chat_status),
                      ("className", v("cursor-pointer transition-all")),
                    ]),
                  ]),
                ]),
              ),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("TaskPromptInput", v(task_prompt_input))])
}
