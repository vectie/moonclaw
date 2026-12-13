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
  wait,
  promise,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let content : Ref[V] = Ref(undef())

///|
let file : Ref[V] = Ref(undef())

///|
let ctx : Ref[V] = Ref(undef())

///|
let record : Ref[V] = Ref(undef())

///|
fn retained(arg_0 : V) -> V {
  promise(() => {
    let status : V = default_value(arg_0, () => v("Failed"))
    let detail : V = @host.checked(() => {
      obj([
        (
          "run",
          obj([
            ("id", prop(invoke(ctx.val, []), "run_id")),
            ("job_id", v("job-original")),
            ("status", status),
          ]),
        ),
        ("artifacts", sequence([invoke(record.val, [])])),
      ])
    })
    let payload : V = obj([
      ("artifact", @host.checked(() => invoke(record.val, []))),
      ("content", sequence([content.val])),
      (
        "revision_source",
        obj([
          ("run_id", prop(invoke(ctx.val, []), "run_id")),
          ("parent_version", v(2)),
          (
            "parent_digest",
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_6"), "sha256"), [
                content.val,
              ])
            }),
          ),
        ]),
      ),
    ])
    return obj([
      ("detail", detail),
      ("payload", payload),
      (
        "source",
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "retainedSnapshot"), [
            payload,
            detail,
            prop(invoke(record.val, []), "id"),
          ])
        }),
      ),
    ])
  })
}

