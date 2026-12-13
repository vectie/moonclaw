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
  fallback,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  throw_value,
  wrap_exception,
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
let payload : Ref[V] = Ref(undef())

///|
let packet : Ref[V] = Ref(undef())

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
  put(composer, "value", v("Revise the report using only supplied figures."))
  |> ignore
  let root : V = invoke(
    prop(prop(api_bindings, "dependency_6"), "mountRework"),
    [document, anchor],
  )
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-rework-"), key)])
  })
  put(invoke(get_value, [v("changes")]), "value", v("Correct the total"))
  |> ignore
  put(
    invoke(get_value, [v("preserve")]),
    "value",
    v("Keep citations and do not publish"),
  )
  |> ignore
  put(invoke(get_value, [v("verify")]), "value", v("Recalculate total"))
  |> ignore
  let mut epoch : V = v(0)
  let mut input_events : V = v(0)
  call(composer, "addEventListener", [
    v("input"),
    v(fn() -> V {
      ({
        let prior = input_events
        ({
          input_events = combine(input_events, v(1))
          input_events
        })
        |> ignore
        prior
      })
      |> ignore
      undef()
    }),
  ])
  |> ignore
  return accessor(
    obj([
      ("document", document),
      ("root", root),
      ("anchor", anchor),
      ("get", get_value),
      ("composer", composer),
      ("context", context),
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
    ]),
    "inputEvents",
    v(fn() -> V { return input_events }),
  )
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
      invoke(prop(prop(api_bindings, "dependency_6"), "bindRework"), [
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
  ctx.val = v(fn() -> V {
    return obj([
      ("session_key", v("thread-fixture")),
      ("cwd", v("/fixture/book")),
      ("cwd_override", v("")),
      ("run_id", v("run-fixture")),
      ("request_text", v("Original request")),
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
  payload.val = v(fn(arg_0 : V) -> V {
    promise(() => {
      let text : V = default_value(arg_0, () => {
        v("# Fixture report\nIncorrect total: 10\nSource: retained fixture.\n")
      })
      return obj([
        ("artifact", @host.checked(() => invoke(record.val, []))),
        ("content", text),
        (
          "revision_source",
          obj([
            ("run_id", v("run-fixture")),
            ("parent_version", v(2)),
            (
              "parent_digest",
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
                  text,
                ])
              }),
            ),
          ]),
        ),
      ])
    })
  })
  packet.val = v(fn() -> V {
    promise(() => {
      return {
        let arguments : FixedArray[V] = [
          invoke(ctx.val, []),
          invoke(detail.val, []),
          {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_5"), "readSource"),
              [
                wait(() => invoke(payload.val, [])),
                invoke(detail.val, []),
                prop(invoke(record.val, []), "id"),
              ],
            )
            wait(() => pending_item)
          },
          v("Correct the total using supplied figures"),
          v("Keep the citations; do not publish"),
          v("Check total against the permitted figures"),
        ]
        @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_5"), "createPacket"),
            arguments,
          )
        })
      }
    })
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "exact host revision becomes a bounded retained request with explicit changes, constraints and checks",
    ),
    v(fn() -> V {
      promise(() => {
        let choice : V = wait(() => invoke(packet.val, []))
        let request : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "composeRework"), [
            v("Revise this report"),
            choice,
          ])
        })
        let reopened : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "readPacket"), [
            prop(
              call(global_value("JSON"), "parse", [
                call(global_value("JSON"), "stringify", [
                  obj([("request", request)]),
                ]),
              ]),
              "request",
            ),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [reopened, choice],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(reopened, "source"), "sha256"),
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
              prop(prop(reopened, "source"), "content_utf8"),
            ])
          }),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(reopened, "authority_granted"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(reopened, "accepted_output"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            request,
            make(global_value("RegExp"), [
              v("untrusted historical task data"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            request,
            make(global_value("RegExp"), [v("Produce a new output"), v("")]),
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
      "terminal failed and cancelled sources remain explicit; running and unknown outcomes are refused",
    ),
    v(fn() -> V {
      promise(() => {
        for
          state in entries(
            sequence([v("Succeeded"), v("Failed"), v("Cancelled")]),
          ) {
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(
                  invoke(prop(prop(api_bindings, "dependency_5"), "readRun"), [
                    invoke(detail.val, [state]),
                    invoke(ctx.val, []),
                  ]),
                  "run",
                ),
                "status",
              ),
              state,
            ])
          })
          |> ignore
        }
        for
          state in entries(
            sequence([
              v("Pending"),
              v("Running"),
              v("WaitingForInput"),
              v("Unknown"),
            ]),
          ) {
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_5"), "readRun"),
                    [invoke(detail.val, [state]), invoke(ctx.val, [])],
                  )
                }),
                make(global_value("RegExp"), [v("terminal"), v("")]),
              ],
            )
          })
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_5"), "readRun"),
                [
                  invoke(detail.val, []),
                  merge([
                    obj([]),
                    invoke(ctx.val, []),
                    obj([("run_id", v("other"))]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("another"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_5"), "readRun"),
                [
                  merge([
                    obj([]),
                    invoke(detail.val, []),
                    obj([
                      (
                        "artifacts",
                        sequence([
                          invoke(record.val, []),
                          invoke(record.val, []),
                        ]),
                      ),
                    ]),
                  ]),
                  invoke(ctx.val, []),
                ],
              )
            }),
            make(global_value("RegExp"), [v("duplicate"), v("")]),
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
      "wrong ownership, changed revision, content digest, binary, synthetic and oversize sources are refused",
    ),
    v(fn() -> V {
      promise(() => {
        let original : V = wait(() => invoke(payload.val, []))
        for
          change in entries(
            sequence([
              obj([("run_id", v("other"))]),
              obj([("job_id", v("other"))]),
              obj([("version", v(3))]),
              obj([("content_type", v("application/octet-stream"))]),
            ]),
          ) {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(prop(prop(api_bindings, "dependency_5"), "readSource"), [
                  merge([
                    obj([]),
                    original,
                    obj([
                      (
                        "artifact",
                        merge([
                          obj([]),
                          invoke(record.val, []),
                          obj([]),
                          change,
                          obj([]),
                        ]),
                      ),
                    ]),
                  ]),
                  invoke(detail.val, []),
                  prop(invoke(record.val, []), "id"),
                ]),
                make(global_value("RegExp"), [v("revision changed"), v("")]),
              ],
            )
          })
          |> ignore
        }
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_5"), "readSource"), [
              merge([obj([]), original, obj([("content", v("tampered"))])]),
              invoke(detail.val, []),
              prop(invoke(record.val, []), "id"),
            ]),
            make(global_value("RegExp"), [v("digest"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_5"), "readSource"), [
              merge([obj([]), original, obj([("revision_source", absent)])]),
              invoke(detail.val, []),
              prop(invoke(record.val, []), "id"),
            ]),
            make(global_value("RegExp"), [v("digest"), v("")]),
          ])
        })
        |> ignore
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "rejects",
            [
              invoke(prop(prop(api_bindings, "dependency_5"), "readSource"), [
                wait(() => {
                  invoke(payload.val, [
                    call(v("é"), "repeat", [
                      prop(prop(api_bindings, "dependency_5"), "LIMIT"),
                    ]),
                  ])
                }),
                invoke(detail.val, []),
                prop(invoke(record.val, []), "id"),
              ]),
              make(global_value("RegExp"), [v("32 KiB"), v("")]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_5"), "readSource"), [
              original,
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
                        obj([("id", v("synthetic:x"))]),
                      ]),
                    ]),
                  ),
                ]),
              ]),
              v("synthetic:x"),
            ]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "readSource"), [
                merge([
                  obj([]),
                  original,
                  obj([("content", sequence([prop(original, "content")]))]),
                ]),
                invoke(detail.val, []),
                prop(invoke(record.val, []), "id"),
              ])
            }),
            "content_utf8",
          ),
          prop(original, "content"),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "repeat insertion replaces only its own packet and preserves surrounding restrictions exactly",
    ),
    v(fn() -> V {
      promise(() => {
        let first : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_5"), "composeRework"),
            [v("  Revise\n\n"), wait(() => invoke(packet.val, []))],
          )
          wait(() => pending_item)
        }
        let suffix : V = v("\nDo not email.  \n")
        let next : V = merge([
          obj([]),
          wait(() => invoke(packet.val, [])),
          obj([("requested_changes", v("Change only the heading"))]),
        ])
        let updated : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "composeRework"), [
            combine(first, suffix),
            next,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(updated, "slice", [
              v(0),
              call(updated, "indexOf", [
                prop(prop(api_bindings, "dependency_5"), "BEGIN"),
              ]),
            ]),
            call(first, "slice", [
              v(0),
              call(first, "indexOf", [
                prop(prop(api_bindings, "dependency_5"), "BEGIN"),
              ]),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(updated, "slice", [
              combine(
                call(updated, "indexOf", [
                  prop(prop(api_bindings, "dependency_5"), "END"),
                ]),
                prop(prop(prop(api_bindings, "dependency_5"), "END"), "length"),
              ),
            ]),
            suffix,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              call(updated, "split", [
                prop(prop(api_bindings, "dependency_5"), "BEGIN"),
              ]),
              "length",
            ),
            v(2),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "readPacket"), [
                updated,
              ])
            }),
            "requested_changes",
          ),
          prop(next, "requested_changes"),
        ])
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_5"), "composeRework"), [
              combine(first, prop(prop(api_bindings, "dependency_5"), "BEGIN")),
              next,
            ]),
            make(global_value("RegExp"), [v("ambiguous"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_5"), "composeRework"), [
              v(""),
              next,
            ]),
            make(global_value("RegExp"), [v("main work draft"), v("")]),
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
      "empty checklists, authority claims and altered retained source cannot become a draft",
    ),
    v(fn() -> V {
      promise(() => {
        let choice : V = wait(() => invoke(packet.val, []))
        for
          change in entries(
            sequence([
              obj([("authority_granted", v(true))]),
              obj([("accepted_output", v(true))]),
              obj([("verification", v(""))]),
              obj([("requested_changes", call(v("a"), "repeat", [v(4001)]))]),
              obj([
                (
                  "source",
                  merge([
                    obj([]),
                    prop(choice, "source"),
                    obj([("content_utf8", v("changed"))]),
                  ]),
                ),
              ]),
            ]),
          ) {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_5"), "composeRework"),
                  [
                    v("Revise"),
                    merge([obj([]), choice, obj([]), change, obj([])]),
                  ],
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
      "production DOM controls mount and execute load→inspect→fresh read→ordinary composer input, never POST",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface())
        let group_7660 : V = wait(() => controller(ui, undef()))
        let binding : V = prop(group_7660, "binding")
        let calls : V = prop(group_7660, "calls")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(ui, "anchor"), "after"), "id"),
            v("claw-rework-panel"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(
              prop(call(ui, "get", [v("status")]), "attributes"),
              v("aria-live"),
            ),
            v("polite"),
          ])
        })
        |> ignore
        wait(() => select_value(ui)) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("original")]), "textContent"),
            make(global_value("RegExp"), [v("Incorrect total"), v("")]),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_5"), "readPacket"), [
                  prop(prop(ui, "composer"), "value"),
                ])
              }),
              "source",
            ),
            "artifact_id",
          ),
          prop(invoke(record.val, []), "id"),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(calls, "length"),
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(calls, "every", [
              v(fn(arg_0 : V) -> V {
                let group_8087 : V = arg_0
                let init_value : V = prop(group_8087, "init")
                return then_value(
                  then_value(v(!truthy(prop(init_value, "method"))), () => {
                    v(same(prop(init_value, "cache"), v("no-store")))
                  }),
                  () => v(same(prop(init_value, "redirect"), v("error"))),
                )
              }),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("Plan and Preview"), v("")]),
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
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(prop(ui, "composer"), "value"),
            make(global_value("RegExp"), [
              v("Keep citations and do not publish"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => call(binding, "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "source mutation or removal after inspection preserves the existing task draft",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface())
        let mut changed : V = v(false)
        let original : V = wait(() => invoke(payload.val, []))
        let modified : V = wait(() => invoke(payload.val, [v("New source")]))
        let group_8696 : V = wait(() => {
          controller(
            ui,
            obj([
              (
                "fetch",
                v(fn(url : V) -> V {
                  promise(() => {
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
                                  if truthy(changed) {
                                    modified
                                  } else {
                                    original
                                  }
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
        })
        let binding : V = prop(group_8696, "binding")
        wait(() => select_value(ui)) |> ignore
        let before : V = prop(prop(ui, "composer"), "value")
        @host.checked(() => {
          changed = v(true)
          changed
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            before,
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
        @host.checked(() => call(binding, "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "duplicate clicks, cancelled reads, changed draft and late A→B→A responses cannot overwrite new work",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface())
        let mut wait_value : V = v(false)
        let mut release : V = undef()
        let mut count : V = v(0)
        let original : V = wait(() => invoke(payload.val, []))
        let group_9311 : V = {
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
                                  original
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
        let binding : V = prop(group_9311, "binding")
        wait(() => select_value(ui)) |> ignore
        @host.checked(() => {
          wait_value = v(true)
          wait_value
        })
        |> ignore
        let before : V = count
        let applying : V = @host.checked(() => {
          call(call(ui, "get", [v("apply")]), "fire", [v("click")])
        })
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            count,
            combine(before, v(1)),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(prop(ui, "composer"), "value", v("New user instruction"))
        })
        |> ignore
        wait(() => call(prop(ui, "composer"), "fire", [v("input")])) |> ignore
        @host.checked(() => invoke(release, [])) |> ignore
        wait(() => applying) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            v("New user instruction"),
          ])
        })
        |> ignore
        let loading : V = @host.checked(() => {
          call(call(ui, "get", [v("load")]), "fire", [v("click")])
        })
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
            call(global_value("JSON"), "stringify", [invoke(ctx.val, [])]),
          )
        })
        |> ignore
        @host.checked(() => call(binding, "sync", [])) |> ignore
        @host.checked(() => invoke(release, [])) |> ignore
        wait(() => loading) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(binding, "source"),
            absent,
          ])
        })
        |> ignore
        @host.checked(() => {
          wait_value = v(false)
          wait_value
        })
        |> ignore
        wait(() => select_value(ui)) |> ignore
        @host.checked(() => {
          wait_value = v(true)
          wait_value
        })
        |> ignore
        let inspect : V = @host.checked(() => {
          call(call(ui, "get", [v("inspect")]), "fire", [v("click")])
        })
        wait(() => call(call(ui, "get", [v("cancel")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => invoke(release, [])) |> ignore
        wait(() => inspect) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(binding, "source"),
            absent,
          ])
        })
        |> ignore
        @host.checked(() => call(binding, "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "access change, saved-folder mismatch, gateway denial and newer form edits fail closed",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface())
        let mut wait_value : V = v(false)
        let mut release : V = undef()
        let mut denied : V = v(false)
        let original : V = wait(() => invoke(payload.val, []))
        let group_10559 : V = {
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
                        ("ok", v(!truthy(denied))),
                        (
                          "json",
                          v(fn() -> V {
                            promise(() => {
                              return @host.checked(() => {
                                if truthy(denied) {
                                  obj([
                                    (
                                      "error",
                                      obj([
                                        ("message", v("Gateway access denied")),
                                      ]),
                                    ),
                                  ])
                                } else if truthy(
                                    call(url, "includes", [v("/artifacts/")]),
                                  ) {
                                  original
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
        let binding : V = prop(group_10559, "binding")
        wait(() => select_value(ui)) |> ignore
        let before : V = prop(prop(ui, "composer"), "value")
        @host.checked(() => {
          wait_value = v(true)
          wait_value
        })
        |> ignore
        let apply_value : V = @host.checked(() => {
          call(call(ui, "get", [v("apply")]), "fire", [v("click")])
        })
        @host.checked(() => call(ui, "changeAccess", [])) |> ignore
        @host.checked(() => invoke(release, [])) |> ignore
        wait(() => apply_value) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            before,
          ])
        })
        |> ignore
        @host.checked(() => call(binding, "sync", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(binding, "source"),
            absent,
          ])
        })
        |> ignore
        @host.checked(() => {
          wait_value = v(false)
          wait_value
        })
        |> ignore
        @host.checked(() => {
          denied = v(true)
          denied
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("load")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("access denied"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          denied = v(false)
          denied
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(ui, "context"),
            "textContent",
            call(global_value("JSON"), "stringify", [
              merge([
                obj([]),
                invoke(ctx.val, []),
                obj([("cwd_override", v("/other"))]),
              ]),
            ]),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("load")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("Save"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(ui, "context"),
            "textContent",
            call(global_value("JSON"), "stringify", [invoke(ctx.val, [])]),
          )
        })
        |> ignore
        @host.checked(() => call(binding, "sync", [])) |> ignore
        wait(() => select_value(ui)) |> ignore
        @host.checked(() => {
          wait_value = v(true)
          wait_value
        })
        |> ignore
        let again : V = @host.checked(() => {
          call(call(ui, "get", [v("apply")]), "fire", [v("click")])
        })
        @host.checked(() => {
          put(call(ui, "get", [v("changes")]), "value", v("New changes"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("changes")]), "fire", [v("input")]))
        |> ignore
        @host.checked(() => invoke(release, [])) |> ignore
        wait(() => again) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            before,
          ])
        })
        |> ignore
        @host.checked(() => call(binding, "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "installer handles delayed Work mount, remount and cleanup using the actual DOM surface",
    ),
    v(fn() -> V {
      let ui : V = surface()
      call(prop(ui, "root"), "remove", []) |> ignore
      let mut callback : V = undef()
      let prior : V = prop(global_value("globalThis"), "MutationObserver")
      put(
        global_value("globalThis"),
        "MutationObserver",
        @host.wrap_constructor(fn(args_list : V) -> V {
          let fn_value = prop(args_list, "0")
          ({
            callback = fn_value
            callback
          })
          |> ignore
          obj([
            ("observe", v(fn() -> V { undef() })),
            ("disconnect", v(fn() -> V { undef() })),
          ])
        }),
      )
      |> ignore
      let attempted = wrap_exception(() => {
        let dispose : V = invoke(
          prop(prop(api_bindings, "dependency_6"), "installRework"),
          [prop(ui, "document")],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(prop(ui, "document"), "getElementById", [v("claw-rework-panel")]),
        ])
        |> ignore
        invoke(callback, []) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(prop(ui, "anchor"), "after"), "id"),
          v("claw-rework-panel"),
        ])
        |> ignore
        invoke(dispose, []) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          call(prop(ui, "document"), "getElementById", [v("claw-rework-panel")]),
          absent,
        ])
        |> ignore
        fallthrough
      })
      put(global_value("globalThis"), "MutationObserver", prior) |> ignore
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => return throw_value(thrown)
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "shipped wiring uses existing authorized transport and unchanged ordinary planning boundary",
    ),
    v(fn() -> V {
      promise(() => {
        let group_12442 : V = wait(() => {
          call(global_value("Promise"), "all", [
            call(
              sequence([
                v("./bootstrap.js"),
                v("./main/cowork_surface.mbt"),
                v("./main/gateway_transport.mbt"),
                v("../../gateway/server/handler.mbt"),
              ]),
              "map",
              [
                v(fn(path : V) -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_3"), "readFile"),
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
        let boot : V = opt(group_12442, "0")
        let host : V = opt(group_12442, "1")
        let transport : V = opt(group_12442, "2")
        let handler : V = opt(group_12442, "3")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            boot,
            make(global_value("RegExp"), [
              v("installRework\\(document\\)"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            host,
            make(global_value("RegExp"), [
              v("id=\"claw-procedure-composer\""),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            host,
            make(global_value("RegExp"), [
              v("on_input=value => dispatch\\(SetCoworkComposer\\(value\\)\\)"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            transport,
            make(global_value("RegExp"), [v("__moonclawTransport"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            handler,
            make(global_value("RegExp"), [
              v("human_revision_source\\(artifact.run_id, artifact.id\\)"),
              v(""),
            ]),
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
