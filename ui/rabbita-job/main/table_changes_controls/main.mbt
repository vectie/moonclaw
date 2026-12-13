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
fn mount_table_changes(document : V, anchor : V) -> V {
  let root : V = call(document, "createElement", [v("details")])
  put(root, "id", v("claw-changes-panel")) |> ignore
  put(root, "className", v("procedure-panel")) |> ignore
  let add : V = v(fn(tag : V, key : V, arg_2 : V) -> V {
    let text : V = default_value(arg_2, () => v(""))
    let node : V = call(document, "createElement", [tag])
    if truthy(key) {
      put(node, "id", combine(v("claw-changes-"), key)) |> ignore
    }
    put(node, "textContent", text) |> ignore
    call(root, "appendChild", [node]) |> ignore
    return node
  })
  let field : V = v(fn(tag : V, key : V, label : V) -> V {
    let name : V = invoke(add, [v("label"), v(""), label])
    call(name, "setAttribute", [v("for"), combine(v("claw-changes-"), key)])
    |> ignore
    return invoke(add, [tag, key])
  })
  let button : V = v(fn(key : V, label : V) -> V {
    let node : V = invoke(add, [v("button"), key, label])
    put(node, "type", v("button")) |> ignore
    return node
  })
  invoke(add, [v("summary"), v(""), v("Prepare a task from CSV changes")])
  |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Compare two frozen local snapshots using identifying columns you choose. Inspect and select changes before placing any cells in the ordinary task draft. No files are uploaded and no task starts.",
    ),
  ])
  |> ignore
  for side in entries(sequence([v("before"), v("after")])) {
    let file : V = invoke(field, [
      v("input"),
      combine(side, v("-file")),
      if truthy(v(same(side, v("before")))) {
        v("Before CSV snapshot")
      } else {
        v("After CSV snapshot")
      },
    ])
    put(file, "type", v("file")) |> ignore
    put(file, "accept", v(".csv,text/csv,text/plain")) |> ignore
    invoke(add, [
      v("pre"),
      combine(side, v("-identity")),
      combine(combine(v("No "), side), v(" snapshot imported.")),
    ])
    |> ignore
    invoke(field, [
      v("input"),
      combine(side, v("-keys")),
      combine(
        side,
        v(" identifying column numbers, in matching order (for example 1, 3)"),
      ),
    ])
    |> ignore
    invoke(field, [
      v("input"),
      combine(side, v("-columns")),
      combine(side, v(" comparison column numbers, in matching order")),
    ])
    |> ignore
  }
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Columns map pairwise in the entered order, by original position. Headers may be duplicate, blank or renamed. Keys use exact literal cell values; blank or duplicate keys require different identifying columns. No row matches are guessed.",
    ),
  ])
  |> ignore
  invoke(button, [v("compare"), v("Compare selected columns")]) |> ignore
  invoke(add, [v("p"), v("counts")]) |> ignore
  let kind : V = invoke(field, [
    v("select"),
    v("kind"),
    v("Show changes of this kind"),
  ])
  for
    element_1987 in entries(
      sequence([
        sequence([v("all"), v("All changes")]),
        sequence([v("changed"), v("Changed")]),
        sequence([v("added"), v("Added")]),
        sequence([v("removed"), v("Removed")]),
      ]),
    ) {
    let group_1987 : V = element_1987
    let value : V = opt(group_1987, "0")
    let label : V = opt(group_1987, "1")
    let option : V = call(document, "createElement", [v("option")])
    put(option, "value", value) |> ignore
    put(option, "textContent", label) |> ignore
    call(kind, "appendChild", [option]) |> ignore
  }
  put(kind, "value", v("all")) |> ignore
  invoke(field, [v("select"), v("record"), v("Compared change to inspect")])
  |> ignore
  invoke(add, [v("pre"), v("record-text")]) |> ignore
  invoke(button, [v("add"), v("Add inspected change")]) |> ignore
  invoke(field, [
    v("select"),
    v("selected"),
    v("Selected changes in task order"),
  ])
  |> ignore
  invoke(button, [v("up"), v("Move selected change up")]) |> ignore
  invoke(button, [v("down"), v("Move selected change down")]) |> ignore
  invoke(button, [v("remove"), v("Remove selected change")]) |> ignore
  invoke(field, [
    v("textarea"),
    v("purpose"),
    v("Why should these changes inform this task?"),
  ])
  |> ignore
  let budget : V = invoke(field, [
    v("input"),
    v("budget"),
    v("Selected headers, keys and cells: UTF-8 byte budget"),
  ])
  put(budget, "type", v("number")) |> ignore
  put(budget, "min", v("1024")) |> ignore
  put(budget, "max", v("16384")) |> ignore
  put(budget, "step", v("1")) |> ignore
  put(budget, "value", v("8192")) |> ignore
  invoke(add, [v("pre"), v("selection")]) |> ignore
  invoke(button, [v("preview"), v("Preview selected changes in task")])
  |> ignore
  invoke(add, [v("pre"), v("preview-text")]) |> ignore
  put(
    invoke(button, [v("apply"), v("Put previewed changes in draft")]),
    "disabled",
    v(true),
  )
  |> ignore
  invoke(button, [v("detach"), v("Remove CSV change block from draft")])
  |> ignore
  invoke(button, [v("clear"), v("Clear unsent CSV comparison")]) |> ignore
  invoke(button, [v("cancel"), v("Interrupt preparation")]) |> ignore
  let status : V = invoke(add, [
    v("p"),
    v("status"),
    v(
      "Import both snapshots and choose columns. Nothing is selected automatically. Unsent comparison is lost on reload or leaving this Work thread.",
    ),
  ])
  call(status, "setAttribute", [v("role"), v("status")]) |> ignore
  call(status, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Each input uses the existing 256 KiB / 2000-record / 128-column CSV limits. Choose at most 32 distinct key and comparison columns per side, and 50 changes per task. Changes to omitted columns are not compared. Formulas and dates remain literal strings. Review through the existing Plan, Preview, Promote and Confirm controls.",
    ),
  ])
  |> ignore
  call(anchor, "insertAdjacentElement", [v("afterend"), root]) |> ignore
  return root
}