///|
fn selected() -> V {
  promise(() => {
    let session : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
    })
    call(session, "import", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "readLocalFiles"), [
          sequence([
            invoke(file.val, [v("notes.txt")]),
            invoke(file.val, [
              v("second.md"),
              v("# Second source\nUseful comparison\n"),
            ]),
            invoke(file.val, [v("empty.txt"), v("")]),
          ]),
        ])
      }),
    ])
    |> ignore
    @host.checked(() => call(session, "setBudget", [v(4096)])) |> ignore
    @host.checked(() => {
      call(session, "put", [
        v("notes.txt"),
        v(2),
        v(2),
        v("Supports the quantity"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(session, "put", [
        v("second.md"),
        v(1),
        v(2),
        v("Independent comparison"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(session, "put", [v("notes.txt"), v(4), v(4), v("Closing detail")])
    })
    |> ignore
    @host.checked(() => call(session, "move", [v(2), v(-2.0)])) |> ignore
    return session
  })
}

///|
#export_name("base__Node__Object__2")
pub fn node_init(receiver : V, document : V, tag : V) -> V {
  put(receiver, "document", document) |> ignore
  put(receiver, "tagName", tag) |> ignore
  put(receiver, "_value", v("")) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "isConnected", v(true)) |> ignore
  put(receiver, "events", make(global_value("Map"), [])) |> ignore
  put(receiver, "children", sequence([])) |> ignore
  put(receiver, "files", sequence([])) |> ignore
  put(receiver, "attributes", obj([])) |> ignore
  undef()
}

///|
#export_name("set__Node__value__1")
pub fn node_set_value(receiver : V, value : V) -> V {
  put(
    receiver,
    "_value",
    if truthy(
        then_value(v(same(prop(receiver, "tagName"), v("select"))), () => {
          v(
            !truthy(
              call(prop(receiver, "children"), "some", [
                v(fn(node : V) -> V {
                  return v(same(prop(node, "value"), value))
                }),
              ]),
            ),
          )
        }),
      ) {
      v("")
    } else {
      value
    },
  )
  |> ignore
  undef()
}

///|
#export_name("get__Node__value__0")
pub fn node_get_value(receiver : V) -> V {
  return prop(receiver, "_value")
}

///|
#export_name("set__Node__id__1")
pub fn node_set_id(receiver : V, value : V) -> V {
  put(receiver, "_id", value) |> ignore
  call(prop(prop(receiver, "document"), "nodes"), "set", [value, receiver])
  |> ignore
  undef()
}

///|
#export_name("get__Node__id__0")
pub fn node_get_id(receiver : V) -> V {
  return prop(receiver, "_id")
}

///|
#export_name("method__Node__setAttribute__2")
pub fn node_set_attribute(receiver : V, key : V, value : V) -> V {
  put(prop(receiver, "attributes"), string(key), value) |> ignore
  undef()
}

///|
#export_name("method__Node__appendChild__1")
pub fn node_append_child(receiver : V, node : V) -> V {
  call(prop(receiver, "children"), "push", [node]) |> ignore
  undef()
}

///|
#export_name("method__Node__replaceChildren__0")
pub fn node_replace_children(receiver : V) -> V {
  put(receiver, "children", sequence([])) |> ignore
  put(receiver, "value", v("")) |> ignore
  undef()
}

///|
#export_name("method__Node__insertAdjacentElement__2")
pub fn node_insert_adjacent_element(receiver : V, __value : V, node : V) -> V {
  put(receiver, "after", node) |> ignore
  undef()
}

///|
#export_name("method__Node__remove__0")
pub fn node_remove(receiver : V) -> V {
  put(receiver, "isConnected", v(false)) |> ignore
  call(prop(prop(receiver, "document"), "nodes"), "delete", [
    prop(receiver, "id"),
  ])
  |> ignore
  undef()
}

///|
#export_name("method__Node__addEventListener__3")
pub fn node_add_event_listener(
  receiver : V,
  type_value : V,
  fn_value : V,
  input_2 : V,
) -> V {
  let options : V = default_value(input_2, () => obj([]))
  let handlers : V = fallback(
    call(prop(receiver, "events"), "get", [type_value]),
    () => sequence([]),
  )
  call(handlers, "push", [fn_value]) |> ignore
  call(prop(receiver, "events"), "set", [type_value, handlers]) |> ignore
  optional_method(prop(options, "signal"), "addEventListener", [
    v("abort"),
    v(fn() -> V {
      return call(prop(receiver, "events"), "set", [
        type_value,
        call(
          fallback(call(prop(receiver, "events"), "get", [type_value]), () => {
            sequence([])
          }),
          "filter",
          [v(fn(item : V) -> V { return v(!same(item, fn_value)) })],
        ),
      ])
    }),
    obj([("once", v(true))]),
  ])
  |> ignore
  undef()
}

///|
#export_name("method__Node__dispatchEvent__1")
pub fn node_dispatch_event(receiver : V, event : V) -> V {
  for
    fn_value in entries(
      fallback(call(prop(receiver, "events"), "get", [prop(event, "type")]), () => {
        sequence([])
      }),
    ) {
    invoke(fn_value, [event]) |> ignore
  }
  return v(true)
}

///|
#export_name("method__Node__fire__1")
pub fn node_fire(receiver : V, type_value : V) -> V {
  promise(() => {
    for
      fn_value in entries(
        fallback(call(prop(receiver, "events"), "get", [type_value]), () => {
          sequence([])
        }),
      ) {
      wait(() => invoke(fn_value, [])) |> ignore
    }
    undef()
  })
}

///|
fn surface(fixture : V) -> V {
  let document : V = obj([
    ("nodes", make(global_value("Map"), [])),
    (
      "getElementById",
      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
        let id : V = @host.prop(args_list, "0")
        return fallback(call(prop(receiver, "nodes"), "get", [id]), () => absent)
      }),
    ),
    (
      "createElement",
      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
        let tag : V = @host.prop(args_list, "0")
        return make(prop(api_bindings, "Node"), [receiver, tag])
      }),
    ),
  ])
  let add : V = v(fn(id : V) -> V {
    let node : V = call(document, "createElement", [v("div")])
    put(node, "id", id) |> ignore
    return node
  })
  let anchor : V = invoke(add, [v("claw-procedure-panel")])
  let context : V = invoke(add, [v("claw-procedure-context")])
  let composer : V = invoke(add, [v("claw-procedure-composer")])
  put(
    context,
    "textContent",
    call(global_value("JSON"), "stringify", [invoke(ctx.val, [])]),
  )
  |> ignore
  put(composer, "value", v("Compare these sources; do not publish.\n"))
  |> ignore
  let root : V = invoke(
    prop(prop(api_bindings, "dependency_8"), "mountSourceBrief"),
    [document, anchor],
  )
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-sources-"), key)])
  })
  let mut epoch : V = v(0)
  let mut input_events : V = v(0)
  call(composer, "addEventListener", [
    v("input"),
    v(fn() -> V {
      return {
        let prior = input_events
        ({
          input_events = combine(input_events, v(1))
          input_events
        })
        |> ignore
        prior
      }
    }),
  ])
  |> ignore
  let ui : V = accessor(
    obj([
      ("document", document),
      ("context", context),
      ("composer", composer),
      ("root", root),
      ("get", get_value),
      ("saved", sequence([])),
      ("calls", sequence([])),
      ("fixture", fixture),
      (
        "changeAccess",
        v(fn() -> V {
          ({
            let prior = epoch
            ({
              epoch = combine(epoch, v(1))
              epoch
            })
            |> ignore
            prior
          })
          |> ignore
          undef()
        }),
      ),
      (
        "transport",
        v(fn() -> V {
          return obj([
            ("base", v(fn() -> V { return v("http://fixture") })),
            ("epoch", v(fn() -> V { return epoch })),
          ])
        }),
      ),
    ]),
    "inputEvents",
    v(fn() -> V { return input_events }),
  )
  put(
    ui,
    "downloadProject",
    v(fn(raw_value : V) -> V {
      return call(prop(ui, "saved"), "push", [raw_value])
    }),
  )
  |> ignore
  put(
    ui,
    "fetch",
    v(fn(url : V, init_value : V) -> V {
      promise(() => {
        @host.checked(() => {
          call(prop(ui, "calls"), "push", [
            obj([("url", url), ("init", init_value)]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            prop(ui, "fixture"),
            v("local project must not use network"),
          ])
        })
        |> ignore
        return @host.checked(() => {
          obj([
            ("ok", v(true)),
            (
              "json",
              v(fn() -> V {
                promise(() => {
                  return @host.checked(() => {
                    invoke(global_value("structuredClone"), [
                      if truthy(call(url, "includes", [v("/artifacts/")])) {
                        prop(prop(ui, "fixture"), "payload")
                      } else {
                        prop(prop(ui, "fixture"), "detail")
                      },
                    ])
                  })
                })
              }),
            ),
          ])
        })
      })
    }),
  )
  |> ignore
  put(
    ui,
    "binding",
    invoke(prop(prop(api_bindings, "dependency_8"), "bindSourceBrief"), [
      document, ui,
    ]),
  )
  |> ignore
  return ui
}

///|
fn import_u_i(ui : V, arg_1 : V) -> V {
  promise(() => {
    let files : V = default_value(arg_1, () => {
      sequence([
        invoke(file.val, [v("notes.txt")]),
        invoke(file.val, [
          v("second.md"),
          v("# Second source\nUseful comparison\n"),
        ]),
      ])
    })
    @host.checked(() => put(call(ui, "get", [v("files")]), "files", files))
    |> ignore
    wait(() => call(call(ui, "get", [v("files")]), "fire", [v("change")]))
    |> ignore
    undef()
  })
}

///|
fn add_u_i(ui : V, name : V, start : V, end : V, purpose : V) -> V {
  promise(() => {
    @host.checked(() => {
      put(
        call(ui, "get", [v("source")]),
        "value",
        invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
          obj([("name", name)]),
        ]),
      )
    })
    |> ignore
    wait(() => call(call(ui, "get", [v("source")]), "fire", [v("change")]))
    |> ignore
    @host.checked(() => {
      put(
        call(ui, "get", [v("start")]),
        "value",
        invoke(global_value("String"), [start]),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        call(ui, "get", [v("end")]),
        "value",
        invoke(global_value("String"), [end]),
      )
    })
    |> ignore
    @host.checked(() => put(call(ui, "get", [v("purpose")]), "value", purpose))
    |> ignore
    wait(() => call(call(ui, "get", [v("add")]), "fire", [v("click")]))
    |> ignore
    undef()
  })
}

