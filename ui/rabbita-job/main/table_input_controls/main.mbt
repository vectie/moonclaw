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
  number,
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
  scalar,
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
fn mount_table_input(document : V, anchor : V) -> V {
  let root : V = call(document, "createElement", [v("details")])
  put(root, "id", v("claw-table-panel")) |> ignore
  put(root, "className", v("panel")) |> ignore
  let summary : V = call(document, "createElement", [v("summary")])
  put(summary, "textContent", v("Choose CSV records and columns")) |> ignore
  call(root, "appendChild", [summary]) |> ignore
  let add : V = v(fn(tag : V, key : V, arg_2 : V) -> V {
    let text : V = default_value(arg_2, () => v(""))
    let node : V = call(document, "createElement", [tag])
    put(node, "id", combine(v("claw-table-"), key)) |> ignore
    put(node, "textContent", text) |> ignore
    call(root, "appendChild", [node]) |> ignore
    return node
  })
  let field : V = v(fn(tag : V, key : V, title : V) -> V {
    let label : V = invoke(add, [v("label"), combine(key, v("-label")), title])
    put(label, "htmlFor", combine(v("claw-table-"), key)) |> ignore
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
      "Choose a local UTF-8 comma-separated CSV with a header, up to 256 KiB, 2000 data records and 128 columns. Quoted multiline cells, duplicate/blank headers and literal formula-like text are supported. Importing replaces only this unsent table selection after successful parsing. No upload or task is sent.",
    ),
  ])
  |> ignore
  let file : V = invoke(field, [v("input"), v("file"), v("Open one CSV table")])
  put(file, "type", v("file")) |> ignore
  put(file, "accept", v(".csv,text/csv,text/plain")) |> ignore
  invoke(add, [v("p"), v("identity"), v("No table imported.")]) |> ignore
  invoke(field, [
    v("input"),
    v("query"),
    v("Find literal text in any cell (selection is unchanged)"),
  ])
  |> ignore
  invoke(field, [
    v("select"),
    v("filter-column"),
    v("Filter one original column"),
  ])
  |> ignore
  let operator : V = invoke(field, [
    v("select"),
    v("filter-operator"),
    v("Literal comparison (case-sensitive; no trimming)"),
  ])
  for
    element_1682 in entries(
      sequence([
        sequence([v("equals"), v("Equals")]),
        sequence([v("contains"), v("Contains")]),
        sequence([v("blank"), v("Is empty (zero characters)")]),
      ]),
    ) {
    let group_1682 : V = element_1682
    let value : V = opt(group_1682, "0")
    let title : V = opt(group_1682, "1")
    let option : V = call(document, "createElement", [v("option")])
    put(option, "value", value) |> ignore
    put(option, "textContent", title) |> ignore
    call(operator, "appendChild", [option]) |> ignore
  }
  put(operator, "value", v("equals")) |> ignore
  invoke(field, [
    v("textarea"),
    v("filter-value"),
    v("Exact filter text; ignored for Is empty"),
  ])
  |> ignore
  invoke(button, [v("add-filter"), v("Add column filter (AND)")]) |> ignore
  invoke(field, [v("select"), v("selected-filter"), v("Active column filters")])
  |> ignore
  invoke(button, [v("remove-filter"), v("Remove selected filter")]) |> ignore
  invoke(button, [v("clear-filters"), v("Clear column filters")]) |> ignore
  invoke(add, [
    v("p"),
    v("filter-help"),
    v(
      "All active filters and the any-cell search must match. Filters do not select or remove records. Inspect the matching cells below before adding them; selected records remain unchanged when filters change.",
    ),
  ])
  |> ignore
  invoke(add, [v("p"), v("matches")]) |> ignore
  invoke(add, [v("pre"), v("matching-text")]) |> ignore
  invoke(button, [
    v("add-matches"),
    v("Add all matching records in source order"),
  ])
  |> ignore
  invoke(field, [
    v("select"),
    v("record"),
    v("Matching data record (header is logical record 1)"),
  ])
  |> ignore
  invoke(add, [v("pre"), v("record-text")]) |> ignore
  invoke(button, [v("add-record"), v("Add inspected record")]) |> ignore
  invoke(field, [
    v("select"),
    v("selected-record"),
    v("Selected records, in task order"),
  ])
  |> ignore
  invoke(button, [v("record-up"), v("Move selected record up")]) |> ignore
  invoke(button, [v("record-down"), v("Move selected record down")]) |> ignore
  invoke(button, [v("remove-record"), v("Remove selected record")]) |> ignore
  invoke(field, [
    v("select"),
    v("column"),
    v("Source column (identified by its original position)"),
  ])
  |> ignore
  invoke(button, [v("add-column"), v("Add column")]) |> ignore
  invoke(field, [
    v("select"),
    v("selected-column"),
    v("Selected columns, in task order"),
  ])
  |> ignore
  invoke(button, [v("column-up"), v("Move selected column left")]) |> ignore
  invoke(button, [v("column-down"), v("Move selected column right")]) |> ignore
  invoke(button, [v("remove-column"), v("Remove selected column")]) |> ignore
  invoke(field, [
    v("textarea"),
    v("purpose"),
    v("Why should these records and columns inform the task?"),
  ])
  |> ignore
  let budget : V = invoke(field, [
    v("input"),
    v("budget"),
    v("Selected headers and cells: UTF-8 byte budget, not tokens"),
  ])
  put(budget, "type", v("number")) |> ignore
  put(budget, "min", v("1024")) |> ignore
  put(budget, "max", v("16384")) |> ignore
  put(budget, "step", v("1")) |> ignore
  put(budget, "value", v("8192")) |> ignore
  invoke(add, [v("pre"), v("selection")]) |> ignore
  invoke(button, [v("preview"), v("Preview selected table in task")]) |> ignore
  invoke(add, [v("pre"), v("preview-text")]) |> ignore
  put(
    invoke(button, [v("apply"), v("Put previewed table in draft")]),
    "disabled",
    v(true),
  )
  |> ignore
  invoke(button, [v("detach"), v("Remove table block from draft")]) |> ignore
  invoke(button, [v("clear"), v("Clear unsent table")]) |> ignore
  invoke(button, [v("cancel"), v("Interrupt preparation")]) |> ignore
  let status : V = invoke(add, [
    v("p"),
    v("status"),
    v(
      "Select columns and records explicitly. Nothing is selected automatically. Unsent table preparation is lost on reload or leaving this Work thread.",
    ),
  ])
  call(status, "setAttribute", [v("role"), v("status")]) |> ignore
  call(status, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  invoke(add, [
    v("p"),
    v("limits"),
    v(
      "Up to 50 records and 32 columns per task, with 1024–16384 selected UTF-8 bytes. Preview shows the complete resulting task, including other existing task text. Omitted cells may contain important context. Values are not converted to numbers, dates or formulas. Use the ordinary Plan, Preview, Promote and Confirm controls to review work and authority.",
    ),
  ])
  |> ignore
  call(anchor, "insertAdjacentElement", [v("afterend"), root]) |> ignore
  return root
}

