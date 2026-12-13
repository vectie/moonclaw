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
  combine,
  obj,
  merge,
  sequence,
  entries,
  default_value,
  optional_method,
  optional_invoke,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let encode : Ref[V] = Ref(undef())

///|
let context : Ref[V] = Ref(undef())

///|
let native_vectors : Ref[V] = Ref(undef())

///|
let actual : Ref[V] = Ref(undef())

///|
let record : Ref[V] = Ref(undef())

///|
let fixture_record : Ref[V] = Ref(undef())

///|
let inventory : Ref[V] = Ref(undef())

///|
let choose : Ref[V] = Ref(undef())

///|
let result_value : Ref[V] = Ref(undef())

///|
#export_name("base__Node__Object__0")
pub fn node_init(receiver : V) -> V {
  put(receiver, "value", v("")) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "isConnected", v(true)) |> ignore
  put(receiver, "events", make(global_value("Map"), [])) |> ignore
  put(receiver, "children", sequence([])) |> ignore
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
  call(prop(receiver, "events"), "set", [type_value, handler]) |> ignore
  optional_method(prop(options, "signal"), "addEventListener", [
    v("abort"),
    v(fn() -> V {
      return call(prop(receiver, "events"), "delete", [type_value])
    }),
    obj([("once", v(true))]),
  ])
  |> ignore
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
#export_name("method__Node__appendChild__1")
pub fn node_append_child(receiver : V, node : V) -> V {
  call(prop(receiver, "children"), "push", [node]) |> ignore
  undef()
}

///|
#export_name("method__Node__dispatchEvent__1")
pub fn node_dispatch_event(receiver : V, event : V) -> V {
  optional_invoke(
    call(prop(receiver, "events"), "get", [prop(event, "type")]),
    [event],
  )
  |> ignore
  return v(true)
}

///|
#export_name("method__Node__fire__1")
pub fn node_fire(receiver : V, event : V) -> V {
  promise(() => {
    return @host.checked(() => {
      optional_invoke(call(prop(receiver, "events"), "get", [event]), [])
    })
  })
}

