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
  coalesce,
  then_value,
  default_value,
  optional_method,
  optional_lookup,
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
let prefix : Ref[V] = Ref(undef())

///|
let gaps : Ref[V] = Ref(undef())

///|
let field_names : Ref[V] = Ref(undef())

///|
let pretty : Ref[V] = Ref(undef())

///|
let in_memory : Ref[V] = Ref(undef())

///|
fn bind_book_outcome(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(prefix.val, key)])
  })
  let root : V = invoke(node, [v("panel")])
  if truthy(
      fallback(v(!truthy(root)), () => prop(prop(root, "dataset"), "bound")),
    ) {
    return absent
  }
  put(prop(root, "dataset"), "bound", v("true")) |> ignore
  let events : V = make(global_value("AbortController"), [])
  let listen : V = v(fn(target : V, event : V, fn_value : V) -> V {
    return call(target, "addEventListener", [
      event,
      fn_value,
      obj([("signal", prop(events, "signal"))]),
    ])
  })
  let transport : V = fallback(prop(options, "transport"), () => {
    v(fn() -> V {
      return prop(global_value("globalThis"), "__moonclawTransport")
    })
  })
  let mut storage : V = prop(options, "storage")
  if truthy(v(!truthy(storage))) {
    let attempted = wrap_exception(() => {
      ({
        storage = prop(global_value("globalThis"), "sessionStorage")
        storage
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let __value = thrown
      }
    }
  }
  let download : V = fallback(prop(options, "download"), () => {
    v(fn(raw_value : V, name : V, arg_2 : V) -> V {
      let type_value : V = default_value(arg_2, () => v("application/json"))
      let url : V = call(global_value("URL"), "createObjectURL", [
        make(global_value("Blob"), [
          sequence([raw_value]),
          obj([("type", type_value)]),
        ]),
      ])
      let link : V = call(document, "createElement", [v("a")])
      put(link, "href", url) |> ignore
      put(link, "download", name) |> ignore
      call(link, "click", []) |> ignore
      invoke(global_value("setTimeout"), [
        v(fn() -> V {
          return call(global_value("URL"), "revokeObjectURL", [url])
        }),
        v(30000),
      ])
      |> ignore
      undef()
    })
  })
  let status : V = v(fn(text : V) -> V {
    put(invoke(node, [v("status")]), "textContent", text) |> ignore
    undef()
  })
  let context_text : V = v(fn() -> V {
    return prop(invoke(node, [v("context")]), "textContent")
  })
  let context : V = v(fn() -> V {
    return call(global_value("JSON"), "parse", [invoke(context_text, [])])
  })
  let gateway : V = v(fn() -> V {
    return fallback(optional_method(invoke(transport, []), "base", []), () => {
      v("")
    })
  })
  let mut epoch : V = undef()
  epoch = v(fn() -> V {
    return fallback(optional_method(invoke(transport, []), "epoch", []), () => {
      v(0)
    })
  })
  let key : V = v(fn() -> V {
    return combine(
      combine(
        combine(v("moonclaw-book-draft-v1:"), invoke(gateway, [])),
        v(":"),
      ),
      prop(invoke(context, []), "run_id"),
    )
  })
  let initial_key : V = invoke(key, [])
  let mut saved : V = call(in_memory.val, "get", [initial_key])
  let mut storage_warning : V = v("")
  if truthy(v(!truthy(saved))) {
    let attempted = wrap_exception(() => {
      ({
        saved = call(global_value("JSON"), "parse", [
          fallback(optional_method(storage, "getItem", [initial_key]), () => {
            v("null")
          }),
        ])
        saved
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let __value = thrown
        ({
          storage_warning = v(
            "Saved draft could not be read. Open a previously downloaded handoff to recover it.",
          )
          storage_warning
        })
        |> ignore
      }
    }
  }
  if truthy(
      then_value(saved, () => {
        fallback(
          fallback(
            fallback(v(!truthy(prop(saved, "fields"))), () => {
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [
                    prop(saved, "selected"),
                  ]),
                ),
              )
            }),
            () => {
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [
                    prop(saved, "receipts"),
                  ]),
                ),
              )
            },
          ),
          () => {
            v(
              !truthy(
                call(global_value("Array"), "isArray", [prop(saved, "history")]),
              ),
            )
          },
        )
      }),
    ) {
    ({
      saved = absent
      saved
    })
    |> ignore
    ({
      storage_warning = v(
        "Saved draft could not be decoded. Open a downloaded handoff or recovery file.",
      )
      storage_warning
    })
    |> ignore
  }
  let session : V = make(
    prop(prop(api_bindings, "dependency_0"), "OutcomeSession"),
    [saved],
  )
  let mut controller : V = absent
  let initial_context : V = invoke(context_text, [])
  let initial_epoch : V = invoke(epoch, [])
  let persist : V = v(fn() -> V {
    call(in_memory.val, "set", [initial_key, prop(session, "state")]) |> ignore
    let attempted = wrap_exception(() => {
      invoke(need.val, [storage, v("No browser storage")]) |> ignore
      call(storage, "setItem", [
        initial_key,
        call(global_value("JSON"), "stringify", [prop(session, "state")]),
      ])
      |> ignore
      ({
        storage_warning = v("")
        storage_warning
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let __value = thrown
        ({
          storage_warning = v(
            "Browser draft storage is full or unavailable. Download the saved handoff or draft recovery before closing this page.",
          )
          storage_warning
        })
        |> ignore
      }
    }
    undef()
  })
  let refresh_fields : V = v(fn() -> V {
    let fields : V = prop(prop(session, "state"), "fields")
    put(
      invoke(node, [v("summary")]),
      "value",
      fallback(prop(fields, "outcome_summary"), () => v("")),
    )
    |> ignore
    put(
      invoke(node, [v("observed")]),
      "value",
      if truthy(
          call(global_value("Number"), "isSafeInteger", [
            prop(fields, "observed_at"),
          ]),
        ) {
        call(
          call(
            make(global_value("Date"), [
              v(number(prop(fields, "observed_at")) * 1000.0),
            ]),
            "toISOString",
            [],
          ),
          "replace",
          [v(".000Z"), v("Z")],
        )
      } else {
        v("")
      },
    )
    |> ignore
    for gap in entries(gaps.val) {
      put(
        invoke(node, [combine(gap, v("-severity"))]),
        "value",
        coalesce(opt(optional_lookup(prop(fields, "gaps"), gap), "severity"), () => {
          v("")
        }),
      )
      |> ignore
      put(
        invoke(node, [combine(gap, v("-summary"))]),
        "value",
        fallback(opt(optional_lookup(prop(fields, "gaps"), gap), "summary"), () => {
          v("")
        }),
      )
      |> ignore
    }
    for field in entries(sequence([v("id"), v("version"), v("summary")])) {
      put(
        invoke(node, [combine(v("capability-"), field)]),
        "value",
        fallback(optional_lookup(prop(fields, "capability"), field), () => v("")),
      )
      |> ignore
    }
    call(prop(invoke(context, []), "artifacts"), "forEach", [
      v(fn(item : V, index : V) -> V {
        let choice : V = invoke(node, [combine(v("choose-"), index)])
        if truthy(choice) {
          put(
            choice,
            "checked",
            call(prop(prop(session, "state"), "selected"), "includes", [
              prop(item, "id"),
            ]),
          )
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    undef()
  })
  let refresh_retained : V = v(fn() -> V {
    let source : V = prop(prop(session, "state"), "source")
    put(
      invoke(node, [v("identity")]),
      "textContent",
      if truthy(source) {
        combine(
          combine(
            combine(v("Frozen source "), prop(source, "source_digest")),
            v("\n"),
          ),
          prop(source, "source_json"),
        )
      } else {
        v("No source frozen yet")
      },
    )
    |> ignore
    put(
      invoke(node, [v("original")]),
      "textContent",
      if truthy(source) {
        call(
          call(prop(source, "artifacts"), "map", [
            v(fn(item : V) -> V {
              return combine(
                combine(combine(v("Artifact "), prop(item, "id")), v("\n")),
                prop(item, "text"),
              )
            }),
          ]),
          "join",
          [v("\n\n")],
        )
      } else {
        v("Freeze or open a saved handoff to inspect exact source text")
      },
    )
    |> ignore
    put(
      invoke(node, [v("saved")]),
      "textContent",
      if truthy(prop(prop(session, "state"), "handoff")) {
        combine(
          v("Saved immutable handoff: "),
          prop(
            call(global_value("JSON"), "parse", [
              prop(prop(session, "state"), "handoff"),
            ]),
            "package_digest",
          ),
        )
      } else {
        v("No exported handoff saved")
      },
    )
    |> ignore
    put(
      invoke(node, [v("history")]),
      "textContent",
      fallback(
        call(
          call(prop(prop(session, "state"), "history"), "map", [
            v(fn(entry : V, index : V) -> V {
              return v(
                string(index) +
                ": " +
                string(
                  fallback(opt(prop(entry, "source"), "source_digest"), () => {
                    v("draft only")
                  }),
                ) +
                " · " +
                string(
                  if truthy(prop(entry, "handoff")) {
                    v("saved handoff available")
                  } else {
                    v("unexported source draft")
                  },
                ),
              )
            }),
          ]),
          "join",
          [v("\n")],
        ),
        () => v("No earlier source snapshots yet"),
      ),
    )
    |> ignore
    if truthy(prop(prop(prop(session, "state"), "receipts"), "length")) {
      let receipts : V = call(prop(prop(session, "state"), "receipts"), "map", [
        v(fn(raw_value : V) -> V {
          return call(global_value("JSON"), "parse", [raw_value])
        }),
      ])
      put(
        invoke(node, [v("readback")]),
        "textContent",
        combine(
          call(
            call(receipts, "map", [
              v(fn(receipt : V, index : V) -> V {
                return v(
                  "Historical Book observation " +
                  string(combine(index, v(1))) +
                  ": " +
                  string(prop(prop(receipt, "progress"), "state")) +
                  "\n" +
                  string(
                    fallback(prop(prop(receipt, "progress"), "title"), () => {
                      v("")
                    }),
                  ) +
                  "\n" +
                  string(invoke(pretty.val, [prop(receipt, "reviews")])),
                )
              }),
            ]),
            "join",
            [v("\n\n")],
          ),
          v(
            "\nUnsigned local observations, shown in import order, not a claim of current Book status. Reopen Book and refresh before relying on any decision. No authority is granted here.",
          ),
        ),
      )
      |> ignore
    } else {
      put(
        invoke(node, [v("readback")]),
        "textContent",
        v("No Book disposition opened for this handoff"),
      )
      |> ignore
    }
    undef()
  })
  let read_fields : V = v(fn() -> V {
    let observed : V = call(
      prop(invoke(node, [v("observed")]), "value"),
      "trim",
      [],
    )
    let timestamp : V = if truthy(
        call(
          make(global_value("RegExp"), [
            v("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"),
            v(""),
          ]),
          "test",
          [observed],
        ),
      ) {
      v(number(call(global_value("Date"), "parse", [observed])) / 1000.0)
    } else {
      absent
    }
    let fields : V = obj([
      ("outcome_summary", prop(invoke(node, [v("summary")]), "value")),
      (
        "observed_at",
        if truthy(call(global_value("Number"), "isSafeInteger", [timestamp])) {
          timestamp
        } else {
          absent
        },
      ),
      ("gaps", obj([])),
      ("capability", obj([])),
    ])
    for gap in entries(gaps.val) {
      let raw_value : V = call(
        prop(invoke(node, [combine(gap, v("-severity"))]), "value"),
        "trim",
        [],
      )
      put(
        prop(fields, "gaps"),
        string(gap),
        obj([
          (
            "severity",
            if truthy(v(same(raw_value, v("")))) {
              absent
            } else {
              invoke(global_value("Number"), [raw_value])
            },
          ),
          (
            "summary",
            prop(invoke(node, [combine(gap, v("-summary"))]), "value"),
          ),
        ]),
      )
      |> ignore
    }
    for field in entries(sequence([v("id"), v("version"), v("summary")])) {
      put(
        prop(fields, "capability"),
        string(field),
        prop(invoke(node, [combine(v("capability-"), field)]), "value"),
      )
      |> ignore
    }
    let selected : V = call(
      call(prop(invoke(context, []), "artifacts"), "filter", [
        v(fn(__value : V, index : V) -> V {
          return opt(invoke(node, [combine(v("choose-"), index)]), "checked")
        }),
      ]),
      "map",
      [v(fn(item : V) -> V { return prop(item, "id") })],
    )
    call(session, "edit", [fields, selected]) |> ignore
    invoke(persist, []) |> ignore
    undef()
  })
  let perform : V = v(fn(operation : V) -> V {
    return v(fn() -> V {
      promise(() => {
        let ticket_context : V = @host.checked(() => invoke(context_text, []))
        let ticket_epoch : V = @host.checked(() => invoke(epoch, []))
        let ticket_gateway : V = @host.checked(() => invoke(gateway, []))
        if truthy(prop(session, "pending")) {
          return undef()
        }
        @host.checked(() => {
          invoke(status, [
            v(
              "Reading and validating exact source… You can interrupt this read; the prior saved handoff is kept",
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          controller = make(global_value("AbortController"), [])
          controller
        })
        |> ignore
        let signal : V = prop(controller, "signal")
        let current_value : V = v(fn() -> V {
          invoke(need.val, [
            then_value(
              then_value(
                then_value(
                  then_value(v(!truthy(prop(signal, "aborted"))), () => {
                    v(!same(prop(root, "isConnected"), v(false)))
                  }),
                  () => v(same(invoke(context_text, []), ticket_context)),
                ),
                () => v(same(invoke(gateway, []), ticket_gateway)),
              ),
              () => v(same(invoke(epoch, []), ticket_epoch)),
            ),
            v(
              "Run, source list or gateway access changed; the interrupted draft and prior handoff were kept",
            ),
          ])
          |> ignore
          undef()
        })
        let finalized = wrap_async(() => {
          let attempted = wrap_async(() => {
            ({
              let pending_item = call(session, "transaction", [
                v(fn(valid : V) -> V {
                  promise(() => {
                    let checked_value : V = v(fn() -> V {
                      invoke(current_value, []) |> ignore
                      invoke(valid, []) |> ignore
                      undef()
                    })
                    wait(() => {
                      invoke(operation, [checked_value, signal, ticket_gateway])
                    })
                    |> ignore
                    @host.checked(() => invoke(checked_value, [])) |> ignore
                    @host.checked(() => invoke(persist, [])) |> ignore
                    @host.checked(() => invoke(refresh_retained, [])) |> ignore
                    undef()
                  })
                }),
              ])
              wait(() => pending_item)
            })
            |> ignore
            if truthy(storage_warning) {
              @host.checked(() => invoke(status, [storage_warning])) |> ignore
            }
            fallthrough
          })
          match attempted {
            Ok(value) => value
            Err(thrown) => {
              let error_value = thrown
              if truthy(v(!same(prop(root, "isConnected"), v(false)))) {
                @host.checked(() => {
                  invoke(status, [
                    combine(
                      fallback(prop(error_value, "message"), () => {
                        v("Read failed")
                      }),
                      v(" · Current draft and earlier saved sources were kept"),
                    ),
                  ])
                })
                |> ignore
              }
              fallthrough
            }
          }
        })
        @host.checked(() => {
          controller = absent
          controller
        })
        |> ignore
        match finalized {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => return @host.reject(thrown)
        }
        undef()
      })
    })
  })
  let request_source : V = v(fn(run : V, ids : V, signal : V, base : V) -> V {
    promise(() => {
      @host.checked(() => {
        invoke(need.val, [
          base,
          v("Connect the current Claw gateway before freezing a source"),
        ])
      })
      |> ignore
      let response : V = wait(() => {
        invoke(
          fallback(prop(options, "fetch"), () => {
            prop(global_value("globalThis"), "fetch")
          }),
          [
            combine(
              combine(
                combine(base, v("/v1/jobs/runs/")),
                invoke(global_value("encodeURIComponent"), [run]),
              ),
              v("/book-outcome-source"),
            ),
            obj([
              ("method", v("POST")),
              ("headers", obj([("Content-Type", v("application/json"))])),
              (
                "body",
                call(global_value("JSON"), "stringify", [
                  obj([("artifact_ids", ids)]),
                ]),
              ),
              ("cache", v("no-store")),
              ("redirect", v("error")),
              ("signal", signal),
            ]),
          ],
        )
      })
      let result_value : V = wait(() => call(response, "json", []))
      @host.checked(() => {
        invoke(need.val, [
          prop(response, "ok"),
          fallback(opt(prop(result_value, "error"), "message"), () => {
            v("Source read failed. Refresh the completed run and retry")
          }),
        ])
      })
      |> ignore
      return result_value
    })
  })
  call(field_names.val, "forEach", [
    v(fn(name : V) -> V {
      return invoke(listen, [invoke(node, [name]), v("input"), read_fields])
    }),
  ])
  |> ignore
  call(prop(invoke(context, []), "artifacts"), "forEach", [
    v(fn(__value : V, index : V) -> V {
      if truthy(invoke(node, [combine(v("choose-"), index)])) {
        invoke(listen, [
          invoke(node, [combine(v("choose-"), index)]),
          v("change"),
          read_fields,
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("freeze")]),
    v("click"),
    invoke(perform, [
      v(fn(valid : V, signal : V, base : V) -> V {
        promise(() => {
          let current_value : V = @host.checked(() => invoke(context, []))
          @host.checked(() => {
            invoke(need.val, [
              call(
                sequence([v("Succeeded"), v("Failed"), v("Cancelled")]),
                "includes",
                [prop(current_value, "status")],
              ),
              v(
                "Choose a completed run; no result is inferred while it is pending",
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(need.val, [
              prop(prop(prop(session, "state"), "selected"), "length"),
              v("Select the real UTF-8 output(s) to retain"),
            ])
          })
          |> ignore
          let candidate : V = wait(() => {
            invoke(request_source, [
              prop(current_value, "run_id"),
              prop(prop(session, "state"), "selected"),
              signal,
              base,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          let parsed : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "readSource"), [
              candidate,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              then_value(
                v(
                  same(
                    prop(prop(prop(parsed, "context"), "run"), "id"),
                    prop(current_value, "run_id"),
                  ),
                ),
                () => {
                  v(
                    same(
                      invoke(pretty.val, [
                        call(prop(prop(parsed, "source"), "artifacts"), "map", [
                          v(fn(item : V) -> V { return prop(item, "id") }),
                        ]),
                      ]),
                      invoke(pretty.val, [
                        prop(prop(session, "state"), "selected"),
                      ]),
                    ),
                  )
                },
              ),
              v("Gateway returned a different run or artifact selection"),
            ])
          })
          |> ignore
          wait(() => call(session, "freeze", [candidate, valid])) |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Selected text and run identity are frozen. Inspect the source details, describe your interpretation, then export for Book",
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
    invoke(node, [v("export")]),
    v("click"),
    invoke(perform, [
      v(fn(valid : V, signal : V, base : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              v(
                !same(
                  prop(prop(prop(session, "state"), "fields"), "observed_at"),
                  absent,
                ),
              ),
              v(
                "Enter observation time in UTC, for example 2026-10-07T01:00:00Z",
              ),
            ])
          })
          |> ignore
          let source : V = prop(prop(session, "state"), "source")
          @host.checked(() => {
            invoke(need.val, [
              source,
              v("Freeze the selected completed text outputs first"),
            ])
          })
          |> ignore
          let original : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [prop(source, "source_json")])
          })
          @host.checked(() => {
            invoke(need.val, [
              then_value(
                v(
                  same(
                    prop(prop(original, "run"), "id"),
                    prop(invoke(context, []), "run_id"),
                  ),
                ),
                () => {
                  v(
                    same(
                      invoke(pretty.val, [
                        call(prop(source, "artifacts"), "map", [
                          v(fn(item : V) -> V { return prop(item, "id") }),
                        ]),
                      ]),
                      invoke(pretty.val, [
                        prop(prop(session, "state"), "selected"),
                      ]),
                    ),
                  )
                },
              ),
              v("Selection changed; freeze the new selected source explicitly"),
            ])
          })
          |> ignore
          let raw_value : V = wait(() => {
            call(session, "export", [
              v(fn() -> V {
                return invoke(request_source, [
                  prop(prop(original, "run"), "id"),
                  call(prop(source, "artifacts"), "map", [
                    v(fn(item : V) -> V { return prop(item, "id") }),
                  ]),
                  signal,
                  base,
                ])
              }),
              valid,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(download, [raw_value, v("moonclaw-book-outcome.json")])
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Saved and exported the exact handoff. Import it in Book → Product outcomes, then use Book’s existing review controls. Book acceptance is pending",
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
    invoke(node, [v("open")]),
    v("change"),
    invoke(perform, [
      v(fn(valid : V) -> V {
        promise(() => {
          let file : V = @host.checked(() => {
            optional_lookup(prop(invoke(node, [v("open")]), "files"), v(0))
          })
          @host.checked(() => {
            invoke(need.val, [
              then_value(file, () => {
                v(
                  number(prop(file, "size")) <=
                  number(prop(prop(api_bindings, "dependency_0"), "FILE_LIMIT")),
                )
              }),
              v("Choose a saved handoff up to 16 MiB"),
            ])
          })
          |> ignore
          ({
            let pending_item = call(session, "open", [
              wait(() => call(file, "text", [])),
              valid,
            ])
            wait(() => pending_item)
          })
          |> ignore
          @host.checked(() => invoke(refresh_fields, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Opened the original saved handoff and exact retained text. This does not replace any live run or imply a current Book decision",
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
    invoke(node, [v("receipt")]),
    v("change"),
    invoke(perform, [
      v(fn(valid : V) -> V {
        promise(() => {
          let file : V = @host.checked(() => {
            optional_lookup(prop(invoke(node, [v("receipt")]), "files"), v(0))
          })
          @host.checked(() => {
            invoke(need.val, [
              then_value(file, () => {
                v(
                  number(prop(file, "size")) <=
                  number(prop(prop(api_bindings, "dependency_0"), "FILE_LIMIT")),
                )
              }),
              v("Choose a Book disposition receipt up to 16 MiB"),
            ])
          })
          |> ignore
          ({
            let pending_item = call(session, "receive", [
              wait(() => call(file, "text", [])),
              valid,
            ])
            wait(() => pending_item)
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Opened Book’s exact returned handoff, disposition and retained original text. Older receipts remain historical; refresh in Book for current status",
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
    invoke(node, [v("download")]),
    v("click"),
    v(fn() -> V {
      if truthy(v(!truthy(prop(prop(session, "state"), "handoff")))) {
        return invoke(status, [v("Export or open a saved handoff first")])
      }
      invoke(download, [
        prop(prop(session, "state"), "handoff"),
        v("moonclaw-book-outcome.json"),
      ])
      |> ignore
      invoke(status, [
        v(
          "Downloaded the unchanged saved handoff, including its original source version",
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("download-source")]),
    v("click"),
    v(fn() -> V {
      if truthy(v(!truthy(prop(prop(session, "state"), "source")))) {
        return invoke(status, [v("Freeze or open an original source first")])
      }
      let index : V = invoke(global_value("Number"), [
        prop(invoke(node, [v("source-index")]), "value"),
      ])
      let artifact : V = lookup(
        prop(prop(prop(session, "state"), "source"), "artifacts"),
        index,
      )
      if truthy(
          fallback(
            v(!truthy(call(global_value("Number"), "isSafeInteger", [index]))),
            () => v(!truthy(artifact)),
          ),
        ) {
        return invoke(status, [
          combine(
            v("Choose an original source index from 0 to "),
            v(
              scalar(
                prop(prop(prop(session, "state"), "source"), "artifacts"),
                "length",
              ) -
              1.0,
            ),
          ),
        ])
      }
      invoke(download, [
        prop(artifact, "text"),
        combine(combine(v("moonclaw-original-"), index), v(".txt")),
        v("text/plain;charset=utf-8"),
      ])
      |> ignore
      invoke(status, [
        combine(
          v("Downloaded the exact original UTF-8 bytes for "),
          prop(artifact, "id"),
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("recovery")]),
    v("click"),
    v(fn() -> V {
      invoke(download, [
        invoke(pretty.val, [
          obj([
            ("contract_version", v("moonclaw.book-draft-recovery.v1")),
            ("state", prop(session, "state")),
          ]),
        ]),
        v("moonclaw-book-draft-recovery.json"),
      ])
      |> ignore
      invoke(status, [
        v(
          "Downloaded the current draft and earlier source snapshots. Open saved handoffs individually to import their Book receipts",
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("recovery-open")]),
    v("change"),
    invoke(perform, [
      v(fn(valid : V) -> V {
        promise(() => {
          let file : V = @host.checked(() => {
            optional_lookup(
              prop(invoke(node, [v("recovery-open")]), "files"),
              v(0),
            )
          })
          @host.checked(() => {
            invoke(need.val, [
              then_value(file, () => {
                v(number(prop(file, "size")) <= 64.0 * 1024.0 * 1024.0)
              }),
              v("Choose a draft recovery file up to 64 MiB"),
            ])
          })
          |> ignore
          ({
            let pending_item = call(session, "restore", [
              wait(() => call(file, "text", [])),
              valid,
            ])
            wait(() => pending_item)
          })
          |> ignore
          @host.checked(() => invoke(refresh_fields, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Recovered draft, saved handoff and earlier sources. No live run or Book state was changed",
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
    invoke(node, [v("history-open")]),
    v("click"),
    invoke(perform, [
      v(fn(valid : V) -> V {
        promise(() => {
          let index : V = @host.checked(() => {
            invoke(global_value("Number"), [
              prop(invoke(node, [v("history-index")]), "value"),
            ])
          })
          let entry : V = lookup(prop(prop(session, "state"), "history"), index)
          @host.checked(() => {
            invoke(need.val, [
              then_value(
                call(global_value("Number"), "isSafeInteger", [index]),
                () => entry,
              ),
              v("Choose an earlier source index shown above"),
            ])
          })
          |> ignore
          let candidate : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              call(global_value("JSON"), "stringify", [entry]),
            ])
          })
          let history : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              call(global_value("JSON"), "stringify", [
                prop(prop(session, "state"), "history"),
              ]),
            ])
          })
          wait(() => {
            call(session, "restore", [
              call(global_value("JSON"), "stringify", [
                obj([
                  ("contract_version", v("moonclaw.book-draft-recovery.v1")),
                  (
                    "state",
                    merge([
                      obj([]),
                      candidate,
                      obj([
                        (
                          "selected",
                          fallback(
                            optional_method(
                              opt(prop(candidate, "source"), "artifacts"),
                              "map",
                              [v(fn(item : V) -> V { return prop(item, "id") })],
                            ),
                            () => sequence([]),
                          ),
                        ),
                        ("history", sequence([])),
                      ]),
                    ]),
                  ),
                ]),
              ]),
              valid,
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(
                scalar(prop(prop(session, "state"), "history"), "length") >=
                scalar(history, "length"),
              ),
              v("Earlier source history must remain available"),
            ])
          })
          |> ignore
          @host.checked(() => invoke(refresh_fields, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Reopened that exact earlier source and its saved handoff. Later work remains in history; any Book receipt must match this handoff",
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
    invoke(node, [v("cancel")]),
    v("click"),
    v(fn() -> V {
      optional_method(controller, "abort", []) |> ignore
      call(session, "cancel", []) |> ignore
      invoke(persist, []) |> ignore
      invoke(status, [
        v(
          "Interrupted read/export. The draft, original source and saved handoff were kept",
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(refresh_fields, []) |> ignore
  invoke(refresh_retained, []) |> ignore
  if truthy(storage_warning) {
    invoke(status, [storage_warning]) |> ignore
  }
  let binding : V = obj([
    ("session", session),
    (
      "changed",
      v(fn() -> V {
        if truthy(
            fallback(
              fallback(
                fallback(v(same(prop(root, "isConnected"), v(false))), () => {
                  v(!same(initial_context, invoke(context_text, [])))
                }),
                () => v(!same(initial_epoch, invoke(epoch, []))),
              ),
              () => v(!same(invoke(key, []), initial_key)),
            ),
          ) {
          optional_method(controller, "abort", []) |> ignore
          call(events, "abort", []) |> ignore
          call(session, "cancel", []) |> ignore
          invoke(persist, []) |> ignore
          put(prop(root, "dataset"), "bound", v("")) |> ignore
          return v(true)
        }
        return v(false)
      }),
    ),
  ])
  return binding
}

///|
fn install_book_outcome(document : V) -> V {
  let mut binding : V = absent
  let bind : V = v(fn() -> V {
    if truthy(optional_method(binding, "changed", [])) {
      ({
        binding = absent
        binding
      })
      |> ignore
    }
    if truthy(v(!truthy(binding))) {
      ({
        binding = bind_book_outcome(document, undef())
        binding
      })
      |> ignore
    }
    undef()
  })
  call(make(global_value("MutationObserver"), [bind]), "observe", [
    prop(document, "documentElement"),
    obj([("childList", v(true)), ("subtree", v(true))]),
  ])
  |> ignore
  invoke(bind, []) |> ignore
  undef()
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
  prefix.val = v("claw-book-")
  gaps.val = sequence([v("information"), v("recognition"), v("decisiveness")])
  field_names.val = sequence(
    spread([
      sequence([v("summary")]),
      sequence([v("observed")]),
      v(
        call(global_value("Array"), "from", [
          call(gaps.val, "flatMap", [
            v(fn(key : V) -> V {
              return sequence([
                combine(key, v("-severity")),
                combine(key, v("-summary")),
              ])
            }),
          ]),
        ]),
      ),
      sequence([v("capability-id")]),
      sequence([v("capability-version")]),
      sequence([v("capability-summary")]),
    ]).cast(),
  )
  pretty.val = v(fn(value : V) -> V {
    return call(global_value("JSON"), "stringify", [value, absent, v(2)])
  })
  in_memory.val = make(global_value("Map"), [])
  obj([
    ("bindBookOutcome", v(bind_book_outcome)),
    ("installBookOutcome", v(install_book_outcome)),
  ])
}
