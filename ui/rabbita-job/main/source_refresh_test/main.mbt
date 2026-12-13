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
  accessor,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  default_value,
  optional_method,
  type_name,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let file : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let exact : Ref[V] = Ref(undef())

///|
let range : Ref[V] = Ref(undef())

///|
let drop : Ref[V] = Ref(undef())

///|
let context : Ref[V] = Ref(undef())

///|
fn selection(arg_0 : V) -> V {
  promise(() => {
    let text : V = default_value(arg_0, () => {
      v("Header\nKeep this €😀\nChange me\nDrop me\n")
    })
    let session : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
    })
    call(session, "import", [
      sequence([
        wait(() => invoke(source.val, [text])),
        wait(() => invoke(source.val, [v("Other source\n"), v("other.txt")])),
      ]),
    ])
    |> ignore
    @host.checked(() => call(session, "setBudget", [v(4096)])) |> ignore
    @host.checked(() => {
      call(session, "put", [
        v("notes.txt"),
        v(2),
        v(2),
        v("Exact retained note"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(session, "put", [v("other.txt"), v(1), v(1), v("Independent source")])
    })
    |> ignore
    @host.checked(() => {
      call(session, "put", [v("notes.txt"), v(3), v(3), v("Old relevance")])
    })
    |> ignore
    @host.checked(() => {
      call(session, "put", [v("notes.txt"), v(4), v(4), v("No longer needed")])
    })
    |> ignore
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
fn surface(arg_0 : V) -> V {
  let fixture : V = default_value(arg_0, () => absent)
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
  let ctx : V = invoke(add, [v("claw-procedure-context")])
  let composer : V = invoke(add, [v("claw-procedure-composer")])
  put(
    ctx,
    "textContent",
    call(global_value("JSON"), "stringify", [invoke(context.val, [])]),
  )
  |> ignore
  put(
    composer,
    "value",
    v("Explain the revised evidence. Do not run any commands.\n"),
  )
  |> ignore
  let root : V = invoke(
    prop(prop(api_bindings, "dependency_9"), "mountSourceBrief"),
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
      ("ctx", ctx),
      ("composer", composer),
      ("root", root),
      ("get", get_value),
      (
        "r",
        v(fn(key : V) -> V {
          return invoke(get_value, [combine(v("refresh-"), key)])
        }),
      ),
      ("saved", sequence([])),
      ("calls", sequence([])),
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
            fixture,
            v("local refresh must not use network"),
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
                        prop(fixture, "payload")
                      } else {
                        prop(fixture, "detail")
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
    invoke(prop(prop(api_bindings, "dependency_9"), "bindSourceBrief"), [
      document, ui,
    ]),
  )
  |> ignore
  return ui
}

///|
fn open_u_i(ui : V, session : V) -> V {
  promise(() => {
    put(
      call(ui, "get", [v("project-file")]),
      "files",
      sequence([
        invoke(file.val, [
          v("project.json"),
          if truthy(v(same(v(type_name(session)), v("string")))) {
            session
          } else {
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
                [session],
              )
            })
          },
        ]),
      ]),
    )
    |> ignore
    wait(() => call(call(ui, "get", [v("project-file")]), "fire", [v("change")]))
    |> ignore
    wait(() => {
      call(call(ui, "get", [v("project-restore")]), "fire", [v("click")])
    })
    |> ignore
    undef()
  })
}

///|
fn refresh_u_i(ui : V, text : V, arg_2 : V) -> V {
  promise(() => {
    let name : V = default_value(arg_2, () => v("notes.txt"))
    @host.checked(() => {
      put(
        call(ui, "r", [v("file")]),
        "files",
        sequence([invoke(file.val, [name, text])]),
      )
    })
    |> ignore
    wait(() => call(call(ui, "r", [v("file")]), "fire", [v("change")]))
    |> ignore
    undef()
  })
}

///|
fn choose_u_i(ui : V, index : V, decision : V) -> V {
  promise(() => {
    @host.checked(() => {
      put(
        call(ui, "r", [v("excerpt")]),
        "value",
        invoke(global_value("String"), [index]),
      )
    })
    |> ignore
    wait(() => call(call(ui, "r", [v("excerpt")]), "fire", [v("change")]))
    |> ignore
    if truthy(v(same(prop(decision, "mode"), v("exact")))) {
      @host.checked(() => {
        put(
          call(ui, "r", [v("candidate")]),
          "value",
          invoke(global_value("String"), [prop(decision, "candidate")]),
        )
      })
      |> ignore
      wait(() => call(call(ui, "r", [v("candidate")]), "fire", [v("change")]))
      |> ignore
    }
    if truthy(v(same(prop(decision, "mode"), v("range")))) {
      @host.checked(() => {
        put(
          call(ui, "r", [v("start")]),
          "value",
          invoke(global_value("String"), [prop(decision, "start_line")]),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          call(ui, "r", [v("end")]),
          "value",
          invoke(global_value("String"), [prop(decision, "end_line")]),
        )
      })
      |> ignore
      @host.checked(() => {
        put(call(ui, "r", [v("purpose")]), "value", prop(decision, "purpose"))
      })
      |> ignore
      wait(() => call(call(ui, "r", [v("purpose")]), "fire", [v("input")]))
      |> ignore
    }
    wait(() => {
      call(call(ui, "r", [prop(decision, "mode")]), "fire", [v("click")])
    })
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
      prop(prop(api_bindings, "dependency_3"), "webcrypto"),
    )
    |> ignore
  }
  file.val = v(fn(name : V, text : V) -> V {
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
  source.val = v(fn(text : V, arg_1 : V) -> V {
    promise(() => {
      let name : V = default_value(arg_1, () => v("notes.txt"))
      return lookup(
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readLocalFiles"), [
            sequence([invoke(file.val, [name, text])]),
          ])
        }),
        v(0),
      )
    })
  })
  exact.val = v(fn(arg_0 : V) -> V {
    let candidate : V = default_value(arg_0, () => v(0))
    return obj([("mode", v("exact")), ("candidate", candidate)])
  })
  range.val = v(fn(start_line : V, end_line : V, arg_2 : V) -> V {
    let purpose : V = default_value(arg_2, () => v("Updated relevance"))
    return obj([
      ("mode", v("range")),
      ("start_line", start_line),
      ("end_line", end_line),
      ("purpose", purpose),
    ])
  })
  drop.val = v(fn() -> V { return obj([("mode", v("drop"))]) })
  context.val = v(fn() -> V {
    return obj([
      ("session_key", v("refresh-thread")),
      ("cwd", v("/work")),
      ("cwd_override", v("")),
      ("run_id", v("run-1")),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "refresh maps exact shifted passages, revises changed excerpts, drops obsolete ones and retains interleaved order and notes",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = wait(() => selection(undef()))
        let before : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [session],
          )
        })
        let plan : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
            [
              session,
              invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                lookup(prop(session, "sources"), v(0)),
              ]),
              wait(() => {
                invoke(source.val, [
                  v("New heading\nHeader\nKeep this €😀\nChanged finding\n"),
                ])
              }),
            ],
          )
          wait(() => pending_item)
        }
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(plan, "rows"), "map", [
                v(fn(row : V) -> V { return prop(row, "candidates") }),
              ]),
              sequence([
                sequence([obj([("start_line", v(3)), ("end_line", v(3))])]),
                sequence([]),
                sequence([]),
              ]),
            ],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [session],
            )
          }),
          before,
        ])
        |> ignore
        let preview : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_8"), "previewSourceRefresh"),
            [
              plan,
              sequence([
                invoke(exact.val, []),
                invoke(range.val, [v(4), v(4)]),
                invoke(drop.val, []),
              ]),
            ],
          )
        })
        let next : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_8"), "acceptSourceRefresh"),
            [session, preview],
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(next, "excerpts"), "map", [
                v(fn(item : V) -> V {
                  return sequence([
                    prop(item, "name"),
                    prop(item, "start_line"),
                    prop(item, "purpose"),
                  ])
                }),
              ]),
              sequence([
                sequence([v("notes.txt"), v(3), v("Exact retained note")]),
                sequence([v("other.txt"), v(1), v("Independent source")]),
                sequence([v("notes.txt"), v(4), v("Updated relevance")]),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(next, "excerpts"), v(0)), "content_utf8"),
            prop(lookup(prop(session, "excerpts"), v(0)), "content_utf8"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [
              prop(lookup(prop(next, "excerpts"), v(0)), "source_sha256"),
              prop(lookup(prop(session, "excerpts"), v(0)), "source_sha256"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(next, "budget"),
            v(4096),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(next, "sources"), v(0)), "restored_from_project"),
            undef(),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [session],
            )
          }),
          before,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "openSourceProject"),
                [prop(preview, "raw")],
              )
            }),
            "excerpts",
          ),
          prop(next, "excerpts"),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "repeated passages require explicit selection, even when one candidate occupies the old offset",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        call(session, "import", [
          sequence([wait(() => invoke(source.val, [v("Keep\n")]))]),
        ])
        |> ignore
        @host.checked(() => {
          call(session, "put", [
            v("notes.txt"),
            v(1),
            v(1),
            v("Context matters"),
          ])
        })
        |> ignore
        let plan : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
            [
              session,
              invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                lookup(prop(session, "sources"), v(0)),
              ]),
              wait(() => invoke(source.val, [v("Keep\nBetween\nKeep\n")])),
            ],
          )
          wait(() => pending_item)
        }
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(plan, "rows"), v(0)), "candidates"),
              sequence([
                obj([("start_line", v(1)), ("end_line", v(1))]),
                obj([("start_line", v(3)), ("end_line", v(3))]),
              ]),
            ],
          )
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_8"), "previewSourceRefresh"),
              [plan, sequence([absent])],
            ),
            make(global_value("RegExp"), [v("every old excerpt"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_8"), "previewSourceRefresh"),
              [plan, sequence([invoke(exact.val, [v(2)])])],
            ),
            make(global_value("RegExp"), [v("candidate"), v("")]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                prop(
                  wait(() => {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "previewSourceRefresh",
                      ),
                      [plan, sequence([invoke(exact.val, [v(1)])])],
                    )
                  }),
                  "next",
                ),
                "excerpts",
              ),
              v(0),
            ),
            "start_line",
          ),
          v(3),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "exact matching preserves BOM, Unicode, CRLF, bare CR, whitespace and final newline distinctions",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        let text : V = v("﻿First\r\n€😀\r\nBare\rCR\nFinal")
        call(session, "import", [
          sequence([wait(() => invoke(source.val, [text]))]),
        ])
        |> ignore
        @host.checked(() => {
          call(session, "put", [v("notes.txt"), v(1), v(2), v("Exact bytes")])
        })
        |> ignore
        @host.checked(() => {
          call(session, "put", [
            v("notes.txt"),
            v(4),
            v(4),
            v("No final newline"),
          ])
        })
        |> ignore
        let plan : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
            [
              session,
              invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                lookup(prop(session, "sources"), v(0)),
              ]),
              wait(() => invoke(source.val, [combine(v("Heading\n"), text)])),
            ],
          )
          wait(() => pending_item)
        }
        let next : V = prop(
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_8"), "previewSourceRefresh"),
              [plan, sequence([invoke(exact.val, []), invoke(exact.val, [])])],
            )
          }),
          "next",
        )
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(next, "excerpts"), v(0)), "content_utf8"),
            v("﻿First\r\n€😀\r\n"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(next, "excerpts"), v(1)), "content_utf8"),
            v("Final"),
          ])
        })
        |> ignore
        let changed : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
            [
              session,
              invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                lookup(prop(session, "sources"), v(0)),
              ]),
              wait(() => {
                invoke(source.val, [
                  combine(
                    call(text, "replaceAll", [v("\r\n"), v("\n")]),
                    v("\n"),
                  ),
                ])
              }),
            ],
          )
          wait(() => pending_item)
        }
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(changed, "rows"), "map", [
                v(fn(row : V) -> V { return prop(row, "candidates") }),
              ]),
              sequence([sequence([]), sequence([])]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            invoke(
              prop(prop(api_bindings, "dependency_8"), "quoteSourceLines"),
              [text],
            ),
            make(global_value("RegExp"), [v("\\\\r\\\\n"), v("")]),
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
      "unresolved, invalid, overlapping and over-budget decisions reject atomically",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = wait(() => selection(undef()))
        let saved : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [session],
          )
        })
        let plan : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
            [
              session,
              invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                lookup(prop(session, "sources"), v(0)),
              ]),
              wait(() => {
                invoke(source.val, [
                  combine(
                    combine(
                      v("Keep this €😀\nChanged\n"),
                      call(v("X"), "repeat", [v(5000)]),
                    ),
                    v("\n"),
                  ),
                ])
              }),
            ],
          )
          wait(() => pending_item)
        }
        for
          decisions in entries(
            sequence([
              sequence([]),
              sequence([invoke(exact.val, [])]),
              sequence([invoke(exact.val, []), absent, invoke(drop.val, [])]),
              sequence([
                invoke(exact.val, [v(-1.0)]),
                invoke(drop.val, []),
                invoke(drop.val, []),
              ]),
              sequence([
                invoke(exact.val, [v(0.5)]),
                invoke(drop.val, []),
                invoke(drop.val, []),
              ]),
              sequence([
                obj([("mode", v("guess"))]),
                invoke(drop.val, []),
                invoke(drop.val, []),
              ]),
              sequence([
                invoke(range.val, [v(0), v(1)]),
                invoke(drop.val, []),
                invoke(drop.val, []),
              ]),
              sequence([
                invoke(range.val, [v(2), v(1)]),
                invoke(drop.val, []),
                invoke(drop.val, []),
              ]),
              sequence([
                invoke(range.val, [v(1), v(10)]),
                invoke(drop.val, []),
                invoke(drop.val, []),
              ]),
              sequence([
                invoke(range.val, [v(1.5), v(2)]),
                invoke(drop.val, []),
                invoke(drop.val, []),
              ]),
              sequence([
                invoke(range.val, [v(1), v(1), v("")]),
                invoke(drop.val, []),
                invoke(drop.val, []),
              ]),
              sequence([
                invoke(exact.val, []),
                invoke(range.val, [v(1), v(2)]),
                invoke(drop.val, []),
              ]),
              sequence([
                invoke(range.val, [v(3), v(3)]),
                invoke(drop.val, []),
                invoke(drop.val, []),
              ]),
            ]),
          ) {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "previewSourceRefresh",
                  ),
                  [plan, decisions],
                ),
              ],
            )
          })
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [session],
            )
          }),
          saved,
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "refresh supports no excerpts, identical bytes and empty replacement only when selected excerpts are dropped",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        call(session, "import", [
          sequence([wait(() => invoke(source.val, [v("x\n")]))]),
        ])
        |> ignore
        let mut plan : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
            [
              session,
              invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                lookup(prop(session, "sources"), v(0)),
              ]),
              wait(() => invoke(source.val, [v("")])),
            ],
          )
          wait(() => pending_item)
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                prop(
                  wait(() => {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "previewSourceRefresh",
                      ),
                      [plan, sequence([])],
                    )
                  }),
                  "next",
                ),
                "sources",
              ),
              v(0),
            ),
            "content",
          ),
          v(""),
        ])
        |> ignore
        @host.checked(() => {
          call(session, "put", [v("notes.txt"), v(1), v(1), v("Keep")])
        })
        |> ignore
        ({
          plan = {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
              [
                session,
                invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                  lookup(prop(session, "sources"), v(0)),
                ]),
                wait(() => invoke(source.val, [v("x\n")])),
              ],
            )
            wait(() => pending_item)
          }
          plan
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                prop(
                  wait(() => {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "previewSourceRefresh",
                      ),
                      [plan, sequence([invoke(exact.val, [])])],
                    )
                  }),
                  "next",
                ),
                "excerpts",
              ),
              v(0),
            ),
            "content_utf8",
          ),
          v("x\n"),
        ])
        |> ignore
        ({
          plan = {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
              [
                session,
                invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                  lookup(prop(session, "sources"), v(0)),
                ]),
                wait(() => invoke(source.val, [v("")])),
              ],
            )
            wait(() => pending_item)
          }
          plan
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_8"), "previewSourceRefresh"),
              [plan, sequence([invoke(range.val, [v(1), v(1)])])],
            ),
            make(global_value("RegExp"), [v("empty"), v("")]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              prop(
                wait(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "previewSourceRefresh",
                    ),
                    [plan, sequence([invoke(drop.val, [])])],
                  )
                }),
                "next",
              ),
              "excerpts",
            ),
            "length",
          ),
          v(0),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "refresh refuses renamed, retained, corrupted and oversized snapshots and bounds total source bytes",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        call(session, "import", [
          sequence([wait(() => invoke(source.val, [v("x\n")]))]),
        ])
        |> ignore
        let key : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
            lookup(prop(session, "sources"), v(0)),
          ])
        })
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "rejects",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
                [
                  session,
                  key,
                  wait(() => invoke(source.val, [v("y"), v("renamed.txt")])),
                ],
              ),
              make(global_value("RegExp"), [v("same name"), v("")]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "rejects",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
                [
                  session,
                  v("missing"),
                  wait(() => invoke(source.val, [v("y")])),
                ],
              ),
              make(global_value("RegExp"), [v("Select a local source"), v("")]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "rejects",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
                [
                  session,
                  key,
                  merge([
                    obj([]),
                    wait(() => invoke(source.val, [v("y")])),
                    obj([("bytes", v(9))]),
                  ]),
                ],
              ),
              make(global_value("RegExp"), [v("byte count"), v("")]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "rejects",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
                [
                  session,
                  key,
                  merge([
                    obj([]),
                    wait(() => invoke(source.val, [v("y")])),
                    obj([("sha256", v("wrong"))]),
                  ]),
                ],
              ),
              make(global_value("RegExp"), [v("fingerprint"), v("")]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "rejects",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
                [
                  session,
                  key,
                  merge([
                    obj([]),
                    wait(() => invoke(source.val, [v("y")])),
                    obj([("content", v("\u0000"))]),
                  ]),
                ],
              ),
              make(global_value("RegExp"), [v("NUL"), v("")]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        for i = v(0); truthy(v(number(i) < 4.0)); i = v(number(i) + 1.0) {
          call(session, "import", [
            sequence([
              wait(() => {
                invoke(source.val, [
                  call(v("a"), "repeat", [v(262143)]),
                  combine(v("large"), i),
                ])
              }),
            ]),
          ])
          |> ignore
        }
        let plan : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
            [
              session,
              key,
              wait(() => {
                invoke(source.val, [call(v("a"), "repeat", [v(262144)])])
              }),
            ],
          )
          wait(() => pending_item)
        }
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_8"), "previewSourceRefresh"),
              [plan, sequence([])],
            ),
            make(global_value("RegExp"), [v("1 MiB"), v("")]),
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
      "bounded matcher exposes all repeated candidates and overlapping exact pattern occurrences",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        call(session, "import", [
          sequence([wait(() => invoke(source.val, [v("A\nA\n")]))]),
        ])
        |> ignore
        @host.checked(() => {
          call(session, "put", [v("notes.txt"), v(1), v(2), v("Repeated lines")])
        })
        |> ignore
        let plan : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
            [
              session,
              invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                lookup(prop(session, "sources"), v(0)),
              ]),
              wait(() => {
                invoke(source.val, [call(v("A\n"), "repeat", [v(2000)])])
              }),
            ],
          )
          wait(() => pending_item)
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(lookup(prop(plan, "rows"), v(0)), "candidates"), "length"),
            v(1999),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(lookup(prop(plan, "rows"), v(0)), "candidates"), "at", [
                v(-1.0),
              ]),
              obj([("start_line", v(1999)), ("end_line", v(2000))]),
            ],
          )
        })
        |> ignore
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "rejects",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
                [
                  session,
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "sourceKey"),
                    [lookup(prop(session, "sources"), v(0))],
                  ),
                  wait(() => {
                    invoke(source.val, [call(v("A\n"), "repeat", [v(2001)])])
                  }),
                ],
              ),
              make(global_value("RegExp"), [v("2000 lines"), v("")]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        call(session, "import", [
          sequence([
            wait(() => invoke(source.val, [call(v("A\n"), "repeat", [v(2001)])])),
          ]),
        ])
        |> ignore
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "rejects",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
                [
                  session,
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "sourceKey"),
                    [lookup(prop(session, "sources"), v(0))],
                  ),
                  wait(() => invoke(source.val, [v("A\n")])),
                ],
              ),
              make(global_value("RegExp"), [v("2000 lines"), v("")]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "accept refuses changed working sets and changed prepared results without overwriting either",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = wait(() => selection(undef()))
        let plan : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
            [
              session,
              invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
                lookup(prop(session, "sources"), v(0)),
              ]),
              wait(() => {
                invoke(source.val, [
                  v("Header\nKeep this €😀\nChange me\nDrop me\n"),
                ])
              }),
            ],
          )
          wait(() => pending_item)
        }
        let preview : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_8"), "previewSourceRefresh"),
            [
              plan,
              sequence([
                invoke(exact.val, []),
                invoke(exact.val, []),
                invoke(exact.val, []),
              ]),
            ],
          )
        })
        @host.checked(() => call(session, "move", [v(0), v(1)])) |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_8"), "acceptSourceRefresh"),
              [session, preview],
            ),
            make(global_value("RegExp"), [v("working set changed"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => call(session, "move", [v(1), v(-1.0)])) |> ignore
        @host.checked(() => {
          call(prop(preview, "next"), "put", [
            v("notes.txt"),
            v(2),
            v(2),
            v("Edited after preview"),
            v(0),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_8"), "acceptSourceRefresh"),
              [session, preview],
            ),
            make(global_value("RegExp"), [v("preview changed"), v("")]),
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
      "production cold-reopen→refresh→review→replace→task preview/apply→save/reopen→refresh again journey",
    ),
    v(fn() -> V {
      promise(() => {
        let first : V = @host.checked(() => surface(undef()))
        ({
          let pending_item = open_u_i(first, wait(() => selection(undef())))
          wait(() => pending_item)
        })
        |> ignore
        wait(() => {
          call(call(first, "get", [v("preview")]), "fire", [v("click")])
        })
        |> ignore
        wait(() => call(call(first, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let applied : V = prop(prop(first, "composer"), "value")
        let old : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [prop(prop(first, "binding"), "session")],
          )
        })
        wait(() => {
          call(call(first, "get", [v("project-preview-save")]), "fire", [
            v("click"),
          ])
        })
        |> ignore
        wait(() => {
          call(call(first, "get", [v("project-download")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => call(prop(first, "binding"), "dispose", []))
        |> ignore
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => open_u_i(ui, lookup(prop(first, "saved"), v(0)))) |> ignore
        @host.checked(() => put(prop(ui, "composer"), "value", applied))
        |> ignore
        wait(() => {
          refresh_u_i(
            ui,
            v("New heading\nHeader\nKeep this €😀\nChanged finding\n"),
            undef(),
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [prop(prop(ui, "binding"), "session")],
            )
          }),
          old,
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "r", [v("candidate")]), "value"),
            v(""),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "r", [v("lines")]), "textContent"),
            make(global_value("RegExp"), [
              v("4: \"Changed finding\\\\n\""),
              v(""),
            ]),
          ])
        })
        |> ignore
        wait(() => choose_u_i(ui, v(0), invoke(exact.val, []))) |> ignore
        wait(() => {
          choose_u_i(
            ui,
            v(1),
            invoke(range.val, [v(4), v(4), v("Inspect revised finding")]),
          )
        })
        |> ignore
        wait(() => choose_u_i(ui, v(2), invoke(drop.val, []))) |> ignore
        wait(() => call(call(ui, "r", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "r", [v("apply")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "r", [v("preview-text")]), "textContent"),
            make(global_value("RegExp"), [v("Inspect revised finding"), v("")]),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "r", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            applied,
          ])
        })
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
            v(3),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "r", [v("apply")]), "fire", [v("click")]))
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
            v(3),
          ])
        })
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
            prop(lookup(prop(packet, "excerpts"), v(0)), "start_line"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(packet, "excerpts"), v(2)), "content_utf8"),
            v("Changed finding\n"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "authority_granted"),
            v(false),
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
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        let next : V = @host.checked(() => surface(undef()))
        wait(() => open_u_i(next, lookup(prop(ui, "saved"), v(0)))) |> ignore
        wait(() => {
          refresh_u_i(
            next,
            v(
              "Another heading\nNew heading\nHeader\nKeep this €😀\nChanged again\n",
            ),
            undef(),
          )
        })
        |> ignore
        wait(() => choose_u_i(next, v(0), invoke(exact.val, []))) |> ignore
        wait(() => {
          choose_u_i(
            next,
            v(1),
            invoke(range.val, [v(5), v(5), v("Second refresh")]),
          )
        })
        |> ignore
        wait(() => call(call(next, "r", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(next, "r", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                prop(prop(prop(next, "binding"), "session"), "excerpts"),
                "map",
                [v(fn(item : V) -> V { return prop(item, "start_line") })],
              ),
              sequence([v(4), v(1), v(5)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(prop(prop(next, "binding"), "session"), "excerpts"),
                v(0),
              ),
              "purpose",
            ),
            v("Exact retained note"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            combine(
              combine(
                prop(prop(ui, "calls"), "length"),
                prop(prop(first, "calls"), "length"),
              ),
              prop(prop(next, "calls"), "length"),
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(next, "binding"), "dispose", []))
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "UI requires every choice, invalidates edited previews, permits changing decisions and preserves old state on invalid ranges",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        ({
          let pending_item = open_u_i(ui, wait(() => selection(undef())))
          wait(() => pending_item)
        })
        |> ignore
        let old : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
            [prop(prop(ui, "binding"), "session")],
          )
        })
        wait(() => refresh_u_i(ui, v("Keep this €😀\nChanged\n"), undef()))
        |> ignore
        wait(() => call(call(ui, "r", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "r", [v("apply")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "r", [v("exact")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("Choose an exact"), v("")]),
          ])
        })
        |> ignore
        wait(() => choose_u_i(ui, v(0), invoke(exact.val, []))) |> ignore
        wait(() => choose_u_i(ui, v(1), invoke(range.val, [v(2), v(2)])))
        |> ignore
        wait(() => choose_u_i(ui, v(2), invoke(drop.val, []))) |> ignore
        wait(() => call(call(ui, "r", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "r", [v("purpose")]), "fire", [v("input")]))
        |> ignore
        wait(() => call(call(ui, "r", [v("apply")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [prop(prop(ui, "binding"), "session")],
            )
          }),
          old,
        ])
        |> ignore
        wait(() => choose_u_i(ui, v(1), invoke(range.val, [v(1), v(2)])))
        |> ignore
        wait(() => call(call(ui, "r", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("overlaps"), v("")]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [prop(prop(ui, "binding"), "session")],
            )
          }),
          old,
        ])
        |> ignore
        wait(() => choose_u_i(ui, v(1), invoke(range.val, [v(2), v(2)])))
        |> ignore
        wait(() => call(call(ui, "r", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "r", [v("apply")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "notEqual", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [prop(prop(ui, "binding"), "session")],
            )
          }),
          old,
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
      "UI source selection, edits, cancellation, close and save/reopen actions discard staged refresh previews",
    ),
    v(fn() -> V {
      promise(() => {
        for
          action in entries(
            sequence([
              v("source"),
              v("purpose"),
              v("budget"),
              v("query"),
              v("composer"),
              v("cancel"),
              v("close"),
              v("refresh-close"),
              v("save"),
              v("project"),
              v("remove-source"),
            ]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          let original : V = wait(() => selection(undef()))
          wait(() => open_u_i(ui, original)) |> ignore
          wait(() => {
            refresh_u_i(
              ui,
              v("Keep this €😀\nChange me\nDrop me\n"),
              undef(),
            )
          })
          |> ignore
          wait(() => choose_u_i(ui, v(0), invoke(exact.val, []))) |> ignore
          wait(() => choose_u_i(ui, v(1), invoke(exact.val, []))) |> ignore
          wait(() => choose_u_i(ui, v(2), invoke(exact.val, []))) |> ignore
          wait(() => call(call(ui, "r", [v("preview")]), "fire", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(ui, "r", [v("apply")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          if truthy(v(same(action, v("source")))) {
            wait(() => {
              call(call(ui, "get", [v("source")]), "fire", [v("change")])
            })
            |> ignore
          }
          if truthy(
              @host.checked(() => {
                call(
                  sequence([v("purpose"), v("budget"), v("query")]),
                  "includes",
                  [action],
                )
              }),
            ) {
            wait(() => call(call(ui, "get", [action]), "fire", [v("input")]))
            |> ignore
          }
          if truthy(v(same(action, v("composer")))) {
            wait(() => call(prop(ui, "composer"), "fire", [v("input")]))
            |> ignore
          }
          if truthy(v(same(action, v("cancel")))) {
            wait(() => {
              call(call(ui, "get", [v("cancel")]), "fire", [v("click")])
            })
            |> ignore
          }
          if truthy(v(same(action, v("close")))) {
            @host.checked(() => put(prop(ui, "root"), "open", v(false)))
            |> ignore
            wait(() => call(prop(ui, "root"), "fire", [v("toggle")])) |> ignore
          }
          if truthy(v(same(action, v("refresh-close")))) {
            @host.checked(() => {
              put(call(ui, "r", [v("panel")]), "open", v(false))
            })
            |> ignore
            wait(() => call(call(ui, "r", [v("panel")]), "fire", [v("toggle")]))
            |> ignore
          }
          if truthy(v(same(action, v("save")))) {
            wait(() => {
              call(call(ui, "get", [v("project-preview-save")]), "fire", [
                v("click"),
              ])
            })
            |> ignore
          }
          if truthy(v(same(action, v("project")))) {
            wait(() => open_u_i(ui, original)) |> ignore
          }
          if truthy(v(same(action, v("remove-source")))) {
            wait(() => {
              call(call(ui, "get", [v("remove-source")]), "fire", [v("click")])
            })
            |> ignore
          }
          let current_value : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [prop(prop(ui, "binding"), "session")],
            )
          })
          wait(() => call(call(ui, "r", [v("apply")]), "fire", [v("click")]))
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
                [prop(prop(ui, "binding"), "session")],
              )
            }),
            current_value,
          ])
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(ui, "r", [v("apply")]), "disabled"),
              v(true),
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
      "late revised-file reads cannot replace new picks, edits, closed panels, disposed views or changed context/access",
    ),
    v(fn() -> V {
      promise(() => {
        for
          action in entries(
            sequence([
              v("cancel"),
              v("new-file"),
              v("edit"),
              v("close"),
              v("refresh-close"),
              v("unmount"),
              v("dispose"),
              v("context"),
              v("access"),
            ]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          ({
            let pending_item = open_u_i(ui, wait(() => selection(undef())))
            wait(() => pending_item)
          })
          |> ignore
          let old : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
              [prop(prop(ui, "binding"), "session")],
            )
          })
          let mut release : V = undef()
          let slow : V = @host.checked(() => {
            invoke(file.val, [
              v("notes.txt"),
              v("Slow\nKeep this €😀\nChange me\nDrop me\n"),
            ])
          })
          put(
            call(ui, "r", [v("file")]),
            "files",
            sequence([
              merge([
                obj([]),
                slow,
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
                                    wait(() => call(slow, "arrayBuffer", [])),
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
            call(call(ui, "r", [v("file")]), "fire", [v("change")])
          })
          if truthy(v(same(action, v("cancel")))) {
            wait(() => {
              call(call(ui, "get", [v("cancel")]), "fire", [v("click")])
            })
            |> ignore
          }
          if truthy(v(same(action, v("new-file")))) {
            wait(() => {
              refresh_u_i(
                ui,
                v("Newer\nKeep this €😀\nChange me\nDrop me\n"),
                undef(),
              )
            })
            |> ignore
          }
          if truthy(v(same(action, v("edit")))) {
            wait(() => {
              call(call(ui, "get", [v("purpose")]), "fire", [v("input")])
            })
            |> ignore
          }
          if truthy(v(same(action, v("close")))) {
            @host.checked(() => put(prop(ui, "root"), "open", v(false)))
            |> ignore
            wait(() => call(prop(ui, "root"), "fire", [v("toggle")])) |> ignore
          }
          if truthy(v(same(action, v("refresh-close")))) {
            @host.checked(() => {
              put(call(ui, "r", [v("panel")]), "open", v(false))
            })
            |> ignore
            wait(() => call(call(ui, "r", [v("panel")]), "fire", [v("toggle")]))
            |> ignore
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
                prop(ui, "ctx"),
                "textContent",
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    invoke(context.val, []),
                    obj([("session_key", v("other"))]),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
            @host.checked(() => {
              put(
                prop(ui, "ctx"),
                "textContent",
                call(global_value("JSON"), "stringify", [
                  invoke(context.val, []),
                ]),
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
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(call(ui, "r", [v("lines")]), "textContent"),
                make(global_value("RegExp"), [v("Slow"), v("")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(ui, "r", [v("apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          if truthy(v(same(action, v("new-file")))) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "r", [v("lines")]), "textContent"),
                  make(global_value("RegExp"), [v("Newer"), v("")]),
                ],
              )
            })
            |> ignore
          }
          if truthy(
              @host.checked(() => {
                call(sequence([v("context"), v("access")]), "includes", [action])
              }),
            ) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(prop(prop(ui, "binding"), "session"), "sources"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
          } else {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              wait(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "exportSourceProject",
                  ),
                  [prop(prop(ui, "binding"), "session")],
                )
              }),
              old,
            ])
            |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(ui, "inputEvents"),
              v(0),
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
      "refresh leaves same-name retained provenance untouched and ordinary task preview still checks its gateway revision",
    ),
    v(fn() -> V {
      promise(() => {
        let text : V = v("Exact retained\n")
        let artifact : V = obj([
          ("id", v("notes.txt")),
          ("run_id", v("run-1")),
          ("job_id", v("job-1")),
          ("version", v(2)),
          ("content_type", v("text/plain")),
          ("logical_key", sequence([v("notes")])),
        ])
        let fixture : V = obj([
          (
            "detail",
            obj([
              (
                "run",
                obj([
                  ("id", v("run-1")),
                  ("job_id", v("job-1")),
                  ("status", v("Failed")),
                ]),
              ),
              ("artifacts", sequence([artifact])),
            ]),
          ),
          (
            "payload",
            obj([
              ("artifact", artifact),
              ("content", sequence([text])),
              (
                "revision_source",
                obj([
                  ("run_id", v("run-1")),
                  ("parent_version", v(2)),
                  (
                    "parent_digest",
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_6"), "sha256"),
                        [text],
                      )
                    }),
                  ),
                ]),
              ),
            ]),
          ),
        ])
        let retained : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "retainedSnapshot"), [
            prop(fixture, "payload"),
            prop(fixture, "detail"),
            prop(artifact, "id"),
          ])
        })
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "SourceBrief"), [])
        })
        call(session, "import", [
          sequence([wait(() => invoke(source.val, [v("Local\n")])), retained]),
        ])
        |> ignore
        @host.checked(() => {
          call(session, "put", [v("notes.txt"), v(1), v(1), v("Local note")])
        })
        |> ignore
        @host.checked(() => {
          call(session, "put", [
            invoke(prop(prop(api_bindings, "dependency_5"), "sourceKey"), [
              retained,
            ]),
            v(1),
            v(1),
            v("Retained note"),
          ])
        })
        |> ignore
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "rejects",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "prepareSourceRefresh"),
                [
                  session,
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "sourceKey"),
                    [retained],
                  ),
                  wait(() => invoke(source.val, [v("New")])),
                ],
              ),
              make(global_value("RegExp"), [v("local source"), v("")]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        let ui : V = @host.checked(() => surface(fixture))
        wait(() => open_u_i(ui, session)) |> ignore
        wait(() => refresh_u_i(ui, v("Heading\nLocal\n"), undef())) |> ignore
        wait(() => choose_u_i(ui, v(0), invoke(exact.val, []))) |> ignore
        wait(() => call(call(ui, "r", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "r", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              lookup(
                prop(prop(prop(ui, "binding"), "session"), "excerpts"),
                v(1),
              ),
              lookup(prop(session, "excerpts"), v(1)),
            ],
          )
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
          put(
            prop(fixture, "payload"),
            "content",
            sequence([v("Changed remotely\n")]),
          )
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
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "portable demonstration files reproduce the reviewed source project through the production mounted entrypoint",
    ),
    v(fn() -> V {
      promise(() => {
        let base : V = @host.checked(() => {
          make(global_value("URL"), [
            v("../../docs/examples/source-refresh/"),
            prop(prop(api_bindings, "meta"), "url"),
          ])
        })
        let before : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            make(global_value("URL"), [v("before.json"), base]),
            v("utf8"),
          ])
        })
        let revised : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            make(global_value("URL"), [v("research-note.txt"), base]),
            v("utf8"),
          ])
        })
        let choices : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              make(global_value("URL"), [v("decisions.json"), base]),
              v("utf8"),
            ])
          }),
        ])
        let expected : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            make(global_value("URL"), [v("after.json"), base]),
            v("utf8"),
          ])
        })
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => open_u_i(ui, before)) |> ignore
        wait(() => refresh_u_i(ui, revised, v("research-note.txt"))) |> ignore
        for index = v(0)
            truthy(v(number(index) < scalar(choices, "length")))
            index = v(number(index) + 1.0) {
          wait(() => choose_u_i(ui, index, lookup(choices, index))) |> ignore
        }
        wait(() => call(call(ui, "r", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "r", [v("apply")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          call(global_value("JSON"), "parse", [
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "exportSourceProject"),
                [prop(prop(ui, "binding"), "session")],
              )
            }),
          ]),
          call(global_value("JSON"), "parse", [expected]),
        ])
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
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "excerpts"), "map", [
                v(fn(item : V) -> V {
                  return sequence([
                    prop(item, "start_line"),
                    prop(item, "end_line"),
                    prop(item, "content_utf8"),
                  ])
                }),
              ]),
              sequence([
                sequence([
                  v(3),
                  v(3),
                  v("The queue now retries only after confirmed no effect.\n"),
                ]),
                sequence([
                  v(4),
                  v(4),
                  v("Unknown effects require reconciliation.\n"),
                ]),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputEvents"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