///|
fn bind_table_changes(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-changes-"), key)])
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
  let mut before : V = absent
  let mut after : V = absent
  let mut selection : V = absent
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
    let old : V = prop(target, "value")
    call(target, "replaceChildren", []) |> ignore
    for
      element_5080 in entries(
        sequence(
          spread([
            sequence([sequence([v(""), v("Choose…")])]),
            v(call(global_value("Array"), "from", [entries_value])),
          ]).cast(),
        ),
      ) {
      let group_5080 : V = element_5080
      let value : V = opt(group_5080, "0")
      let label : V = opt(group_5080, "1")
      let option : V = call(document, "createElement", [v("option")])
      put(option, "value", value) |> ignore
      put(option, "textContent", label) |> ignore
      call(target, "appendChild", [option]) |> ignore
    }
    put(
      target,
      "value",
      if truthy(
          call(entries_value, "some", [
            v(fn(arg_0 : V) -> V {
              let group_5292 : V = arg_0
              let value : V = opt(group_5292, "0")
              return v(same(value, old))
            }),
          ]),
        ) {
        old
      } else {
        v("")
      },
    )
    |> ignore
    undef()
  })
  let label : V = v(fn(row : V) -> V {
    return combine(
      combine(prop(row, "kind"), v(" · key ")),
      call(global_value("JSON"), "stringify", [prop(row, "key")]),
    )
  })
  let inspect : V = v(fn() -> V {
    let row : V = optional_method(
      opt(opt(selection, "comparison"), "records"),
      "find",
      [
        v(fn(row : V) -> V {
          return v(
            same(prop(row, "id"), prop(invoke(node, [v("record")]), "value")),
          )
        }),
      ],
    )
    put(
      invoke(node, [v("record-text")]),
      "textContent",
      if truthy(row) {
        call(global_value("JSON"), "stringify", [
          obj([
            ("key_columns", prop(prop(selection, "comparison"), "keys")),
            ("columns", prop(prop(selection, "comparison"), "columns")),
            ("change", row),
          ]),
          absent,
          v(2),
        ])
      } else {
        v(
          "Choose a change to inspect its exact mapped headers, key, before/after cells and original record/line positions.",
        )
      },
    )
    |> ignore
    undef()
  })
  let render : V = v(fn() -> V {
    for
      element_5846 in entries(
        sequence([
          sequence([v("before"), before]),
          sequence([v("after"), after]),
        ]),
      ) {
      let group_5846 : V = element_5846
      let side : V = opt(group_5846, "0")
      let table : V = opt(group_5846, "1")
      put(
        invoke(node, [combine(side, v("-identity"))]),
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
                          prop(prop(table, "source"), "name"),
                          v("\nSHA-256: "),
                        ),
                        prop(prop(table, "source"), "sha256"),
                      ),
                      v("\n"),
                    ),
                    prop(prop(table, "source"), "bytes"),
                  ),
                  v(" bytes · "),
                ),
                prop(prop(table, "records"), "length"),
              ),
              v(" records\n"),
            ),
            call(
              call(prop(prop(table, "header"), "cells"), "map", [
                v(fn(header : V, index : V) -> V {
                  return combine(
                    combine(
                      combine(v("Column "), combine(index, v(1))),
                      v(": "),
                    ),
                    call(global_value("JSON"), "stringify", [header]),
                  )
                }),
              ]),
              "join",
              [v("\n")],
            ),
          )
        } else {
          combine(combine(v("No "), side), v(" snapshot imported."))
        },
      )
      |> ignore
    }
    let rows : V = fallback(opt(opt(selection, "comparison"), "records"), () => {
      sequence([])
    })
    let kind : V = prop(invoke(node, [v("kind")]), "value")
    invoke(choices, [
      v("record"),
      call(
        call(rows, "filter", [
          v(fn(row : V) -> V {
            return fallback(v(same(kind, v("all"))), () => {
              v(same(prop(row, "kind"), kind))
            })
          }),
        ]),
        "map",
        [
          v(fn(row : V) -> V {
            return sequence([prop(row, "id"), invoke(label, [row])])
          }),
        ],
      ),
    ])
    |> ignore
    invoke(choices, [
      v("selected"),
      call(fallback(opt(selection, "ids"), () => sequence([])), "map", [
        v(fn(id : V, index : V) -> V {
          return sequence([
            id,
            combine(
              combine(combine(index, v(1)), v(". ")),
              invoke(label, [
                call(rows, "find", [
                  v(fn(row : V) -> V { return v(same(prop(row, "id"), id)) }),
                ]),
              ]),
            ),
          ])
        }),
      ]),
    ])
    |> ignore
    put(
      invoke(node, [v("counts")]),
      "textContent",
      if truthy(selection) {
        combine(
          combine(
            combine(
              call(
                call(
                  sequence([v("added"), v("removed"), v("changed")]),
                  "map",
                  [
                    v(fn(kind : V) -> V {
                      return combine(
                        combine(
                          prop(
                            call(rows, "filter", [
                              v(fn(row : V) -> V {
                                return v(same(prop(row, "kind"), kind))
                              }),
                            ]),
                            "length",
                          ),
                          v(" "),
                        ),
                        kind,
                      )
                    }),
                  ],
                ),
                "join",
                [v(" · ")],
              ),
              v(" · "),
            ),
            prop(prop(selection, "comparison"), "unchanged"),
          ),
          v(
            " unchanged in the compared columns. Nothing was matched by row position.",
          ),
        )
      } else {
        v("Choose corresponding key and comparison columns, then compare.")
      },
    )
    |> ignore
    put(
      invoke(node, [v("selection")]),
      "textContent",
      if truthy(selection) {
        combine(
          prop(prop(selection, "ids"), "length"),
          v(
            " selected changes. Keys and only the mapped comparison columns enter the task.",
          ),
        )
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
      before = absent
      before
    })
    |> ignore
    ({
      after = absent
      after
    })
    |> ignore
    ({
      selection = absent
      selection
    })
    |> ignore
    for side in entries(sequence([v("before"), v("after")])) {
      put(invoke(node, [combine(side, v("-file"))]), "value", v("")) |> ignore
      put(invoke(node, [combine(side, v("-keys"))]), "value", v("")) |> ignore
      put(invoke(node, [combine(side, v("-columns"))]), "value", v(""))
      |> ignore
    }
    put(invoke(node, [v("purpose")]), "value", v("")) |> ignore
    put(invoke(node, [v("budget")]), "value", v("8192")) |> ignore
    put(invoke(node, [v("kind")]), "value", v("all")) |> ignore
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
          "Work thread, folder or gateway access changed. Choose CSV snapshots again; the main draft was kept.",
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
              v("CSV change preparation failed; draft kept")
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
                v("CSV change preparation changed or interrupted; draft kept"),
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
                      v("CSV change preparation failed; draft kept")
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
  for side in entries(sequence([v("before"), v("after")])) {
    invoke(listen, [
      invoke(node, [combine(side, v("-file"))]),
      v("change"),
      v(fn() -> V {
        promise(() => {
          let files : V = @host.checked(() => {
            call(global_value("Array"), "from", [
              fallback(
                prop(invoke(node, [combine(side, v("-file"))]), "files"),
                () => sequence([]),
              ),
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
                        v("Choose one CSV file for each snapshot"),
                      ])
                    })
                    |> ignore
                    let table : V = wait(() => {
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_0"),
                          "readTableFile",
                        ),
                        [lookup(files, v(0))],
                      )
                    })
                    @host.checked(() => invoke(valid, [])) |> ignore
                    if truthy(v(same(side, v("before")))) {
                      @host.checked(() => {
                        before = table
                        before
                      })
                      |> ignore
                    } else {
                      @host.checked(() => {
                        after = table
                        after
                      })
                      |> ignore
                    }
                    @host.checked(() => {
                      selection = absent
                      selection
                    })
                    |> ignore
                    @host.checked(() => invoke(render, [])) |> ignore
                    @host.checked(() => {
                      invoke(status, [
                        v(
                          "Snapshot imported. Review corresponding column positions and compare again. The main draft is unchanged.",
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
    for name in entries(sequence([v("keys"), v("columns")])) {
      invoke(listen, [
        invoke(node, [combine(combine(side, v("-")), name)]),
        v("input"),
        invoke(action, [
          v(fn() -> V {
            ({
              selection = absent
              selection
            })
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
    invoke(node, [v("compare")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        invoke(need.val, [
          then_value(before, () => after),
          v("Import both CSV snapshots first"),
        ])
        |> ignore
        let comparison : V = invoke(
          prop(prop(api_bindings, "dependency_0"), "compareTables"),
          [
            before,
            after,
            obj([
              (
                "beforeKeys",
                invoke(prop(prop(api_bindings, "dependency_0"), "positions"), [
                  prop(invoke(node, [v("before-keys")]), "value"),
                ]),
              ),
              (
                "afterKeys",
                invoke(prop(prop(api_bindings, "dependency_0"), "positions"), [
                  prop(invoke(node, [v("after-keys")]), "value"),
                ]),
              ),
              (
                "beforeColumns",
                invoke(prop(prop(api_bindings, "dependency_0"), "positions"), [
                  prop(invoke(node, [v("before-columns")]), "value"),
                ]),
              ),
              (
                "afterColumns",
                invoke(prop(prop(api_bindings, "dependency_0"), "positions"), [
                  prop(invoke(node, [v("after-columns")]), "value"),
                ]),
              ),
            ]),
          ],
        )
        ({
          selection = make(
            prop(prop(api_bindings, "dependency_0"), "ChangeSelection"),
            [comparison],
          )
          selection
        })
        |> ignore
        invoke(render, []) |> ignore
        invoke(status, [
          v(
            "Compared exact literal values. Inspect and select changes in the order your task needs; unchanged records are not offered.",
          ),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  for name in entries(sequence([v("purpose"), v("budget")])) {
    invoke(listen, [
      invoke(node, [name]),
      v("input"),
      invoke(action, [v(fn() -> V { undef() })]),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(node, [v("kind")]),
    v("change"),
    invoke(action, [render]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("record")]),
    v("change"),
    invoke(action, [inspect]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("selected")]),
    v("change"),
    invoke(action, [
      v(fn() -> V {
        put(invoke(node, [v("kind")]), "value", v("all")) |> ignore
        invoke(render, []) |> ignore
        put(
          invoke(node, [v("record")]),
          "value",
          prop(invoke(node, [v("selected")]), "value"),
        )
        |> ignore
        invoke(inspect, []) |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  let current_value : V = v(fn() -> V {
    invoke(need.val, [
      selection,
      v("Compare the current snapshots and columns first"),
    ])
    |> ignore
    return selection
  })
  invoke(listen, [
    invoke(node, [v("add")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        call(invoke(current_value, []), "add", [
          prop(invoke(node, [v("record")]), "value"),
        ])
        |> ignore
        invoke(render, []) |> ignore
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
        call(invoke(current_value, []), "remove", [
          prop(invoke(node, [v("selected")]), "value"),
        ])
        |> ignore
        invoke(render, []) |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  for
    element_10838 in entries(
      sequence([sequence([v("up"), v(-1.0)]), sequence([v("down"), v(1)])]),
    ) {
    let group_10838 : V = element_10838
    let name : V = opt(group_10838, "0")
    let offset : V = opt(group_10838, "1")
    invoke(listen, [
      invoke(node, [name]),
      v("click"),
      invoke(action, [
        v(fn() -> V {
          call(invoke(current_value, []), "move", [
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
    invoke(node, [v("preview")]),
    v("click"),
    invoke(perform, [
      v(fn(context : V, valid : V) -> V {
        promise(() => {
          let draft : V = @host.checked(() => {
            prop(invoke(composer, []), "value")
          })
          let packet : V = wait(() => {
            call(invoke(current_value, []), "packet", [
              context,
              prop(invoke(node, [v("purpose")]), "value"),
              invoke(global_value("Number"), [
                prop(invoke(node, [v("budget")]), "value"),
              ]),
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          let next : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "composeChanges"), [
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
                      v("Complete task preview ready: "),
                      prop(packet, "selected_bytes"),
                    ),
                    v(" / "),
                  ),
                  prop(packet, "cell_budget_bytes"),
                ),
                v(" selected UTF-8 bytes. Nothing has been sent."),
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
              v("Preview the current CSV changes and task draft first"),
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
                "Previewed changes placed in the ordinary draft. Review work through Plan, Preview, Promote and Confirm.",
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
            invoke(prop(prop(api_bindings, "dependency_0"), "removeChanges"), [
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
                "CSV change block removed. Other draft text and unsent comparison were kept.",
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
          v("Unsent comparison cleared; the task draft was kept."),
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
          "Pending preparation interrupted; snapshots, selections and draft kept.",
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
      }
      undef()
    }),
  ])
  |> ignore
  invoke(render, []) |> ignore
  return accessor(
    accessor(
      accessor(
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
      ),
      "before",
      v(fn() -> V { return before }),
    ),
    "after",
    v(fn() -> V { return after }),
  )
}

///|
fn install_table_changes(document : V) -> V {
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
          mount_table_changes(document, next)
        } else {
          absent
        }
        root
      })
      |> ignore
      ({
        binding = if truthy(root) {
          bind_table_changes(document, undef())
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
    ("mountTableChanges", v(mount_table_changes)),
    ("bindTableChanges", v(bind_table_changes)),
    ("installTableChanges", v(install_table_changes)),
  ])
}
