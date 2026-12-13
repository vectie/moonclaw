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
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  wait,
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let need : Ref[V] = Ref(undef())

///|
fn mount_source_refresh(document : V, root : V) -> V {
  let panel : V = call(document, "createElement", [v("details")])
  put(panel, "id", v("claw-sources-refresh-panel")) |> ignore
  call(root, "appendChild", [panel]) |> ignore
  let add : V = v(fn(tag : V, key : V, text : V) -> V {
    let node : V = call(document, "createElement", [tag])
    if truthy(key) {
      put(node, "id", combine(v("claw-sources-refresh-"), key)) |> ignore
    }
    put(node, "textContent", text) |> ignore
    call(panel, "appendChild", [node]) |> ignore
    return node
  })
  let field : V = v(fn(tag : V, key : V, title : V) -> V {
    let label : V = invoke(add, [v("label"), v(""), title])
    put(label, "htmlFor", combine(v("claw-sources-refresh-"), key)) |> ignore
    return invoke(add, [tag, key, v("")])
  })
  let button : V = v(fn(key : V, text : V) -> V {
    let node : V = invoke(add, [v("button"), key, text])
    put(node, "type", v("button")) |> ignore
    return node
  })
  invoke(add, [
    v("summary"),
    v(""),
    v("Refresh a local source and review its excerpts"),
  ])
  |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Select a local source in the editor above, then choose its revised same-name file here. Review each old excerpt against the new snapshot. Nothing changes until you preview and replace the unsent working set. Save a source project first if you want to retain the old snapshot.",
    ),
  ])
  |> ignore
  put(
    invoke(field, [
      v("input"),
      v("file"),
      v("Choose the revised file (same local name, at most 256 KiB)"),
    ]),
    "type",
    v("file"),
  )
  |> ignore
  invoke(add, [
    v("p"),
    v("info"),
    v("Choose a local source above, then its revised file."),
  ])
  |> ignore
  let contents : V = invoke(add, [v("details"), v("contents"), v("")])
  let summary : V = call(document, "createElement", [v("summary")])
  let text : V = call(document, "createElement", [v("pre")])
  put(
    summary,
    "textContent",
    v("Inspect every revised line, with exact whitespace and line endings"),
  )
  |> ignore
  call(contents, "appendChild", [summary]) |> ignore
  put(text, "id", v("claw-sources-refresh-lines")) |> ignore
  call(contents, "appendChild", [text]) |> ignore
  invoke(field, [v("select"), v("excerpt"), v("Old excerpt to review")])
  |> ignore
  invoke(add, [v("pre"), v("old"), v("")]) |> ignore
  invoke(field, [
    v("select"),
    v("candidate"),
    v("Exact matching range (no automatic choice)"),
  ])
  |> ignore
  invoke(button, [v("exact"), v("Keep chosen exact match")]) |> ignore
  for
    element_1972 in entries(
      sequence([
        sequence([v("start"), v("Revised first line")]),
        sequence([v("end"), v("Revised last line")]),
      ]),
    ) {
    let group_1972 : V = element_1972
    let key : V = opt(group_1972, "0")
    let label : V = opt(group_1972, "1")
    let node : V = invoke(field, [v("input"), key, label])
    put(node, "type", v("number")) |> ignore
    put(node, "min", v("1")) |> ignore
    put(node, "step", v("1")) |> ignore
  }
  invoke(field, [
    v("textarea"),
    v("purpose"),
    v("Relevance note for a replacement range"),
  ])
  |> ignore
  invoke(button, [v("range"), v("Use revised line range")]) |> ignore
  invoke(button, [
    v("drop"),
    v("Drop this excerpt from the refreshed selection"),
  ])
  |> ignore
  invoke(add, [v("pre"), v("decisions"), v("")]) |> ignore
  invoke(button, [v("preview"), v("Preview refreshed working set")]) |> ignore
  invoke(add, [v("pre"), v("preview-text"), v("")]) |> ignore
  put(
    invoke(button, [v("apply"), v("Replace source with previewed refresh")]),
    "disabled",
    v(true),
  )
  |> ignore
  return panel
}

