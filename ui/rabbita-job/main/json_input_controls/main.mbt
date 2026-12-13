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
  same,
  combine,
  obj,
  accessor,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  optional_method,
  type_name,
  wait,
  promise,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let need : Ref[V] = Ref(undef())

///|
fn mount_j_s_o_n_input(document : V, anchor : V) -> V {
  let root : V = call(document, "createElement", [v("details")])
  put(root, "id", v("claw-json-panel")) |> ignore
  put(root, "className", v("panel")) |> ignore
  let summary : V = call(document, "createElement", [v("summary")])
  put(summary, "textContent", v("Choose nested JSON values for a task"))
  |> ignore
  call(root, "appendChild", [summary]) |> ignore
  let add : V = v(fn(tag : V, key : V, arg_2 : V) -> V {
    let text : V = default_value(arg_2, () => v(""))
    let node : V = call(document, "createElement", [tag])
    put(node, "id", combine(v("claw-json-"), key)) |> ignore
    put(node, "textContent", text) |> ignore
    call(root, "appendChild", [node]) |> ignore
    return node
  })
  let field : V = v(fn(tag : V, key : V, title : V) -> V {
    let label : V = invoke(add, [v("label"), combine(key, v("-label")), title])
    put(label, "htmlFor", combine(v("claw-json-"), key)) |> ignore
    return invoke(add, [tag, key])
  })
  let button : V = v(fn(key : V, title : V) -> V {
    let node : V = invoke(add, [v("button"), key, title])
    put(node, "type", v("button")) |> ignore
    return node
  })
  invoke(add, [
    v("p"),
    v("help"),
    v(
      "Open a local UTF-8 JSON or JSON Lines export, inspect exact typed values, then select only the paths this task needs. Up to 256 KiB, 4096 nodes and 32 nesting levels. No upload, URL fetch or task starts here. A valid new import replaces the unsent selection only; a failed import keeps it.",
    ),
  ])
  |> ignore
  let format : V = invoke(field, [
    v("select"),
    v("format"),
    v("Input format (choose before opening a file)"),
  ])
  for
    element_1442 in entries(
      sequence([
        sequence([v("json"), v("JSON: one complete document")]),
        sequence([
          v("jsonl"),
          v("JSON Lines: one complete document per nonblank line"),
        ]),
      ]),
    ) {
    let group_1442 : V = element_1442
    let value : V = opt(group_1442, "0")
    let title : V = opt(group_1442, "1")
    let option : V = call(document, "createElement", [v("option")])
    put(option, "value", value) |> ignore
    put(option, "textContent", title) |> ignore
    call(format, "appendChild", [option]) |> ignore
  }
  put(format, "value", v("json")) |> ignore
  let file : V = invoke(field, [
    v("input"),
    v("file"),
    v("Open one local snapshot"),
  ])
  put(file, "type", v("file")) |> ignore
  put(file, "accept", v(".json,.jsonl,.ndjson,application/json,text/plain"))
  |> ignore
  invoke(add, [v("p"), v("identity"), v("No JSON imported.")]) |> ignore
  invoke(field, [
    v("input"),
    v("query"),
    v("Find literal text in paths, types or values (selection is unchanged)"),
  ])
  |> ignore
  invoke(add, [v("p"), v("matches")]) |> ignore
  invoke(field, [
    v("select"),
    v("node"),
    v("Matching JSON value: document, JSON Pointer and type"),
  ])
  |> ignore
  invoke(add, [v("pre"), v("node-text")]) |> ignore
  invoke(button, [v("add"), v("Add inspected JSON value")]) |> ignore
  invoke(add, [
    v("p"),
    v("projection-help"),
    v(
      "Choose ordered exact fields across records: inspect an array above or choose JSON Lines documents below. Enter /id for one field, or [\"/id\",\"/details/amount\"] for several fields in that order. Empty input or [\"\"] includes complete records. Preview shows each record and every cell, distinguishing missing from null. Nothing is selected automatically.",
    ),
  ])
  |> ignore
  let projection_mode : V = invoke(field, [
    v("select"),
    v("projection-mode"),
    v("Project records from"),
  ])
  for
    element_2668 in entries(
      sequence([
        sequence([v("array"), v("Immediate items of the inspected array")]),
        sequence([v("jsonl"), v("All imported JSON Lines documents")]),
      ]),
    ) {
    let group_2668 : V = element_2668
    let value : V = opt(group_2668, "0")
    let title : V = opt(group_2668, "1")
    let option : V = call(document, "createElement", [v("option")])
    put(option, "value", value) |> ignore
    put(option, "textContent", title) |> ignore
    call(projection_mode, "appendChild", [option]) |> ignore
  }
  put(projection_mode, "value", v("array")) |> ignore
  let cohort_type : V = invoke(field, [
    v("select"),
    v("cohort-type"),
    v("Keep records whose field equals a typed scalar (optional)"),
  ])
  for
    value in entries(
      sequence([v("all"), v("string"), v("number"), v("boolean"), v("null")]),
    ) {
    let option : V = call(document, "createElement", [v("option")])
    put(option, "value", value) |> ignore
    put(
      option,
      "textContent",
      if truthy(v(same(value, v("all")))) {
        v("All records (no predicate)")
      } else {
        value
      },
    )
    |> ignore
    call(cohort_type, "appendChild", [option]) |> ignore
  }
  put(cohort_type, "value", v("all")) |> ignore
  invoke(field, [
    v("input"),
    v("cohort-pointer"),
    v(
      "Cohort field: exact relative JSON Pointer (empty means the record itself)",
    ),
  ])
  |> ignore
  invoke(field, [
    v("input"),
    v("cohort-value"),
    v("Equals JSON scalar: for example \"ready\", 1, true or null"),
  ])
  |> ignore
  invoke(add, [
    v("p"),
    v("cohort-help"),
    v(
      "Equality keeps types separate. Strings compare decoded text; numbers compare exact decimal values (1, 1.0 and 1e0 match; -0 equals 0). Missing fields never equal null. No expressions or coercion. Original selected JSON spelling is preserved. Preview shows the source-ordered cohort; literal search above is not a record filter.",
    ),
  ])
  |> ignore
  invoke(field, [
    v("textarea"),
    v("projection-pointer"),
    v(
      "Ordered relative JSON Pointers: one pointer or a JSON array of pointer strings",
    ),
  ])
  |> ignore
  invoke(button, [v("projection-preview"), v("Preview record fields")])
  |> ignore
  invoke(add, [v("pre"), v("projection-text")]) |> ignore
  put(
    invoke(button, [
      v("projection-add"),
      v("Add previewed values: record order, then field order"),
    ]),
    "disabled",
    v(true),
  )
  |> ignore
  invoke(add, [
    v("p"),
    v("projection-order"),
    v(
      "New values append record by record, in your chosen field order. Existing selected values keep their positions; already-selected values are not added twice. Missing cells are omitted and explicit null is included. The task packet is still an ordered flat list with exact document and pointer identities, not a structured table or record packet. Duplicate or parent/child field pointers are refused, even when missing.",
    ),
  ])
  |> ignore
  invoke(field, [
    v("select"),
    v("selected"),
    v("Selected values, in task order"),
  ])
  |> ignore
  invoke(button, [v("up"), v("Move selected value up")]) |> ignore
  invoke(button, [v("down"), v("Move selected value down")]) |> ignore
  invoke(button, [v("remove"), v("Remove selected value")]) |> ignore
  invoke(field, [
    v("textarea"),
    v("purpose"),
    v("Why should these values inform the task?"),
  ])
  |> ignore
  let budget : V = invoke(field, [
    v("input"),
    v("budget"),
    v("Exact selected JSON text: UTF-8 byte budget, not tokens"),
  ])
  put(budget, "type", v("number")) |> ignore
  put(budget, "min", v("1024")) |> ignore
  put(budget, "max", v("16384")) |> ignore
  put(budget, "step", v("1")) |> ignore
  put(budget, "value", v("8192")) |> ignore
  invoke(add, [v("pre"), v("selection")]) |> ignore
  invoke(button, [v("preview"), v("Preview selected JSON in task")]) |> ignore
  invoke(add, [v("pre"), v("preview-text")]) |> ignore
  put(
    invoke(button, [v("apply"), v("Put previewed JSON in draft")]),
    "disabled",
    v(true),
  )
  |> ignore
  invoke(button, [v("detach"), v("Remove JSON block from draft")]) |> ignore
  invoke(button, [v("clear"), v("Clear unsent JSON")]) |> ignore
  invoke(button, [v("cancel"), v("Interrupt preparation")]) |> ignore
  let status : V = invoke(add, [
    v("p"),
    v("status"),
    v(
      "Nothing is selected automatically. Unsent preparation is lost on reload or leaving this Work thread.",
    ),
  ])
  call(status, "setAttribute", [v("role"), v("status")]) |> ignore
  call(status, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  invoke(add, [
    v("p"),
    v("limits"),
    v(
      "Select up to 32 nonoverlapping values with 1024–16384 selected UTF-8 bytes. Selecting an object or array includes all its children; inspect before adding it. JSON Pointer uses ~0 for ~ and ~1 for /; array positions are zero-based. Number spelling, string escapes, null and boolean types are kept exactly. Duplicate object keys are refused. Use the ordinary Plan, Preview, Promote and Confirm controls for work and authority.",
    ),
  ])
  |> ignore
  call(anchor, "insertAdjacentElement", [v("afterend"), root]) |> ignore
  return root
}

///|
fn bind_j_s_o_n_input(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-json-"), key)])
  })
  let root : V = invoke(node, [v("panel")])
  if truthy(
      fallback(v(!truthy(root)), () => prop(prop(root, "dataset"), "bound")),
    ) {
    return absent
  }
  put(prop(root, "dataset"), "bound", v("true")) |> ignore
  let composer : V = v(fn() -> V {
    return call(document, "getElementById", [v("claw-procedure-composer")])
  })
  let context_text : V = v(fn() -> V {
    return fallback(
      opt(
        call(document, "getElementById", [v("claw-procedure-context")]),
        "textContent",
      ),
      () => v(""),
    )
  })
  let transport : V = fallback(prop(options, "transport"), () => {
    v(fn() -> V {
      return prop(global_value("globalThis"), "__moonclawTransport")
    })
  })
  let ownership : V = v(fn() -> V {
    return call(global_value("JSON"), "stringify", [
      sequence([
        invoke(context_text, []),
        fallback(optional_method(invoke(transport, []), "base", []), () => v("")),
        fallback(optional_method(invoke(transport, []), "epoch", []), () => v(0)),
      ]),
    ])
  })
  let events : V = make(global_value("AbortController"), [])
  let listen : V = v(fn(target : V, type_value : V, handler : V) -> V {
    return call(target, "addEventListener", [
      type_value,
      handler,
      obj([("signal", prop(events, "signal"))]),
    ])
  })
  let mut selection : V = absent
  let mut scope : V = invoke(ownership, [])
  let mut generation : V = v(0)
  let mut pending : V = v(false)
  let mut preview : V = absent
  let mut projection : V = absent
  let status : V = v(fn(message : V) -> V {
    if truthy(
        v(!same(prop(invoke(node, [v("status")]), "textContent"), message)),
      ) {
      put(invoke(node, [v("status")]), "textContent", message) |> ignore
    }
    undef()
  })
  let invalidate : V = v(fn() -> V {
    ({
      let prior = generation
      ({
        generation = combine(generation, v(1))
        generation
      })
      |> ignore
      prior
    })
    |> ignore
    ({
      pending = v(false)
      pending
    })
    |> ignore
    ({
      preview = absent
      preview
    })
    |> ignore
    ({
      projection = absent
      projection
    })
    |> ignore
    put(invoke(node, [v("projection-text")]), "textContent", v("")) |> ignore
    put(invoke(node, [v("projection-add")]), "disabled", v(true)) |> ignore
    put(invoke(node, [v("preview-text")]), "textContent", v("")) |> ignore
    put(invoke(node, [v("apply")]), "disabled", v(true)) |> ignore
    undef()
  })
  let choices : V = v(fn(key : V, entries_value : V) -> V {
    let target : V = invoke(node, [key])
    let value : V = prop(target, "value")
    call(target, "replaceChildren", []) |> ignore
    for
      element_7526 in entries(
        sequence(
          spread([
            sequence([sequence([v(""), v("Choose…")])]),
            v(call(global_value("Array"), "from", [entries_value])),
          ]).cast(),
        ),
      ) {
      let group_7526 : V = element_7526
      let id : V = opt(group_7526, "0")
      let label : V = opt(group_7526, "1")
      let option : V = call(document, "createElement", [v("option")])
      put(option, "value", id) |> ignore
      put(option, "textContent", label) |> ignore
      call(target, "appendChild", [option]) |> ignore
    }
    put(
      target,
      "value",
      if truthy(
          call(entries_value, "some", [
            v(fn(arg_0 : V) -> V {
              let group_7732 : V = arg_0
              let id : V = opt(group_7732, "0")
              return v(same(id, value))
            }),
          ]),
        ) {
        value
      } else {
        v("")
      },
    )
    |> ignore
    undef()
  })
  let inspect : V = v(fn() -> V {
    let value : V = optional_method(
      opt(opt(selection, "snapshot"), "nodes"),
      "find",
      [
        v(fn(item : V) -> V {
          return v(
            same(prop(item, "id"), prop(invoke(node, [v("node")]), "value")),
          )
        }),
      ],
    )
    put(
      invoke(node, [v("node-text")]),
      "textContent",
      if truthy(value) {
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "nodeLabel"),
                          [value],
                        ),
                        v(" · physical lines "),
                      ),
                      prop(value, "start_line"),
                    ),
                    v("–"),
                  ),
                  prop(value, "end_line"),
                ),
                v("\nExact JSON text ("),
              ),
              prop(
                call(make(global_value("TextEncoder"), []), "encode", [
                  prop(value, "json_text"),
                ]),
                "length",
              ),
            ),
            v(" bytes):\n"),
          ),
          prop(value, "json_text"),
        )
      } else {
        v(
          "Choose a matching value to inspect. Objects and arrays include their complete subtree.",
        )
      },
    )
    |> ignore
    undef()
  })
  let render : V = v(fn() -> V {
    let snapshot : V = opt(selection, "snapshot")
    let matches : V = if truthy(snapshot) {
      invoke(prop(prop(api_bindings, "dependency_0"), "matchingJSONNodes"), [
        snapshot,
        prop(invoke(node, [v("query")]), "value"),
      ])
    } else {
      sequence([])
    }
    invoke(choices, [
      v("node"),
      call(matches, "map", [
        v(fn(value : V) -> V {
          return sequence([
            prop(value, "id"),
            invoke(prop(prop(api_bindings, "dependency_0"), "nodeLabel"), [
              value,
            ]),
          ])
        }),
      ]),
    ])
    |> ignore
    invoke(choices, [
      v("selected"),
      call(
        fallback(optional_method(selection, "selected", []), () => sequence([])),
        "map",
        [
          v(fn(value : V, index : V) -> V {
            return sequence([
              prop(value, "id"),
              combine(
                combine(combine(index, v(1)), v(". ")),
                invoke(prop(prop(api_bindings, "dependency_0"), "nodeLabel"), [
                  value,
                ]),
              ),
            ])
          }),
        ],
      ),
    ])
    |> ignore
    put(
      invoke(node, [v("identity")]),
      "textContent",
      if truthy(snapshot) {
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(
                              prop(prop(snapshot, "source"), "name"),
                              v(" · "),
                            ),
                            prop(snapshot, "format"),
                          ),
                          v(" · "),
                        ),
                        prop(prop(snapshot, "source"), "bytes"),
                      ),
                      v(" bytes · "),
                    ),
                    prop(snapshot, "documents"),
                  ),
                  v(" documents · "),
                ),
                prop(prop(snapshot, "nodes"), "length"),
              ),
              v(" nodes\n"),
            ),
            prop(prop(snapshot, "source"), "sha256"),
          ),
          v("\nFrozen snapshot; authenticity and disk freshness unverified."),
        )
      } else {
        v("No JSON imported.")
      },
    )
    |> ignore
    put(
      invoke(node, [v("matches")]),
      "textContent",
      combine(
        combine(
          combine(prop(matches, "length"), v(" of ")),
          fallback(opt(opt(snapshot, "nodes"), "length"), () => v(0)),
        ),
        v(
          " nodes match. Every bounded match is reachable; filtering never selects or removes values.",
        ),
      ),
    )
    |> ignore
    put(
      invoke(node, [v("selection")]),
      "textContent",
      call(
        call(
          fallback(optional_method(selection, "selected", []), () => {
            sequence([])
          }),
          "map",
          [
            v(fn(value : V, index : V) -> V {
              return combine(
                combine(
                  combine(
                    combine(combine(index, v(1)), v(". ")),
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "nodeLabel"),
                      [value],
                    ),
                  ),
                  v("\n"),
                ),
                prop(value, "json_text"),
              )
            }),
          ],
        ),
        "join",
        [v("\n\n")],
      ),
    )
    |> ignore
    invoke(inspect, []) |> ignore
    undef()
  })
  let clear : V = v(fn() -> V {
    ({
      selection = absent
      selection
    })
    |> ignore
    for
      key in entries(
        sequence([
          v("file"),
          v("query"),
          v("purpose"),
          v("projection-pointer"),
          v("cohort-pointer"),
          v("cohort-value"),
        ]),
      ) {
      put(invoke(node, [key]), "value", v("")) |> ignore
    }
    put(invoke(node, [v("cohort-type")]), "value", v("all")) |> ignore
    put(invoke(node, [v("projection-mode")]), "value", v("array")) |> ignore
    put(invoke(node, [v("budget")]), "value", v("8192")) |> ignore
    invoke(render, []) |> ignore
    undef()
  })
  let sync : V = v(fn() -> V {
    if truthy(v(!same(scope, invoke(ownership, [])))) {
      invoke(invalidate, []) |> ignore
      ({
        scope = invoke(ownership, [])
        scope
      })
      |> ignore
      invoke(clear, []) |> ignore
      invoke(status, [
        v(
          "Work thread, folder or gateway access changed. Choose JSON inputs again; the main task draft was kept.",
        ),
      ])
      |> ignore
    }
    undef()
  })
  let guard_value : V = v(fn() -> V {
    invoke(sync, []) |> ignore
    invoke(need.val, [
      then_value(v(!same(prop(root, "isConnected"), v(false))), () => {
        invoke(composer, [])
      }),
      v("This Work thread was closed"),
    ])
    |> ignore
    let context : V = call(global_value("JSON"), "parse", [
      invoke(context_text, []),
    ])
    invoke(need.val, [
      then_value(prop(context, "session_key"), () => {
        v(same(v(type_name(prop(context, "cwd"))), v("string")))
      }),
      v("Choose a Work thread first"),
    ])
    |> ignore
    invoke(need.val, [
      fallback(v(!truthy(prop(context, "cwd_override"))), () => {
        v(same(prop(context, "cwd_override"), prop(context, "cwd")))
      }),
      v("Save the work folder change first"),
    ])
    |> ignore
    return context
  })
  let action : V = v(fn(operation : V) -> V {
    return v(fn() -> V {
      let attempted = wrap_exception(() => {
        invoke(guard_value, []) |> ignore
        let prepared : V = projection
        invoke(invalidate, []) |> ignore
        invoke(operation, [prepared]) |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          invoke(status, [
            fallback(prop(error_value, "message"), () => {
              v("JSON preparation failed; draft kept")
            }),
          ])
          |> ignore
        }
      }
      undef()
    })
  })
  let perform : V = v(fn(operation : V) -> V {
    return v(fn() -> V {
      promise(() => {
        let mut ticket : V = undef()
        let finalized = wrap_async(() => {
          let attempted = wrap_async(() => {
            let context : V = @host.checked(() => invoke(guard_value, []))
            if truthy(pending) {
              return undef()
            }
            let prepared : V = preview
            @host.checked(() => invoke(invalidate, [])) |> ignore
            @host.checked(() => {
              pending = v(true)
              pending
            })
            |> ignore
            @host.checked(() => {
              ticket = generation
              ticket
            })
            |> ignore
            let owner : V = @host.checked(() => invoke(ownership, []))
            let valid : V = v(fn() -> V {
              return invoke(need.val, [
                then_value(
                  then_value(v(same(ticket, generation)), () => {
                    v(same(owner, invoke(ownership, [])))
                  }),
                  () => v(!same(prop(root, "isConnected"), v(false))),
                ),
                v("JSON preparation changed or interrupted; draft kept"),
              ])
            })
            wait(() => invoke(operation, [context, valid, prepared])) |> ignore
            @host.checked(() => invoke(valid, [])) |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => value
            Err(thrown) => {
              let error_value = thrown
              if truthy(
                  then_value(
                    fallback(v(same(ticket, undef())), () => {
                      v(same(ticket, generation))
                    }),
                    () => v(!same(prop(root, "isConnected"), v(false))),
                  ),
                ) {
                @host.checked(() => {
                  invoke(status, [
                    fallback(prop(error_value, "message"), () => {
                      v("JSON preparation failed; draft kept")
                    }),
                  ])
                })
                |> ignore
              }
              fallthrough
            }
          }
        })
        if truthy(v(same(ticket, generation))) {
          @host.checked(() => {
            pending = v(false)
            pending
          })
          |> ignore
        }
        match finalized {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => return @host.reject(thrown)
        }
        undef()
      })
    })
  })
  invoke(listen, [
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
        let format : V = @host.checked(() => {
          prop(invoke(node, [v("format")]), "value")
        })
        @host.checked(() => invoke(invalidate, [])) |> ignore
        if truthy(v(!truthy(prop(files, "length")))) {
          return undef()
        }
        ({
          let pending_item = invoke(
            invoke(perform, [
              v(fn(__value : V, valid : V) -> V {
                promise(() => {
                  @host.checked(() => {
                    invoke(need.val, [
                      v(same(prop(files, "length"), v(1))),
                      v("Choose one JSON file"),
                    ])
                  })
                  |> ignore
                  let snapshot : V = wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "readJSONFile"),
                      [lookup(files, v(0)), format],
                    )
                  })
                  @host.checked(() => invoke(valid, [])) |> ignore
                  @host.checked(() => invoke(clear, [])) |> ignore
                  @host.checked(() => {
                    selection = make(
                      prop(prop(api_bindings, "dependency_0"), "JSONSelection"),
                      [snapshot],
                    )
                    selection
                  })
                  |> ignore
                  @host.checked(() => invoke(render, [])) |> ignore
                  @host.checked(() => {
                    invoke(status, [
                      v(
                        "Snapshot imported. Inspect and select the paths the task needs. The draft is unchanged.",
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
  invoke(listen, [
    invoke(node, [v("format")]),
    v("change"),
    invoke(action, [
      v(fn() -> V {
        invoke(status, [
          v(
            "Format changed for the next import. Existing imported values retain their original format; reopen a file to reinterpret it.",
          ),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  for key in entries(sequence([v("query"), v("purpose"), v("budget")])) {
    invoke(listen, [
      invoke(node, [key]),
      v("input"),
      invoke(action, [
        v(fn() -> V {
          if truthy(v(same(key, v("query")))) {
            invoke(render, []) |> ignore
          }
          undef()
        }),
      ]),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(composer, []),
    v("input"),
    v(fn() -> V {
      invoke(sync, []) |> ignore
      invoke(invalidate, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("node")]),
    v("change"),
    invoke(action, [inspect]),
  ])
  |> ignore
  let require_selection : V = v(fn() -> V {
    invoke(need.val, [selection, v("Import a JSON snapshot first")]) |> ignore
    return selection
  })
  invoke(listen, [
    invoke(node, [v("projection-mode")]),
    v("change"),
    invoke(action, [v(fn() -> V { undef() })]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("projection-pointer")]),
    v("input"),
    invoke(action, [v(fn() -> V { undef() })]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("cohort-type")]),
    v("change"),
    invoke(action, [v(fn() -> V { undef() })]),
  ])
  |> ignore
  for key in entries(sequence([v("cohort-pointer"), v("cohort-value")])) {
    invoke(listen, [
      invoke(node, [key]),
      v("input"),
      invoke(action, [v(fn() -> V { undef() })]),
    ])
    |> ignore
  }
  let cohort_input : V = v(fn() -> V {
    return if truthy(
        v(same(prop(invoke(node, [v("cohort-type")]), "value"), v("all"))),
      ) {
      absent
    } else {
      obj([
        ("pointer", prop(invoke(node, [v("cohort-pointer")]), "value")),
        ("type", prop(invoke(node, [v("cohort-type")]), "value")),
        ("json_text", prop(invoke(node, [v("cohort-value")]), "value")),
      ])
    }
  })
  let input_signature : V = v(fn() -> V {
    return call(global_value("JSON"), "stringify", [
      sequence(
        spread([
          sequence([invoke(ownership, [])]),
          sequence([opt(invoke(composer, []), "value")]),
          sequence([opt(selection, "ids")]),
          v(
            call(global_value("Array"), "from", [
              call(
                sequence([
                  v("format"),
                  v("query"),
                  v("node"),
                  v("projection-mode"),
                  v("projection-pointer"),
                  v("cohort-type"),
                  v("cohort-pointer"),
                  v("cohort-value"),
                  v("purpose"),
                  v("budget"),
                ]),
                "map",
                [
                  v(fn(key : V) -> V {
                    return prop(invoke(node, [key]), "value")
                  }),
                ],
              ),
            ]),
          ),
        ]).cast(),
      ),
    ])
  })
  let mut projected_input_signature : V = absent
  invoke(listen, [
    invoke(node, [v("projection-preview")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        ({
          projection = invoke(
            prop(prop(api_bindings, "dependency_1"), "projectJSONRecordFields"),
            [
              prop(invoke(require_selection, []), "snapshot"),
              prop(invoke(node, [v("projection-mode")]), "value"),
              prop(invoke(node, [v("node")]), "value"),
              invoke(
                prop(
                  prop(api_bindings, "dependency_1"),
                  "parseJSONProjectionFields",
                ),
                [prop(invoke(node, [v("projection-pointer")]), "value")],
              ),
              invoke(cohort_input, []),
            ],
          )
          projection
        })
        |> ignore
        ({
          projected_input_signature = invoke(input_signature, [])
          projected_input_signature
        })
        |> ignore
        put(
          invoke(node, [v("projection-text")]),
          "textContent",
          call(global_value("JSON"), "stringify", [
            obj([
              ("total_records", prop(projection, "total")),
              ("excluded_records", prop(projection, "excluded")),
              ("missing_predicate_fields", prop(projection, "predicateMissing")),
              ("predicate", invoke(cohort_input, [])),
              ("records", prop(prop(projection, "rows"), "length")),
              ("matched", prop(prop(projection, "values"), "length")),
              ("missing", prop(projection, "missing")),
              ("fields", prop(projection, "fields")),
              (
                "append_order",
                v(
                  "record-major, then chosen field order; existing selection positions retained",
                ),
              ),
              ("packet_shape", v("ordered flat values; missing cells omitted")),
              (
                "rows",
                call(prop(projection, "rows"), "map", [
                  v(fn(row : V) -> V {
                    return obj([
                      ("document", prop(row, "document")),
                      ("record_pointer", prop(row, "record_pointer")),
                      (
                        "cells",
                        call(prop(row, "cells"), "map", [
                          v(fn(cell : V) -> V {
                            return merge([
                              obj([
                                ("relative_pointer", prop(cell, "relative")),
                                ("pointer", prop(cell, "pointer")),
                                ("state", prop(cell, "state")),
                                (
                                  "present",
                                  v(!truthy(v(!truthy(prop(cell, "value"))))),
                                ),
                              ]),
                              if truthy(prop(cell, "value")) {
                                obj([
                                  ("type", prop(prop(cell, "value"), "type")),
                                  (
                                    "json_text",
                                    prop(prop(cell, "value"), "json_text"),
                                  ),
                                ])
                              } else {
                                obj([])
                              },
                              obj([]),
                            ])
                          }),
                        ]),
                      ),
                    ])
                  }),
                ]),
              ),
            ]),
            absent,
            v(2),
          ]),
        )
        |> ignore
        put(
          invoke(node, [v("projection-add")]),
          "disabled",
          v(same(prop(prop(projection, "values"), "length"), v(0))),
        )
        |> ignore
        invoke(status, [
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(
                            prop(prop(projection, "rows"), "length"),
                            v(" of "),
                          ),
                          prop(projection, "total"),
                        ),
                        v(" records in cohort; "),
                      ),
                      prop(prop(projection, "fields"), "length"),
                    ),
                    v(" fields per record; "),
                  ),
                  prop(prop(projection, "values"), "length"),
                ),
                v(" projected values; "),
              ),
              prop(projection, "missing"),
            ),
            v(
              " missing cells omitted. Inspect every cell before adding. Existing selection and task draft are unchanged.",
            ),
          ),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("projection-add")]),
    v("click"),
    invoke(action, [
      v(fn(prepared : V) -> V {
        invoke(need.val, [
          then_value(prepared, () => {
            v(same(projected_input_signature, invoke(input_signature, [])))
          }),
          v(
            "Projection fields, selection or draft changed; preview again before adding",
          ),
        ])
        |> ignore
        let count : V = invoke(
          prop(prop(api_bindings, "dependency_1"), "addJSONProjection"),
          [
            invoke(require_selection, []),
            prepared,
            invoke(global_value("Number"), [
              prop(invoke(node, [v("budget")]), "value"),
            ]),
          ],
        )
        invoke(render, []) |> ignore
        invoke(status, [
          combine(
            combine(
              combine(
                count,
                v(" projected values added in record order, then field order; "),
              ),
              prop(prepared, "missing"),
            ),
            v(
              " missing cells omitted. Existing selected values kept their positions. Preview the complete task before applying.",
            ),
          ),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("add")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        call(invoke(require_selection, []), "add", [
          prop(invoke(node, [v("node")]), "value"),
        ])
        |> ignore
        invoke(render, []) |> ignore
        invoke(status, [
          v("Value added. Preview the full task before applying it."),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("selected")]),
    v("change"),
    invoke(action, [
      v(fn() -> V {
        if truthy(prop(invoke(node, [v("selected")]), "value")) {
          let id : V = prop(invoke(node, [v("selected")]), "value")
          put(invoke(node, [v("query")]), "value", v("")) |> ignore
          invoke(render, []) |> ignore
          put(invoke(node, [v("node")]), "value", id) |> ignore
          invoke(inspect, []) |> ignore
        }
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("remove")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        call(invoke(require_selection, []), "remove", [
          prop(invoke(node, [v("selected")]), "value"),
        ])
        |> ignore
        invoke(render, []) |> ignore
        invoke(status, [
          v(
            "Value removed from unsent selection. Preview and apply to update an existing task block.",
          ),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  for
    element_15647 in entries(
      sequence([sequence([v("up"), v(-1.0)]), sequence([v("down"), v(1)])]),
    ) {
    let group_15647 : V = element_15647
    let direction : V = opt(group_15647, "0")
    let offset : V = opt(group_15647, "1")
    invoke(listen, [
      invoke(node, [direction]),
      v("click"),
      invoke(action, [
        v(fn() -> V {
          call(invoke(require_selection, []), "move", [
            prop(invoke(node, [v("selected")]), "value"),
            offset,
          ])
          |> ignore
          invoke(render, []) |> ignore
          undef()
        }),
      ]),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(node, [v("preview")]),
    v("click"),
    invoke(perform, [
      v(fn(context : V, valid : V) -> V {
        promise(() => {
          let draft : V = @host.checked(() => {
            prop(invoke(composer, []), "value")
          })
          let signature : V = @host.checked(() => invoke(input_signature, []))
          let snapshot : V = @host.checked(() => {
            prop(invoke(require_selection, []), "snapshot")
          })
          let packet : V = wait(() => {
            call(invoke(require_selection, []), "packet", [
              context,
              prop(invoke(node, [v("purpose")]), "value"),
              invoke(global_value("Number"), [
                prop(invoke(node, [v("budget")]), "value"),
              ]),
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          let next : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "composeJSON"), [
              draft, packet,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(same(prop(invoke(composer, []), "value"), draft)),
              v("Main draft changed; preview again"),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(need.val, [
              then_value(v(same(signature, invoke(input_signature, []))), () => {
                v(same(snapshot, opt(selection, "snapshot")))
              }),
              v("JSON inputs changed; preview again"),
            ])
          })
          |> ignore
          @host.checked(() => {
            preview = obj([
              ("draft", draft),
              ("next", next),
              ("scope", invoke(ownership, [])),
              ("signature", signature),
              ("snapshot", snapshot),
            ])
            preview
          })
          |> ignore
          @host.checked(() => {
            put(invoke(node, [v("preview-text")]), "textContent", next)
          })
          |> ignore
          @host.checked(() => {
            put(invoke(node, [v("apply")]), "disabled", v(false))
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              combine(
                combine(
                  combine(
                    combine(
                      v("Full task preview ready: "),
                      prop(packet, "selected_bytes"),
                    ),
                    v(" / "),
                  ),
                  prop(packet, "value_budget_bytes"),
                ),
                v(
                  " selected JSON bytes. Inspect complete subtrees and omitted context. Nothing has been sent.",
                ),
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
  invoke(listen, [
    invoke(node, [v("apply")]),
    v("click"),
    invoke(perform, [
      v(fn(__value : V, valid : V, prepared : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              then_value(
                then_value(
                  then_value(
                    then_value(prepared, () => {
                      v(same(prop(prepared, "scope"), invoke(ownership, [])))
                    }),
                    () => {
                      v(
                        same(
                          prop(invoke(composer, []), "value"),
                          prop(prepared, "draft"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      same(
                        prop(prepared, "signature"),
                        invoke(input_signature, []),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    same(prop(prepared, "snapshot"), opt(selection, "snapshot")),
                  )
                },
              ),
              v("Preview the current JSON and task draft first"),
            ])
          })
          |> ignore
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            put(invoke(composer, []), "value", prop(prepared, "next"))
          })
          |> ignore
          @host.checked(() => {
            pending = v(false)
            pending
          })
          |> ignore
          @host.checked(() => {
            call(invoke(composer, []), "dispatchEvent", [
              fallback(optional_method(options, "inputEvent", []), () => {
                make(global_value("Event"), [
                  v("input"),
                  obj([("bubbles", v(true))]),
                ])
              }),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Previewed JSON placed in the ordinary task draft. Use Plan and Preview, then Promote and Confirm only the work you approve.",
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
  invoke(listen, [
    invoke(node, [v("detach")]),
    v("click"),
    invoke(perform, [
      v(fn(__value : V, valid : V) -> V {
        promise(() => {
          let draft : V = @host.checked(() => {
            prop(invoke(composer, []), "value")
          })
          let next : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "removeJSON"), [
              draft,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(same(prop(invoke(composer, []), "value"), draft)),
              v("Main draft changed; remove again"),
            ])
          })
          |> ignore
          @host.checked(() => put(invoke(composer, []), "value", next))
          |> ignore
          @host.checked(() => {
            pending = v(false)
            pending
          })
          |> ignore
          @host.checked(() => {
            call(invoke(composer, []), "dispatchEvent", [
              fallback(optional_method(options, "inputEvent", []), () => {
                make(global_value("Event"), [
                  v("input"),
                  obj([("bubbles", v(true))]),
                ])
              }),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "JSON block removed. Other task text and unsent selections were kept.",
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
  invoke(listen, [
    invoke(node, [v("clear")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        invoke(clear, []) |> ignore
        invoke(status, [
          v("Unsent JSON cleared; the existing task draft was kept."),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("cancel")]),
    v("click"),
    v(fn() -> V {
      invoke(invalidate, []) |> ignore
      invoke(status, [
        v(
          "Pending preparation interrupted; selections and task draft were kept.",
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    root,
    v("toggle"),
    v(fn() -> V {
      if truthy(v(!truthy(prop(root, "open")))) {
        invoke(invalidate, []) |> ignore
        invoke(status, [
          v(
            "JSON panel closed; pending preparation interrupted. The task draft was kept.",
          ),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(render, []) |> ignore
  return accessor(
    obj([
      ("sync", sync),
      (
        "dispose",
        v(fn() -> V {
          invoke(invalidate, []) |> ignore
          call(events, "abort", []) |> ignore
          call(global_value("Reflect"), "deleteProperty", [
            prop(root, "dataset"),
            v("bound"),
          ])
          |> ignore
          undef()
        }),
      ),
    ]),
    "selection",
    v(fn() -> V { return selection }),
  )
}

///|
fn install_j_s_o_n_input(document : V) -> V {
  let mut anchor : V = absent
  let mut root : V = absent
  let mut binding : V = absent
  let mut sync : V = undef()
  sync = v(fn() -> V {
    let next : V = call(document, "getElementById", [v("claw-procedure-panel")])
    if truthy(
        fallback(v(!same(next, anchor)), () => {
          then_value(root, () => v(same(prop(root, "isConnected"), v(false))))
        }),
      ) {
      optional_method(binding, "dispose", []) |> ignore
      optional_method(root, "remove", []) |> ignore
      ({
        anchor = next
        anchor
      })
      |> ignore
      ({
        root = if truthy(next) {
          mount_j_s_o_n_input(document, next)
        } else {
          absent
        }
        root
      })
      |> ignore
      ({
        binding = if truthy(root) {
          bind_j_s_o_n_input(document, undef())
        } else {
          absent
        }
        binding
      })
      |> ignore
    }
    optional_method(binding, "sync", []) |> ignore
    undef()
  })
  invoke(sync, []) |> ignore
  let observer : V = make(global_value("MutationObserver"), [sync])
  call(observer, "observe", [
    prop(document, "body"),
    obj([
      ("childList", v(true)),
      ("subtree", v(true)),
      ("characterData", v(true)),
    ]),
  ])
  |> ignore
  return v(fn() -> V {
    call(observer, "disconnect", []) |> ignore
    optional_method(binding, "dispose", []) |> ignore
    optional_method(root, "remove", []) |> ignore
    undef()
  })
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
    ("mountJSONInput", v(mount_j_s_o_n_input)),
    ("bindJSONInput", v(bind_j_s_o_n_input)),
    ("installJSONInput", v(install_j_s_o_n_input)),
  ])
}