///|
fn open_u_i(ui : V, raw_value : V) -> V {
  promise(() => {
    @host.checked(() => {
      put(
        call(ui, "get", [v("project-file")]),
        "files",
        sequence([invoke(file.val, [v("project.json"), raw_value])]),
      )
    })
    |> ignore
    wait(() => call(call(ui, "get", [v("project-file")]), "fire", [v("change")]))
    |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  if truthy(v(!truthy(prop(global_value("globalThis"), "crypto")))) {
    put(
      global_value("globalThis"),
      "crypto",
      prop(prop(api_bindings, "dependency_2"), "webcrypto"),
    )
    |> ignore
  }
  content.val = v(
    "﻿Research notes\r\nExact fact €😀\r\nOmitted private context\r\nFinal observation",
  )
  file.val = v(fn(name : V, arg_1 : V) -> V {
    let text : V = default_value(arg_1, () => content.val)
    let bytes : V = call(make(global_value("TextEncoder"), []), "encode", [text])
    return obj([
      ("name", name),
      ("size", prop(bytes, "byteLength")),
      (
        "arrayBuffer",
        v(fn() -> V { promise(() => { return prop(bytes, "buffer") }) }),
      ),
    ])
  })
  ctx.val = v(fn() -> V {
    return obj([
      ("session_key", v("thread-A")),
      ("cwd", v("/private/work-folder")),
      ("cwd_override", v("")),
      ("run_id", v("run-original")),
    ])
  })
  record.val = v(fn() -> V {
    return obj([
      ("id", v("retained-report")),
      ("run_id", prop(invoke(ctx.val, []), "run_id")),
      ("job_id", v("job-original")),
      ("version", v(2)),
      ("content_type", v("text/markdown")),
      ("logical_key", sequence([v("report")])),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "portable project round-trips exact BOM/CRLF/Unicode/no-final-newline snapshots, unselected sources, notes, budget and order",
    ),
    v(fn() -> V {
      promise(() => {
        let before : V = wait(() => selected())
        let raw_value : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [before],
          )
        })
        let after : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
            [raw_value],
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(after, "excerpts"), prop(before, "excerpts")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(after, "budget"),
            v(4096),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(after, "sources"), v(0)), "content"),
            content.val,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(after, "sources"), v(2)), "content"),
            v(""),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(after, "sources"), "every", [
              v(fn(item : V) -> V { return prop(item, "restored_from_project") }),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(after, "sources"), "every", [
              prop(global_value("Object"), "isFrozen"),
            ]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [after],
            )
          }),
          raw_value,
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            raw_value,
            make(global_value("RegExp"), [v("Omitted private context"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "describeSourceProject"),
              [after],
            ),
            make(global_value("RegExp"), [
              v("even omitted lines and unselected sources"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              raw_value,
              make(global_value("RegExp"), [
                v(
                  "thread-A|private\\/work-folder|request_text|gateway|token|approval",
                ),
                v(""),
              ]),
            ],
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "unfinished source preparation with no excerpts can be saved, reopened and selected later",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        call(session, "import", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "readLocalFiles"), [
              sequence([invoke(file.val, [v("notes.txt")])]),
            ])
          }),
        ])
        |> ignore
        let reopened : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
            [
              wait(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "exportSourceProject",
                  ),
                  [session],
                )
              }),
            ],
          )
          wait(() => pending_item)
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(reopened, "excerpts"), "length"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(reopened, "put", [
            v("notes.txt"),
            v(2),
            v(2),
            v("Continue later"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            wait(() => call(reopened, "packet", [invoke(ctx.val, [])])),
            "selected_bytes",
          ),
          invoke(prop(prop(api_bindings, "dependency_4"), "byteLength"), [
            v("Exact fact €😀\r\n"),
          ]),
        ])
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [
                make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), []),
              ],
            ),
            make(global_value("RegExp"), [v("one to eight"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "shipped fictional project opens through production controls and resumes into the ordinary task packet",
    ),
    v(fn() -> V {
      promise(() => {
        let raw_value : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/source-project-demo.json"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => open_u_i(ui, raw_value)) |> ignore
        wait(() => {
          call(call(ui, "get", [v("project-restore")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "session"), "excerpts"),
              "length",
            ),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("excerpt")]), "value", v("1"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("excerpt")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Check the stop condition first"),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("update")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("up")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readPacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(packet, "excerpts"), v(0)), "content_utf8"),
            v("Unknown effects require reconciliation.\n"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(packet, "excerpts"), v(0)), "purpose"),
            v("Check the stop condition first"),
          ])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("project-preview-save")]), "fire", [
            v("click"),
          ])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("project-download")]), "fire", [v("click")])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                wait(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "openSourceProject",
                    ),
                    [lookup(prop(ui, "saved"), v(0))],
                  )
                }),
                "excerpts",
              ),
              v(0),
            ),
            "start_line",
          ),
          v(3),
        ])
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "local and retained snapshots with the same name preserve distinct identity and failed/cancelled run state",
    ),
    v(fn() -> V {
      promise(() => {
        for
          state in entries(
            sequence([v("Failed"), v("Cancelled"), v("Succeeded")]),
          ) {
          let fixture : V = wait(() => retained(state))
          let session : V = @host.checked(() => {
            make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
          })
          call(session, "import", [
            sequence(
              spread([
                sequence([prop(fixture, "source")]),
                v(
                  call(global_value("Array"), "from", [
                    wait(() => {
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_4"),
                          "readLocalFiles",
                        ),
                        [
                          sequence([
                            invoke(file.val, [
                              prop(invoke(record.val, []), "id"),
                            ]),
                          ]),
                        ],
                      )
                    }),
                  ]),
                ),
              ]).cast(),
            ),
          ])
          |> ignore
          @host.checked(() => {
            call(session, "put", [
              invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                prop(fixture, "source"),
              ]),
              v(2),
              v(2),
              v("Retained evidence"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(session, "put", [
              prop(invoke(record.val, []), "id"),
              v(4),
              v(4),
              v("Local evidence"),
            ])
          })
          |> ignore
          let project : V = call(global_value("JSON"), "parse", [
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
                [session],
              )
            }),
          ])
          @host.checked(() => {
            put(
              lookup(prop(project, "sources"), v(0)),
              "provenance",
              call(global_value("Object"), "fromEntries", [
                call(
                  call(global_value("Object"), "entries", [
                    prop(lookup(prop(project, "sources"), v(0)), "provenance"),
                  ]),
                  "reverse",
                  [],
                ),
              ]),
            )
          })
          |> ignore
          let reopened : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
              [call(global_value("JSON"), "stringify", [project])],
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(reopened, "sources"), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(reopened, "excerpts"), prop(session, "excerpts")],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(lookup(prop(reopened, "excerpts"), v(0)), "provenance"),
                "original_run_status",
              ),
              state,
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "checkSourceProjectContext",
              ),
              [reopened, invoke(ctx.val, [])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "checkSourceProjectContext",
                    ),
                    [reopened, obj([("run_id", v("other"))])],
                  )
                }),
                make(global_value("RegExp"), [v("another linked run"), v("")]),
              ],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              wait(() => call(reopened, "packet", [invoke(ctx.val, [])])),
              "authority_granted",
            ),
            v(false),
          ])
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "malformed and forged projects reject unknown schemas/fields/claims, invalid bytes/digests and broken source references",
    ),
    v(fn() -> V {
      promise(() => {
        let project : V = call(global_value("JSON"), "parse", [
          {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [wait(() => selected())],
            )
            wait(() => pending_item)
          },
        ])
        let changes : V = @host.checked(() => {
          sequence([
            v(fn(value : V) -> V {
              put(value, "contract_version", v("future")) |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(value, "authority_granted", v(true)) |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(value, "disk_freshness_verified", v(true)) |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(value, "accepted_knowledge", v(true)) |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(value, "token", v("must-not-be-imported")) |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              ({
                let prior = prop(lookup(prop(value, "sources"), v(0)), "bytes")
                put(
                  lookup(prop(value, "sources"), v(0)),
                  "bytes",
                  combine(
                    prop(lookup(prop(value, "sources"), v(0)), "bytes"),
                    v(1),
                  ),
                )
                |> ignore
                prior
              })
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(
                lookup(prop(value, "sources"), v(0)),
                "content_utf8",
                combine(
                  prop(lookup(prop(value, "sources"), v(0)), "content_utf8"),
                  v("changed"),
                ),
              )
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(
                lookup(prop(value, "sources"), v(0)),
                "name",
                @host.combine(
                  @host.v(""),
                  @host.call(@host.global_value("String"), "fromCharCode", [
                    @host.v(55296),
                  ]),
                ),
              )
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(
                lookup(prop(value, "sources"), v(0)),
                "content_utf8",
                @host.combine(
                  @host.v(""),
                  @host.call(@host.global_value("String"), "fromCharCode", [
                    @host.v(55296),
                  ]),
                ),
              )
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(
                lookup(prop(value, "sources"), v(0)),
                "content_utf8",
                v("x\u0000y"),
              )
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(lookup(prop(value, "sources"), v(0)), "sha256", v("wrong"))
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(lookup(prop(value, "sources"), v(0)), "credential", v("no"))
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(
                lookup(prop(value, "excerpts"), v(0)),
                "source_key",
                v("missing"),
              )
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(lookup(prop(value, "excerpts"), v(0)), "purpose", v(""))
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(
                lookup(prop(value, "excerpts"), v(0)),
                "content_utf8",
                v("forged excerpt"),
              )
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(lookup(prop(value, "excerpts"), v(0)), "end_line", v(100))
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(lookup(prop(value, "excerpts"), v(0)), "start_line", v(1.5))
              |> ignore
              undef()
            }),
            v(fn(value : V) -> V {
              put(value, "excerpt_budget_bytes", v(1000)) |> ignore
              undef()
            }),
          ])
        })
        for change in entries(changes) {
          let next : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [project])
          })
          @host.checked(() => invoke(change, [next])) |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
                  [call(global_value("JSON"), "stringify", [next])],
                ),
              ],
            )
          })
          |> ignore
        }
        for
          raw_value in entries(
            sequence([v("{"), v("null"), v("[]"), v("{}"), v("\"string\"")]),
          ) {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
                  [raw_value],
                ),
              ],
            )
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "duplicates, overlap, missing fields and all source/excerpt/serialized-byte limits fail without truncation",
    ),
    v(fn() -> V {
      promise(() => {
        let project : V = call(global_value("JSON"), "parse", [
          {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [wait(() => selected())],
            )
            wait(() => pending_item)
          },
        ])
        for
          change in entries(
            sequence([
              v(fn(value : V) -> V {
                call(prop(value, "sources"), "push", [
                  lookup(prop(value, "sources"), v(0)),
                ])
                |> ignore
                undef()
              }),
              v(fn(value : V) -> V {
                call(prop(value, "excerpts"), "push", [
                  lookup(prop(value, "excerpts"), v(0)),
                ])
                |> ignore
                undef()
              }),
              v(fn(value : V) -> V {
                call(global_value("Reflect"), "deleteProperty", [
                  lookup(prop(value, "sources"), v(0)),
                  v("bytes"),
                ])
                |> ignore
                undef()
              }),
              v(fn(value : V) -> V {
                put(
                  value,
                  "sources",
                  call(invoke(global_value("Array"), [v(9)]), "fill", [
                    lookup(prop(value, "sources"), v(0)),
                  ]),
                )
                |> ignore
                undef()
              }),
              v(fn(value : V) -> V {
                put(
                  value,
                  "excerpts",
                  call(invoke(global_value("Array"), [v(9)]), "fill", [
                    lookup(prop(value, "excerpts"), v(0)),
                  ]),
                )
                |> ignore
                undef()
              }),
            ]),
          ) {
          let next : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [project])
          })
          @host.checked(() => invoke(change, [next])) |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
                  [call(global_value("JSON"), "stringify", [next])],
                ),
              ],
            )
          })
          |> ignore
        }
        let large : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        call(large, "import", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "readLocalFiles"), [
              sequence([
                invoke(file.val, [v("large"), call(v("é"), "repeat", [v(600)])]),
              ]),
            ])
          }),
        ])
        |> ignore
        @host.checked(() => {
          call(large, "put", [
            v("large"),
            v(1),
            v(1),
            v("Too much after lowering"),
          ])
        })
        |> ignore
        @host.checked(() => call(large, "setBudget", [v(1024)])) |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [large],
            ),
            make(global_value("RegExp"), [v("budget"), v("")]),
          ])
        })
        |> ignore
        let huge : V = @host.checked(() => {
          merge([
            obj([]),
            lookup(prop(project, "sources"), v(0)),
            obj([
              (
                "content_utf8",
                call(v("x"), "repeat", [
                  combine(
                    prop(prop(api_bindings, "dependency_4"), "FILE_LIMIT"),
                    v(1),
                  ),
                ]),
              ),
              (
                "bytes",
                combine(
                  prop(prop(api_bindings, "dependency_4"), "FILE_LIMIT"),
                  v(1),
                ),
              ),
            ]),
          ])
        })
        put(
          huge,
          "sha256",
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "sha256"), [
              prop(huge, "content_utf8"),
            ])
          }),
        )
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
              [
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    project,
                    obj([
                      ("sources", sequence([huge])),
                      ("excerpts", sequence([])),
                    ]),
                  ]),
                ]),
              ],
            ),
            make(global_value("RegExp"), [v("256 KiB"), v("")]),
          ])
        })
        |> ignore
        let one : V = @host.checked(() => {
          merge([
            obj([]),
            huge,
            obj([
              (
                "content_utf8",
                call(v("x"), "repeat", [
                  prop(prop(api_bindings, "dependency_4"), "FILE_LIMIT"),
                ]),
              ),
              ("bytes", prop(prop(api_bindings, "dependency_4"), "FILE_LIMIT")),
            ]),
          ])
        })
        put(
          one,
          "sha256",
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "sha256"), [
              prop(one, "content_utf8"),
            ])
          }),
        )
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
              [
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    project,
                    obj([
                      (
                        "sources",
                        call(global_value("Array"), "from", [
                          obj([("length", v(5))]),
                          v(fn(__value : V, i : V) -> V {
                            return merge([
                              obj([]),
                              one,
                              obj([
                                ("name", invoke(global_value("String"), [i])),
                              ]),
                            ])
                          }),
                        ]),
                      ),
                      ("excerpts", sequence([])),
                    ]),
                  ]),
                ]),
              ],
            ),
            make(global_value("RegExp"), [v("1 MiB"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
              [
                call(v(" "), "repeat", [
                  combine(
                    prop(prop(api_bindings, "dependency_7"), "PROJECT_LIMIT"),
                    v(1),
                  ),
                ]),
              ],
            ),
            make(global_value("RegExp"), [v("8 MiB"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "project file reader bounds reads and rejects invalid UTF-8, changed byte counts and malformed JSON",
    ),
    v(fn() -> V {
      promise(() => {
        let mut read : V = v(false)
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "readSourceProjectFile"),
              [
                obj([
                  (
                    "size",
                    combine(
                      prop(prop(api_bindings, "dependency_7"), "PROJECT_LIMIT"),
                      v(1),
                    ),
                  ),
                  (
                    "arrayBuffer",
                    v(fn() -> V {
                      ({
                        read = v(true)
                        read
                      })
                      |> ignore
                      undef()
                    }),
                  ),
                ]),
              ],
            ),
            make(global_value("RegExp"), [v("8 MiB"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            read,
            v(false),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "readSourceProjectFile"),
              [
                obj([
                  ("size", v(1)),
                  (
                    "arrayBuffer",
                    v(fn() -> V {
                      promise(() => {
                        return @host.checked(() => {
                          prop(
                            call(global_value("Uint8Array"), "of", [v(255)]),
                            "buffer",
                          )
                        })
                      })
                    }),
                  ),
                ]),
              ],
            ),
            make(global_value("RegExp"), [v("UTF-8"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "readSourceProjectFile"),
              [
                merge([
                  obj([]),
                  invoke(file.val, [v("project"), v("{}")]),
                  obj([("size", v(1))]),
                ]),
              ],
            ),
            make(global_value("RegExp"), [v("changed"), v("")]),
          ])
        })
        |> ignore
        let raw_value : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [wait(() => selected())],
          )
          wait(() => pending_item)
        }
        let opened : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "readSourceProjectFile"),
            [
              invoke(file.val, [v("project.json"), combine(v("﻿"), raw_value)]),
            ],
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(opened, "session"), "excerpts"), "length"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(opened, "raw"),
            raw_value,
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "export catches stale internal selections and takes an immutable snapshot before hashing",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = wait(() => selected())
        let pending : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [session],
          )
        })
        @host.checked(() => {
          put(
            lookup(prop(session, "excerpts"), v(0)),
            "purpose",
            v("Edited later"),
          )
        })
        |> ignore
        let saved : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
            [wait(() => pending)],
          )
          wait(() => pending_item)
        }
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [
              prop(lookup(prop(saved, "excerpts"), v(0)), "purpose"),
              prop(lookup(prop(session, "excerpts"), v(0)), "purpose"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            lookup(prop(session, "excerpts"), v(0)),
            "content_utf8",
            v("different"),
          )
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [session],
            ),
            make(global_value("RegExp"), [v("no longer matches"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "production file import→curate→save→cold reopen→edit/reorder→preview/apply completes with exact task output",
    ),
    v(fn() -> V {
      promise(() => {
        let first : V = @host.checked(() => surface(undef()))
        wait(() => import_u_i(first, undef())) |> ignore
        @host.checked(() => {
          put(call(first, "get", [v("budget")]), "value", v("4096"))
        })
        |> ignore
        wait(() => add_u_i(first, v("notes.txt"), v(2), v(2), v("Evidence A")))
        |> ignore
        wait(() => add_u_i(first, v("second.md"), v(2), v(2), v("Evidence B")))
        |> ignore
        let first_draft : V = prop(prop(first, "composer"), "value")
        wait(() => {
          call(call(first, "get", [v("project-preview-save")]), "fire", [
            v("click"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(first, "get", [v("project-info")]), "textContent"),
            make(global_value("RegExp"), [v("full|All"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(first, "get", [v("project-text")]), "textContent"),
            make(global_value("RegExp"), [v("Omitted private context"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(call(first, "get", [v("project-download")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(first, "saved"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(first, "composer"), "value"),
            first_draft,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(first, "inputEvents"),
            v(0),
          ])
        })
        |> ignore
        let raw_value : V = lookup(prop(first, "saved"), v(0))
        @host.checked(() => call(prop(first, "binding"), "dispose", []))
        |> ignore
        let reopened : V = @host.checked(() => surface(undef()))
        wait(() => {
          import_u_i(
            reopened,
            sequence([
              invoke(file.val, [v("existing.txt"), v("Keep me unless replaced")]),
            ]),
          )
        })
        |> ignore
        let old : V = @host.checked(() => {
          call(global_value("JSON"), "stringify", [
            prop(prop(reopened, "binding"), "session"),
          ])
        })
        wait(() => open_u_i(reopened, raw_value)) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(global_value("JSON"), "stringify", [
              prop(prop(reopened, "binding"), "session"),
            ]),
            old,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(reopened, "get", [v("project-info")]), "textContent"),
            make(global_value("RegExp"), [
              v("discard the current 1 unsent sources"),
              v(""),
            ]),
          ])
        })
        |> ignore
        wait(() => {
          call(call(reopened, "get", [v("project-restore")]), "fire", [
            v("click"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(reopened, "binding"), "session"), "sources"),
              "length",
            ),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(reopened, "get", [v("budget")]), "value"),
            v("4096"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(reopened, "get", [v("source-info")]), "textContent"),
            make(global_value("RegExp"), [
              v("reopened saved snapshot; freshness unverified"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(reopened, "get", [v("excerpt")]), "value", v("1"))
        })
        |> ignore
        wait(() => {
          call(call(reopened, "get", [v("excerpt")]), "fire", [v("change")])
        })
        |> ignore
        @host.checked(() => {
          put(
            call(reopened, "get", [v("purpose")]),
            "value",
            v("Compare this first"),
          )
        })
        |> ignore
        wait(() => {
          call(call(reopened, "get", [v("update")]), "fire", [v("click")])
        })
        |> ignore
        wait(() => call(call(reopened, "get", [v("up")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(prop(prop(reopened, "binding"), "session"), "excerpts"),
                v(0),
              ),
              "name",
            ),
            v("second.md"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(prop(prop(reopened, "binding"), "session"), "excerpts"),
                v(0),
              ),
              "purpose",
            ),
            v("Compare this first"),
          ])
        })
        |> ignore
        wait(() => {
          call(call(reopened, "get", [v("preview")]), "fire", [v("click")])
        })
        |> ignore
        wait(() => {
          call(call(reopened, "get", [v("apply")]), "fire", [v("click")])
        })
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readPacket"), [
            prop(prop(reopened, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(packet, "excerpts"), v(0)), "content_utf8"),
            v("Useful comparison\n"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(packet, "excerpts"), v(1)), "content_utf8"),
            v("Exact fact €😀\r\n"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "excerpt_budget_bytes"),
            v(4096),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "session_key"),
            prop(invoke(ctx.val, []), "session_key"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "disk_freshness_verified"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              prop(prop(reopened, "composer"), "value"),
              make(global_value("RegExp"), [v("Omitted private context"), v("")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(reopened, "inputEvents"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            combine(
              prop(prop(first, "calls"), "length"),
              prop(prop(reopened, "calls"), "length"),
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(reopened, "binding"), "dispose", []))
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "failed project open is atomic and preserves an already-applied task and current curated sources",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => import_u_i(ui, undef())) |> ignore
        wait(() => add_u_i(ui, v("notes.txt"), v(2), v(2), v("Current choice")))
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let before : V = @host.checked(() => {
          call(global_value("JSON"), "stringify", [
            prop(prop(ui, "binding"), "session"),
          ])
        })
        let draft : V = prop(prop(ui, "composer"), "value")
        let project : V = call(global_value("JSON"), "parse", [
          {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [wait(() => selected())],
            )
            wait(() => pending_item)
          },
        ])
        @host.checked(() => {
          put(lookup(prop(project, "excerpts"), v(2)), "end_line", v(900))
        })
        |> ignore
        wait(() => {
          open_u_i(ui, call(global_value("JSON"), "stringify", [project]))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("project-restore")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(global_value("JSON"), "stringify", [
              prop(prop(ui, "binding"), "session"),
            ]),
            before,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            draft,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputEvents"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("project-restore")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "saved and opened project previews are invalidated by every ordinary editor change and cannot be replayed",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => import_u_i(ui, undef())) |> ignore
        wait(() => add_u_i(ui, v("notes.txt"), v(2), v(2), v("Current choice")))
        |> ignore
        let raw_value : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [prop(prop(ui, "binding"), "session")],
          )
        })
        for
          key in entries(
            sequence([
              v("purpose"),
              v("start"),
              v("end"),
              v("budget"),
              v("query"),
            ]),
          ) {
          wait(() => {
            call(call(ui, "get", [v("project-preview-save")]), "fire", [
              v("click"),
            ])
          })
          |> ignore
          wait(() => call(call(ui, "get", [key]), "fire", [v("input")]))
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("project-download")]), "fire", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(ui, "saved"), "length"),
              v(0),
            ])
          })
          |> ignore
          wait(() => open_u_i(ui, raw_value)) |> ignore
          wait(() => call(call(ui, "get", [key]), "fire", [v("input")]))
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("project-restore")]), "fire", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(
                  prop(prop(prop(ui, "binding"), "session"), "sources"),
                  v(0),
                ),
                "restored_from_project",
              ),
              undef(),
            ])
          })
          |> ignore
        }
        wait(() => {
          call(call(ui, "get", [v("project-preview-save")]), "fire", [
            v("click"),
          ])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("project-download")]), "fire", [v("click")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("project-download")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "saved"), "length"),
            v(1),
          ])
        })
        |> ignore
        wait(() => open_u_i(ui, raw_value)) |> ignore
        wait(() => call(prop(ui, "composer"), "fire", [v("input")])) |> ignore
        wait(() => {
          call(call(ui, "get", [v("project-restore")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(prop(prop(ui, "binding"), "session"), "sources"),
                v(0),
              ),
              "restored_from_project",
            ),
            undef(),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "cancel/new file/close/unmount/dispose/context A→B→A/access changes fence late project reads",
    ),
    v(fn() -> V {
      promise(() => {
        let raw_value : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [wait(() => selected())],
          )
          wait(() => pending_item)
        }
        for
          action in entries(
            sequence([
              v("cancel"),
              v("new-file"),
              v("close"),
              v("unmount"),
              v("dispose"),
              v("context"),
              v("access"),
            ]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          let mut release : V = undef()
          put(
            call(ui, "get", [v("project-file")]),
            "files",
            sequence([
              merge([
                obj([]),
                invoke(file.val, [v("slow.json"), raw_value]),
                obj([
                  (
                    "arrayBuffer",
                    v(fn() -> V {
                      return make(global_value("Promise"), [
                        v(fn(resolve : V) -> V {
                          ({
                            release = v(fn() -> V {
                              promise(() => {
                                return {
                                  let arguments : FixedArray[V] = [
                                    wait(() => {
                                      call(
                                        invoke(file.val, [v("x"), raw_value]),
                                        "arrayBuffer",
                                        [],
                                      )
                                    }),
                                  ]
                                  @host.checked(() => invoke(resolve, arguments))
                                }
                              })
                            })
                            release
                          })
                          |> ignore
                          undef()
                        }),
                      ])
                    }),
                  ),
                ]),
              ]),
            ]),
          )
          |> ignore
          let pending : V = @host.checked(() => {
            call(call(ui, "get", [v("project-file")]), "fire", [v("change")])
          })
          if truthy(v(same(action, v("cancel")))) {
            wait(() => {
              call(call(ui, "get", [v("cancel")]), "fire", [v("click")])
            })
            |> ignore
          }
          if truthy(v(same(action, v("new-file")))) {
            ({
              let pending_item = open_u_i(
                ui,
                {
                  let pending_item = invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "exportSourceProject",
                    ),
                    [wait(() => selected())],
                  )
                  wait(() => pending_item)
                },
              )
              wait(() => pending_item)
            })
            |> ignore
          }
          if truthy(v(same(action, v("close")))) {
            @host.checked(() => put(prop(ui, "root"), "open", v(false)))
            |> ignore
            wait(() => call(prop(ui, "root"), "fire", [v("toggle")])) |> ignore
          }
          if truthy(v(same(action, v("unmount")))) {
            @host.checked(() => put(prop(ui, "root"), "isConnected", v(false)))
            |> ignore
          }
          if truthy(v(same(action, v("dispose")))) {
            @host.checked(() => call(prop(ui, "binding"), "dispose", []))
            |> ignore
          }
          if truthy(v(same(action, v("context")))) {
            @host.checked(() => {
              put(
                prop(ui, "context"),
                "textContent",
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    invoke(ctx.val, []),
                    obj([("session_key", v("B"))]),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
            @host.checked(() => {
              put(
                prop(ui, "context"),
                "textContent",
                call(global_value("JSON"), "stringify", [invoke(ctx.val, [])]),
              )
            })
            |> ignore
            @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
          }
          if truthy(v(same(action, v("access")))) {
            @host.checked(() => call(ui, "changeAccess", [])) |> ignore
            @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
          }
          wait(() => invoke(release, [])) |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(prop(prop(ui, "binding"), "session"), "sources"),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(ui, "composer"), "value"),
              v("Compare these sources; do not publish.\n"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(ui, "get", [v("project-restore")]), "disabled"),
              v(!same(action, v("new-file"))),
            ])
          })
          |> ignore
          @host.checked(() => call(prop(ui, "binding"), "dispose", []))
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "reopening retained sources is offline snapshot curation and preview/apply still reread exact current gateway revision",
    ),
    v(fn() -> V {
      promise(() => {
        let fixture : V = wait(() => retained(undef()))
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        @host.checked(() => {
          call(session, "import", [sequence([prop(fixture, "source")])])
        })
        |> ignore
        @host.checked(() => {
          call(session, "put", [
            invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
              prop(fixture, "source"),
            ]),
            v(2),
            v(2),
            v("Retained fact"),
          ])
        })
        |> ignore
        let ui : V = @host.checked(() => surface(fixture))
        ({
          let pending_item = open_u_i(
            ui,
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
                [session],
              )
            }),
          )
          wait(() => pending_item)
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("project-restore")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "calls"), "length"),
            v(0),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "calls"), "length"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("apply")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(prop(prop(fixture, "payload"), "artifact"), "version", v(3))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputEvents"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("changed"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(prop(prop(fixture, "payload"), "artifact"), "version", v(2))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputEvents"),
            v(1),
          ])
        })
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readPacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(lookup(prop(packet, "excerpts"), v(0)), "provenance"),
              "original_run_status",
            ),
            v("Failed"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(lookup(prop(packet, "excerpts"), v(0)), "provenance"),
              "version",
            ),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(ui, "calls"), "every", [
              v(fn(call_value : V) -> V {
                return then_value(
                  v(
                    same(prop(prop(call_value, "init"), "cache"), v("no-store")),
                  ),
                  () => {
                    v(
                      same(
                        prop(prop(call_value, "init"), "redirect"),
                        v("error"),
                      ),
                    )
                  },
                )
              }),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "saved retained provenance cannot cross linked runs or bypass changed bytes, job, logical key, or terminal status",
    ),
    v(fn() -> V {
      promise(() => {
        let original : V = wait(() => retained(undef()))
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        @host.checked(() => {
          call(session, "import", [sequence([prop(original, "source")])])
        })
        |> ignore
        @host.checked(() => {
          call(session, "put", [
            invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
              prop(original, "source"),
            ]),
            v(2),
            v(2),
            v("Retained fact"),
          ])
        })
        |> ignore
        let raw_value : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [session],
          )
        })
        let different : V = @host.checked(() => surface(undef()))
        @host.checked(() => {
          put(
            prop(different, "context"),
            "textContent",
            call(global_value("JSON"), "stringify", [
              merge([
                obj([]),
                invoke(ctx.val, []),
                obj([("run_id", v("other"))]),
              ]),
            ]),
          )
        })
        |> ignore
        wait(() => open_u_i(different, raw_value)) |> ignore
        wait(() => {
          call(call(different, "get", [v("project-restore")]), "fire", [
            v("click"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(different, "binding"), "session"), "sources"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(different, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("another linked run"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(different, "binding"), "dispose", []))
        |> ignore
        for
          change in entries(
            sequence([
              v(fn(fixture : V) -> V {
                put(
                  prop(fixture, "payload"),
                  "content",
                  sequence([v("changed")]),
                )
                |> ignore
                undef()
              }),
              v(fn(fixture : V) -> V {
                put(
                  prop(prop(fixture, "payload"), "artifact"),
                  "job_id",
                  v("other"),
                )
                |> ignore
                undef()
              }),
              v(fn(fixture : V) -> V {
                put(
                  prop(prop(fixture, "payload"), "artifact"),
                  "logical_key",
                  sequence([v("other")]),
                )
                |> ignore
                undef()
              }),
              v(fn(fixture : V) -> V {
                put(
                  prop(prop(fixture, "detail"), "run"),
                  "status",
                  v("Running"),
                )
                |> ignore
                undef()
              }),
            ]),
          ) {
          let fixture : V = wait(() => retained(undef()))
          let ui : V = @host.checked(() => surface(fixture))
          wait(() => open_u_i(ui, raw_value)) |> ignore
          wait(() => {
            call(call(ui, "get", [v("project-restore")]), "fire", [v("click")])
          })
          |> ignore
          @host.checked(() => invoke(change, [fixture])) |> ignore
          wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
          |> ignore
          wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(ui, "inputEvents"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(prop(prop(ui, "binding"), "session"), "excerpts"),
                "length",
              ),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => call(prop(ui, "binding"), "dispose", []))
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "download uses exact JSON Blob, fixed local filename, explicit click and object URL cleanup",
    ),
    v(fn() -> V {
      promise(() => {
        let raw_value : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [wait(() => selected())],
          )
          wait(() => pending_item)
        }
        let mut blob : V = undef()
        let mut clicked : V = v(0)
        let mut removed : V = v(0)
        let mut cleanup : V = undef()
        let mut revoked : V = undef()
        let link : V = obj([
          (
            "click",
            v(fn() -> V {
              ({
                let prior = clicked
                ({
                  clicked = combine(clicked, v(1))
                  clicked
                })
                |> ignore
                prior
              })
              |> ignore
              undef()
            }),
          ),
          (
            "remove",
            v(fn() -> V {
              ({
                let prior = removed
                ({
                  removed = combine(removed, v(1))
                  removed
                })
                |> ignore
                prior
              })
              |> ignore
              undef()
            }),
          ),
        ])
        let document : V = obj([
          ("createElement", v(fn() -> V { return link })),
          ("body", obj([("appendChild", v(fn() -> V { undef() }))])),
        ])
        let url : V = obj([
          (
            "createObjectURL",
            v(fn(value : V) -> V {
              ({
                blob = value
                blob
              })
              |> ignore
              return v("blob:local-test")
            }),
          ),
          (
            "revokeObjectURL",
            v(fn(value : V) -> V {
              ({
                revoked = value
                revoked
              })
              |> ignore
              undef()
            }),
          ),
        ])
        let timer : V = prop(global_value("globalThis"), "setTimeout")
        @host.checked(() => {
          put(
            global_value("globalThis"),
            "setTimeout",
            v(fn(fn_value : V) -> V {
              ({
                cleanup = fn_value
                cleanup
              })
              |> ignore
              undef()
            }),
          )
        })
        |> ignore
        let attempted = wrap_async(() => {
          @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "downloadSourceProject"),
              [raw_value, document, url],
            )
          })
          |> ignore
          fallthrough
        })
        @host.checked(() => put(global_value("globalThis"), "setTimeout", timer))
        |> ignore
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => return @host.reject(thrown)
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => call(blob, "text", [])),
          raw_value,
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(blob, "type"),
            v("application/json;charset=utf-8"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(link, "download"),
            v("moonclaw-source-project.json"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(link, "href"),
            v("blob:local-test"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            clicked,
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            removed,
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => invoke(cleanup, [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            revoked,
            v("blob:local-test"),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
