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
  fallback,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let ctx : Ref[V] = Ref(undef())

///|
let record : Ref[V] = Ref(undef())

///|
let detail : Ref[V] = Ref(undef())

///|
let original : Ref[V] = Ref(undef())

///|
let payload : Ref[V] = Ref(undef())

///|
let fields : Ref[V] = Ref(undef())

///|
let create_case : Ref[V] = Ref(undef())

///|
#export_name("base__Node__Object__2")
pub fn node_init(receiver : V, document : V, tag : V) -> V {
  put(receiver, "document", document) |> ignore
  put(receiver, "tagName", tag) |> ignore
  put(receiver, "value", v("")) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "isConnected", v(true)) |> ignore
  put(receiver, "events", make(global_value("Map"), [])) |> ignore
  put(receiver, "children", sequence([])) |> ignore
  put(receiver, "attributes", obj([])) |> ignore
  undef()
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
pub fn node_insert_adjacent_element(
  receiver : V,
  _where_value : V,
  node : V,
) -> V {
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
  handler : V,
  input_2 : V,
) -> V {
  let options : V = default_value(input_2, () => obj([]))
  let handlers : V = fallback(
    call(prop(receiver, "events"), "get", [type_value]),
    () => sequence([]),
  )
  call(handlers, "push", [handler]) |> ignore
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
          [v(fn(fn_value : V) -> V { return v(!same(fn_value, handler)) })],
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
fn surface() -> V {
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
  put(composer, "value", v("Ordinary unsent task")) |> ignore
  let root : V = invoke(
    prop(prop(api_bindings, "dependency_7"), "mountObservedCases"),
    [document, anchor],
  )
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-cases-"), key)])
  })
  let mut epoch : V = v(0)
  let downloads : V = sequence([])
  return obj([
    ("document", document),
    ("root", root),
    ("anchor", anchor),
    ("get", get_value),
    ("context", context),
    ("composer", composer),
    ("downloads", downloads),
    ("download", v(fn(csv : V) -> V { return call(downloads, "push", [csv]) })),
    (
      "transport",
      v(fn() -> V {
        return obj([
          ("base", v(fn() -> V { return v("http://fixture") })),
          ("epoch", v(fn() -> V { return epoch })),
        ])
      }),
    ),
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
  ])
}

///|
fn controller(ui : V, arg_1 : V) -> V {
  promise(() => {
    let overrides : V = default_value(arg_1, () => obj([]))
    let calls : V = sequence([])
    let source : V = wait(() => invoke(payload.val, []))
    let fetch : V = v(fn(url : V, init_value : V) -> V {
      promise(() => {
        @host.checked(() => {
          call(calls, "push", [obj([("url", url), ("init", init_value)])])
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
                    if truthy(call(url, "includes", [v("/artifacts/")])) {
                      source
                    } else {
                      invoke(detail.val, [])
                    }
                  })
                })
              }),
            ),
          ])
        })
      })
    })
    let binding : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "bindObservedCases"), [
        prop(ui, "document"),
        merge([obj([]), ui, obj([("fetch", fetch)]), overrides, obj([])]),
      ])
    })
    return obj([("binding", binding), ("calls", calls), ("source", source)])
  })
}

///|
fn select_value(ui : V) -> V {
  promise(() => {
    wait(() => call(call(ui, "get", [v("load")]), "fire", [v("click")]))
    |> ignore
    @host.checked(() => {
      put(
        call(ui, "get", [v("choice")]),
        "value",
        prop(invoke(record.val, []), "id"),
      )
    })
    |> ignore
    wait(() => call(call(ui, "get", [v("choice")]), "fire", [v("change")]))
    |> ignore
    wait(() => call(call(ui, "get", [v("inspect")]), "fire", [v("click")]))
    |> ignore
    undef()
  })
}