///|
fn bind_table_input(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-table-"), key)])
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
  let mut filters : V = sequence([])
  let mut scope : V = invoke(ownership, [])
  let mut generation : V = v(0)
  let mut pending : V = v(false)
  let mut preview : V = absent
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
    put(invoke(node, [v("preview-text")]), "textContent", v("")) |> ignore
    put(invoke(node, [v("apply")]), "disabled", v(true)) |> ignore
    undef()
  })
  let choices : V = v(fn(key : V, entries_value : V) -> V {
    let target : V = invoke(node, [key])
    let value : V = prop(target, "value")
    call(target, "replaceChildren", []) |> ignore
    for
      element_5870 in entries(
        sequence(
          spread([
            sequence([sequence([v(""), v("Choose…")])]),
            v(call(global_value("Array"), "from", [entries_value])),
          ]).cast(),
        ),
      ) {
      let group_5870 : V = element_5870
      let id : V = opt(group_5870, "0")
      let label : V = opt(group_5870, "1")
      let option : V = call(document, "createElement", [v("option")])
      put(option, "value", invoke(global_value("String"), [id])) |> ignore
      put(option, "textContent", label) |> ignore
      call(target, "appendChild", [option]) |> ignore
    }
    put(
      target,
      "value",
      if truthy(
          call(entries_value, "some", [
            v(fn(arg_0 : V) -> V {
              let group_6084 : V = arg_0
              let id : V = opt(group_6084, "0")
              return v(same(invoke(global_value("String"), [id]), value))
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
    let record : V = optional_method(
      opt(opt(selection, "table"), "records"),
      "find",
      [
        v(fn(item : V) -> V {
          return v(
            same(
              invoke(global_value("String"), [prop(item, "record_number")]),
              prop(invoke(node, [v("record")]), "value"),
            ),
          )
        }),
      ],
    )
    put(
      invoke(node, [v("record-text")]),
      "textContent",
      if truthy(record) {
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      v("Original logical record "),
                      prop(record, "record_number"),
                    ),
                    v(" · physical lines "),
                  ),
                  prop(record, "start_line"),
                ),
                v("–"),
              ),
              prop(record, "end_line"),
            ),
            v("\n"),
          ),
          call(
            call(prop(record, "cells"), "map", [
              v(fn(cell : V, index : V) -> V {
                return combine(
                  combine(
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "columnLabel"),
                      [prop(selection, "table"), index],
                    ),
                    v("\n"),
                  ),
                  call(global_value("JSON"), "stringify", [cell]),
                )
              }),
            ]),
            "join",
            [v("\n\n")],
          ),
        )
      } else {
        v("Choose a matching record to inspect all its exact cell values.")
      },
    )
    |> ignore
    undef()
  })
  let render : V = v(fn() -> V {
    let table : V = opt(selection, "table")
    let matches : V = if truthy(table) {
      invoke(prop(prop(api_bindings, "dependency_0"), "matchingRecords"), [
        table,
        prop(invoke(node, [v("query")]), "value"),
        filters,
      ])
    } else {
      sequence([])
    }
    invoke(choices, [
      v("record"),
      call(matches, "map", [
        v(fn(record : V) -> V {
          return sequence([
            prop(record, "record_number"),
            combine(
              combine(
                combine(
                  combine(
                    combine(v("Record "), prop(record, "record_number")),
                    v(" · lines "),
                  ),
                  prop(record, "start_line"),
                ),
                v("–"),
              ),
              prop(record, "end_line"),
            ),
          ])
        }),
      ]),
    ])
    |> ignore
    invoke(choices, [
      v("column"),
      if truthy(table) {
        call(prop(prop(table, "header"), "cells"), "map", [
          v(fn(__value : V, index : V) -> V {
            return sequence([
              combine(index, v(1)),
              invoke(prop(prop(api_bindings, "dependency_0"), "columnLabel"), [
                table, index,
              ]),
            ])
          }),
        ])
      } else {
        sequence([])
      },
    ])
    |> ignore
    invoke(choices, [
      v("filter-column"),
      if truthy(table) {
        call(prop(prop(table, "header"), "cells"), "map", [
          v(fn(__value : V, index : V) -> V {
            return sequence([
              combine(index, v(1)),
              invoke(prop(prop(api_bindings, "dependency_0"), "columnLabel"), [
                table, index,
              ]),
            ])
          }),
        ])
      } else {
        sequence([])
      },
    ])
    |> ignore
    invoke(choices, [
      v("selected-filter"),
      call(filters, "map", [
        v(fn(filter : V, index : V) -> V {
          return sequence([
            combine(index, v(1)),
            combine(
              combine(
                combine(
                  invoke(
                    prop(prop(api_bindings, "dependency_0"), "columnLabel"),
                    [table, v(number(prop(filter, "column")) - 1.0)],
                  ),
                  v(" "),
                ),
                prop(filter, "operator"),
              ),
              if truthy(v(same(prop(filter, "operator"), v("blank")))) {
                v("")
              } else {
                combine(
                  v(" "),
                  call(global_value("JSON"), "stringify", [
                    prop(filter, "value"),
                  ]),
                )
              },
            ),
          ])
        }),
      ]),
    ])
    |> ignore
    invoke(choices, [
      v("selected-record"),
      call(fallback(opt(selection, "records"), () => sequence([])), "map", [
        v(fn(id : V, index : V) -> V {
          return sequence([
            id,
            combine(combine(combine(index, v(1)), v(". Original record ")), id),
          ])
        }),
      ]),
    ])
    |> ignore
    invoke(choices, [
      v("selected-column"),
      call(fallback(opt(selection, "columns"), () => sequence([])), "map", [
        v(fn(id : V, index : V) -> V {
          return sequence([
            id,
            combine(
              combine(combine(index, v(1)), v(". ")),
              invoke(prop(prop(api_bindings, "dependency_0"), "columnLabel"), [
                table,
                v(number(id) - 1.0),
              ]),
            ),
          ])
        }),
      ]),
    ])
    |> ignore
    put(
      invoke(node, [v("identity")]),
      "textContent",
      if truthy(table) {
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(prop(prop(table, "source"), "name"), v(" · ")),
                        prop(prop(table, "source"), "bytes"),
                      ),
                      v(" bytes · "),
                    ),
                    prop(prop(table, "records"), "length"),
                  ),
                  v(" data records · "),
                ),
                prop(prop(prop(table, "header"), "cells"), "length"),
              ),
              v(" columns\n"),
            ),
            prop(prop(table, "source"), "sha256"),
          ),
          v(
            "\nFrozen local snapshot; authenticity and disk freshness unverified.",
          ),
        )
      } else {
        v("No table imported.")
      },
    )
    |> ignore
    put(
      invoke(node, [v("matches")]),
      "textContent",
      combine(
        combine(
          combine(prop(matches, "length"), v(" of ")),
          fallback(opt(opt(table, "records"), "length"), () => v(0)),
        ),
        v(
          " data records match. Filtering does not change selected rows or columns.",
        ),
      ),
    )
    |> ignore
    put(
      invoke(node, [v("matching-text")]),
      "textContent",
      if truthy(table) {
        call(global_value("JSON"), "stringify", [
          obj([
            ("headers", prop(prop(table, "header"), "cells")),
            ("matching_records", matches),
          ]),
          absent,
          v(2),
        ])
      } else {
        v("")
      },
    )
    |> ignore
    put(
      invoke(node, [v("selection")]),
      "textContent",
      if truthy(selection) {
        call(global_value("JSON"), "stringify", [
          obj([
            (
              "columns",
              call(prop(selection, "columns"), "map", [
                v(fn(id : V) -> V {
                  return obj([
                    ("column_number", id),
                    (
                      "header",
                      lookup(
                        prop(prop(table, "header"), "cells"),
                        v(number(id) - 1.0),
                      ),
                    ),
                  ])
                }),
              ]),
            ),
            (
              "records",
              call(prop(selection, "records"), "map", [
                v(fn(id : V) -> V {
                  return obj([
                    ("record_number", id),
                    (
                      "cells",
                      call(prop(selection, "columns"), "map", [
                        v(fn(column : V) -> V {
                          return lookup(
                            prop(
                              lookup(
                                prop(table, "records"),
                                v(number(id) - 2.0),
                              ),
                              "cells",
                            ),
                            v(number(column) - 1.0),
                          )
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
        ])
      } else {
        v("")
      },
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
    ({
      filters = sequence([])
      filters
    })
    |> ignore
    for
      key in entries(
        sequence([v("file"), v("query"), v("purpose"), v("filter-value")]),
      ) {
      put(invoke(node, [key]), "value", v("")) |> ignore
    }
    put(invoke(node, [v("filter-operator")]), "value", v("equals")) |> ignore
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
          "Work thread, folder or gateway access changed. Choose table inputs again; the main task draft was kept.",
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
        invoke(invalidate, []) |> ignore
        invoke(operation, []) |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          invoke(status, [
            fallback(prop(error_value, "message"), () => {
              v("Table preparation failed; draft kept")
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
                v("Table preparation changed or interrupted; draft kept"),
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
                      v("Table preparation failed; draft kept")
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
                      v("Choose one CSV file"),
                    ])
                  })
                  |> ignore
                  let table : V = wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "readTableFile"),
                      [lookup(files, v(0))],
                    )
                  })
                  @host.checked(() => invoke(valid, [])) |> ignore
                  @host.checked(() => invoke(clear, [])) |> ignore
                  @host.checked(() => {
                    selection = make(
                      prop(prop(api_bindings, "dependency_0"), "TableSelection"),
                      [table],
                    )
                    selection
                  })
                  |> ignore
                  @host.checked(() => invoke(render, [])) |> ignore
                  @host.checked(() => {
                    invoke(status, [
                      v(
                        "CSV imported. Inspect records, then select columns and rows in the order the task should see. The draft is unchanged.",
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
    invoke(node, [v("record")]),
    v("change"),
    invoke(action, [inspect]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("column")]),
    v("change"),
    invoke(action, [v(fn() -> V { undef() })]),
  ])
  |> ignore
  let require_selection : V = v(fn() -> V {
    invoke(need.val, [selection, v("Import a CSV table first")]) |> ignore
    return selection
  })
  for
    key in entries(
      sequence([v("filter-column"), v("filter-operator"), v("selected-filter")]),
    ) {
    invoke(listen, [
      invoke(node, [key]),
      v("change"),
      invoke(action, [v(fn() -> V { undef() })]),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(node, [v("filter-value")]),
    v("input"),
    invoke(action, [v(fn() -> V { undef() })]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("add-filter")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        let table : V = prop(invoke(require_selection, []), "table")
        let next : V = sequence(
          spread([
            v(call(global_value("Array"), "from", [filters])),
            sequence([
              obj([
                (
                  "column",
                  invoke(global_value("Number"), [
                    prop(invoke(node, [v("filter-column")]), "value"),
                  ]),
                ),
                (
                  "operator",
                  prop(invoke(node, [v("filter-operator")]), "value"),
                ),
                ("value", prop(invoke(node, [v("filter-value")]), "value")),
              ]),
            ]),
          ]).cast(),
        )
        invoke(prop(prop(api_bindings, "dependency_0"), "matchingRecords"), [
          table,
          prop(invoke(node, [v("query")]), "value"),
          next,
        ])
        |> ignore
        ({
          filters = next
          filters
        })
        |> ignore
        invoke(render, []) |> ignore
        invoke(status, [
          v(
            "Filter added. Inspect all matching records before adding them; existing selection was kept.",
          ),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("remove-filter")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        let index : V = v(
          number(
            invoke(global_value("Number"), [
              prop(invoke(node, [v("selected-filter")]), "value"),
            ]),
          ) -
          1.0,
        )
        invoke(need.val, [
          then_value(v(number(index) >= 0.0), () => {
            v(number(index) < scalar(filters, "length"))
          }),
          v("Choose an active filter"),
        ])
        |> ignore
        call(filters, "splice", [index, v(1)]) |> ignore
        invoke(render, []) |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("clear-filters")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        ({
          filters = sequence([])
          filters
        })
        |> ignore
        invoke(render, []) |> ignore
        invoke(status, [v("Column filters cleared; selected records kept.")])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("add-matches")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        let count : V = call(invoke(require_selection, []), "addMatching", [
          prop(invoke(node, [v("query")]), "value"),
          filters,
        ])
        invoke(render, []) |> ignore
        invoke(status, [
          combine(
            count,
            v(
              " matching records added after the existing selection in original source order. Already selected records were kept in their positions. Preview the task before applying.",
            ),
          ),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  for kind in entries(sequence([v("record"), v("column")])) {
    let plural : V = combine(kind, v("s"))
    invoke(listen, [
      invoke(node, [combine(v("add-"), kind)]),
      v("click"),
      invoke(action, [
        v(fn() -> V {
          call(invoke(require_selection, []), "add", [
            plural,
            invoke(global_value("Number"), [prop(invoke(node, [kind]), "value")]),
          ])
          |> ignore
          invoke(render, []) |> ignore
          invoke(status, [
            v("Selection updated; preview the task before applying it."),
          ])
          |> ignore
          undef()
        }),
      ]),
    ])
    |> ignore
    invoke(listen, [
      invoke(node, [combine(v("selected-"), kind)]),
      v("change"),
      invoke(action, [
        v(fn() -> V {
          if truthy(
              then_value(v(same(kind, v("record"))), () => {
                prop(invoke(node, [v("selected-record")]), "value")
              }),
            ) {
            put(invoke(node, [v("query")]), "value", v("")) |> ignore
            ({
              filters = sequence([])
              filters
            })
            |> ignore
            invoke(render, []) |> ignore
            put(
              invoke(node, [v("record")]),
              "value",
              prop(invoke(node, [v("selected-record")]), "value"),
            )
            |> ignore
            invoke(inspect, []) |> ignore
          }
          undef()
        }),
      ]),
    ])
    |> ignore
    invoke(listen, [
      invoke(node, [combine(v("remove-"), kind)]),
      v("click"),
      invoke(action, [
        v(fn() -> V {
          call(invoke(require_selection, []), "remove", [
            plural,
            invoke(global_value("Number"), [
              prop(invoke(node, [combine(v("selected-"), kind)]), "value"),
            ]),
          ])
          |> ignore
          invoke(render, []) |> ignore
          invoke(status, [
            v(
              "Item removed from unsent selection. Preview and apply to update an already-applied draft.",
            ),
          ])
          |> ignore
          undef()
        }),
      ]),
    ])
    |> ignore
    for
      element_13351 in entries(
        sequence([sequence([v("up"), v(-1.0)]), sequence([v("down"), v(1)])]),
      ) {
      let group_13351 : V = element_13351
      let direction : V = opt(group_13351, "0")
      let offset : V = opt(group_13351, "1")
      invoke(listen, [
        invoke(node, [combine(combine(kind, v("-")), direction)]),
        v("click"),
        invoke(action, [
          v(fn() -> V {
            call(invoke(require_selection, []), "move", [
              plural,
              invoke(global_value("Number"), [
                prop(invoke(node, [combine(v("selected-"), kind)]), "value"),
              ]),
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
            invoke(prop(prop(api_bindings, "dependency_0"), "composeTable"), [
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
            preview = obj([
              ("draft", draft),
              ("next", next),
              ("scope", invoke(ownership, [])),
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
                  prop(packet, "cell_budget_bytes"),
                ),
                v(
                  " selected header/cell bytes. Review omitted columns/records and the exact included cells. Nothing has been sent.",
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
              v("Preview the current table and task draft first"),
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
                "Previewed table placed in the ordinary task draft. Use Plan and Preview, then Promote and Confirm only the work you approve.",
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
            invoke(prop(prop(api_bindings, "dependency_0"), "removeTable"), [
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
                "Table block removed. Other task text and unsent table selections were kept.",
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
          v("Unsent table cleared; the existing task draft was kept."),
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
          "Pending table preparation interrupted; selections and task draft were kept.",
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
            "Table panel closed; pending preparation interrupted. The task draft was kept.",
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
fn install_table_input(document : V) -> V {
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
          mount_table_input(document, next)
        } else {
          absent
        }
        root
      })
      |> ignore
      ({
        binding = if truthy(root) {
          bind_table_input(document, undef())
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
    ("mountTableInput", v(mount_table_input)),
    ("bindTableInput", v(bind_table_input)),
    ("installTableInput", v(install_table_input)),
  ])
}
