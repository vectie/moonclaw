///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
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
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  optional_method,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let style_id : Ref[V] = Ref(undef())

///|
let slash_commands : Ref[V] = Ref(undef())

///|
fn create_item(info : V, start_offset : V, range : V) -> V {
  let label : V = prop(info, "name")
  let mut insert_text : V = label
  let mut detail : V = {
    v(0) |> ignore
    undef()
  }
  let variant_code = prop(info, "kind")
  if same(variant_code, v("command")) {
    ({
      insert_text = v(string(label) + " ")
      insert_text
    })
    |> ignore
  } else if same(variant_code, v("file")) {
    ({
      insert_text = v("file:" + string(label) + " ")
      insert_text
    })
    |> ignore
    ({
      detail = prop(info, "uri")
      detail
    })
    |> ignore
  } else if same(variant_code, v("symbol")) {
    ({
      insert_text = v("sym:" + string(label) + " ")
      insert_text
    })
    |> ignore
    ({
      detail = prop(info, "uri")
      detail
    })
    |> ignore
  }
  let arg : V = obj([
    ("info", info),
    ("start", start_offset),
    ("end", combine(start_offset, prop(insert_text, "length"))),
  ])
  return obj([
    ("label", label),
    ("kind", prop(info, "itemKind")),
    ("detail", detail),
    (
      "command",
      obj([
        ("id", v("chat/add-dynamic-variable")),
        ("title", v("Chat: Add Dynamic Variable")),
        ("arguments", sequence([arg])),
      ]),
    ),
    ("insertText", insert_text),
    ("range", range),
  ])
}

///|
fn get_dynamic_variables() -> V {
  return invoke(prop(prop(api_bindings, "dependency_2"), "executeCommand"), [
    v("chat/get-dynamic-variables"),
  ])
}

///|
let chat_dynamic_variable_class : Ref[V] = Ref(undef())

///|
let decorations : Ref[V] = Ref(undef())

///|
let editor_instance : Ref[V] = Ref(undef())