///|
fn surface() -> V {
  let nodes : V = make(global_value("Map"), [])
  let document : V = obj([
    (
      "getElementById",
      v(fn(id : V) -> V {
        if truthy(v(!truthy(call(nodes, "has", [id])))) {
          call(nodes, "set", [id, make(prop(api_bindings, "Node"), [])])
          |> ignore
        }
        return call(nodes, "get", [id])
      }),
    ),
    (
      "createElement",
      v(fn() -> V { return make(prop(api_bindings, "Node"), []) }),
    ),
  ])
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-procedure-"), key)])
  })
  put(
    invoke(get_value, [v("context")]),
    "textContent",
    call(global_value("JSON"), "stringify", [invoke(context.val, [])]),
  )
  |> ignore
  put(
    invoke(get_value, [v("composer")]),
    "value",
    v("Compare the allowed sources"),
  )
  |> ignore
  let mut epoch : V = v(0)
  return obj([
    ("document", document),
    ("get", get_value),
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
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    if truthy(v(!truthy(prop(global_value("globalThis"), "crypto")))) {
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "crypto",
          prop(prop(api_bindings, "dependency_3"), "webcrypto"),
        )
      })
      |> ignore
    }
    encode.val = v(fn(text : V) -> V {
      return call(make(global_value("TextEncoder"), []), "encode", [text])
    })
    context.val = v(fn() -> V {
      return obj([
        ("session_key", v("work:fixture")),
        ("cwd", v("/fixture/book")),
        ("cwd_override", v("")),
        ("request_text", v("")),
        ("run_id", v("")),
      ])
    })
    native_vectors.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../../internal/book_learning/testdata/accepted-memory-v1.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    actual.val = @host.checked(() => {
      call(prop(native_vectors.val, "desk_imported_records"), "find", [
        v(fn(record : V) -> V {
          return call(prop(record, "path"), "startsWith", [
            v("memory/procedures/"),
          ])
        }),
      ])
    })
    record.val = @host.checked(() => {
      obj([
        ("path", prop(actual.val, "path")),
        ("category", v("procedure")),
        ("format", v("text")),
        ("content_utf8", prop(actual.val, "content")),
        (
          "size_bytes",
          prop(invoke(encode.val, [prop(actual.val, "content")]), "length"),
        ),
        ("sha256", prop(actual.val, "sha256")),
      ])
    })
    fixture_record.val = v(fn(arg_0 : V) -> V {
      promise(() => {
        let fields : V = default_value(arg_0, () => obj([]))
        let content : V = @host.checked(() => {
          call(global_value("JSON"), "stringify", [
            merge([
              obj([
                ("status", v("accepted")),
                ("title", v("Fixture-only source comparison")),
                (
                  "applicability",
                  v("Comparable source sets; inspect contradictions"),
                ),
                (
                  "outcome_summary",
                  v("Synthetic prior evidence retained, not a quality claim"),
                ),
                (
                  "effort",
                  obj([("runtime_ms", v(100)), ("tokens", v("unknown"))]),
                ),
                ("verification", v("Open both original citations")),
              ]),
              fields,
              obj([]),
            ]),
          ])
        })
        return obj([
          ("path", v("memory/procedures/source-comparison.json")),
          ("category", v("procedure")),
          ("format", v("json")),
          ("content_utf8", content),
          ("size_bytes", prop(invoke(encode.val, [content]), "length")),
          (
            "sha256",
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
                content,
              ])
            }),
          ),
        ])
      })
    })
    inventory.val = v(fn(arg_0 : V) -> V {
      promise(() => {
        let records : V = default_value(arg_0, () => sequence([record.val]))
        return obj([
          ("contract_version", v("moonclaw.cowork-procedures.v1")),
          ("session_key", prop(invoke(context.val, []), "session_key")),
          ("cwd", prop(invoke(context.val, []), "cwd")),
          (
            "status",
            if truthy(prop(records, "length")) {
              v("ready")
            } else {
              v("empty")
            },
          ),
          (
            "content_digest",
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
                call(global_value("JSON"), "stringify", [records]),
              ])
            }),
          ),
          ("records", records),
          ("reasons", sequence([])),
          ("source_scope", v("selected_work_thread_folder")),
          ("authority_granted", v(false)),
        ])
      })
    })
    choose.val = v(fn(arg_0 : V) -> V {
      promise(() => {
        let records : V = default_value(arg_0, () => sequence([record.val]))
        let list : V = wait(() => invoke(inventory.val, [records]))
        return @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "chooseProcedure"), [
            list,
            prop(lookup(records, v(0)), "path"),
            v("The fixture concerns this exact source and bounded task"),
            v("A reviewable comparison with exact retained citations"),
            list,
          ])
        })
      })
    })
    result_value.val = v(fn(arg_0 : V, arg_1 : V) -> V {
      let id : V = default_value(arg_0, () => v("run-fixture"))
      let status : V = default_value(arg_1, () => v("Succeeded"))
      return obj([
        (
          "run",
          obj([
            ("id", id),
            ("job_id", v("job-fixture")),
            ("status", status),
            ("started_at", sequence([v(100)])),
            ("finished_at", sequence([v(250)])),
            ("summary", sequence([v("Synthetic result: citations retained")])),
            ("error", sequence([])),
          ]),
        ),
        (
          "artifacts",
          sequence([
            obj([
              ("id", v("artifact-fixture")),
              ("run_id", id),
              ("job_id", v("job-fixture")),
              ("logical_key", sequence([v("report")])),
              ("version", v(2)),
            ]),
          ]),
        ),
      ])
    })
    ({
      let arguments : FixedArray[V] = [
        v(
          "real frozen Book-produced procedure bytes survive browsing, selection and durable plan round-trip",
        ),
        v(fn() -> V {
          promise(() => {
            let list : V = {
              let pending_item = invoke(
                prop(prop(api_bindings, "dependency_5"), "readProcedures"),
                [wait(() => invoke(inventory.val, [])), invoke(context.val, [])],
              )
              wait(() => pending_item)
            }
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(list, "records"), v(0)), "sha256"),
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
                  prop(actual.val, "content"),
                ])
              }),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(lookup(prop(list, "records"), v(0)), "content_utf8"),
                  prop(actual.val, "content"),
                ],
              )
            })
            |> ignore
            let choice : V = wait(() => invoke(choose.val, []))
            let draft : V = wait(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_5"),
                  "composeProcedureDraft",
                ),
                [v("Compare the permitted evidence"), choice],
              )
            })
            let reopened : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "readChoice"), [
                draft,
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(prop(reopened, "record"), "content_utf8"),
                  prop(actual.val, "content"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(prop(reopened, "record"), "sha256"),
                  prop(actual.val, "sha256"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(reopened, "authority_granted"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  draft,
                  make(global_value("RegExp"), [
                    v("grants no tools, permissions, budget"),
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
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "describeProcedure",
                      ),
                      [record.val],
                    ),
                    "effort",
                  ),
                  make(global_value("RegExp"), [v("Not recorded"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "describeProcedure",
                      ),
                      [record.val],
                    ),
                    "outcome",
                  ),
                  make(global_value("RegExp"), [v("Not recorded"), v("")]),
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
          "operator discovery shows recorded outcomes and effort without inventing applicability or measurements",
        ),
        v(fn() -> V {
          promise(() => {
            let measured : V = wait(() => invoke(fixture_record.val, []))
            let list : V = sequence([record.val, measured])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "matchingProcedures",
                      ),
                      [list, v("source contradictions")],
                    ),
                    "length",
                  ),
                  v(1),
                ],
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
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "matchingProcedures",
                      ),
                      [list, v("does-not-match")],
                    ),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "describeProcedure",
                      ),
                      [measured],
                    ),
                    "effort",
                  ),
                  make(global_value("RegExp"), [v("100"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "describeProcedure",
                      ),
                      [measured],
                    ),
                    "outcome",
                  ),
                  make(global_value("RegExp"), [v("Synthetic"), v("")]),
                ],
              )
            })
            |> ignore
            let empty : V = {
              let pending_item = invoke(
                prop(prop(api_bindings, "dependency_5"), "readProcedures"),
                [
                  wait(() => invoke(inventory.val, [sequence([])])),
                  invoke(context.val, []),
                ],
              )
              wait(() => pending_item)
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(empty, "records"), "length"), v(0)],
              )
            })
            |> ignore
            for
              status in entries(sequence([v("unavailable"), v("over_budget")])) {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      wait(() => {
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_5"),
                            "readProcedures",
                          ),
                          [
                            merge([obj([]), empty, obj([("status", status)])]),
                            invoke(context.val, []),
                          ],
                        )
                      }),
                      "records",
                    ),
                    "length",
                  ),
                  v(0),
                ],
              )
              |> ignore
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
          "another workspace, belief, traversal, changed bytes, duplicate identity and authority claims are refused",
        ),
        v(fn() -> V {
          promise(() => {
            let list : V = wait(() => invoke(inventory.val, []))
            for
              patch in entries(
                sequence([
                  obj([("session_key", v("other"))]),
                  obj([("cwd", v("/other"))]),
                  obj([("authority_granted", v(true))]),
                ]),
              ) {
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "rejects",
                  [
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "readProcedures"),
                      [
                        merge([obj([]), list, obj([]), patch, obj([])]),
                        invoke(context.val, []),
                      ],
                    ),
                    make(global_value("RegExp"), [
                      v("another work thread"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            for
              patch in entries(
                sequence([
                  obj([("category", v("belief"))]),
                  obj([("path", v("memory/procedures/../private"))]),
                  obj([("content_utf8", v("changed"))]),
                ]),
              ) {
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "rejects",
                  [
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "readProcedures"),
                      [
                        merge([
                          obj([]),
                          list,
                          obj([
                            (
                              "records",
                              sequence([
                                merge([
                                  obj([]),
                                  record.val,
                                  obj([]),
                                  patch,
                                  obj([]),
                                ]),
                              ]),
                            ),
                          ]),
                        ]),
                        invoke(context.val, []),
                      ],
                    ),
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
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "readProcedures"),
                    [
                      merge([
                        obj([]),
                        list,
                        obj([("records", sequence([record.val, record.val]))]),
                      ]),
                      invoke(context.val, []),
                    ],
                  ),
                  make(global_value("RegExp"), [v("Duplicate"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "readProcedures"),
                    [
                      merge([obj([]), list, obj([("status", v("unavailable"))])]),
                      invoke(context.val, []),
                    ],
                  ),
                  make(global_value("RegExp"), [v("Unavailable"), v("")]),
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
          "changed or newly rejected procedure cannot enter the draft; independent procedure edits do not block unchanged choice",
        ),
        v(fn() -> V {
          promise(() => {
            let list : V = wait(() => invoke(inventory.val, []))
            let extra : V = wait(() => invoke(fixture_record.val, []))
            let allowed : V = {
              let pending_item = invoke(
                prop(prop(api_bindings, "dependency_5"), "chooseProcedure"),
                [
                  list,
                  prop(record.val, "path"),
                  v("Applies"),
                  v("Exact evidence"),
                  wait(() => {
                    invoke(inventory.val, [sequence([record.val, extra])])
                  }),
                ],
              )
              wait(() => pending_item)
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(prop(allowed, "record"), "sha256"),
                  prop(actual.val, "sha256"),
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
                    prop(prop(api_bindings, "dependency_5"), "chooseProcedure"),
                    [
                      list,
                      prop(record.val, "path"),
                      v("Applies"),
                      v("Exact evidence"),
                      wait(() => invoke(inventory.val, [sequence([])])),
                    ],
                  ),
                  make(global_value("RegExp"), [v("no longer accepted"), v("")]),
                ],
              )
              wait(() => pending_item)
            })
            |> ignore
            let altered : V = merge([
              obj([]),
              record.val,
              obj([
                (
                  "content_utf8",
                  combine(prop(record.val, "content_utf8"), v("\nChanged")),
                ),
                ("size_bytes", combine(prop(record.val, "size_bytes"), v(8))),
                (
                  "sha256",
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
                      combine(prop(record.val, "content_utf8"), v("\nChanged")),
                    ])
                  }),
                ),
              ]),
            ])
            ({
              let pending_item = call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "chooseProcedure"),
                    [
                      list,
                      prop(record.val, "path"),
                      v("Applies"),
                      v("Exact evidence"),
                      wait(() => invoke(inventory.val, [sequence([altered])])),
                    ],
                  ),
                  make(global_value("RegExp"), [v("changed"), v("")]),
                ],
              )
              wait(() => pending_item)
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "chooseProcedure"),
                    [list, prop(record.val, "path"), v(""), v("Expected"), list],
                  ),
                  make(global_value("RegExp"), [v("Explain"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "chooseProcedure"),
                    [list, prop(record.val, "path"), v("Applies"), v(""), list],
                  ),
                  make(global_value("RegExp"), [v("expected result"), v("")]),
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
          "repeated method choice replaces one source block and retains the original request",
        ),
        v(fn() -> V {
          promise(() => {
            let first : V = {
              let pending_item = invoke(
                prop(
                  prop(api_bindings, "dependency_5"),
                  "composeProcedureDraft",
                ),
                [
                  v("Keep this request exactly"),
                  wait(() => invoke(choose.val, [])),
                ],
              )
              wait(() => pending_item)
            }
            let changed : V = {
              let pending_item = invoke(
                prop(
                  prop(api_bindings, "dependency_5"),
                  "composeProcedureDraft",
                ),
                [
                  first,
                  {
                    let pending_item = invoke(choose.val, [
                      sequence([wait(() => invoke(fixture_record.val, []))]),
                    ])
                    wait(() => pending_item)
                  },
                ],
              )
              wait(() => pending_item)
            }
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(changed, "startsWith", [v("Keep this request exactly\n")]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    call(changed, "split", [
                      prop(prop(api_bindings, "dependency_5"), "BEGIN"),
                    ]),
                    "length",
                  ),
                  v(2),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "readChoice"),
                      [changed],
                    )
                  }),
                  "record",
                ),
                "path",
              ),
              v("memory/procedures/source-comparison.json"),
            ])
            |> ignore
            ({
              let pending_item = call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_5"),
                      "composeProcedureDraft",
                    ),
                    [v(""), wait(() => invoke(choose.val, []))],
                  ),
                  make(global_value("RegExp"), [v("work request"), v("")]),
                ],
              )
              wait(() => pending_item)
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "readChoice"),
                    [
                      combine(
                        combine(
                          combine(
                            first,
                            prop(prop(api_bindings, "dependency_5"), "BEGIN"),
                          ),
                          v("{}"),
                        ),
                        prop(prop(api_bindings, "dependency_5"), "END"),
                      ),
                    ],
                  ),
                  make(global_value("RegExp"), [v("ambiguous"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "readChoice"),
                    [
                      call(first, "replace", [
                        prop(actual.val, "sha256"),
                        combine(v("sha256:"), call(v("0"), "repeat", [v(64)])),
                      ]),
                    ],
                  ),
                  make(global_value("RegExp"), [v("digest changed"), v("")]),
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
          "same or changed method preserves both surrounding draft spans including trailing authority restrictions",
        ),
        v(fn() -> V {
          promise(() => {
            let original_choice : V = wait(() => invoke(choose.val, []))
            let replacement : V = {
              let pending_item = invoke(choose.val, [
                sequence([wait(() => invoke(fixture_record.val, []))]),
              ])
              wait(() => pending_item)
            }
            let original_draft : V = v(
              "  Compare only the supplied evidence.\n\n",
            )
            let first : V = wait(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_5"),
                  "composeProcedureDraft",
                ),
                [original_draft, original_choice],
              )
            })
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(first, "startsWith", [original_draft]),
                v("First selection preserves existing draft whitespace"),
              ])
            })
            |> ignore
            let prefix : V = @host.checked(() => {
              combine(
                v("Owner instructions before the task.\n\n"),
                call(first, "slice", [
                  v(0),
                  call(first, "indexOf", [
                    prop(prop(api_bindings, "dependency_5"), "BEGIN"),
                  ]),
                ]),
              )
            })
            let suffix : V = v(
              "\n\nDo not email or publish this report.\nKeep the original authority limits.\n\n  ",
            )
            let authored : V = combine(
              combine(v("Owner instructions before the task.\n\n"), first),
              suffix,
            )
            for next in entries(sequence([original_choice, replacement])) {
              let updated : V = wait(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_5"),
                    "composeProcedureDraft",
                  ),
                  [authored, next],
                )
              })
              let start : V = @host.checked(() => {
                call(updated, "indexOf", [
                  prop(prop(api_bindings, "dependency_5"), "BEGIN"),
                ])
              })
              let end : V = @host.checked(() => {
                combine(
                  call(updated, "indexOf", [
                    prop(prop(api_bindings, "dependency_5"), "END"),
                    start,
                  ]),
                  prop(
                    prop(prop(api_bindings, "dependency_5"), "END"),
                    "length",
                  ),
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [call(updated, "slice", [v(0), start]), prefix],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [call(updated, "slice", [end]), suffix],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_5"), "readChoice"),
                          [updated],
                        )
                      }),
                      "record",
                    ),
                    "sha256",
                  ),
                  prop(prop(next, "record"), "sha256"),
                ],
              )
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(
                      call(updated, "split", [
                        prop(prop(api_bindings, "dependency_5"), "BEGIN"),
                      ]),
                      "length",
                    ),
                    v(2),
                  ],
                )
              })
              |> ignore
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
          "linked delivered result uses the reviewed proposal source, exact run identity and honest unmeasured dimensions",
        ),
        v(fn() -> V {
          promise(() => {
            let ctx : V = merge([
              obj([]),
              invoke(context.val, []),
              obj([
                (
                  "request_text",
                  {
                    let pending_item = invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeProcedureDraft",
                      ),
                      [v("Compare sources"), wait(() => invoke(choose.val, []))],
                    )
                    wait(() => pending_item)
                  },
                ),
                ("run_id", v("run-fixture")),
              ]),
            ])
            let comparison : V = wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_5"), "compareProcedure"),
                [ctx, invoke(result_value.val, [])],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(prop(prop(comparison, "choice"), "record"), "sha256"),
                  prop(actual.val, "sha256"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(comparison, "elapsed_ms"), v(150)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(lookup(prop(comparison, "artifacts"), v(0)), "version"),
                  v(2),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(comparison, "assessment"),
                  make(global_value("RegExp"), [
                    v("Human review required"),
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
                [prop(comparison, "cost"), undef()],
              )
            })
            |> ignore
            let pending : V = wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_5"), "compareProcedure"),
                [
                  ctx,
                  invoke(result_value.val, [v("run-fixture"), v("Running")]),
                ],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(pending, "elapsed_ms"), absent],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(pending, "terminal"), v(false)],
              )
            })
            |> ignore
            for status in entries(sequence([v("Failed"), v("Cancelled")])) {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_5"),
                          "compareProcedure",
                        ),
                        [
                          ctx,
                          invoke(result_value.val, [v("run-fixture"), status]),
                        ],
                      )
                    }),
                    "status",
                  ),
                  status,
                ],
              )
              |> ignore
            }
            let unknown : V = @host.checked(() => invoke(result_value.val, []))
            @host.checked(() => {
              put(prop(unknown, "run"), "started_at", sequence([]))
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "compareProcedure"),
                    [ctx, unknown],
                  )
                }),
                "elapsed_ms",
              ),
              absent,
            ])
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "compareProcedure"),
                    [ctx, invoke(result_value.val, [v("wrong-run")])],
                  ),
                  make(global_value("RegExp"), [v("another run"), v("")]),
                ],
              )
            })
            |> ignore
            let unrelated : V = @host.checked(() => invoke(result_value.val, []))
            @host.checked(() => {
              put(
                lookup(prop(unrelated, "artifacts"), v(0)),
                "job_id",
                v("other"),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "compareProcedure"),
                    [ctx, unrelated],
                  ),
                  make(global_value("RegExp"), [v("another run"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_5"), "compareProcedure"),
                    [
                      merge([
                        obj([]),
                        ctx,
                        obj([("request_text", v("no selected procedure"))]),
                      ]),
                      invoke(result_value.val, []),
                    ],
                  ),
                  make(global_value("RegExp"), [v("no matching"), v("")]),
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
          "shipped operator controls execute load → inspect → apply → existing draft input → linked result comparison",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => surface())
            let calls : V = sequence([])
            let list : V = {
              let pending_item = invoke(inventory.val, [
                sequence([wait(() => invoke(fixture_record.val, []))]),
              ])
              wait(() => pending_item)
            }
            let fetch : V = v(fn(url : V) -> V {
              promise(() => {
                @host.checked(() => call(calls, "push", [url])) |> ignore
                return @host.checked(() => {
                  obj([
                    ("ok", v(true)),
                    (
                      "json",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            if truthy(call(url, "endsWith", [v("/procedures")])) {
                              list
                            } else {
                              invoke(result_value.val, [])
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
              invoke(
                prop(prop(api_bindings, "dependency_6"), "bindProcedures"),
                [
                  prop(ui, "document"),
                  merge([obj([]), ui, obj([("fetch", fetch)])]),
                ],
              )
            })
            wait(() => call(call(ui, "get", [v("load")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("choice")]),
                "value",
                prop(lookup(prop(list, "records"), v(0)), "path"),
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("choice")]), "fire", [v("change")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("evidence")]), "textContent"),
                  make(global_value("RegExp"), [v("Recorded effort"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(ui, "get", [v("original")]), "textContent"),
                  prop(lookup(prop(list, "records"), v(0)), "content_utf8"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("why")]),
                "value",
                v("Same bounded source comparison"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("expected")]),
                "value",
                v("Inspect exact citations"),
              )
            })
            |> ignore
            wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
            |> ignore
            let draft : V = @host.checked(() => {
              prop(call(ui, "get", [v("composer")]), "value")
            })
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_5"), "readChoice"), [
                  draft,
                ])
              }),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("Choose Plan"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(calls, "length"),
                  v(2),
                  v("Applying performs a fresh read, never a job mutation"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(calls, "every", [
                  v(fn(url : V) -> V {
                    return call(url, "endsWith", [v("/procedures")])
                  }),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("context")]),
                "textContent",
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    invoke(context.val, []),
                    obj([("request_text", draft), ("run_id", v("run-fixture"))]),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => call(binding, "sync", [])) |> ignore
            wait(() => {
              call(call(ui, "get", [v("compare")]), "fire", [v("click")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("comparison")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Expected: Inspect exact citations"),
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
                  prop(call(ui, "get", [v("comparison")]), "textContent"),
                  make(global_value("RegExp"), [v("150 ms"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("comparison")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Tokens and cost: not measured"),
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
                  prop(call(ui, "get", [v("comparison")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Human review required"),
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
          "shipped controls retain draft across duplicate clicks, interrupted reads, changed context, stale records and access failure",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => surface())
            let list : V = wait(() => invoke(inventory.val, []))
            let mut release : V = undef()
            let mut blocker : V = absent
            let mut calls : V = v(0)
            let mut response : V = list
            let mut ok : V = v(true)
            let fetch : V = v(fn() -> V {
              promise(() => {
                ({
                  let prior = calls
                  ({
                    calls = combine(calls, v(1))
                    calls
                  })
                  |> ignore
                  prior
                })
                |> ignore
                if truthy(blocker) {
                  wait(() => blocker) |> ignore
                }
                return obj([
                  ("ok", ok),
                  ("json", v(fn() -> V { promise(() => { return response }) })),
                ])
              })
            })
            let binding : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "bindProcedures"),
                [
                  prop(ui, "document"),
                  merge([obj([]), ui, obj([("fetch", fetch)])]),
                ],
              )
            })
            @host.checked(() => {
              blocker = make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  ({
                    release = resolve
                    release
                  })
                  |> ignore
                  undef()
                }),
              ])
              blocker
            })
            |> ignore
            let first : V = @host.checked(() => {
              call(call(ui, "get", [v("load")]), "fire", [v("click")])
            })
            wait(() => call(call(ui, "get", [v("load")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [calls, v(1)],
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("cancel")]), "fire", [v("click")])
            })
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => first) |> ignore
            @host.checked(() => {
              blocker = absent
              blocker
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "session"), "inventory"), absent],
              )
            })
            |> ignore
            wait(() => call(call(ui, "get", [v("load")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("choice")]),
                "value",
                prop(record.val, "path"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "get", [v("why")]), "value", v("Applies"))
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "get", [v("expected")]), "value", v("Expected"))
            })
            |> ignore
            let draft : V = @host.checked(() => {
              prop(call(ui, "get", [v("composer")]), "value")
            })
            ({
              response = wait(() => invoke(inventory.val, [sequence([])]))
              response
            })
            |> ignore
            wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(ui, "get", [v("composer")]), "value"), draft],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("no longer accepted"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              response = list
              response
            })
            |> ignore
            @host.checked(() => {
              blocker = make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  ({
                    release = resolve
                    release
                  })
                  |> ignore
                  undef()
                }),
              ])
              blocker
            })
            |> ignore
            let applying : V = @host.checked(() => {
              call(call(ui, "get", [v("apply")]), "fire", [v("click")])
            })
            @host.checked(() => call(ui, "changeAccess", [])) |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => applying) |> ignore
            @host.checked(() => {
              blocker = absent
              blocker
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(ui, "get", [v("composer")]), "value"), draft],
              )
            })
            |> ignore
            @host.checked(() => call(binding, "sync", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "session"), "inventory"), absent],
              )
            })
            |> ignore
            @host.checked(() => {
              response = obj([
                (
                  "error",
                  obj([("message", v("Gateway bearer token required"))]),
                ),
              ])
              response
            })
            |> ignore
            @host.checked(() => {
              ok = v(false)
              ok
            })
            |> ignore
            wait(() => call(call(ui, "get", [v("load")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("token required"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(ui, "get", [v("composer")]), "value"), draft],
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
          "shipped reapply action preserves user restrictions appended after the selected procedure",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => surface())
            let list : V = {
              let pending_item = invoke(inventory.val, [
                sequence([
                  record.val,
                  wait(() => invoke(fixture_record.val, [])),
                ]),
              ])
              wait(() => pending_item)
            }
            let binding : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "bindProcedures"),
                [
                  prop(ui, "document"),
                  merge([
                    obj([]),
                    ui,
                    obj([
                      (
                        "fetch",
                        v(fn() -> V {
                          promise(() => {
                            return obj([
                              ("ok", v(true)),
                              (
                                "json",
                                v(fn() -> V { promise(() => { return list }) }),
                              ),
                            ])
                          })
                        }),
                      ),
                    ]),
                  ]),
                ],
              )
            })
            wait(() => call(call(ui, "get", [v("load")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("choice")]),
                "value",
                prop(record.val, "path"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "get", [v("why")]), "value", v("Applies"))
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("expected")]),
                "value",
                v("Review exact evidence"),
              )
            })
            |> ignore
            wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
            |> ignore
            let restriction : V = v(
              "\n\nDo not email or publish this report.\n\n",
            )
            @host.checked(() => {
              put(
                call(ui, "get", [v("composer")]),
                "value",
                combine(
                  prop(call(ui, "get", [v("composer")]), "value"),
                  restriction,
                ),
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("composer")]), "fire", [v("input")])
            })
            |> ignore
            let prefix : V = @host.checked(() => {
              call(prop(call(ui, "get", [v("composer")]), "value"), "slice", [
                v(0),
                call(
                  prop(call(ui, "get", [v("composer")]), "value"),
                  "indexOf",
                  [prop(prop(api_bindings, "dependency_5"), "BEGIN")],
                ),
              ])
            })
            for selected in entries(prop(list, "records")) {
              @host.checked(() => {
                put(
                  call(ui, "get", [v("choice")]),
                  "value",
                  prop(selected, "path"),
                )
              })
              |> ignore
              wait(() => {
                call(call(ui, "get", [v("choice")]), "fire", [v("change")])
              })
              |> ignore
              wait(() => {
                call(call(ui, "get", [v("apply")]), "fire", [v("click")])
              })
              |> ignore
              let updated : V = @host.checked(() => {
                prop(call(ui, "get", [v("composer")]), "value")
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    call(updated, "slice", [
                      v(0),
                      call(updated, "indexOf", [
                        prop(prop(api_bindings, "dependency_5"), "BEGIN"),
                      ]),
                    ]),
                    prefix,
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    call(updated, "slice", [
                      combine(
                        call(updated, "indexOf", [
                          prop(prop(api_bindings, "dependency_5"), "END"),
                        ]),
                        prop(
                          prop(prop(api_bindings, "dependency_5"), "END"),
                          "length",
                        ),
                      ),
                    ]),
                    restriction,
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_5"), "readChoice"),
                          [updated],
                        )
                      }),
                      "record",
                    ),
                    "sha256",
                  ),
                  prop(selected, "sha256"),
                ],
              )
              |> ignore
            }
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
          "pending controller operations cannot write into a replaced work thread or changed draft",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => surface())
            let list : V = wait(() => invoke(inventory.val, []))
            let mut pending : V = v(false)
            let mut release : V = undef()
            let fetch : V = v(fn() -> V {
              promise(() => {
                if truthy(pending) {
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
                return obj([
                  ("ok", v(true)),
                  ("json", v(fn() -> V { promise(() => { return list }) })),
                ])
              })
            })
            let binding : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "bindProcedures"),
                [
                  prop(ui, "document"),
                  merge([obj([]), ui, obj([("fetch", fetch)])]),
                ],
              )
            })
            wait(() => call(call(ui, "get", [v("load")]), "fire", [v("click")]))
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("choice")]),
                "value",
                prop(record.val, "path"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "get", [v("why")]), "value", v("Applies"))
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "get", [v("expected")]), "value", v("Expected"))
            })
            |> ignore
            @host.checked(() => {
              pending = v(true)
              pending
            })
            |> ignore
            let apply_value : V = @host.checked(() => {
              call(call(ui, "get", [v("apply")]), "fire", [v("click")])
            })
            @host.checked(() => {
              put(
                call(ui, "get", [v("composer")]),
                "value",
                v("Newer user draft"),
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("composer")]), "fire", [v("input")])
            })
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => apply_value) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(ui, "get", [v("composer")]), "value"),
                  v("Newer user draft"),
                ],
              )
            })
            |> ignore
            let load : V = @host.checked(() => {
              call(call(ui, "get", [v("load")]), "fire", [v("click")])
            })
            @host.checked(() => {
              put(
                call(ui, "get", [v("context")]),
                "textContent",
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    invoke(context.val, []),
                    obj([("session_key", v("another"))]),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => call(binding, "sync", [])) |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => load) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(binding, "session"), "inventory"), absent],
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
          "source wiring reaches actual Work screen, existing capture reader and normal review controls",
        ),
        v(fn() -> V {
          promise(() => {
            let group_15976 : V = wait(() => {
              call(global_value("Promise"), "all", [
                call(
                  sequence([
                    v("./main/cowork_surface.mbt"),
                    v("./bootstrap.js"),
                    v("../../gateway/server/cowork_procedures.mbt"),
                    v("../../gateway/server/request.mbt"),
                  ]),
                  "map",
                  [
                    v(fn(path : V) -> V {
                      return invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [
                          make(global_value("URL"), [
                            path,
                            prop(prop(api_bindings, "meta"), "url"),
                          ]),
                          v("utf8"),
                        ],
                      )
                    }),
                  ],
                ),
              ])
            })
            let surface_source : V = opt(group_15976, "0")
            let bootstrap : V = opt(group_15976, "1")
            let gateway : V = opt(group_15976, "2")
            let route : V = opt(group_15976, "3")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  surface_source,
                  make(global_value("RegExp"), [
                    v("render_cowork_procedures\\(model\\)"),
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
                  surface_source,
                  make(global_value("RegExp"), [
                    v(
                      "on_input=value => dispatch\\(SetCoworkComposer\\(value\\)\\)",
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
                  bootstrap,
                  make(global_value("RegExp"), [
                    v("installProcedures\\(document\\)"),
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
                  gateway,
                  make(global_value("RegExp"), [
                    v(
                      "@book_learning.capture\\(binding, current_time_ms\\(\\)\\)",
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
                  gateway,
                  make(global_value("RegExp"), [
                    v("self.sessions.get\\(session_key\\)"),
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
                  gateway,
                  make(global_value("RegExp"), [
                    v("self.auth.token is Some\\(token\\)"),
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
                  route,
                  make(global_value("RegExp"), [
                    v(
                      "self.handle_cowork_procedures\\(w, session_key.to_owned\\(\\)\\)",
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
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