///|
fn bind_source_refresh(document : V, host : V) -> V {
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [
      combine(v("claw-sources-refresh-"), key),
    ])
  })
  let mut plan : V = absent
  let mut decisions : V = sequence([])
  let mut preview : V = absent
  let options : V = v(fn(target : V, entries_value : V) -> V {
    call(target, "replaceChildren", []) |> ignore
    for
      element_2971 in entries(
        sequence(
          spread([
            sequence([sequence([v(""), v("Choose…")])]),
            v(call(global_value("Array"), "from", [entries_value])),
          ]).cast(),
        ),
      ) {
      let group_2971 : V = element_2971
      let value : V = opt(group_2971, "0")
      let label : V = opt(group_2971, "1")
      let option : V = call(document, "createElement", [v("option")])
      put(option, "value", value) |> ignore
      put(option, "textContent", label) |> ignore
      call(target, "appendChild", [option]) |> ignore
    }
    put(target, "value", v("")) |> ignore
    undef()
  })
  let picked : V = v(fn() -> V {
    let value : V = prop(invoke(node, [v("excerpt")]), "value")
    invoke(need.val, [
      then_value(then_value(plan, () => v(!same(value, v("")))), () => {
        lookup(prop(plan, "rows"), invoke(global_value("Number"), [value]))
      }),
      v("Choose an old excerpt to review"),
    ])
    |> ignore
    return invoke(global_value("Number"), [value])
  })
  let decision_view : V = v(fn() -> V {
    put(
      invoke(node, [v("decisions")]),
      "textContent",
      if truthy(plan) {
        fallback(
          call(
            call(prop(plan, "rows"), "map", [
              v(fn(row : V, index : V) -> V {
                return v(
                  string(combine(index, v(1))) +
                  ". Old lines " +
                  string(prop(row, "start_line")) +
                  "–" +
                  string(prop(row, "end_line")) +
                  ": " +
                  string(
                    if truthy(lookup(decisions, index)) {
                      call(global_value("JSON"), "stringify", [
                        lookup(decisions, index),
                      ])
                    } else {
                      v("needs review")
                    },
                  ),
                )
              }),
            ]),
            "join",
            [v("\n")],
          ),
          () => {
            v("No old excerpts. Preview to replace only the source snapshot.")
          },
        )
      } else {
        v("")
      },
    )
    |> ignore
    undef()
  })
  let row_view : V = v(fn() -> V {
    let index : V = invoke(picked, [])
    let row : V = lookup(prop(plan, "rows"), index)
    put(
      invoke(node, [v("old")]),
      "textContent",
      v(
        "Old lines " +
        string(prop(row, "start_line")) +
        "–" +
        string(prop(row, "end_line")) +
        "\nRelevance: " +
        string(prop(row, "purpose")) +
        "\nExact old text: " +
        string(
          call(global_value("JSON"), "stringify", [prop(row, "content_utf8")]),
        ) +
        "\n" +
        string(prop(prop(row, "candidates"), "length")) +
        " exact matches. " +
        string(
          if truthy(prop(prop(row, "candidates"), "length")) {
            v("Inspect surrounding revised lines before choosing.")
          } else {
            v(
              "The passage changed or disappeared. Select revised lines with a relevance note, or explicitly drop it.",
            )
          },
        ),
      ),
    )
    |> ignore
    invoke(options, [
      invoke(node, [v("candidate")]),
      call(prop(row, "candidates"), "map", [
        v(fn(range : V, i : V) -> V {
          return sequence([
            invoke(global_value("String"), [i]),
            v(
              "Lines " +
              string(prop(range, "start_line")) +
              "–" +
              string(prop(range, "end_line")),
            ),
          ])
        }),
      ]),
    ])
    |> ignore
    put(invoke(node, [v("start")]), "value", v("")) |> ignore
    put(invoke(node, [v("end")]), "value", v("")) |> ignore
    put(invoke(node, [v("purpose")]), "value", prop(row, "purpose")) |> ignore
    undef()
  })
  let invalidate : V = v(fn(keep_plan : V) -> V {
    ({
      preview = absent
      preview
    })
    |> ignore
    put(invoke(node, [v("preview-text")]), "textContent", v("")) |> ignore
    put(invoke(node, [v("apply")]), "disabled", v(true)) |> ignore
    if truthy(keep_plan) {
      return undef()
    }
    ({
      plan = absent
      plan
    })
    |> ignore
    ({
      decisions = sequence([])
      decisions
    })
    |> ignore
    put(invoke(node, [v("file")]), "value", v("")) |> ignore
    put(
      invoke(node, [v("info")]),
      "textContent",
      v("Choose a local source above, then its revised file."),
    )
    |> ignore
    for key in entries(sequence([v("old"), v("lines"), v("decisions")])) {
      put(invoke(node, [key]), "textContent", v("")) |> ignore
    }
    for key in entries(sequence([v("excerpt"), v("candidate")])) {
      invoke(options, [invoke(node, [key]), sequence([])]) |> ignore
    }
    for key in entries(sequence([v("start"), v("end"), v("purpose")])) {
      put(invoke(node, [key]), "value", v("")) |> ignore
    }
    undef()
  })
  call(host, "listen", [
    invoke(node, [v("file")]),
    v("change"),
    v(fn() -> V {
      promise(() => {
        let files : V = @host.checked(() => {
          call(global_value("Array"), "from", [
            fallback(prop(invoke(node, [v("file")]), "files"), () => {
              sequence([])
            }),
          ])
        })
        @host.checked(() => call(host, "invalidate", [])) |> ignore
        if truthy(v(!truthy(prop(files, "length")))) {
          return undef()
        }
        ({
          let pending_item = invoke(
            call(host, "perform", [
              v(fn(__value : V, valid : V) -> V {
                promise(() => {
                  @host.checked(() => {
                    invoke(need.val, [
                      v(same(prop(files, "length"), v(1))),
                      v("Choose exactly one revised source file"),
                    ])
                  })
                  |> ignore
                  let key : V = @host.checked(() => {
                    call(host, "selectedSource", [])
                  })
                  let group_5181 : V = wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "readLocalFiles"),
                      [files],
                    )
                  })
                  let replacement : V = opt(group_5181, "0")
                  @host.checked(() => invoke(valid, [])) |> ignore
                  let prepared : V = wait(() => {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_1"),
                        "prepareSourceRefresh",
                      ),
                      [call(host, "getSession", []), key, replacement],
                    )
                  })
                  @host.checked(() => invoke(valid, [])) |> ignore
                  @host.checked(() => {
                    plan = prepared
                    plan
                  })
                  |> ignore
                  @host.checked(() => {
                    decisions = call(prop(plan, "rows"), "map", [
                      v(fn() -> V { return absent }),
                    ])
                    decisions
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      invoke(node, [v("info")]),
                      "textContent",
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_1"),
                          "describeSourceRefresh",
                        ),
                        [plan],
                      ),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      invoke(node, [v("lines")]),
                      "textContent",
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_1"),
                          "quoteSourceLines",
                        ),
                        [prop(prop(plan, "replacement"), "content_utf8")],
                      ),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    invoke(options, [
                      invoke(node, [v("excerpt")]),
                      call(prop(plan, "rows"), "map", [
                        v(fn(row : V, index : V) -> V {
                          return sequence([
                            invoke(global_value("String"), [index]),
                            v(
                              string(combine(index, v(1))) +
                              ". Old lines " +
                              string(prop(row, "start_line")) +
                              "–" +
                              string(prop(row, "end_line")) +
                              " · " +
                              string(prop(prop(row, "candidates"), "length")) +
                              " exact matches",
                            ),
                          ])
                        }),
                      ]),
                    ])
                  })
                  |> ignore
                  if truthy(prop(prop(plan, "rows"), "length")) {
                    @host.checked(() => {
                      put(invoke(node, [v("excerpt")]), "value", v("0"))
                    })
                    |> ignore
                    @host.checked(() => invoke(row_view, [])) |> ignore
                  }
                  @host.checked(() => invoke(decision_view, [])) |> ignore
                  @host.checked(() => {
                    call(host, "status", [
                      v(
                        "Revised snapshot loaded for review. Choose a decision for every old excerpt, then preview. Sources and the task draft are unchanged.",
                      ),
                    ])
                  })
                  |> ignore
                  undef()
                })
              }),
            ]),
            [],
          )
          wait(() => pending_item)
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  call(host, "listen", [
    invoke(node, [v("excerpt")]),
    v("change"),
    call(host, "action", [row_view]),
  ])
  |> ignore
  for
    element_6036 in entries(
      sequence([
        sequence([v("candidate"), v("change")]),
        sequence([v("start"), v("input")]),
        sequence([v("end"), v("input")]),
        sequence([v("purpose"), v("input")]),
      ]),
    ) {
    let group_6036 : V = element_6036
    let key : V = opt(group_6036, "0")
    let event : V = opt(group_6036, "1")
    call(host, "listen", [
      invoke(node, [key]),
      event,
      call(host, "action", [v(fn() -> V { undef() })]),
    ])
    |> ignore
  }
  for mode in entries(sequence([v("exact"), v("range"), v("drop")])) {
    call(host, "listen", [
      invoke(node, [mode]),
      v("click"),
      call(host, "action", [
        v(fn() -> V {
          let index : V = invoke(picked, [])
          let row : V = lookup(prop(plan, "rows"), index)
          if truthy(v(same(mode, v("exact")))) {
            invoke(need.val, [
              then_value(
                v(!same(prop(invoke(node, [v("candidate")]), "value"), v(""))),
                () => {
                  lookup(
                    prop(row, "candidates"),
                    invoke(global_value("Number"), [
                      prop(invoke(node, [v("candidate")]), "value"),
                    ]),
                  )
                },
              ),
              v("Choose an exact matching range"),
            ])
            |> ignore
            put(
              decisions,
              string(index),
              obj([
                ("mode", mode),
                (
                  "candidate",
                  invoke(global_value("Number"), [
                    prop(invoke(node, [v("candidate")]), "value"),
                  ]),
                ),
              ]),
            )
            |> ignore
          }
          if truthy(v(same(mode, v("range")))) {
            let check : V = obj([
              ("mode", mode),
              (
                "start_line",
                invoke(global_value("Number"), [
                  prop(invoke(node, [v("start")]), "value"),
                ]),
              ),
              (
                "end_line",
                invoke(global_value("Number"), [
                  prop(invoke(node, [v("end")]), "value"),
                ]),
              ),
              (
                "purpose",
                call(prop(invoke(node, [v("purpose")]), "value"), "trim", []),
              ),
            ])
            invoke(need.val, [
              then_value(
                then_value(
                  then_value(
                    then_value(
                      then_value(
                        then_value(
                          call(global_value("Number"), "isSafeInteger", [
                            prop(check, "start_line"),
                          ]),
                          () => v(number(prop(check, "start_line")) >= 1.0),
                        ),
                        () => {
                          call(global_value("Number"), "isSafeInteger", [
                            prop(check, "end_line"),
                          ])
                        },
                      ),
                      () => {
                        v(
                          number(prop(check, "end_line")) >=
                          number(prop(check, "start_line")),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(prop(plan, "replacement"), "content_utf8"),
                          v(""),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      number(prop(check, "end_line")) <=
                      scalar(
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "linesOf"),
                          [prop(prop(plan, "replacement"), "content_utf8")],
                        ),
                        "length",
                      ),
                    )
                  },
                ),
                () => prop(check, "purpose"),
              ),
              v("Choose valid revised line numbers and a relevance note"),
            ])
            |> ignore
            put(decisions, string(index), check) |> ignore
          }
          if truthy(v(same(mode, v("drop")))) {
            put(decisions, string(index), obj([("mode", mode)])) |> ignore
          }
          invoke(decision_view, []) |> ignore
          call(host, "status", [
            v(
              "Refresh decision recorded for this excerpt. Review all decisions and preview before replacing the source.",
            ),
          ])
          |> ignore
          undef()
        }),
      ]),
    ])
    |> ignore
  }
  call(host, "listen", [
    invoke(node, [v("preview")]),
    v("click"),
    call(host, "perform", [
      v(fn(__value : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [plan, v("Choose a revised file first")])
          })
          |> ignore
          let result_value : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_1"), "previewSourceRefresh"),
              [plan, decisions],
            )
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            preview = result_value
            preview
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("preview-text")]),
              "textContent",
              combine(
                v(
                  "Complete proposed source project, including every source byte and the final ordered excerpts:\n",
                ),
                prop(result_value, "raw"),
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            put(invoke(node, [v("apply")]), "disabled", v(false))
          })
          |> ignore
          @host.checked(() => {
            call(host, "status", [
              v(
                "Refreshed working set ready for inspection. Replacing updates only unsent sources and excerpts; any existing task draft remains unchanged.",
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  call(host, "listen", [
    invoke(node, [v("apply")]),
    v("click"),
    v(fn() -> V {
      let prepared : V = preview
      return invoke(
        call(host, "perform", [
          v(fn(__value : V, valid : V) -> V {
            promise(() => {
              let next : V = wait(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_1"),
                    "acceptSourceRefresh",
                  ),
                  [call(host, "getSession", []), prepared],
                )
              })
              @host.checked(() => invoke(valid, [])) |> ignore
              @host.checked(() => call(host, "replaceSession", [next]))
              |> ignore
              @host.checked(() => invoke(invalidate, [v(false)])) |> ignore
              @host.checked(() => {
                call(host, "status", [
                  v(
                    "Local source and reviewed excerpts replaced. Notes and task order were retained for kept excerpts. Preview and apply the ordinary source brief to update the task draft; save a source project to keep this revision.",
                  ),
                ])
              })
              |> ignore
              undef()
            })
          }),
        ]),
        [],
      )
    }),
  ])
  |> ignore
  call(host, "listen", [
    invoke(node, [v("panel")]),
    v("toggle"),
    v(fn() -> V {
      if truthy(v(!truthy(prop(invoke(node, [v("panel")]), "open")))) {
        call(host, "invalidate", []) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  return obj([("invalidate", invalidate)])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  need.val = v(fn(ok : V, message : V) -> V {
    if truthy(v(!truthy(ok))) {
      return throw_value(make(global_value("Error"), [message]))
    }
    undef()
  })
  obj([
    ("mountSourceRefresh", v(mount_source_refresh)),
    ("bindSourceRefresh", v(bind_source_refresh)),
  ])
}
