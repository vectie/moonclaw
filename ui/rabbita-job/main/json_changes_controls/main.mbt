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
fn mount_j_s_o_n_changes(document : V, anchor : V) -> V {
  let root : V = call(document, "createElement", [v("details")])
  put(root, "id", v("claw-json-changes-panel")) |> ignore
  put(root, "className", v("panel")) |> ignore
  let add : V = v(fn(tag : V, key : V, arg_2 : V) -> V {
    let text : V = default_value(arg_2, () => v(""))
    let n : V = call(document, "createElement", [tag])
    put(n, "id", combine(v("claw-json-changes-"), key)) |> ignore
    put(n, "textContent", text) |> ignore
    call(root, "appendChild", [n]) |> ignore
    return n
  })
  let field : V = v(fn(tag : V, key : V, title : V) -> V {
    put(
      invoke(add, [v("label"), combine(key, v("-label")), title]),
      "htmlFor",
      combine(v("claw-json-changes-"), key),
    )
    |> ignore
    return invoke(add, [tag, key])
  })
  let button : V = v(fn(key : V, title : V) -> V {
    let n : V = invoke(add, [v("button"), key, title])
    put(n, "type", v("button")) |> ignore
    return n
  })
  invoke(add, [
    v("summary"),
    v("title"),
    v("Compare explicitly chosen JSON locations"),
  ])
  |> ignore
  invoke(add, [
    v("p"),
    v("help"),
    v(
      "Import old and new local frozen snapshots, then explicitly choose a document and JSON Pointer on each side. Empty pointer means root. Use ~1 for / and ~0 for ~. A missing path is absent, not null. No pairing, record identity or array matching is inferred. JSON Lines document numbers are locations only. Nothing is sent or executed here.",
    ),
  ])
  |> ignore
  for side in entries(sequence([v("old"), v("new")])) {
    let format : V = invoke(field, [
      v("select"),
      combine(side, v("-format")),
      combine(side, v(" input format (for next import)")),
    ])
    for value in entries(sequence([v("json"), v("jsonl")])) {
      let o : V = call(document, "createElement", [v("option")])
      put(o, "value", value) |> ignore
      put(o, "textContent", value) |> ignore
      call(format, "appendChild", [o]) |> ignore
    }
    put(format, "value", v("json")) |> ignore
    let file : V = invoke(field, [
      v("input"),
      combine(side, v("-file")),
      combine(combine(v("Open "), side), v(" snapshot")),
    ])
    put(file, "type", v("file")) |> ignore
    put(file, "accept", v(".json,.jsonl,.ndjson,application/json,text/plain"))
    |> ignore
    invoke(add, [
      v("pre"),
      combine(side, v("-identity")),
      v("No snapshot imported."),
    ])
    |> ignore
    let doc : V = invoke(field, [
      v("input"),
      combine(side, v("-document")),
      combine(side, v(" document number (explicitly choose, starting at 1)")),
    ])
    put(doc, "type", v("number")) |> ignore
    put(doc, "min", v("1")) |> ignore
    invoke(field, [
      v("input"),
      combine(side, v("-pointer")),
      combine(side, v(" JSON Pointer (empty = root)")),
    ])
    |> ignore
  }
  invoke(button, [v("inspect"), v("Inspect this explicit pair")]) |> ignore
  invoke(add, [v("pre"), v("inspection")]) |> ignore
  invoke(button, [v("add"), v("Choose inspected change")]) |> ignore
  invoke(field, [v("select"), v("selected"), v("Chosen changes")]) |> ignore
  invoke(button, [v("remove"), v("Remove chosen change")]) |> ignore
  invoke(add, [v("pre"), v("selection")]) |> ignore
  invoke(field, [
    v("textarea"),
    v("purpose"),
    v("Why should these changes inform the task?"),
  ])
  |> ignore
  let budget : V = invoke(field, [
    v("input"),
    v("budget"),
    v("Combined old/new selected JSON bytes (1024–16384)"),
  ])
  put(budget, "type", v("number")) |> ignore
  put(budget, "min", v("1024")) |> ignore
  put(budget, "max", v("16384")) |> ignore
  put(budget, "value", v("8192")) |> ignore
  invoke(button, [v("preview"), v("Preview chosen changes in task")]) |> ignore
  invoke(add, [v("pre"), v("preview-text")]) |> ignore
  put(
    invoke(button, [v("apply"), v("Put previewed changes in draft")]),
    "disabled",
    v(true),
  )
  |> ignore
  invoke(button, [v("detach"), v("Remove comparison block from draft")])
  |> ignore
  invoke(button, [v("clear"), v("Clear unsent comparison")]) |> ignore
  invoke(button, [v("cancel"), v("Interrupt preparation")]) |> ignore
  let status : V = invoke(add, [
    v("p"),
    v("status"),
    v(
      "No changes chosen. Exact text comparison includes number spelling, string escapes and subtree whitespace. Choosing an object or array includes its entire subtree. Up to 256 KiB per source and 32 chosen changes.",
    ),
  ])
  call(status, "setAttribute", [v("role"), v("status")]) |> ignore
  call(status, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  call(anchor, "insertAdjacentElement", [v("afterend"), root]) |> ignore
  return root
}

///|
fn bind_j_s_o_n_changes(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [
      combine(v("claw-json-changes-"), key),
    ])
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
  let mut snapshots : V = obj([("old", absent), ("new", absent)])
  let mut selection : V = absent
  let mut inspected : V = absent
  let mut preview : V = absent
  let mut scope : V = invoke(ownership, [])
  let mut generation : V = v(0)
  let mut pending : V = v(false)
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
  let forget_inspection : V = v(fn() -> V {
    ({
      inspected = absent
      inspected
    })
    |> ignore
    put(invoke(node, [v("inspection")]), "textContent", v("")) |> ignore
    undef()
  })
  let paths : V = v(fn() -> V {
    return sequence([
      invoke(global_value("Number"), [
        prop(invoke(node, [v("old-document")]), "value"),
      ]),
      prop(invoke(node, [v("old-pointer")]), "value"),
      invoke(global_value("Number"), [
        prop(invoke(node, [v("new-document")]), "value"),
      ]),
      prop(invoke(node, [v("new-pointer")]), "value"),
    ])
  })
  let render : V = v(fn() -> V {
    for side in entries(sequence([v("old"), v("new")])) {
      let s : V = lookup(snapshots, side)
      put(
        invoke(node, [combine(side, v("-identity"))]),
        "textContent",
        if truthy(s) {
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(prop(prop(s, "source"), "name"), v(" · ")),
                          prop(s, "format"),
                        ),
                        v(" · "),
                      ),
                      prop(s, "documents"),
                    ),
                    v(" documents · "),
                  ),
                  prop(prop(s, "source"), "bytes"),
                ),
                v(" bytes\n"),
              ),
              prop(prop(s, "source"), "sha256"),
            ),
            v("\nFrozen; authenticity and disk freshness unverified."),
          )
        } else {
          v("No snapshot imported.")
        },
      )
      |> ignore
    }
    let target : V = invoke(node, [v("selected")])
    let prior : V = prop(target, "value")
    call(target, "replaceChildren", []) |> ignore
    for
      element_4976 in entries(
        call(
          fallback(opt(selection, "changes"), () => sequence([])),
          "entries",
          [],
        ),
      ) {
      let group_4976 : V = element_4976
      let i : V = opt(group_4976, "0")
      let change : V = opt(group_4976, "1")
      let o : V = call(document, "createElement", [v("option")])
      put(o, "value", invoke(global_value("String"), [i])) |> ignore
      put(
        o,
        "textContent",
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(combine(i, v(1)), v(". ")),
                          prop(change, "status"),
                        ),
                        v(": document "),
                      ),
                      prop(prop(change, "old"), "document"),
                    ),
                    v(" "),
                  ),
                  fallback(prop(prop(change, "old"), "pointer"), () => {
                    v("(root)")
                  }),
                ),
                v(" → document "),
              ),
              prop(prop(change, "new"), "document"),
            ),
            v(" "),
          ),
          fallback(prop(prop(change, "new"), "pointer"), () => v("(root)")),
        ),
      )
      |> ignore
      call(target, "appendChild", [o]) |> ignore
    }
    put(target, "value", prior) |> ignore
    put(
      invoke(node, [v("selection")]),
      "textContent",
      call(global_value("JSON"), "stringify", [
        fallback(opt(selection, "changes"), () => sequence([])),
        absent,
        v(2),
      ]),
    )
    |> ignore
    undef()
  })
  let clear : V = v(fn() -> V {
    ({
      snapshots = obj([("old", absent), ("new", absent)])
      snapshots
    })
    |> ignore
    ({
      selection = absent
      selection
    })
    |> ignore
    invoke(forget_inspection, []) |> ignore
    for
      key in entries(
        sequence([
          v("old-file"),
          v("new-file"),
          v("old-document"),
          v("new-document"),
          v("old-pointer"),
          v("new-pointer"),
          v("purpose"),
        ]),
      ) {
      put(invoke(node, [key]), "value", v("")) |> ignore
    }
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
          "Work context or gateway changed. Import snapshots again; main draft kept.",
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
    let ctx : V = call(global_value("JSON"), "parse", [invoke(context_text, [])])
    invoke(need.val, [
      then_value(prop(ctx, "session_key"), () => {
        v(same(v(type_name(prop(ctx, "cwd"))), v("string")))
      }),
      v("Choose a Work thread first"),
    ])
    |> ignore
    invoke(need.val, [
      fallback(v(!truthy(prop(ctx, "cwd_override"))), () => {
        v(same(prop(ctx, "cwd_override"), prop(ctx, "cwd")))
      }),
      v("Save the work folder change first"),
    ])
    |> ignore
    return ctx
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
          let e = thrown
          invoke(status, [
            fallback(prop(e, "message"), () => {
              v("Comparison failed; draft kept")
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
            let ctx : V = @host.checked(() => invoke(guard_value, []))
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
                v("Comparison changed or interrupted; draft kept"),
              ])
            })
            wait(() => invoke(operation, [ctx, valid, prepared])) |> ignore
            @host.checked(() => invoke(valid, [])) |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => value
            Err(thrown) => {
              let e = thrown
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
                    fallback(prop(e, "message"), () => {
                      v("Comparison failed; draft kept")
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
  for side in entries(sequence([v("old"), v("new")])) {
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
          let format : V = @host.checked(() => {
            prop(invoke(node, [combine(side, v("-format"))]), "value")
          })
          @host.checked(() => invoke(invalidate, [])) |> ignore
          @host.checked(() => invoke(forget_inspection, [])) |> ignore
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
                        v("Choose one snapshot"),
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
                    @host.checked(() => put(snapshots, string(side), snapshot))
                    |> ignore
                    @host.checked(() => {
                      selection = if truthy(
                          then_value(prop(snapshots, "old"), () => {
                            prop(snapshots, "new")
                          }),
                        ) {
                        make(
                          prop(
                            prop(api_bindings, "dependency_1"),
                            "JSONChanges",
                          ),
                          [prop(snapshots, "old"), prop(snapshots, "new")],
                        )
                      } else {
                        absent
                      }
                      selection
                    })
                    |> ignore
                    @host.checked(() => {
                      put(
                        invoke(node, [combine(side, v("-document"))]),
                        "value",
                        v(""),
                      )
                    })
                    |> ignore
                    @host.checked(() => {
                      put(
                        invoke(node, [combine(side, v("-pointer"))]),
                        "value",
                        v(""),
                      )
                    })
                    |> ignore
                    @host.checked(() => invoke(render, [])) |> ignore
                    @host.checked(() => {
                      invoke(status, [
                        v(
                          "Frozen snapshot imported. Existing unsent pairs cleared. Explicitly choose both document numbers and pointers; draft kept.",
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
      invoke(node, [combine(side, v("-format"))]),
      v("change"),
      invoke(action, [
        v(fn() -> V {
          invoke(forget_inspection, []) |> ignore
          invoke(status, [
            v(
              "Format applies to the next import. Existing snapshot keeps its format.",
            ),
          ])
          |> ignore
          undef()
        }),
      ]),
    ])
    |> ignore
    for key in entries(sequence([v("document"), v("pointer")])) {
      invoke(listen, [
        invoke(node, [combine(combine(side, v("-")), key)]),
        v("input"),
        invoke(action, [forget_inspection]),
      ])
      |> ignore
    }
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
  for key in entries(sequence([v("purpose"), v("budget")])) {
    invoke(listen, [
      invoke(node, [key]),
      v("input"),
      invoke(action, [v(fn() -> V { undef() })]),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(node, [v("selected")]),
    v("change"),
    invoke(action, [v(fn() -> V { undef() })]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("inspect")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        invoke(need.val, [selection, v("Import both snapshots first")])
        |> ignore
        ({
          inspected = call(
            selection,
            "inspect",
            spread([v(call(global_value("Array"), "from", [invoke(paths, [])]))]).cast(),
          )
          inspected
        })
        |> ignore
        put(
          invoke(node, [v("inspection")]),
          "textContent",
          call(global_value("JSON"), "stringify", [inspected, absent, v(2)]),
        )
        |> ignore
        invoke(status, [
          v(
            "Inspect exact types and tokens. Only added, removed or changed pairs can be chosen; no identity is inferred.",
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
        invoke(need.val, [
          then_value(then_value(selection, () => inspected), () => {
            v(
              same(
                call(global_value("JSON"), "stringify", [inspected]),
                call(global_value("JSON"), "stringify", [
                  call(
                    selection,
                    "inspect",
                    spread([
                      v(
                        call(global_value("Array"), "from", [invoke(paths, [])]),
                      ),
                    ]).cast(),
                  ),
                ]),
              ),
            )
          }),
          v("Inspect the current explicit pair first"),
        ])
        |> ignore
        call(
          selection,
          "add",
          spread([v(call(global_value("Array"), "from", [invoke(paths, [])]))]).cast(),
        )
        |> ignore
        invoke(render, []) |> ignore
        invoke(status, [
          v("Chosen change added. Preview to update the ordinary task draft."),
        ])
        |> ignore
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
        invoke(need.val, [
          then_value(selection, () => {
            v(!same(prop(invoke(node, [v("selected")]), "value"), v("")))
          }),
          v("Choose a change to remove"),
        ])
        |> ignore
        call(selection, "remove", [
          invoke(global_value("Number"), [
            prop(invoke(node, [v("selected")]), "value"),
          ]),
        ])
        |> ignore
        invoke(render, []) |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("preview")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [selection, v("Import both snapshots first")])
          })
          |> ignore
          let draft : V = @host.checked(() => {
            prop(invoke(composer, []), "value")
          })
          let packet : V = wait(() => {
            call(selection, "packet", [
              ctx,
              prop(invoke(node, [v("purpose")]), "value"),
              invoke(global_value("Number"), [
                prop(invoke(node, [v("budget")]), "value"),
              ]),
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          let next : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "composeChanges"), [
              draft, packet,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(same(prop(invoke(composer, []), "value"), draft)),
              v("Task changed; preview again"),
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
              v(
                "Complete task preview ready. Only chosen pairs are included. Nothing sent.",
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
              v("Preview the current comparison and draft first"),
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
                "Chosen changes placed in ordinary draft. Use Plan and Preview, then Promote and Confirm only approved work.",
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
            invoke(prop(prop(api_bindings, "dependency_1"), "removeChanges"), [
              draft,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(same(prop(invoke(composer, []), "value"), draft)),
              v("Task changed; remove again"),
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
              v("Comparison block removed; other task text kept."),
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
        invoke(status, [v("Unsent comparison cleared; main task draft kept.")])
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
      invoke(status, [v("Preparation interrupted; draft kept.")]) |> ignore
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
fn install_j_s_o_n_changes(document : V) -> V {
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
          mount_j_s_o_n_changes(document, next)
        } else {
          absent
        }
        root
      })
      |> ignore
      ({
        binding = if truthy(root) {
          bind_j_s_o_n_changes(document, undef())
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
    ("mountJSONChanges", v(mount_j_s_o_n_changes)),
    ("bindJSONChanges", v(bind_j_s_o_n_changes)),
    ("installJSONChanges", v(install_j_s_o_n_changes)),
  ])
}