///|
fn fill(ui : V, arg_1 : V) -> V {
  promise(() => {
    let values : V = default_value(arg_1, () => invoke(fields.val, []))
    for
      element_4228 in entries(call(global_value("Object"), "entries", [values])) {
      let group_4228 : V = element_4228
      let key : V = opt(group_4228, "0")
      let value : V = opt(group_4228, "1")
      @host.checked(() => {
        put(
          call(ui, "get", [key]),
          "value",
          invoke(global_value("String"), [value]),
        )
      })
      |> ignore
      wait(() => {
        call(call(ui, "get", [key]), "fire", [
          if truthy(v(same(key, v("kind")))) {
            v("change")
          } else {
            v("input")
          },
        ])
      })
      |> ignore
    }
    undef()
  })
}

///|
fn add(ui : V, arg_1 : V) -> V {
  promise(() => {
    let values : V = default_value(arg_1, () => invoke(fields.val, []))
    wait(() => fill(ui, values)) |> ignore
    wait(() => call(call(ui, "get", [v("excerpt")]), "fire", [v("click")]))
    |> ignore
    wait(() => call(call(ui, "get", [v("add")]), "fire", [v("click")]))
    |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    if truthy(v(!truthy(prop(global_value("globalThis"), "crypto")))) {
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "crypto",
          prop(prop(api_bindings, "dependency_2"), "webcrypto"),
        )
      })
      |> ignore
    }
    ctx.val = v(fn() -> V {
      return obj([
        ("session_key", v("thread-fixture")),
        ("cwd", v("/fixture/book")),
        ("cwd_override", v("")),
        ("run_id", v("run-fixture")),
      ])
    })
    record.val = v(fn() -> V {
      return obj([
        ("id", v("artifact-fixture")),
        ("run_id", v("run-fixture")),
        ("job_id", v("job-fixture")),
        ("version", v(2)),
        ("content_type", v("text/markdown")),
        ("logical_key", sequence([v("report")])),
      ])
    })
    detail.val = v(fn(arg_0 : V) -> V {
      let status : V = default_value(arg_0, () => v("Succeeded"))
      return obj([
        (
          "run",
          obj([
            ("id", v("run-fixture")),
            ("job_id", v("job-fixture")),
            ("status", status),
          ]),
        ),
        ("artifacts", sequence([invoke(record.val, [])])),
      ])
    })
    original.val = v(
      "# Report, Q4\r\nSource: \"observed\" 001.20\r\nUncertainty: none\r\n",
    )
    payload.val = v(fn(arg_0 : V) -> V {
      promise(() => {
        let content : V = default_value(arg_0, () => original.val)
        return obj([
          ("artifact", @host.checked(() => invoke(record.val, []))),
          ("content", content),
          (
            "revision_source",
            obj([
              ("run_id", v("run-fixture")),
              ("parent_version", v(2)),
              (
                "parent_digest",
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
                    content,
                  ])
                }),
              ),
            ]),
          ),
        ])
      })
    })
    fields.val = v(fn(arg_0 : V) -> V {
      let kind : V = default_value(arg_0, () => v("useful"))
      return obj([
        ("kind", kind),
        ("name", v("Quarter case")),
        (
          "input",
          if truthy(v(same(kind, v("useful")))) {
            v("Summarize Q4")
          } else {
            v("Explain uncertainty")
          },
        ),
        ("revised", v("")),
        ("required", v("Source:")),
        ("forbidden", v("invented")),
        ("start", v(1)),
        ("end", v(3)),
      ])
    })
    create_case.val = v(fn(arg_0 : V, arg_1 : V, arg_2 : V) -> V {
      promise(() => {
        let values : V = default_value(arg_0, () => invoke(fields.val, []))
        let status : V = default_value(arg_1, () => v("Succeeded"))
        let content : V = default_value(arg_2, () => original.val)
        return {
          let arguments : FixedArray[V] = [
            invoke(ctx.val, []),
            invoke(detail.val, [status]),
            {
              let pending_item = invoke(
                prop(prop(api_bindings, "dependency_5"), "readSource"),
                [
                  wait(() => invoke(payload.val, [content])),
                  invoke(detail.val, [status]),
                  prop(invoke(record.val, []), "id"),
                ],
              )
              wait(() => pending_item)
            },
            values,
          ]
          @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "createObservedCase"),
              arguments,
            )
          })
        }
      })
    })
    ({
      let arguments : FixedArray[V] = [
        v(
          "terminal output becomes explicit observed case with exact source range and Book-compatible lexical fields",
        ),
        v(fn() -> V {
          promise(() => {
            let cases : V = sequence([
              wait(() => invoke(create_case.val, [])),
              wait(() => {
                invoke(create_case.val, [
                  invoke(fields.val, [v("adverse")]),
                  v("Failed"),
                ])
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(prop(lookup(cases, v(0)), "row"), "original"),
                  original.val,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(prop(lookup(cases, v(0)), "row"), "name"),
                  make(global_value("RegExp"), [
                    v(
                      "Succeeded run=run-fixture artifact=artifact-fixture v2 L1-3 sha256:",
                    ),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(prop(lookup(cases, v(1)), "row"), "name"),
                  make(global_value("RegExp"), [v("Failed"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(lookup(cases, v(1)), "row"), "kind"), v("adverse")],
              )
            })
            |> ignore
            let csv : V = wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "exportObservedCases"),
                [cases],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  csv,
                  make(global_value("RegExp"), [
                    v(
                      "^kind,name,input,original,revised,required,forbidden\\r\\n",
                    ),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  csv,
                  make(global_value("RegExp"), [
                    v("\"\"observed\"\" 001.20"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(lookup(cases, v(0)), "row"), "revised"), v("")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_6"), "sourceLines"),
                      [obj([("content_utf8", v("a\r\nb\nc"))])],
                    ),
                    "length",
                  ),
                  v(3),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_6"), "sourceExcerpt"),
                    [obj([("content_utf8", v("a\r\nb\nc"))]), v(2), v(3)],
                  ),
                  v("b\nc"),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(
                  wait(() => {
                    invoke(create_case.val, [
                      invoke(fields.val, []),
                      v("Cancelled"),
                    ])
                  }),
                  "row",
                ),
                "kind",
              ),
              v("useful"),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "invalid outcome, empty/oversize/binary fields, invalid lines and contradictory checks cannot export cases",
        ),
        v(fn() -> V {
          promise(() => {
            for
              change in entries(
                sequence([
                  obj([("kind", v(""))]),
                  obj([("kind", v("success"))]),
                  obj([("name", v(""))]),
                  obj([("name", call(v("x"), "repeat", [v(81)]))]),
                  obj([("input", v(" "))]),
                  obj([("input", call(v("x"), "repeat", [v(8193)]))]),
                  obj([
                    (
                      "input",
                      @host.combine(
                        @host.v(""),
                        @host.call(
                          @host.global_value("String"),
                          "fromCharCode",
                          [@host.v(55296)],
                        ),
                      ),
                    ),
                  ]),
                  obj([("input", v("a\rb"))]),
                  obj([("input", v("a\u0000b"))]),
                  obj([("revised", v(" "))]),
                  obj([("start", v(0))]),
                  obj([("start", v(1.5))]),
                  obj([("end", v(4))]),
                  obj([("start", v(3)), ("end", v(1))]),
                  obj([("required", v("")), ("forbidden", v(""))]),
                  obj([("required", v(" Source:"))]),
                  obj([("required", v("Source:\n"))]),
                  obj([("required", v("Source:\nSource:"))]),
                  obj([
                    ("required", v("invented detail")),
                    ("forbidden", v("invented")),
                  ]),
                  obj([("required", call(v("x"), "repeat", [v(257)]))]),
                  obj([
                    (
                      "required",
                      call(
                        call(global_value("Array"), "from", [
                          obj([("length", v(21))]),
                          v(fn(__value : V, i : V) -> V {
                            return combine(v("x"), i)
                          }),
                        ]),
                        "join",
                        [v("\n")],
                      ),
                    ),
                  ]),
                ]),
              ) {
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "rejects",
                  [
                    invoke(create_case.val, [
                      merge([
                        obj([]),
                        invoke(fields.val, []),
                        obj([]),
                        change,
                        obj([]),
                      ]),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(create_case.val, [
                    merge([
                      obj([]),
                      invoke(fields.val, []),
                      obj([("end", v(1))]),
                    ]),
                    v("Succeeded"),
                    call(v("x"), "repeat", [v(8193)]),
                  ]),
                  make(global_value("RegExp"), [v("8192"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(create_case.val, [invoke(fields.val, []), v("Running")]),
                  make(global_value("RegExp"), [v("terminal"), v("")]),
                ],
              )
            })
            |> ignore
            for
              cases in entries(
                sequence([
                  sequence([]),
                  call(invoke(global_value("Array"), [v(7)]), "fill", [
                    wait(() => invoke(create_case.val, [])),
                  ]),
                  sequence([
                    wait(() => invoke(create_case.val, [])),
                    wait(() => invoke(create_case.val, [])),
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
                        prop(api_bindings, "dependency_6"),
                        "exportObservedCases",
                      ),
                      [cases],
                    ),
                  ],
                )
              })
              |> ignore
            }
            let tampered : V = wait(() => invoke(create_case.val, []))
            @host.checked(() => {
              put(prop(tampered, "row"), "original", v("changed"))
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "exportObservedCases",
                    ),
                    [sequence([tampered])],
                  ),
                  make(global_value("RegExp"), [v("changed"), v("")]),
                ],
              )
            })
            |> ignore
            let bytes_changed : V = wait(() => invoke(create_case.val, []))
            @host.checked(() => {
              put(prop(bytes_changed, "source"), "content_utf8", v("changed"))
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "exportObservedCases",
                    ),
                    [sequence([bytes_changed])],
                  ),
                  make(global_value("RegExp"), [v("bytes changed"), v("")]),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "mounted Work controls complete source→case→preview→fresh-read→download without mutating ordinary draft or posting",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => surface())
            let group_6943 : V = wait(() => controller(ui, undef()))
            let binding : V = prop(group_6943, "binding")
            let calls : V = prop(group_6943, "calls")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(prop(prop(ui, "anchor"), "after"), "id"),
                  v("claw-cases-panel"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  lookup(
                    prop(call(ui, "get", [v("status")]), "attributes"),
                    v("aria-live"),
                  ),
                  v("polite"),
                ],
              )
            })
            |> ignore
            wait(() => select_value(ui)) |> ignore
            wait(() => add(ui, undef())) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "cases"), "length"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(ui, "get", [v("excerpt-preview")]), "textContent"),
                  original.val,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(ui, "downloads"), "length"), v(0)],
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("download")]), "fire", [v("click")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("Preview"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => add(ui, invoke(fields.val, [v("adverse")]))) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "cases"), "length"), v(2)],
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("preview")]), "fire", [v("click")])
            })
            |> ignore
            let exact : V = @host.checked(() => {
              prop(call(ui, "get", [v("csv")]), "textContent")
            })
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              exact,
              wait(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "exportObservedCases",
                  ),
                  [prop(binding, "cases")],
                )
              }),
            ])
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("download")]), "fire", [v("click")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [prop(ui, "downloads"), sequence([exact])],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(ui, "composer"), "value"), v("Ordinary unsent task")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(calls, "every", [
                  v(fn(call_value : V) -> V {
                    return then_value(
                      then_value(
                        v(!truthy(prop(prop(call_value, "init"), "method"))),
                        () => {
                          v(
                            same(
                              prop(prop(call_value, "init"), "cache"),
                              v("no-store"),
                            ),
                          )
                        },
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("No lesson was submitted or accepted"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(binding, "dispose", [])) |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "invalid/repeated add preserves the existing set, removal invalidates preview and detached controls cannot remove replacement",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => surface())
            let group_8134 : V = wait(() => controller(ui, undef()))
            let binding : V = prop(group_8134, "binding")
            wait(() => select_value(ui)) |> ignore
            wait(() => add(ui, undef())) |> ignore
            wait(() => call(call(ui, "get", [v("add")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "cases"), "length"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("already"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              fill(
                ui,
                merge([
                  obj([]),
                  invoke(fields.val, [v("adverse")]),
                  obj([("required", v("")), ("forbidden", v(""))]),
                ]),
              )
            })
            |> ignore
            wait(() => call(call(ui, "get", [v("add")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "cases"), "length"), v(1)],
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("preview")]), "fire", [v("click")])
            })
            |> ignore
            let remove : V = @host.checked(() => {
              lookup(
                prop(
                  lookup(prop(call(ui, "get", [v("list")]), "children"), v(0)),
                  "children",
                ),
                v(2),
              )
            })
            wait(() => call(remove, "fire", [v("click")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "cases"), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(ui, "get", [v("csv")]), "textContent"), v("")],
              )
            })
            |> ignore
            wait(() => add(ui, undef())) |> ignore
            wait(() => call(remove, "fire", [v("click")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "cases"), "length"), v(1)],
              )
            })
            |> ignore
            wait(() => call(call(ui, "get", [v("clear")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "cases"), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(binding, "source"), absent],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(ui, "get", [v("name")]), "value"), v("")],
              )
            })
            |> ignore
            @host.checked(() => call(binding, "dispose", [])) |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "changed source bytes, changed versions, nonterminal or denied run blocks download with previous cases intact",
        ),
        v(fn() -> V {
          promise(() => {
            for
              change in entries(
                sequence([v("bytes"), v("version"), v("running"), v("denied")]),
              ) {
              let ui : V = @host.checked(() => surface())
              let mut changed : V = v(false)
              let first : V = wait(() => invoke(payload.val, []))
              let second : V = wait(() => invoke(payload.val, [v("changed")]))
              let group_9267 : V = wait(() => {
                controller(
                  ui,
                  obj([
                    (
                      "fetch",
                      v(fn(url : V) -> V {
                        promise(() => {
                          return @host.checked(() => {
                            obj([
                              (
                                "ok",
                                v(
                                  !truthy(
                                    then_value(changed, () => {
                                      v(same(change, v("denied")))
                                    }),
                                  ),
                                ),
                              ),
                              (
                                "json",
                                v(fn() -> V {
                                  promise(() => {
                                    return @host.checked(() => {
                                      if truthy(
                                          then_value(changed, () => {
                                            v(same(change, v("denied")))
                                          }),
                                        ) {
                                        obj([
                                          (
                                            "error",
                                            obj([
                                              ("message", v("Access denied")),
                                            ]),
                                          ),
                                        ])
                                      } else if truthy(
                                          call(url, "includes", [
                                            v("/artifacts/"),
                                          ]),
                                        ) {
                                        if truthy(
                                            then_value(changed, () => {
                                              v(same(change, v("bytes")))
                                            }),
                                          ) {
                                          second
                                        } else {
                                          first
                                        }
                                      } else if truthy(
                                          then_value(changed, () => {
                                            v(same(change, v("version")))
                                          }),
                                        ) {
                                        merge([
                                          obj([]),
                                          invoke(detail.val, []),
                                          obj([
                                            (
                                              "artifacts",
                                              sequence([
                                                merge([
                                                  obj([]),
                                                  invoke(record.val, []),
                                                  obj([("version", v(3))]),
                                                ]),
                                              ]),
                                            ),
                                          ]),
                                        ])
                                      } else {
                                        invoke(detail.val, [
                                          if truthy(
                                              then_value(changed, () => {
                                                v(same(change, v("running")))
                                              }),
                                            ) {
                                            v("Running")
                                          } else {
                                            v("Succeeded")
                                          },
                                        ])
                                      }
                                    })
                                  })
                                }),
                              ),
                            ])
                          })
                        })
                      }),
                    ),
                  ]),
                )
              })
              let binding : V = prop(group_9267, "binding")
              wait(() => select_value(ui)) |> ignore
              wait(() => add(ui, undef())) |> ignore
              wait(() => {
                call(call(ui, "get", [v("preview")]), "fire", [v("click")])
              })
              |> ignore
              let prior : V = prop(binding, "cases")
              @host.checked(() => {
                changed = v(true)
                changed
              })
              |> ignore
              wait(() => {
                call(call(ui, "get", [v("download")]), "fire", [v("click")])
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(prop(ui, "downloads"), "length"), v(0)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "deepEqual",
                  [prop(binding, "cases"), prior],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "match",
                  [
                    prop(call(ui, "get", [v("status")]), "textContent"),
                    make(global_value("RegExp"), [
                      v("changed|terminal|denied"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => call(binding, "dispose", [])) |> ignore
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "cancel, changed form, scope/access changes, disconnect and repeat clicks stop stale download callbacks",
        ),
        v(fn() -> V {
          promise(() => {
            for
              change in entries(
                sequence([
                  v("cancel"),
                  v("clear"),
                  v("edit"),
                  v("scope"),
                  v("access"),
                  v("disconnect"),
                ]),
              ) {
              let ui : V = @host.checked(() => surface())
              let mut waiting : V = v(false)
              let mut release : V = undef()
              let mut count : V = v(0)
              let first : V = wait(() => invoke(payload.val, []))
              let group_10365 : V = {
                let pending_item = controller(
                  ui,
                  obj([
                    (
                      "fetch",
                      v(fn(url : V) -> V {
                        promise(() => {
                          ({
                            let prior = count
                            ({
                              count = combine(count, v(1))
                              count
                            })
                            |> ignore
                            prior
                          })
                          |> ignore
                          if truthy(waiting) {
                            wait(() => {
                              make(global_value("Promise"), [
                                v(fn(resolve : V) -> V {
                                  ({
                                    release = resolve
                                    release
                                  })
                                  |> ignore
                                  undef()
                                }),
                              ])
                            })
                            |> ignore
                          }
                          return @host.checked(() => {
                            obj([
                              ("ok", v(true)),
                              (
                                "json",
                                v(fn() -> V {
                                  promise(() => {
                                    return @host.checked(() => {
                                      if truthy(
                                          call(url, "includes", [
                                            v("/artifacts/"),
                                          ]),
                                        ) {
                                        first
                                      } else {
                                        invoke(detail.val, [])
                                      }
                                    })
                                  })
                                }),
                              ),
                            ])
                          })
                        })
                      }),
                    ),
                  ]),
                )
                wait(() => pending_item)
              }
              let binding : V = prop(group_10365, "binding")
              wait(() => select_value(ui)) |> ignore
              wait(() => add(ui, undef())) |> ignore
              wait(() => {
                call(call(ui, "get", [v("preview")]), "fire", [v("click")])
              })
              |> ignore
              @host.checked(() => {
                waiting = v(true)
                waiting
              })
              |> ignore
              let before : V = count
              let pending : V = @host.checked(() => {
                call(call(ui, "get", [v("download")]), "fire", [v("click")])
              })
              wait(() => {
                call(call(ui, "get", [v("download")]), "fire", [v("click")])
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [count, combine(before, v(1))],
                )
              })
              |> ignore
              if truthy(v(same(change, v("cancel")))) {
                wait(() => {
                  call(call(ui, "get", [v("cancel")]), "fire", [v("click")])
                })
                |> ignore
              }
              if truthy(v(same(change, v("clear")))) {
                wait(() => {
                  call(call(ui, "get", [v("clear")]), "fire", [v("click")])
                })
                |> ignore
              }
              if truthy(v(same(change, v("edit")))) {
                @host.checked(() => {
                  put(
                    call(ui, "get", [v("name")]),
                    "value",
                    v("New interpretation"),
                  )
                })
                |> ignore
                wait(() => {
                  call(call(ui, "get", [v("name")]), "fire", [v("input")])
                })
                |> ignore
              }
              if truthy(v(same(change, v("scope")))) {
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
                @host.checked(() => call(binding, "sync", [])) |> ignore
                @host.checked(() => {
                  put(
                    prop(ui, "context"),
                    "textContent",
                    call(global_value("JSON"), "stringify", [
                      invoke(ctx.val, []),
                    ]),
                  )
                })
                |> ignore
                @host.checked(() => call(binding, "sync", [])) |> ignore
              }
              if truthy(v(same(change, v("access")))) {
                @host.checked(() => call(ui, "changeAccess", [])) |> ignore
                @host.checked(() => call(binding, "sync", [])) |> ignore
              }
              if truthy(v(same(change, v("disconnect")))) {
                @host.checked(() => {
                  put(prop(ui, "root"), "isConnected", v(false))
                })
                |> ignore
              }
              @host.checked(() => invoke(release, [])) |> ignore
              wait(() => pending) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(prop(ui, "downloads"), "length"), v(0)],
                )
              })
              |> ignore
              if truthy(
                  @host.checked(() => {
                    call(sequence([v("cancel"), v("edit")]), "includes", [
                      change,
                    ])
                  }),
                ) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [prop(prop(binding, "cases"), "length"), v(1)],
                  )
                })
                |> ignore
              }
              if truthy(
                  @host.checked(() => {
                    call(
                      sequence([v("clear"), v("scope"), v("access")]),
                      "includes",
                      [change],
                    )
                  }),
                ) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [prop(prop(binding, "cases"), "length"), v(0)],
                  )
                })
                |> ignore
              }
              @host.checked(() => call(binding, "dispose", [])) |> ignore
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "selection or cancellation during slow inspect cannot attach stale sources; a fresh binding never restores old cases",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => surface())
            let mut wait_value : V = v(false)
            let mut release : V = undef()
            let first : V = wait(() => invoke(payload.val, []))
            let group_11876 : V = {
              let pending_item = controller(
                ui,
                obj([
                  (
                    "fetch",
                    v(fn(url : V) -> V {
                      promise(() => {
                        if truthy(wait_value) {
                          wait(() => {
                            make(global_value("Promise"), [
                              v(fn(resolve : V) -> V {
                                ({
                                  release = resolve
                                  release
                                })
                                |> ignore
                                undef()
                              }),
                            ])
                          })
                          |> ignore
                        }
                        return @host.checked(() => {
                          obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => {
                                  return @host.checked(() => {
                                    if truthy(
                                        call(url, "includes", [v("/artifacts/")]),
                                      ) {
                                      first
                                    } else {
                                      invoke(detail.val, [])
                                    }
                                  })
                                })
                              }),
                            ),
                          ])
                        })
                      })
                    }),
                  ),
                ]),
              )
              wait(() => pending_item)
            }
            let binding : V = prop(group_11876, "binding")
            wait(() => select_value(ui)) |> ignore
            wait(() => add(ui, undef())) |> ignore
            @host.checked(() => {
              wait_value = v(true)
              wait_value
            })
            |> ignore
            let pending : V = @host.checked(() => {
              call(call(ui, "get", [v("inspect")]), "fire", [v("click")])
            })
            @host.checked(() => {
              put(call(ui, "get", [v("choice")]), "value", v(""))
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("choice")]), "fire", [v("change")])
            })
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(binding, "source"), absent],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "cases"), "length"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => call(binding, "dispose", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_7"),
                          "bindObservedCases",
                        ),
                        [
                          prop(ui, "document"),
                          merge([
                            obj([]),
                            ui,
                            obj([
                              ("fetch", v(fn() -> V { promise(() => undef()) })),
                            ]),
                          ]),
                        ],
                      ),
                      "cases",
                    ),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "existing gateway wiring and installation handles delayed/repeated Work mount and disposal",
        ),
        v(fn() -> V {
          promise(() => {
            let boot : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                make(global_value("URL"), [
                  v("./bootstrap.js"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  boot,
                  make(global_value("RegExp"), [
                    v("installObservedCases\\(document\\)"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let ui : V = @host.checked(() => surface())
            @host.checked(() => call(prop(ui, "root"), "remove", [])) |> ignore
            let mut callback : V = undef()
            let previous : V = prop(
              global_value("globalThis"),
              "MutationObserver",
            )
            @host.checked(() => {
              put(
                global_value("globalThis"),
                "MutationObserver",
                @host.wrap_constructor(fn(args_list : V) -> V {
                  let fn_value = prop(args_list, "0")
                  callback = fn_value
                  obj([
                    ("observe", v(fn() -> V { undef() })),
                    ("disconnect", v(fn() -> V { undef() })),
                  ])
                }),
              )
            })
            |> ignore
            let attempted = wrap_async(() => {
              let dispose : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "installObservedCases",
                  ),
                  [prop(ui, "document")],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [call(ui, "get", [v("panel")])],
                )
              })
              |> ignore
              @host.checked(() => invoke(callback, [])) |> ignore
              @host.checked(() => invoke(dispose, [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [call(ui, "get", [v("panel")]), absent],
                )
              })
              |> ignore
              fallthrough
            })
            @host.checked(() => {
              put(global_value("globalThis"), "MutationObserver", previous)
            })
            |> ignore
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => return @host.reject(thrown)
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    if truthy(
        prop(prop(global_value("process"), "env"), "MOONCLAW_CASE_FIXTURE"),
      ) {
      let useful : V = wait(() => {
        invoke(create_case.val, [
          merge([
            obj([]),
            invoke(fields.val, []),
            obj([("revised", original.val)]),
          ]),
        ])
      })
      let adverse : V = wait(() => {
        invoke(create_case.val, [
          merge([
            obj([]),
            invoke(fields.val, [v("adverse")]),
            obj([
              ("name", v("Unsupported certainty")),
              ("required", v("Source:\nUncertainty:")),
              ("forbidden", v("none")),
              (
                "revised",
                v(
                  "# Report, Q4\r\nSource: \"observed\" 001.20\r\nUncertainty: estimate only\r\n",
                ),
              ),
            ]),
          ]),
        ])
      })
      ({
        let pending_item = invoke(
          prop(prop(api_bindings, "dependency_3"), "writeFile"),
          [
            prop(prop(global_value("process"), "env"), "MOONCLAW_CASE_FIXTURE"),
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "exportObservedCases"),
                [sequence([useful, adverse])],
              )
            }),
          ],
        )
        wait(() => pending_item)
      })
      |> ignore
    }
    ({
      let arguments : FixedArray[V] = [
        v(
          "six-case aggregate UTF-8 size is enforced without partial export or truncation",
        ),
        v(fn() -> V {
          promise(() => {
            let cases : V = sequence([])
            for i = v(0); truthy(v(number(i) < 6.0)); i = v(number(i) + 1.0) {
              call(cases, "push", [
                wait(() => {
                  invoke(create_case.val, [
                    merge([
                      obj([]),
                      invoke(fields.val, []),
                      obj([
                        ("name", combine(v("Case "), i)),
                        (
                          "input",
                          combine(
                            invoke(global_value("String"), [i]),
                            call(v("x"), "repeat", [v(8191)]),
                          ),
                        ),
                        ("revised", call(v("y"), "repeat", [v(8192)])),
                        ("start", v(1)),
                        ("end", v(1)),
                      ]),
                    ]),
                    v("Succeeded"),
                    call(v("z"), "repeat", [v(8192)]),
                  ])
                }),
              ])
              |> ignore
            }
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "exportObservedCases",
                    ),
                    [cases],
                  ),
                  make(global_value("RegExp"), [v("128 KiB"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(cases, "length"), v(6)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(prop(lookup(cases, v(0)), "row"), "original"),
                    "length",
                  ),
                  v(8192),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "failed browser download is reported honestly and retains the exact case set for retry",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => surface())
            let group_14344 : V = wait(() => {
              controller(
                ui,
                obj([
                  (
                    "download",
                    v(fn() -> V {
                      return throw_value(
                        invoke(global_value("Error"), [
                          v("Browser download unavailable"),
                        ]),
                      )
                    }),
                  ),
                ]),
              )
            })
            let binding : V = prop(group_14344, "binding")
            wait(() => select_value(ui)) |> ignore
            wait(() => add(ui, undef())) |> ignore
            wait(() => {
              call(call(ui, "get", [v("preview")]), "fire", [v("click")])
            })
            |> ignore
            let before : V = prop(binding, "cases")
            let preview : V = @host.checked(() => {
              prop(call(ui, "get", [v("csv")]), "textContent")
            })
            wait(() => {
              call(call(ui, "get", [v("download")]), "fire", [v("click")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Browser download unavailable"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [prop(binding, "cases"), before],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(ui, "get", [v("csv")]), "textContent"), preview],
              )
            })
            |> ignore
            @host.checked(() => call(binding, "dispose", [])) |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
