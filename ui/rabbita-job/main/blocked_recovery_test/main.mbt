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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  then_value,
  default_value,
  optional_method,
  optional_invoke,
  optional_lookup,
  wait,
  promise,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let checkpoint : Ref[V] = Ref(undef())

///|
let context : Ref[V] = Ref(undef())

///|
let fixture : Ref[V] = Ref(undef())

///|
#export_name("base__Node__Object__0")
pub fn node_init(receiver : V) -> V {
  put(receiver, "value", v("")) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "isConnected", v(true)) |> ignore
  put(receiver, "events", make(global_value("Map"), [])) |> ignore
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
#export_name("method__Node__fire__1")
pub fn node_fire(receiver : V, type_value : V) -> V {
  promise(() => {
    return @host.checked(() => {
      optional_invoke(call(prop(receiver, "events"), "get", [type_value]), [])
    })
  })
}

///|
fn surface(arg_0 : V) -> V {
  let storage : V = default_value(arg_0, () => make(global_value("Map"), []))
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
  ])
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-recovery-"), key)])
  })
  put(
    invoke(get_value, [v("context")]),
    "textContent",
    call(global_value("JSON"), "stringify", [invoke(context.val, [])]),
  )
  |> ignore
  let mut epoch : V = v(0)
  return obj([
    ("document", document),
    ("get", get_value),
    (
      "storage",
      obj([
        ("getItem", v(fn(key : V) -> V { return call(storage, "get", [key]) })),
        (
          "setItem",
          v(fn(key : V, value : V) -> V {
            return call(storage, "set", [key, value])
          }),
        ),
      ]),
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
let ok : Ref[V] = Ref(undef())

///|
let acknowledgement : Ref[V] = Ref(undef())

///|
fn answer(ui : V, arg_1 : V) -> V {
  promise(() => {
    let text : V = default_value(arg_1, () => {
      v("Use verified date. Do not publish.")
    })
    @host.checked(() => put(call(ui, "get", [v("answer")]), "value", text))
    |> ignore
    wait(() => call(call(ui, "get", [v("answer")]), "fire", [v("input")]))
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
      prop(prop(api_bindings, "dependency_1"), "webcrypto"),
    )
    |> ignore
  }
  checkpoint.val = v(fn(char : V) -> V {
    return combine(v("sha256:"), call(char, "repeat", [v(64)]))
  })
  context.val = v(fn() -> V {
    return obj([
      ("session_key", v("work:fixture")),
      ("cwd", v("/fixture/book")),
      ("cwd_override", v("")),
      ("run_id", v("run-fixture")),
    ])
  })
  fixture.val = v(fn(arg_0 : V) -> V {
    let patch : V = default_value(arg_0, () => obj([]))
    return merge([
      obj([("contract_version", v("moonclaw.blocked-recovery.v1"))]),
      invoke(context.val, []),
      obj([
        ("job_id", v("job-fixture")),
        ("status", v("WaitingForInput")),
        ("observed_at", v(1000)),
        ("checkpoint", invoke(checkpoint.val, [v("a")])),
        ("can_resume", v(true)),
        ("resume_receipt", absent),
        ("launch_pending", v(false)),
        (
          "steps",
          sequence([
            obj([
              ("id", v("completed")),
              ("step_id", v("read-sources")),
              ("status", v("Succeeded")),
              ("summary", sequence([v("Source list retained")])),
              ("error", sequence([])),
            ]),
            obj([
              ("id", v("waiting")),
              ("step_id", v("missing-date")),
              ("status", v("WaitingForInput")),
              ("summary", sequence([v("Which date should the report use?")])),
              ("error", sequence([])),
            ]),
          ]),
        ),
        (
          "artifacts",
          sequence([
            obj([
              ("id", v("artifact")),
              ("logical_key", sequence([v("source-list")])),
              ("version", v(2)),
            ]),
          ]),
        ),
        ("guidance", v("Supply missing input within existing scope")),
      ]),
      patch,
      obj([]),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "recovery combines retained completion, exact artifact revision and the missing input",
    ),
    v(fn() -> V {
      let value : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "readRecovery"),
        [invoke(fixture.val, []), invoke(context.val, [])],
      )
      let text : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "describeRecovery"),
        [value],
      )
      call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
        text,
        make(global_value("RegExp"), [
          v("Retained completed work: read-sources"),
          v(""),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
        text,
        make(global_value("RegExp"), [
          v("Needs your input: missing-date"),
          v(""),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
        text,
        make(global_value("RegExp"), [v("source-list @2"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
        text,
        make(global_value("RegExp"), [v("1970-01-01T00:00:01.000Z"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
        text,
        make(global_value("RegExp"), [v("does not establish acceptance"), v("")]),
      ])
      |> ignore
      for
        patch in entries(
          sequence([
            obj([("run_id", v("other"))]),
            obj([("session_key", v("other"))]),
            obj([("cwd", v("/other"))]),
            obj([("checkpoint", v("made-up"))]),
            obj([("status", v("Unknown"))]),
            obj([("can_resume", v(true)), ("steps", sequence([]))]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_3"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_5"), "readRecovery"),
              [invoke(fixture.val, [patch]), invoke(context.val, [])],
            )
          }),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "saved checkpoint answer survives reload; a newer wait requires explicit review and re-scoping",
    ),
    v(fn() -> V {
      let session : V = make(
        prop(prop(api_bindings, "dependency_5"), "BlockedRecovery"),
        [],
      )
      call(session, "observe", [
        invoke(fixture.val, []),
        invoke(context.val, []),
      ])
      |> ignore
      call(session, "edit", [v("Use 12 October. Do not publish.")]) |> ignore
      let reopened : V = make(
        prop(prop(api_bindings, "dependency_5"), "BlockedRecovery"),
        [
          call(global_value("JSON"), "parse", [
            call(global_value("JSON"), "stringify", [prop(session, "state")]),
          ]),
        ],
      )
      call(reopened, "observe", [
        invoke(fixture.val, [
          obj([("checkpoint", invoke(checkpoint.val, [v("b")]))]),
        ]),
        invoke(context.val, []),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "throws", [
        v(fn() -> V { return call(reopened, "request", []) }),
        make(global_value("RegExp"), [v("checkpoint changed"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
        prop(prop(reopened, "state"), "draft"),
        prop(prop(session, "state"), "draft"),
      ])
      |> ignore
      call(reopened, "adopt", []) |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "deepEqual", [
        call(reopened, "request", []),
        obj([
          ("content", prop(prop(session, "state"), "draft")),
          ("expected_checkpoint", invoke(checkpoint.val, [v("b")])),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "uncertain acknowledgement reconciles the recorded original answer and refuses blind replay",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_5"), "BlockedRecovery"), [])
        })
        @host.checked(() => {
          call(session, "observe", [
            invoke(fixture.val, []),
            invoke(context.val, []),
          ])
        })
        |> ignore
        @host.checked(() => call(session, "edit", [v("Use verified date")]))
        |> ignore
        call(session, "sending", [wait(() => call(session, "prepare", []))])
        |> ignore
        let reopened : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_5"), "BlockedRecovery"), [
            prop(session, "state"),
          ])
        })
        call(reopened, "observe", [
          invoke(fixture.val, [
            obj([
              (
                "checkpoint",
                @host.checked(() => invoke(checkpoint.val, [v("b")])),
              ),
              (
                "resume_receipt",
                obj([
                  ("checkpoint", sequence([invoke(checkpoint.val, [v("a")])])),
                  (
                    "content_digest",
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "sha256"),
                        [v("Use verified date")],
                      )
                    }),
                  ),
                  ("message_id", v("saved")),
                ]),
              ),
            ]),
          ]),
          invoke(context.val, []),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(reopened, "state"), "phase"),
            v("submitted"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "throws", [
            v(fn() -> V { return call(reopened, "request", []) }),
            make(global_value("RegExp"), [v("checkpoint changed"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(reopened, "state"), "draft"),
            v("Use verified date"),
          ])
        })
        |> ignore
        @host.checked(() => call(reopened, "adopt", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(reopened, "state"), "phase"),
            v("draft"),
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
      "an unresolved send can only retry the identical conditional checkpoint and text",
    ),
    v(fn() -> V {
      let session : V = make(
        prop(prop(api_bindings, "dependency_5"), "BlockedRecovery"),
        [],
      )
      call(session, "observe", [
        invoke(fixture.val, []),
        invoke(context.val, []),
      ])
      |> ignore
      call(session, "edit", [v("Original answer")]) |> ignore
      let request : V = call(session, "request", [])
      call(session, "sending", []) |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "throws", [
        v(fn() -> V { return call(session, "edit", [v("Changed answer")]) }),
        make(global_value("RegExp"), [v("Reconcile"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "throws", [
        v(fn() -> V { return call(session, "adopt", []) }),
        make(global_value("RegExp"), [v("uncertain"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "deepEqual", [
        call(session, "request", []),
        request,
      ])
      |> ignore
      call(session, "observe", [
        invoke(fixture.val, [
          obj([("checkpoint", invoke(checkpoint.val, [v("b")]))]),
        ]),
        invoke(context.val, []),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_3"), "default"), "throws", [
        v(fn() -> V { return call(session, "request", []) }),
        make(global_value("RegExp"), [v("changed"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  ok.val = v(fn(value : V) -> V {
    return obj([
      ("ok", v(true)),
      ("json", v(fn() -> V { promise(() => { return value }) })),
    ])
  })
  acknowledgement.val = v(fn() -> V {
    return obj([
      (
        "session",
        obj([
          (
            "session",
            obj([("session_key", prop(invoke(context.val, []), "session_key"))]),
          ),
          (
            "linked_run",
            sequence([obj([("id", prop(invoke(context.val, []), "run_id"))])]),
          ),
        ]),
      ),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "shipped controls load actual recovery route, preserve answer on reopen, and conditionally resume same run",
    ),
    v(fn() -> V {
      promise(() => {
        let storage : V = @host.checked(() => make(global_value("Map"), []))
        let ui : V = @host.checked(() => surface(storage))
        let calls : V = sequence([])
        let fetch : V = v(fn(url : V, init_value : V) -> V {
          promise(() => {
            @host.checked(() => {
              call(calls, "push", [obj([("url", url), ("init", init_value)])])
            })
            |> ignore
            return @host.checked(() => {
              invoke(ok.val, [
                if truthy(call(url, "endsWith", [v("/recovery")])) {
                  invoke(fixture.val, [])
                } else {
                  invoke(acknowledgement.val, [])
                },
              ])
            })
          })
        })
        let mut binding : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
            [
              prop(ui, "document"),
              merge([obj([]), ui, obj([("fetch", fetch)])]),
            ],
          )
        })
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        wait(() => answer(ui, undef())) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(calls, "length"),
            v(1),
            v("Typing and checkpoint reading never start execution"),
          ])
        })
        |> ignore
        @host.checked(() => call(binding, "dispose", [])) |> ignore
        @host.checked(() => {
          binding = invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
            [
              prop(ui, "document"),
              merge([obj([]), ui, obj([("fetch", fetch)])]),
            ],
          )
          binding
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(call(ui, "get", [v("answer")]), "value"),
            v("Use verified date. Do not publish."),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("resume")]), "fire", [v("click")]))
        |> ignore
        let posts : V = @host.checked(() => {
          call(calls, "filter", [
            v(fn(call_value : V) -> V {
              return v(
                same(prop(prop(call_value, "init"), "method"), v("POST")),
              )
            }),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(posts, "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(lookup(posts, v(0)), "url"),
            v(
              "http://fixture/v1/cowork/sessions/work%3Afixture/runs/run-fixture/resume",
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_3"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [
                prop(prop(lookup(posts, v(0)), "init"), "body"),
              ]),
              obj([
                ("content", v("Use verified date. Do not publish.")),
                ("expected_checkpoint", invoke(checkpoint.val, [v("a")])),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(prop(binding, "session"), "state"), "phase"),
            v("submitted"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(call(ui, "get", [v("resume")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("resume")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(
              call(calls, "filter", [
                v(fn(call_value : V) -> V {
                  return v(
                    same(prop(prop(call_value, "init"), "method"), v("POST")),
                  )
                }),
              ]),
              "length",
            ),
            v(1),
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
      "newer wait between inspect and submit prevents POST and keeps answer until deliberate re-review",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        let mut snapshot : V = @host.checked(() => invoke(fixture.val, []))
        let mut posts : V = v(0)
        let fetch : V = v(fn(_url : V, init_value : V) -> V {
          promise(() => {
            if truthy(v(same(prop(init_value, "method"), v("POST")))) {
              ({
                let prior = posts
                ({
                  posts = combine(posts, v(1))
                  posts
                })
                |> ignore
                prior
              })
              |> ignore
            }
            return @host.checked(() => invoke(ok.val, [snapshot]))
          })
        })
        let binding : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
            [
              prop(ui, "document"),
              merge([obj([]), ui, obj([("fetch", fetch)])]),
            ],
          )
        })
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        wait(() => answer(ui, undef())) |> ignore
        @host.checked(() => {
          snapshot = invoke(fixture.val, [
            obj([("checkpoint", invoke(checkpoint.val, [v("b")]))]),
          ])
          snapshot
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("resume")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            posts,
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("checkpoint changed"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(call(ui, "get", [v("answer")]), "value"),
            v("Use verified date. Do not publish."),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("adopt")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(prop(binding, "session"), "state"), "checkpoint"),
            invoke(checkpoint.val, [v("b")]),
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
      "lost POST acknowledgement is retained across reload and reconciles without a replacement run",
    ),
    v(fn() -> V {
      promise(() => {
        let storage : V = @host.checked(() => make(global_value("Map"), []))
        let ui : V = @host.checked(() => surface(storage))
        let mut posts : V = v(0)
        let mut snapshot : V = @host.checked(() => invoke(fixture.val, []))
        let fetch : V = v(fn(_url : V, init_value : V) -> V {
          promise(() => {
            if truthy(v(same(prop(init_value, "method"), v("POST")))) {
              ({
                let prior = posts
                ({
                  posts = combine(posts, v(1))
                  posts
                })
                |> ignore
                prior
              })
              |> ignore
              ({
                snapshot = invoke(fixture.val, [
                  obj([
                    (
                      "checkpoint",
                      @host.checked(() => invoke(checkpoint.val, [v("b")])),
                    ),
                    (
                      "resume_receipt",
                      obj([
                        (
                          "checkpoint",
                          sequence([invoke(checkpoint.val, [v("a")])]),
                        ),
                        (
                          "content_digest",
                          wait(() => {
                            invoke(
                              prop(prop(api_bindings, "dependency_2"), "sha256"),
                              [v("Use verified date. Do not publish.")],
                            )
                          }),
                        ),
                        ("message_id", v("saved")),
                      ]),
                    ),
                  ]),
                ])
                snapshot
              })
              |> ignore
              return @host.reject(
                make(global_value("Error"), [v("connection lost")]),
              )
            }
            return @host.checked(() => invoke(ok.val, [snapshot]))
          })
        })
        let mut binding : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
            [
              prop(ui, "document"),
              merge([obj([]), ui, obj([("fetch", fetch)])]),
            ],
          )
        })
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        wait(() => answer(ui, undef())) |> ignore
        wait(() => call(call(ui, "get", [v("resume")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(prop(binding, "session"), "state"), "phase"),
            v("uncertain"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("may have reached"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => call(binding, "dispose", [])) |> ignore
        @host.checked(() => {
          binding = invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
            [
              prop(ui, "document"),
              merge([obj([]), ui, obj([("fetch", fetch)])]),
            ],
          )
          binding
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(prop(binding, "session"), "state"), "phase"),
            v("submitted"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            posts,
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("recorded this answer"), v("")]),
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
      "repeated clicks share one request and cancel during POST never claims execution stopped",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        let mut release : V = undef()
        let mut posts : V = v(0)
        let fetch : V = v(fn(_url : V, init_value : V) -> V {
          promise(() => {
            if truthy(v(same(prop(init_value, "method"), v("POST")))) {
              ({
                let prior = posts
                ({
                  posts = combine(posts, v(1))
                  posts
                })
                |> ignore
                prior
              })
              |> ignore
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
              return @host.checked(() => {
                invoke(ok.val, [invoke(acknowledgement.val, [])])
              })
            }
            return @host.checked(() => invoke(ok.val, [invoke(fixture.val, [])]))
          })
        })
        let binding : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
            [
              prop(ui, "document"),
              merge([obj([]), ui, obj([("fetch", fetch)])]),
            ],
          )
        })
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        wait(() => answer(ui, undef())) |> ignore
        let submit : V = @host.checked(() => {
          call(call(ui, "get", [v("resume")]), "fire", [v("click")])
        })
        while truthy(v(!truthy(release))) {
          wait(() => {
            make(global_value("Promise"), [
              v(fn(resolve : V) -> V {
                return invoke(global_value("setImmediate"), [resolve])
              }),
            ])
          })
          |> ignore
        }
        wait(() => call(call(ui, "get", [v("resume")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            posts,
            v(1),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("cancel")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("does not cancel execution"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => invoke(release, [])) |> ignore
        wait(() => submit) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(prop(binding, "session"), "state"), "phase"),
            v("uncertain"),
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
      "navigation and access changes discard stale reads without crossing answers between runs",
    ),
    v(fn() -> V {
      promise(() => {
        for change in entries(sequence([v("run"), v("access"), v("unmount")])) {
          let ui : V = @host.checked(() => surface(undef()))
          let mut release : V = undef()
          let mut hold : V = v(false)
          let fetch : V = v(fn() -> V {
            promise(() => {
              if truthy(hold) {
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
                invoke(ok.val, [invoke(fixture.val, [])])
              })
            })
          })
          let binding : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
              [
                prop(ui, "document"),
                merge([obj([]), ui, obj([("fetch", fetch)])]),
              ],
            )
          })
          wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
          |> ignore
          wait(() => answer(ui, undef())) |> ignore
          @host.checked(() => {
            hold = v(true)
            hold
          })
          |> ignore
          let read : V = @host.checked(() => {
            call(call(ui, "get", [v("refresh")]), "fire", [v("click")])
          })
          if truthy(v(same(change, v("run")))) {
            @host.checked(() => {
              put(
                call(ui, "get", [v("context")]),
                "textContent",
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    invoke(context.val, []),
                    obj([("run_id", v("other"))]),
                  ]),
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
          if truthy(v(same(change, v("unmount")))) {
            @host.checked(() => {
              put(call(ui, "get", [v("panel")]), "isConnected", v(false))
            })
            |> ignore
          }
          @host.checked(() => invoke(release, [])) |> ignore
          wait(() => read) |> ignore
          if truthy(v(same(change, v("run")))) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "equal",
                [prop(prop(prop(binding, "session"), "state"), "draft"), v("")],
              )
            })
            |> ignore
          }
          if truthy(v(same(change, v("access")))) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "equal",
                [prop(prop(binding, "session"), "snapshot"), absent],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "equal",
                [
                  prop(prop(prop(binding, "session"), "state"), "draft"),
                  v("Use verified date. Do not publish."),
                ],
              )
            })
            |> ignore
          }
          @host.checked(() => call(binding, "dispose", [])) |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "authentication, malformed evidence, mixed failures and offline storage fail visibly without mutation",
    ),
    v(fn() -> V {
      promise(() => {
        for
          response in entries(
            sequence([
              obj([
                ("ok", v(false)),
                (
                  "json",
                  v(fn() -> V {
                    promise(() => {
                      return obj([
                        (
                          "error",
                          obj([("message", v("Bearer token required"))]),
                        ),
                      ])
                    })
                  }),
                ),
              ]),
              invoke(ok.val, [
                invoke(fixture.val, [obj([("run_id", v("wrong"))])]),
              ]),
              invoke(ok.val, [
                invoke(fixture.val, [
                  obj([("can_resume", v(false)), ("status", v("Failed"))]),
                ]),
              ]),
            ]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          let calls : V = sequence([])
          let binding : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
              [
                prop(ui, "document"),
                merge([
                  obj([]),
                  ui,
                  obj([
                    (
                      "fetch",
                      v(fn(_url : V, init_value : V) -> V {
                        promise(() => {
                          @host.checked(() => call(calls, "push", [init_value]))
                          |> ignore
                          return response
                        })
                      }),
                    ),
                  ]),
                ]),
              ],
            )
          })
          wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
          |> ignore
          wait(() => answer(ui, undef())) |> ignore
          wait(() => call(call(ui, "get", [v("resume")]), "fire", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
              prop(
                call(calls, "filter", [
                  v(fn(call_value : V) -> V {
                    return v(same(prop(call_value, "method"), v("POST")))
                  }),
                ]),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
              prop(call(ui, "get", [v("answer")]), "value"),
              v("Use verified date. Do not publish."),
            ])
          })
          |> ignore
          @host.checked(() => call(binding, "dispose", [])) |> ignore
        }
        let ui : V = @host.checked(() => surface(undef()))
        @host.checked(() => {
          put(
            prop(ui, "storage"),
            "setItem",
            v(fn() -> V {
              return throw_value(make(global_value("Error"), [v("full")]))
            }),
          )
        })
        |> ignore
        let binding : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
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
                        return @host.checked(() => {
                          invoke(ok.val, [invoke(fixture.val, [])])
                        })
                      })
                    }),
                  ),
                ]),
              ]),
            ],
          )
        })
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        wait(() => answer(ui, undef())) |> ignore
        wait(() => call(call(ui, "get", [v("cancel")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("storage is unavailable"), v("")]),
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
      "feature is wired to existing Work surface, guarded resume handler, retained session and bootstrap",
    ),
    v(fn() -> V {
      promise(() => {
        let read : V = v(fn(path : V) -> V {
          return invoke(prop(prop(api_bindings, "dependency_4"), "readFile"), [
            make(global_value("URL"), [
              path,
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
          wait(() => invoke(read, [v("./main/cowork_surface.mbt")])),
          make(global_value("RegExp"), [
            v("render_cowork_blocked_recovery\\(model\\)"),
            v(""),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
          wait(() => invoke(read, [v("./bootstrap.js")])),
          make(global_value("RegExp"), [
            v("installBlockedRecovery\\(document\\)"),
            v(""),
          ]),
        ])
        |> ignore
        let handler : V = wait(() => {
          invoke(read, [v("../../gateway/server/cowork.mbt")])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
            handler,
            make(global_value("RegExp"), [
              v("session.linked_run_id == Some\\(run_id\\)"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
            handler,
            make(global_value("RegExp"), [v("actual == expected"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
            handler,
            make(global_value("RegExp"), [v("recovery_resume_pending"), v("")]),
          ])
        })
        |> ignore
        let part : V = @host.checked(() => {
          call(handler, "slice", [
            call(handler, "indexOf", [
              v("async fn Gateway::handle_cowork_resume_run"),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "ok", [
            v(
              number(call(part, "indexOf", [v("self.save_session_detail")])) <
              number(call(part, "indexOf", [v("self.launch_job_run")])),
            ),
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
      "two different answers for the same checkpoint are never falsely reconciled as this answer",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_5"), "BlockedRecovery"), [])
        })
        @host.checked(() => {
          call(session, "observe", [
            invoke(fixture.val, []),
            invoke(context.val, []),
          ])
        })
        |> ignore
        @host.checked(() => call(session, "edit", [v("Answer from this tab")]))
        |> ignore
        call(session, "sending", [wait(() => call(session, "prepare", []))])
        |> ignore
        call(session, "observe", [
          invoke(fixture.val, [
            obj([
              (
                "checkpoint",
                @host.checked(() => invoke(checkpoint.val, [v("b")])),
              ),
              (
                "resume_receipt",
                obj([
                  ("checkpoint", sequence([invoke(checkpoint.val, [v("a")])])),
                  (
                    "content_digest",
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "sha256"),
                        [v("Different answer from another tab")],
                      )
                    }),
                  ),
                  ("message_id", v("other")),
                ]),
              ),
            ]),
          ]),
          invoke(context.val, []),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(session, "state"), "phase"),
            v("superseded"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(session, "state"), "draft"),
            v("Answer from this tab"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "throws", [
            v(fn() -> V { return call(session, "request", []) }),
            make(global_value("RegExp"), [v("checkpoint changed"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => call(session, "adopt", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(session, "state"), "phase"),
            v("draft"),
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
      "receipt lookup requests the original checkpoint even after later resumptions",
    ),
    v(fn() -> V {
      promise(() => {
        let storage : V = @host.checked(() => make(global_value("Map"), []))
        let ui : V = @host.checked(() => surface(storage))
        let mut snapshot : V = @host.checked(() => invoke(fixture.val, []))
        let mut header : V = undef()
        let mut lose : V = v(true)
        let fetch : V = v(fn(_url : V, init_value : V) -> V {
          promise(() => {
            if truthy(
                then_value(v(same(prop(init_value, "method"), v("POST"))), () =>
                  lose),
              ) {
              @host.checked(() => {
                lose = v(false)
                lose
              })
              |> ignore
              return @host.reject(
                make(global_value("Error"), [v("lost acknowledgement")]),
              )
            }
            @host.checked(() => {
              header = optional_lookup(
                prop(init_value, "headers"),
                v("X-Moonclaw-Recovery-Checkpoint"),
              )
              header
            })
            |> ignore
            return @host.checked(() => invoke(ok.val, [snapshot]))
          })
        })
        let binding : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
            [
              prop(ui, "document"),
              merge([obj([]), ui, obj([("fetch", fetch)])]),
            ],
          )
        })
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        wait(() => answer(ui, undef())) |> ignore
        wait(() => call(call(ui, "get", [v("resume")]), "fire", [v("click")]))
        |> ignore
        ({
          snapshot = invoke(fixture.val, [
            obj([
              (
                "checkpoint",
                @host.checked(() => invoke(checkpoint.val, [v("c")])),
              ),
              (
                "resume_receipt",
                obj([
                  ("checkpoint", sequence([invoke(checkpoint.val, [v("a")])])),
                  (
                    "content_digest",
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "sha256"),
                        [v("Use verified date. Do not publish.")],
                      )
                    }),
                  ),
                  ("message_id", v("original")),
                ]),
              ),
            ]),
          ])
          snapshot
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            header,
            invoke(checkpoint.val, [v("a")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(prop(binding, "session"), "state"), "phase"),
            v("submitted"),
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
      "definite first-submit refusal retains editable answer while genuine transport uncertainty stays locked",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        let fetch : V = v(fn(_url : V, init_value : V) -> V {
          promise(() => {
            return @host.checked(() => {
              if truthy(v(same(prop(init_value, "method"), v("POST")))) {
                obj([
                  ("ok", v(false)),
                  (
                    "json",
                    v(fn() -> V {
                      promise(() => {
                        return obj([
                          (
                            "error",
                            obj([
                              ("code", v("resume_not_submitted")),
                              ("message", v("Checkpoint changed before submit")),
                            ]),
                          ),
                        ])
                      })
                    }),
                  ),
                ])
              } else {
                invoke(ok.val, [invoke(fixture.val, [])])
              }
            })
          })
        })
        let binding : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
            [
              prop(ui, "document"),
              merge([obj([]), ui, obj([("fetch", fetch)])]),
            ],
          )
        })
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        wait(() => answer(ui, undef())) |> ignore
        wait(() => call(call(ui, "get", [v("resume")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(prop(binding, "session"), "state"), "phase"),
            v("draft"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(call(ui, "get", [v("answer")]), "readOnly"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(call(ui, "get", [v("answer")]), "value"),
            v("Use verified date. Do not publish."),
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
      "request and saved answer digest use exactly the same normalized UTF-8 text",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_5"), "BlockedRecovery"), [])
        })
        @host.checked(() => {
          call(session, "observe", [
            invoke(fixture.val, []),
            invoke(context.val, []),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(session, "edit", [v("   Verified 世界\n ")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(call(session, "request", []), "content"),
            v("Verified 世界"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
          wait(() => call(session, "prepare", [])),
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "sha256"), [
              prop(call(session, "request", []), "content"),
            ])
          }),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "malformed receipts and an active launch cannot settle or unlock an uncertain answer",
    ),
    v(fn() -> V {
      promise(() => {
        let session : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_5"), "BlockedRecovery"), [])
        })
        @host.checked(() => {
          call(session, "observe", [
            invoke(fixture.val, []),
            invoke(context.val, []),
          ])
        })
        |> ignore
        @host.checked(() => call(session, "edit", [v("Original answer")]))
        |> ignore
        call(session, "sending", [wait(() => call(session, "prepare", []))])
        |> ignore
        for
          receipt in entries(
            sequence([
              obj([("checkpoint", sequence([invoke(checkpoint.val, [v("a")])]))]),
              obj([
                ("checkpoint", sequence([invoke(checkpoint.val, [v("a")])])),
                ("content_digest", v("invalid")),
                ("message_id", v("one")),
              ]),
              obj([
                ("checkpoint", sequence([invoke(checkpoint.val, [v("a")])])),
                (
                  "content_digest",
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_2"), "sha256"), [
                      v("Other"),
                    ])
                  }),
                ),
                ("message_id", v("")),
              ]),
              obj([
                ("checkpoint", v("invalid")),
                (
                  "content_digest",
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_2"), "sha256"), [
                      v("Other"),
                    ])
                  }),
                ),
                ("message_id", v("one")),
              ]),
            ]),
          ) {
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_3"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return call(session, "observe", [
                    invoke(fixture.val, [obj([("resume_receipt", receipt)])]),
                    invoke(context.val, []),
                  ])
                }),
                make(global_value("RegExp"), [
                  v("Invalid recovery receipt"),
                  v(""),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
              prop(prop(session, "state"), "phase"),
              v("uncertain"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_3"), "default"),
              "throws",
              [
                v(fn() -> V { return call(session, "adopt", []) }),
                make(global_value("RegExp"), [v("uncertain"), v("")]),
              ],
            )
          })
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "throws", [
            v(fn() -> V {
              return call(session, "observe", [
                invoke(fixture.val, [obj([("launch_pending", v(true))])]),
                invoke(context.val, []),
              ])
            }),
            make(global_value("RegExp"), [v("active launch"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(session, "state"), "phase"),
            v("uncertain"),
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
      "corrupt tab storage is preserved exactly and cannot be overwritten by refresh or submission",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        let mut writes : V = v(0)
        let mut posts : V = v(0)
        @host.checked(() => {
          put(
            prop(ui, "storage"),
            "getItem",
            v(fn() -> V { return v("{broken saved answer") }),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(ui, "storage"),
            "setItem",
            v(fn() -> V {
              ({
                let prior = writes
                ({
                  writes = combine(writes, v(1))
                  writes
                })
                |> ignore
                prior
              })
              |> ignore
              undef()
            }),
          )
        })
        |> ignore
        let binding : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "bindBlockedRecovery"),
            [
              prop(ui, "document"),
              merge([
                obj([]),
                ui,
                obj([
                  (
                    "fetch",
                    v(fn(_url : V, init_value : V) -> V {
                      promise(() => {
                        if truthy(
                            v(same(prop(init_value, "method"), v("POST"))),
                          ) {
                          ({
                            let prior = posts
                            ({
                              posts = combine(posts, v(1))
                              posts
                            })
                            |> ignore
                            prior
                          })
                          |> ignore
                        }
                        return @host.checked(() => {
                          invoke(ok.val, [invoke(fixture.val, [])])
                        })
                      })
                    }),
                  ),
                ]),
              ]),
            ],
          )
        })
        wait(() => call(call(ui, "get", [v("refresh")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("resume")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            writes,
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            posts,
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "equal", [
            prop(prop(prop(binding, "session"), "state"), "phase"),
            v("uncertain"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("left untouched"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => call(binding, "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