///|
fn setup_dynamic_variable_decoration(editor : V) -> V {
  ({
    editor_instance.val = editor
    editor_instance.val
  })
  |> ignore
  ({
    decorations.val = call(editor, "createDecorationsCollection", [])
    decorations.val
  })
  |> ignore
  let ed : V = call(editor, "onDidChangeModelContent", [
    v(fn(e : V) -> V {
      let model : V = call(editor, "getModel", [])
      if truthy(v(!truthy(model))) {
        return undef()
      }
      let dynamic_variables : V = get_dynamic_variables()
      let changed_variable_indexes : V = make(global_value("Set"), [])
      let variables_to_delete : V = sequence([])
      for change in entries(prop(e, "changes")) {
        let range_start_offset : V = prop(change, "rangeOffset")
        let range_end_offset : V = combine(
          range_start_offset,
          prop(change, "rangeLength"),
        )
        for i = v(0)
            truthy(v(number(i) < scalar(dynamic_variables, "length")))
            i = v(number(i) + 1.0) {
          let variable : V = lookup(dynamic_variables, i)
          if truthy(
              then_value(
                v(number(range_start_offset) < number(prop(variable, "end"))),
                () => {
                  v(number(range_end_offset) > number(prop(variable, "start")))
                },
              ),
            ) {
            let fully_deleted : V = then_value(
              v(number(range_start_offset) <= number(prop(variable, "start"))),
              () => v(number(range_end_offset) >= number(prop(variable, "end"))),
            )
            if truthy(v(!truthy(fully_deleted))) {
              call(variables_to_delete, "push", [i]) |> ignore
            }
            call(changed_variable_indexes, "add", [i]) |> ignore
          }
        }
      }
      if truthy(v(scalar(variables_to_delete, "length") > 0.0)) {
        let edits : V = call(variables_to_delete, "map", [
          v(fn(i : V) -> V {
            let variable : V = lookup(dynamic_variables, i)
            return obj([
              (
                "range",
                call(
                  prop(prop(api_bindings, "dependency_0"), "Range"),
                  "fromPositions",
                  [
                    call(model, "getPositionAt", [prop(variable, "start")]),
                    call(model, "getPositionAt", [prop(variable, "end")]),
                  ],
                ),
              ),
              ("text", v("")),
            ])
          }),
        ])
        call(model, "pushEditOperations", [
          sequence([]),
          edits,
          v(fn() -> V { return absent }),
        ])
        |> ignore
      }
      let ranges : V = optional_method(decorations.val, "getRanges", [])
      if truthy(
          fallback(v(!truthy(ranges)), () => {
            v(same(prop(ranges, "length"), v(0)))
          }),
        ) {
        return undef()
      }
      if truthy(
          v(!same(prop(ranges, "length"), prop(dynamic_variables, "length"))),
        ) {
        return undef()
      }
      let mut ranges_changed : V = v(false)
      for i = v(0)
          truthy(v(number(i) < scalar(ranges, "length")))
          i = v(number(i) + 1.0) {
        let range : V = lookup(ranges, i)
        let variable : V = lookup(dynamic_variables, i)
        let start_offset : V = call(model, "getOffsetAt", [
          call(range, "getStartPosition", []),
        ])
        if truthy(v(!same(start_offset, prop(variable, "start")))) {
          ({
            ranges_changed = v(true)
            ranges_changed
          })
          |> ignore
          break
        }
        let end_offset : V = call(model, "getOffsetAt", [
          call(range, "getEndPosition", []),
        ])
        if truthy(v(!same(end_offset, prop(variable, "end")))) {
          ({
            ranges_changed = v(true)
            ranges_changed
          })
          |> ignore
          break
        }
      }
      if truthy(ranges_changed) {
        invoke(prop(prop(api_bindings, "dependency_2"), "executeCommand"), [
          v("chat/update-dynamic-variable-ranges"),
          obj([
            (
              "ranges",
              call(ranges, "map", [
                v(fn(range : V) -> V {
                  return obj([
                    (
                      "start",
                      call(model, "getOffsetAt", [
                        call(range, "getStartPosition", []),
                      ]),
                    ),
                    (
                      "end",
                      call(model, "getOffsetAt", [
                        call(range, "getEndPosition", []),
                      ]),
                    ),
                  ])
                }),
              ]),
            ),
          ]),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  return obj([
    (
      "dispose",
      v(fn() -> V {
        call(ed, "dispose", []) |> ignore
        ({
          decorations.val = {
            v(0) |> ignore
            undef()
          }
          decorations.val
        })
        |> ignore
        ({
          editor_instance.val = {
            v(0) |> ignore
            undef()
          }
          editor_instance.val
        })
        |> ignore
        undef()
      }),
    ),
  ])
}

///|
let k_trigger_characters : Ref[V] = Ref(undef())

///|
fn find_trigger_character_in_line(line : V, col : V) -> V {
  for i = col; truthy(v(number(i) >= 0.0)); i = v(number(i) - 1.0) {
    let char : V = lookup(line, i)
    if truthy(call(k_trigger_characters.val, "includes", [char])) {
      return obj([("char", char), ("index", i)])
    }
  }
  return {
    v(0) |> ignore
    undef()
  }
}

///|
fn provide_slash_completions(model : V, start_offset : V, range : V) -> V {
  let content : V = call(call(model, "getValue", []), "slice", [
    v(0),
    start_offset,
  ])
  if truthy(
      call(content, "match", [
        make(global_value("RegExp"), [v("^\\s*$"), v("")]),
      ]),
    ) {
    return obj([
      (
        "suggestions",
        call(slash_commands.val, "map", [
          v(fn(command : V) -> V {
            return create_item(
              obj([
                ("kind", v("command")),
                ("name", command),
                (
                  "itemKind",
                  prop(
                    prop(
                      prop(prop(api_bindings, "dependency_0"), "languages"),
                      "CompletionItemKind",
                    ),
                    "Text",
                  ),
                ),
              ]),
              start_offset,
              range,
            )
          }),
        ]),
      ),
    ])
  }
  return absent
}

///|
fn provide_dynamic_variable_completions(
  model : V,
  start_offset : V,
  range : V,
) -> V {
  promise(() => {
    let ral : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "RAL"), [])
    })
    let query : V = @host.checked(() => call(model, "getValueInRange", [range]))
    if truthy(v(same(prop(ral, "platform"), v("vsc-webview")))) {
      let dynamic_variables : V = wait(() => {
        call(prop(ral, "vscodeApi"), "getDynamicVariables", [query])
      })
      return @host.checked(() => {
        obj([
          ("incomplete", v(true)),
          (
            "suggestions",
            call(dynamic_variables, "map", [
              v(fn(v_value : V) -> V {
                return create_item(v_value, start_offset, range)
              }),
            ]),
          ),
        ])
      })
    } else {
      return absent
    }
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  call(prop(prop(api_bindings, "dependency_0"), "editor"), "defineTheme", [
    v("custom-dark"),
    obj([
      ("base", v("vs-dark")),
      ("inherit", v(true)),
      ("rules", sequence([])),
      ("colors", obj([("editor.background", v("#0a0a0a"))])),
    ]),
  ])
  |> ignore
  style_id.val = v("chat-dynamic-variable-style")
  if truthy(
      v(
        !truthy(
          call(global_value("document"), "getElementById", [style_id.val]),
        ),
      ),
    ) {
    let style : V = call(global_value("document"), "createElement", [v("style")])
    put(style, "id", style_id.val) |> ignore
    put(
      style,
      "textContent",
      v(
        "\n        .chat-dynamic-variable {\n          color: #26569e !important;\n          background-color: #adceff7a !important;\n          border-radius: 3px;\n          padding: 0 2px;\n        }\n        .dark .chat-dynamic-variable {\n          color: #85b6ff !important;\n          background-color: #26477866 !important;\n        }\n      ",
      ),
    )
    |> ignore
    call(prop(global_value("document"), "head"), "appendChild", [style])
    |> ignore
  }
  slash_commands.val = sequence([v("fix-all-warnings")])
  chat_dynamic_variable_class.val = v("chat-dynamic-variable")
  invoke(prop(prop(api_bindings, "dependency_2"), "registerCommand"), [
    v("chat/did-change-dynamic-variables"),
    v(fn() -> V {
      let dynamic_variables : V = get_dynamic_variables()
      if truthy(v(!truthy(decorations.val))) {
        return undef()
      }
      let model : V = optional_method(editor_instance.val, "getModel", [])
      if truthy(v(!truthy(model))) {
        return undef()
      }
      call(decorations.val, "set", [
        call(dynamic_variables, "map", [
          v(fn(variable : V) -> V {
            let range : V = call(
              prop(prop(api_bindings, "dependency_0"), "Range"),
              "fromPositions",
              [
                call(model, "getPositionAt", [prop(variable, "start")]),
                call(model, "getPositionAt", [prop(variable, "end")]),
              ],
            )
            return obj([
              (
                "options",
                obj([
                  ("inlineClassName", chat_dynamic_variable_class.val),
                  (
                    "stickiness",
                    prop(
                      prop(
                        prop(prop(api_bindings, "dependency_0"), "editor"),
                        "TrackedRangeStickiness",
                      ),
                      "NeverGrowsWhenTypingAtEdges",
                    ),
                  ),
                ]),
              ),
              ("range", range),
            ])
          }),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "languages"), "register", [
    obj([("id", v("chat"))]),
  ])
  |> ignore
  k_trigger_characters.val = sequence([v("/"), v("#")])
  call(
    prop(prop(api_bindings, "dependency_0"), "languages"),
    "registerCompletionItemProvider",
    [
      obj([("language", v("chat"))]),
      obj([
        ("triggerCharacters", k_trigger_characters.val),
        (
          "provideCompletionItems",
          v(fn(model : V, position : V, context : V) -> V {
            promise(() => {
              let variant_code = prop(context, "triggerKind")
              if same(
                  variant_code,
                  prop(
                    prop(
                      prop(prop(api_bindings, "dependency_0"), "languages"),
                      "CompletionTriggerKind",
                    ),
                    "TriggerCharacter",
                  ),
                ) {
                let start_offset : V = @host.checked(() => {
                  v(number(call(model, "getOffsetAt", [position])) - 1.0)
                })
                let range : V = @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "Range"),
                    "fromPositions",
                    [position],
                  )
                })
                let variant_code = prop(context, "triggerCharacter")
                if same(variant_code, v("/")) {
                  return @host.checked(() => {
                    provide_slash_completions(model, start_offset, range)
                  })
                } else if same(variant_code, v("#")) {
                  return @host.checked(() => {
                    provide_dynamic_variable_completions(
                      model, start_offset, range,
                    )
                  })
                } else {
                  return absent
                }
              } else if same(
                  variant_code,
                  prop(
                    prop(
                      prop(prop(api_bindings, "dependency_0"), "languages"),
                      "CompletionTriggerKind",
                    ),
                    "Invoke",
                  ),
                ) ||
                same(
                  variant_code,
                  prop(
                    prop(
                      prop(prop(api_bindings, "dependency_0"), "languages"),
                      "CompletionTriggerKind",
                    ),
                    "TriggerForIncompleteCompletions",
                  ),
                ) {
                let line : V = @host.checked(() => {
                  call(model, "getLineContent", [prop(position, "lineNumber")])
                })
                let trigger : V = @host.checked(() => {
                  find_trigger_character_in_line(
                    line,
                    v(number(prop(position, "column")) - 2.0),
                  )
                })
                if truthy(
                    v(
                      same(
                        trigger,
                        {
                          v(0) |> ignore
                          undef()
                        },
                      ),
                    ),
                  ) {
                  return absent
                }
                let group_7329 : V = trigger
                let char : V = prop(group_7329, "char")
                let index : V = prop(group_7329, "index")
                let trigger_pos : V = @host.checked(() => {
                  make(prop(prop(api_bindings, "dependency_0"), "Position"), [
                    prop(position, "lineNumber"),
                    combine(index, v(2)),
                  ])
                })
                let start_offset : V = @host.checked(() => {
                  v(number(call(model, "getOffsetAt", [trigger_pos])) - 1.0)
                })
                let range : V = @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "Range"),
                    "fromPositions",
                    [trigger_pos, position],
                  )
                })
                let variant_code = char
                if same(variant_code, v("/")) {
                  return @host.checked(() => {
                    provide_slash_completions(model, start_offset, range)
                  })
                } else if same(variant_code, v("#")) {
                  return @host.checked(() => {
                    provide_dynamic_variable_completions(
                      model, start_offset, range,
                    )
                  })
                }
              }
              undef()
            })
          }),
        ),
      ]),
    ],
  )
  |> ignore
  obj([("setupDynamicVariableDecoration", v(setup_dynamic_variable_decoration))])
}
