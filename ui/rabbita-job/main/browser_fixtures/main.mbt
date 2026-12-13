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
  then_value,
  default_value,
  optional_method,
  type_name,
  wait,
  promise,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
pub fn live_test_late_body(
  install : V,
  read : V,
  invalidate : V,
  accept : V,
  raw_value : V,
) -> V {
  promise(() => {
    let original_fetch : V = prop(global_value("globalThis"), "fetch")
    let original_transport : V = prop(
      global_value("globalThis"),
      "__moonclawTransport",
    )
    let mut controller : V = undef()
    let mut started : V = undef()
    let body_started : V = @host.checked(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V) -> V {
          return {
            started = resolve
            started
          }
        }),
      ])
    })
    let attempted = wrap_async(() => {
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          global_value("globalThis"),
          v("__moonclawTransport"),
        ])
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "fetch",
          v(fn() -> V {
            promise(() => {
              return @host.checked(() => {
                make(global_value("Response"), [
                  make(global_value("ReadableStream"), [
                    obj([
                      (
                        "start",
                        v(fn(c : V) -> V {
                          ({
                            controller = c
                            controller
                          })
                          |> ignore
                          call(c, "enqueue", [
                            call(
                              make(global_value("TextEncoder"), []),
                              "encode",
                              [call(raw_value, "slice", [v(0), v(10)])],
                            ),
                          ])
                          |> ignore
                          invoke(started, []) |> ignore
                          undef()
                        }),
                      ),
                    ]),
                  ]),
                  obj([("status", v(200))]),
                ])
              })
            })
          }),
        )
      })
      |> ignore
      @host.checked(() => invoke(install, [v("http://127.0.0.1:49999")]))
      |> ignore
      @host.checked(() => {
        call(
          prop(global_value("globalThis"), "__moonclawTransport"),
          "setToken",
          [v("http://127.0.0.1:49999"), v("fixture-token")],
        )
      })
      |> ignore
      let pending : V = @host.checked(() => {
        invoke(read, [
          v("http://127.0.0.1:49999"),
          v("run-1"),
          v("output-1"),
          v("start"),
        ])
      })
      wait(() => body_started) |> ignore
      wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
      @host.checked(() => invoke(invalidate, [])) |> ignore
      @host.checked(() => {
        call(controller, "enqueue", [
          call(make(global_value("TextEncoder"), []), "encode", [
            call(raw_value, "slice", [v(10)]),
          ]),
        ])
      })
      |> ignore
      @host.checked(() => call(controller, "close", [])) |> ignore
      let late : V = wait(() => pending)
      if truthy(@host.checked(() => v(!truthy(invoke(accept, [late]))))) {
        return @host.reject(
          make(global_value("Error"), [
            v("Late body appended after token invalidation"),
          ]),
        )
      }
      return v("LATE_BODY_CONTEXT_PASSED")
    })
    optional_method(
      prop(global_value("globalThis"), "__moonclawTransport"),
      "clear",
      [],
    )
    |> ignore
    @host.checked(() => {
      put(global_value("globalThis"), "__moonclawTransport", original_transport)
    })
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "fetch", original_fetch))
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn test_live_native_flow(install : V, read : V, accept : V) -> V {
  promise(() => {
    let base : V = prop(
      prop(global_value("process"), "env"),
      "MOONCLAW_HTTP_FIXTURE_URL",
    )
    let output : V = prop(
      prop(global_value("process"), "env"),
      "MOONCLAW_LIVE_FIXTURE_OUTPUT",
    )
    if truthy(
        @host.checked(() => {
          fallback(
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [
                    v("^http:\\/\\/127\\.0\\.0\\.1:\\d+$"),
                    v(""),
                  ]),
                  "test",
                  [fallback(base, () => v(""))],
                ),
              ),
            ),
            () => v(!truthy(output)),
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [v("Native live fixture required")]),
      )
    }
    let check : V = v(fn(ok : V, why : V) -> V {
      if truthy(v(!truthy(ok))) {
        return @host.throw_value(make(global_value("Error"), [why]))
      }
      undef()
    })
    let original_fetch : V = prop(global_value("globalThis"), "fetch")
    let original_storage : V = prop(
      global_value("globalThis"),
      "sessionStorage",
    )
    let storage : V = @host.checked(() => make(global_value("Map"), []))
    @host.checked(() => {
      put(
        global_value("globalThis"),
        "sessionStorage",
        obj([
          ("getItem", v(fn(k : V) -> V { return call(storage, "get", [k]) })),
          (
            "setItem",
            v(fn(k : V, v_value : V) -> V {
              return call(storage, "set", [k, v_value])
            }),
          ),
        ]),
      )
    })
    |> ignore
    let attempted = wrap_async(() => {
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          global_value("globalThis"),
          v("__moonclawTransport"),
        ])
      })
      |> ignore
      @host.checked(() => invoke(install, [base])) |> ignore
      @host.checked(() => {
        call(
          prop(global_value("globalThis"), "__moonclawTransport"),
          "setToken",
          [base, v("fixture-only-token")],
        )
      })
      |> ignore
      let snapshot : V = {
        let pending_item = call(
          wait(() => {
            invoke(global_value("fetch"), [
              combine(base, v("/v1/jobs/runs/run-1/ui")),
            ])
          }),
          "text",
          [],
        )
        wait(() => pending_item)
      }
      let mut state : V = @host.checked(() => {
        call(global_value("JSON"), "parse", [
          invoke(accept, [v("snapshot"), snapshot]),
        ])
      })
      @host.checked(() => {
        invoke(check, [
          then_value(prop(state, "found"), () => {
            v(same(prop(state, "run_status"), v("Running")))
          }),
          v("bound command discoverable while analysis run is running"),
        ])
      })
      |> ignore
      let first : V = wait(() => {
        invoke(read, [base, v("run-1"), output, v("start")])
      })
      @host.checked(() => {
        state = call(global_value("JSON"), "parse", [
          invoke(accept, [v("chunk"), first]),
        ])
        state
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(
            then_value(v(same(prop(state, "text"), v("prefix<safe>\n"))), () => {
              v(same(prop(state, "carry"), v("4oI=")))
            }),
            () => v(!truthy(prop(state, "terminal"))),
          ),
          v("actual native bytes rendered preterminal and split UTF8 retained"),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(
            call(prop(state, "html"), "includes", [v("&lt;safe&gt;")]),
            () => call(prop(state, "html"), "includes", [v("Pause tail")]),
          ),
          v("shipped escaped tail UI rendered"),
        ])
      })
      |> ignore
      let cursor : V = prop(state, "cursor")
      @host.checked(() => invoke(accept, [v("pause"), v("")])) |> ignore
      let stale : V = @host.checked(() => {
        call(global_value("JSON"), "parse", [
          invoke(accept, [v("stale"), first]),
        ])
      })
      @host.checked(() => {
        invoke(check, [
          then_value(v(same(prop(stale, "cursor"), cursor)), () => {
            v(same(prop(stale, "text"), prop(state, "text")))
          }),
          v("late paused response ignored"),
        ])
      })
      |> ignore
      let append : V = wait(() => {
        invoke(global_value("fetch"), [
          combine(base, v("/fixture/append")),
          obj([
            ("method", v("POST")),
            (
              "headers",
              obj([("Authorization", v("Bearer fixture-only-token"))]),
            ),
          ]),
        ])
      })
      @host.checked(() => {
        invoke(check, [
          v(same(prop(append, "status"), v(204))),
          v("fixture appended after first live read"),
        ])
      })
      |> ignore
      @host.checked(() => {
        state = call(global_value("JSON"), "parse", [
          invoke(accept, [v("reload"), v("")]),
        ])
        state
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(
            then_value(v(same(prop(state, "cursor"), cursor)), () => {
              v(same(prop(state, "carry"), v("4oI=")))
            }),
            () => v(same(prop(state, "text"), v(""))),
          ),
          v("actual session cursor and UTF8 carry resume after reload"),
        ])
      })
      |> ignore
      let second : V = wait(() => {
        invoke(read, [base, v("run-1"), output, cursor])
      })
      let replay : V = wait(() => {
        invoke(read, [base, v("run-1"), output, cursor])
      })
      @host.checked(() => {
        invoke(check, [
          v(same(second, replay)),
          v("native cursor replay is byte-identical"),
        ])
      })
      |> ignore
      @host.checked(() => {
        state = call(global_value("JSON"), "parse", [
          invoke(accept, [v("chunk"), second]),
        ])
        state
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(
            then_value(v(same(prop(state, "text"), v("€[0x00]�tail\n"))), () => {
              prop(state, "binary")
            }),
            () => v(!truthy(prop(state, "terminal"))),
          ),
          v("appended split UTF8 and binary pass native reader gateway UI"),
        ])
      })
      |> ignore
      let accepted : V = @host.checked(() => {
        call(global_value("JSON"), "parse", [
          invoke(accept, [v("stale"), second]),
        ])
      })
      @host.checked(() => {
        invoke(check, [
          then_value(v(same(prop(accepted, "text"), prop(state, "text"))), () => {
            v(same(prop(accepted, "cursor"), prop(state, "cursor")))
          }),
          v("duplicate response does not duplicate text"),
        ])
      })
      |> ignore
      let tail_cursor : V = prop(state, "cursor")
      @host.checked(() => invoke(accept, [v("resume"), v("")])) |> ignore
      let empty : V = wait(() => {
        invoke(read, [base, v("run-1"), output, tail_cursor])
      })
      @host.checked(() => {
        state = call(global_value("JSON"), "parse", [
          invoke(accept, [v("chunk"), empty]),
        ])
        state
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(prop(state, "terminal"))), () => {
            v(same(prop(state, "run_status"), v("Running")))
          }),
          v("empty native read does not succeed job"),
        ])
      })
      |> ignore
      let wrong : V = call(global_value("JSON"), "parse", [
        wait(() => invoke(read, [base, v("other-run"), output, v("start")])),
      ])
      @host.checked(() => {
        invoke(check, [
          v(same(v(type_name(prop(wrong, "error"))), v("string"))),
          v("cross-run read denied"),
        ])
      })
      |> ignore
      let finish : V = wait(() => {
        invoke(global_value("fetch"), [
          combine(base, v("/fixture/terminal")),
          obj([
            ("method", v("POST")),
            (
              "headers",
              obj([("Authorization", v("Bearer fixture-only-token"))]),
            ),
          ]),
        ])
      })
      @host.checked(() => {
        invoke(check, [
          v(same(prop(finish, "status"), v(204))),
          v("fixture terminal state recorded separately"),
        ])
      })
      |> ignore
      @host.checked(() => invoke(accept, [v("resume"), v("")])) |> ignore
      ({
        state = call(global_value("JSON"), "parse", [
          invoke(accept, [
            v("chunk"),
            wait(() => invoke(read, [base, v("run-1"), output, tail_cursor])),
          ]),
        ])
        state
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(
            then_value(prop(state, "terminal"), () => {
              v(same(prop(state, "run_status"), v("Running")))
            }),
            () => call(prop(state, "html"), "includes", [v("not job success")]),
          ),
          v("native killed terminal stream preserves independent job state"),
        ])
      })
      |> ignore
      let cancelled : V = prop(
        call(global_value("JSON"), "parse", [
          {
            let pending_item = call(
              wait(() => {
                invoke(global_value("fetch"), [
                  combine(base, v("/v1/jobs/runs/run-1/ui")),
                ])
              }),
              "text",
              [],
            )
            wait(() => pending_item)
          },
        ]),
        "snapshot",
      )
      @host.checked(() => {
        invoke(check, [
          v(same(prop(prop(cancelled, "run"), "status"), v("Cancelled"))),
          v("authoritative cancellation comes from run snapshot"),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(prop(global_value("globalThis"), "__moonclawTransport"), "clear", [])
      })
      |> ignore
      ({
        let arguments : FixedArray[V] = [
          call(
            prop(
              call(global_value("JSON"), "parse", [
                wait(() => invoke(read, [base, v("run-1"), output, tail_cursor])),
              ]),
              "error",
            ),
            "includes",
            [v("token")],
          ),
          v("authentication required for cursor resume"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      return v("ACTUAL_FORT_LIVE_CLAW_UI_PASSED")
    })
    optional_method(
      prop(global_value("globalThis"), "__moonclawTransport"),
      "clear",
      [],
    )
    |> ignore
    @host.checked(() => {
      call(global_value("Reflect"), "deleteProperty", [
        global_value("globalThis"),
        v("__moonclawTransport"),
      ])
    })
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "fetch", original_fetch))
    |> ignore
    @host.checked(() => {
      put(global_value("globalThis"), "sessionStorage", original_storage)
    })
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn test_gateway_transport(install : V) -> V {
  promise(() => {
    wait(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V) -> V {
          return invoke(global_value("setTimeout"), [resolve, v(0)])
        }),
      ])
    })
    |> ignore
    let original_fetch : V = prop(global_value("globalThis"), "fetch")
    let original_document : V = prop(global_value("globalThis"), "document")
    let create : V = prop(global_value("URL"), "createObjectURL")
    let revoke : V = prop(global_value("URL"), "revokeObjectURL")
    let timer : V = prop(global_value("globalThis"), "setTimeout")
    let check : V = v(fn(ok : V, message : V) -> V {
      if truthy(v(!truthy(ok))) {
        return @host.throw_value(make(global_value("Error"), [message]))
      }
      undef()
    })
    let calls : V = sequence([])
    let blobs : V = sequence([])
    let clicks : V = sequence([])
    let revoked : V = sequence([])
    let bytes : V = @host.checked(() => {
      make(global_value("Uint8Array"), [
        sequence([v(0), v(255), v(128), v(192), v(10)]),
      ])
    })
    let mut mode : V = v("ok")
    let mut deferred : V = undef()
    let mut deferred_body : V = undef()
    let response : V = v(fn() -> V {
      return make(global_value("Response"), [
        bytes,
        obj([
          (
            "headers",
            obj([
              (
                "Content-Disposition",
                v(
                  "attachment; filename*=UTF-8''%E6%8A%A5%E5%91%8A%F0%9F%93%84.pdf",
                ),
              ),
            ]),
          ),
        ]),
      ])
    })
    let attempted = wrap_async(() => {
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          global_value("globalThis"),
          v("__moonclawTransport"),
        ])
      })
      |> ignore
      put(
        global_value("globalThis"),
        "fetch",
        v(fn(input : V, arg_1 : V) -> V {
          promise(() => {
            let options : V = default_value(arg_1, () => obj([]))
            @host.checked(() => {
              call(calls, "push", [
                obj([
                  (
                    "url",
                    invoke(global_value("String"), [
                      if truthy(
                          then_value(
                            v(same(v(type_name(input)), v("object"))),
                            () => {
                              v(
                                !truthy(
                                  call(
                                    prop(global_value("URL"), "prototype"),
                                    "isPrototypeOf",
                                    [input],
                                  ),
                                ),
                              )
                            },
                          ),
                        ) {
                        prop(input, "url")
                      } else {
                        input
                      },
                    ]),
                  ),
                  ("options", options),
                ]),
              ])
            })
            |> ignore
            if truthy(v(same(mode, v("pending")))) {
              return wait(() => {
                make(global_value("Promise"), [
                  v(fn(resolve : V) -> V {
                    ({
                      deferred = resolve
                      deferred
                    })
                    |> ignore
                    undef()
                  }),
                ])
              })
            }
            if truthy(v(same(mode, v("body")))) {
              let result_value : V = @host.checked(() => invoke(response, []))
              @host.checked(() => {
                put(
                  result_value,
                  "blob",
                  v(fn() -> V {
                    return make(global_value("Promise"), [
                      v(fn(resolve : V) -> V {
                        ({
                          deferred_body = resolve
                          deferred_body
                        })
                        |> ignore
                        undef()
                      }),
                    ])
                  }),
                )
              })
              |> ignore
              return result_value
            }
            if truthy(v(same(mode, v("missing")))) {
              return @host.checked(() => {
                make(global_value("Response"), [
                  call(global_value("JSON"), "stringify", [
                    obj([
                      (
                        "error",
                        obj([("message", v("Restore retained file and retry"))]),
                      ),
                    ]),
                  ]),
                  obj([("status", v(410))]),
                ])
              })
            }
            if truthy(v(same(mode, v("unauthorized")))) {
              return @host.checked(() => {
                make(global_value("Response"), [
                  v("{}"),
                  obj([("status", v(401))]),
                ])
              })
            }
            return @host.checked(() => invoke(response, []))
          })
        }),
      )
      |> ignore
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "document",
          obj([
            ("body", obj([("appendChild", v(fn() -> V { undef() }))])),
            (
              "createElement",
              @host.wrap_method(fn(_receiver : V, _args_list : V) -> V {
                return obj([
                  (
                    "click",
                    @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
                      call(clicks, "push", [
                        obj([
                          ("name", prop(receiver, "download")),
                          ("href", prop(receiver, "href")),
                        ]),
                      ])
                      |> ignore
                      undef()
                    }),
                  ),
                  ("remove", v(fn() -> V { undef() })),
                ])
              }),
            ),
          ]),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("URL"),
          "createObjectURL",
          v(fn(blob : V) -> V {
            call(blobs, "push", [blob]) |> ignore
            return combine(v("blob:fixture-"), prop(blobs, "length"))
          }),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("URL"),
          "revokeObjectURL",
          v(fn(url : V) -> V { return call(revoked, "push", [url]) }),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "setTimeout",
          v(fn(fn_value : V, ms : V) -> V {
            return if truthy(v(same(ms, v(30000)))) {
              invoke(timer, [fn_value, v(0)])
            } else {
              invoke(timer, [fn_value, ms])
            }
          }),
        )
      })
      |> ignore
      let base : V = v("http://127.0.0.1:18123/base")
      @host.checked(() => invoke(install, [base])) |> ignore
      let transport : V = prop(
        global_value("globalThis"),
        "__moonclawTransport",
      )
      @host.checked(() => {
        invoke(check, [
          call(transport, "setToken", [base, v("fixture-session-secret")]),
          v("token accepted"),
        ])
      })
      |> ignore
      wait(() => {
        invoke(global_value("fetch"), [
          make(global_value("URL"), [combine(base, v("/v1/jobs/runs"))]),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          v(
            same(
              call(
                prop(prop(call(calls, "at", [v(-1.0)]), "options"), "headers"),
                "get",
                [v("Authorization")],
              ),
              v("Bearer fixture-session-secret"),
            ),
          ),
          v("read bearer header"),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          v(
            same(
              prop(prop(call(calls, "at", [v(-1.0)]), "options"), "redirect"),
              v("error"),
            ),
          ),
          v("redirect refused"),
        ])
      })
      |> ignore
      for
        url in entries(
          sequence([
            v("http://127.0.0.1:18124/base/v1/jobs"),
            v("http://127.0.0.1:18123/baseevil/v1/jobs"),
            combine(base, v("/v11/jobs")),
            combine(base, v("/ui")),
          ]),
        ) {
        wait(() => invoke(global_value("fetch"), [url])) |> ignore
        @host.checked(() => {
          invoke(check, [
            v(
              !truthy(
                optional_method(
                  prop(prop(call(calls, "at", [v(-1.0)]), "options"), "headers"),
                  "get",
                  [v("Authorization")],
                ),
              ),
            ),
            v("token scoped to exact gateway and API path"),
          ])
        })
        |> ignore
      }
      let mut result_value : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(transport, "download", [
            base,
            v("run-owned"),
            v("artifact-exact"),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(
            then_value(prop(result_value, "ok"), () => {
              v(same(prop(clicks, "length"), v(1)))
            }),
            () => {
              v(same(prop(lookup(clicks, v(0)), "name"), v("报告📄.pdf")))
            },
          ),
          v("Unicode download filename"),
        ])
      })
      |> ignore
      ({
        let arguments : FixedArray[V] = [
          v(
            same(
              invoke(global_value("String"), [
                make(global_value("Uint8Array"), [
                  wait(() => call(lookup(blobs, v(0)), "arrayBuffer", [])),
                ]),
              ]),
              invoke(global_value("String"), [bytes]),
            ),
          ),
          v("binary blob preserved"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          v(
            same(
              prop(call(calls, "at", [v(-1.0)]), "url"),
              combine(
                base,
                v("/v1/jobs/runs/run-owned/artifacts/artifact-exact/download"),
              ),
            ),
          ),
          v("exact identifiers"),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          v(
            !truthy(
              call(calls, "some", [
                v(fn(call_value : V) -> V {
                  return call(prop(call_value, "url"), "includes", [
                    v("fixture-session-secret"),
                  ])
                }),
              ]),
            ),
          ),
          v("no token in URL"),
        ])
      })
      |> ignore
      wait(() => {
        call(transport, "download", [base, v("run-owned"), v("artifact-exact")])
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          v(same(prop(clicks, "length"), v(2))),
          v("repeat download"),
        ])
      })
      |> ignore
      @host.checked(() => {
        mode = v("missing")
        mode
      })
      |> ignore
      ({
        result_value = call(global_value("JSON"), "parse", [
          wait(() => {
            call(transport, "download", [
              base,
              v("run-owned"),
              v("artifact-exact"),
            ])
          }),
        ])
        result_value
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(
            then_value(v(!truthy(prop(result_value, "ok"))), () => {
              call(prop(result_value, "error"), "includes", [v("Restore")])
            }),
            () => v(same(prop(clicks, "length"), v(2))),
          ),
          v("missing file visible without download"),
        ])
      })
      |> ignore
      @host.checked(() => {
        mode = v("unauthorized")
        mode
      })
      |> ignore
      ({
        result_value = call(global_value("JSON"), "parse", [
          wait(() => {
            call(transport, "download", [
              base,
              v("run-owned"),
              v("artifact-exact"),
            ])
          }),
        ])
        result_value
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(prop(result_value, "ok"))), () => {
            call(prop(result_value, "error"), "includes", [v("Gateway token")])
          }),
          v("auth failure recovery"),
        ])
      })
      |> ignore
      @host.checked(() => {
        mode = v("pending")
        mode
      })
      |> ignore
      let pending : V = @host.checked(() => {
        call(transport, "download", [base, v("run-owned"), v("artifact-exact")])
      })
      wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
      @host.checked(() => call(transport, "cancel", [])) |> ignore
      @host.checked(() => invoke(deferred, [invoke(response, [])])) |> ignore
      ({
        result_value = call(global_value("JSON"), "parse", [wait(() => pending)])
        result_value
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(prop(result_value, "ok"))), () => {
            v(same(prop(clicks, "length"), v(2)))
          }),
          v("cancel rejects late download"),
        ])
      })
      |> ignore
      let queued_ticket : V = @host.checked(() => {
        call(transport, "downloadEpoch", [])
      })
      @host.checked(() => call(transport, "cancel", [])) |> ignore
      let before_queued : V = prop(calls, "length")
      ({
        result_value = call(global_value("JSON"), "parse", [
          wait(() => {
            call(transport, "download", [
              base,
              v("run-owned"),
              v("artifact-exact"),
              queued_ticket,
            ])
          }),
        ])
        result_value
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(prop(result_value, "ok"))), () => {
            v(same(prop(calls, "length"), before_queued))
          }),
          v("cancel rejects effect queued before navigation without a request"),
        ])
      })
      |> ignore
      @host.checked(() => {
        mode = v("body")
        mode
      })
      |> ignore
      let stale : V = @host.checked(() => {
        call(
          invoke(global_value("fetch"), [combine(base, v("/v1/jobs"))]),
          "then",
          [v(fn(r : V) -> V { return call(r, "blob", []) })],
        )
      })
      wait(() => {
        make(global_value("Promise"), [
          v(fn(resolve : V) -> V { return invoke(timer, [resolve, v(0)]) }),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(transport, "setToken", [base, v("replacement-fixture")])
      })
      |> ignore
      @host.checked(() => {
        invoke(deferred_body, [make(global_value("Blob"), [sequence([bytes])])])
      })
      |> ignore
      ({
        let arguments : FixedArray[V] = [
          wait(() => {
            call(stale, "then", [
              v(fn() -> V { return v(false) }),
              v(fn() -> V { return v(true) }),
            ])
          }),
          v("token change rejects stale body"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      @host.checked(() => {
        mode = v("pending")
        mode
      })
      |> ignore
      let old : V = @host.checked(() => {
        call(transport, "download", [base, v("run-owned"), v("artifact-exact")])
      })
      wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
      @host.checked(() => {
        call(transport, "configure", [v("http://127.0.0.1:18124")])
      })
      |> ignore
      @host.checked(() => invoke(deferred, [invoke(response, [])])) |> ignore
      ({
        let arguments : FixedArray[V] = [
          then_value(
            v(
              !truthy(
                prop(
                  call(global_value("JSON"), "parse", [wait(() => old)]),
                  "ok",
                ),
              ),
            ),
            () => v(same(prop(clicks, "length"), v(2))),
          ),
          v("gateway change rejects stale download"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      @host.checked(() => {
        mode = v("ok")
        mode
      })
      |> ignore
      wait(() => {
        invoke(global_value("fetch"), [v("http://127.0.0.1:18124/v1/jobs")])
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          v(
            !truthy(
              call(
                prop(prop(call(calls, "at", [v(-1.0)]), "options"), "headers"),
                "has",
                [v("Authorization")],
              ),
            ),
          ),
          v("gateway change clears token"),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(transport, "setToken", [v("http://127.0.0.1:18124"), v("fixture")])
      })
      |> ignore
      @host.checked(() => call(transport, "clear", [])) |> ignore
      wait(() => {
        invoke(global_value("fetch"), [v("http://127.0.0.1:18124/v1/jobs")])
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          v(
            !truthy(
              call(
                prop(prop(call(calls, "at", [v(-1.0)]), "options"), "headers"),
                "has",
                [v("Authorization")],
              ),
            ),
          ),
          v("clear token"),
        ])
      })
      |> ignore
      for
        malformed in entries(
          sequence([
            v("CANARY-CRLF\r\ninjected"),
            v("CANARY-NUL\u0000suffix"),
            v("CANARY-UNICODE☃"),
            v("CANARY-CONTROL"),
          ]),
        ) {
        @host.checked(() => {
          invoke(check, [
            v(
              !truthy(
                call(transport, "setToken", [
                  v("http://127.0.0.1:18124"),
                  malformed,
                ]),
              ),
            ),
            v("malformed token rejected generically"),
          ])
        })
        |> ignore
        wait(() => {
          invoke(global_value("fetch"), [v("http://127.0.0.1:18124/v1/jobs")])
        })
        |> ignore
        @host.checked(() => {
          invoke(check, [
            v(
              !truthy(
                call(
                  prop(prop(call(calls, "at", [v(-1.0)]), "options"), "headers"),
                  "has",
                  [v("Authorization")],
                ),
              ),
            ),
            v("malformed token never transmitted"),
          ])
        })
        |> ignore
      }
      let mut header_error : V = v("")
      wait(() => {
        call(
          invoke(global_value("fetch"), [
            v("http://127.0.0.1:18124/v1/jobs"),
            obj([
              ("headers", obj([("Authorization", v("CANARY-HEADER\u0000"))])),
            ]),
          ]),
          "catch",
          [
            v(fn(error_value : V) -> V {
              ({
                header_error = prop(error_value, "message")
                header_error
              })
              |> ignore
              undef()
            }),
          ],
        )
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(
            call(header_error, "includes", [v("could not be prepared")]),
            () => v(!truthy(call(header_error, "includes", [v("CANARY")]))),
          ),
          v("header errors never echo credentials"),
        ])
      })
      |> ignore
      wait(() => {
        make(global_value("Promise"), [
          v(fn(resolve : V) -> V { return invoke(timer, [resolve, v(10)]) }),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          v(same(prop(revoked, "length"), prop(blobs, "length"))),
          v("object URLs released"),
        ])
      })
      |> ignore
      return v("passed")
    })
    optional_method(
      prop(global_value("globalThis"), "__moonclawTransport"),
      "clear",
      [],
    )
    |> ignore
    @host.checked(() => {
      call(global_value("Reflect"), "deleteProperty", [
        global_value("globalThis"),
        v("__moonclawTransport"),
      ])
    })
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "fetch", original_fetch))
    |> ignore
    @host.checked(() => {
      put(global_value("globalThis"), "document", original_document)
    })
    |> ignore
    @host.checked(() => put(global_value("URL"), "createObjectURL", create))
    |> ignore
    @host.checked(() => put(global_value("URL"), "revokeObjectURL", revoke))
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "setTimeout", timer))
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn human_test_gateway(install : V, edit : V, save_impl : V) -> V {
  promise(() => {
    let base : V = prop(
      prop(global_value("process"), "env"),
      "MOONCLAW_HUMAN_HTTP_URL",
    )
    if truthy(
        @host.checked(() => {
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [
                  v("^http:\\/\\/127\\.0\\.0\\.1:\\d+$"),
                  v(""),
                ]),
                "test",
                [fallback(base, () => v(""))],
              ),
            ),
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [v("Native fixture required")]),
      )
    }
    let check : V = v(fn(ok : V, text : V) -> V {
      if truthy(v(!truthy(ok))) {
        return @host.throw_value(make(global_value("Error"), [text]))
      }
      undef()
    })
    let original : V = prop(global_value("globalThis"), "fetch")
    let attempted = wrap_async(() => {
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          global_value("globalThis"),
          v("__moonclawTransport"),
        ])
      })
      |> ignore
      @host.checked(() => invoke(install, [base])) |> ignore
      let transport : V = prop(
        global_value("globalThis"),
        "__moonclawTransport",
      )
      let save : V = v(fn(base : V, run : V, parent : V, payload : V) -> V {
        return invoke(save_impl, [
          base,
          run,
          parent,
          payload,
          call(transport, "epoch", []),
        ])
      })
      let endpoint : V = combine(
        base,
        v("/v1/jobs/runs/run-human/artifacts/source-human/human-revisions"),
      )
      let mut r : V = wait(() => {
        invoke(global_value("fetch"), [
          endpoint,
          obj([("method", v("POST")), ("body", v("{}"))]),
        ])
      })
      @host.checked(() => {
        invoke(check, [v(same(prop(r, "status"), v(401))), v("missing token")])
      })
      |> ignore
      wait(() => call(r, "text", [])) |> ignore
      @host.checked(() => call(transport, "setToken", [base, v("wrong")]))
      |> ignore
      ({
        r = wait(() => {
          invoke(global_value("fetch"), [
            endpoint,
            obj([("method", v("POST")), ("body", v("{}"))]),
          ])
        })
        r
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [v(same(prop(r, "status"), v(401))), v("wrong token")])
      })
      |> ignore
      wait(() => call(r, "text", [])) |> ignore
      @host.checked(() => {
        call(transport, "setToken", [base, v("fixture-only-token")])
      })
      |> ignore
      let source : V = wait(() => {
        invoke(global_value("fetch"), [
          combine(base, v("/v1/artifacts/source-human")),
        ])
      })
      @host.checked(() => invoke(check, [prop(source, "ok"), v("open source")]))
      |> ignore
      let payload : V = {
        let arguments : FixedArray[V] = [
          base,
          wait(() => call(source, "text", [])),
        ]
        @host.checked(() => invoke(edit, arguments))
      }
      let old_epoch : V = @host.checked(() => call(transport, "epoch", []))
      @host.checked(() => call(transport, "clear", [])) |> ignore
      @host.checked(() => {
        call(transport, "setToken", [base, v("fixture-only-token")])
      })
      |> ignore
      let prior_fetch : V = prop(global_value("globalThis"), "fetch")
      let mut stale_calls : V = v(0)
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "fetch",
          @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
            let args : V = @host.call(args_list, "slice", [@host.v(0)])
            ({
              let prior = stale_calls
              ({
                stale_calls = combine(stale_calls, v(1))
                stale_calls
              })
              |> ignore
              prior
            })
            |> ignore
            return invoke(
              prior_fetch,
              spread([v(call(global_value("Array"), "from", [args]))]).cast(),
            )
          }),
        )
      })
      |> ignore
      ({
        let arguments : FixedArray[V] = [
          then_value(
            v(
              !truthy(
                v(
                  !truthy(
                    prop(
                      call(global_value("JSON"), "parse", [
                        wait(() => {
                          invoke(save_impl, [
                            base,
                            v("run-human"),
                            v("source-human"),
                            payload,
                            old_epoch,
                          ])
                        }),
                      ]),
                      "error",
                    ),
                  ),
                ),
              ),
            ),
            () => v(same(stale_calls, v(0))),
          ),
          v("queued write invalidated by token change"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      @host.checked(() => put(global_value("globalThis"), "fetch", prior_fetch))
      |> ignore
      @host.checked(() => {
        invoke(check, [
          v(
            same(
              prop(call(global_value("JSON"), "parse", [payload]), "content"),
              v("Human revised 世界\u0000\n"),
            ),
          ),
          v("compiled editor draft"),
        ])
      })
      |> ignore
      let denied : V = wait(() => {
        invoke(global_value("fetch"), [
          endpoint,
          obj([
            ("method", v("POST")),
            ("headers", obj([("Content-Type", v("application/json"))])),
            (
              "body",
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  call(global_value("JSON"), "parse", [payload]),
                  obj([("actor_kind", v("executor"))]),
                ]),
              ]),
            ),
          ]),
        ])
      })
      @host.checked(() => {
        invoke(check, [
          v(same(prop(denied, "status"), v(400))),
          v("caller metadata refused"),
        ])
      })
      |> ignore
      wait(() => call(denied, "text", [])) |> ignore
      let transport_fetch : V = prop(global_value("globalThis"), "fetch")
      let mut committed : V = undef()
      put(
        global_value("globalThis"),
        "fetch",
        @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
          promise(() => {
            let args : V = @host.call(args_list, "slice", [@host.v(0)])
            let response : V = wait(() => {
              invoke(
                transport_fetch,
                spread([v(call(global_value("Array"), "from", [args]))]).cast(),
              )
            })
            if truthy(
                @host.checked(() => {
                  then_value(
                    v(
                      same(
                        invoke(global_value("String"), [lookup(args, v(0))]),
                        endpoint,
                      ),
                    ),
                    () => v(same(opt(lookup(args, v(1)), "method"), v("POST"))),
                  )
                }),
              ) {
              ({
                committed = wait(() => call(response, "json", []))
                committed
              })
              |> ignore
              return @host.reject(
                make(global_value("Error"), [
                  v("Fixture drops the acknowledgement after durable commit"),
                ]),
              )
            }
            return response
          })
        }),
      )
      |> ignore
      let uncertain : V = call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(save, [base, v("run-human"), v("source-human"), payload])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(v(!truthy(prop(uncertain, "error"))))), () => {
            opt(committed, "artifact")
          }),
          v("lost acknowledgement preserves committed copy"),
        ])
      })
      |> ignore
      @host.checked(() => {
        put(global_value("globalThis"), "fetch", transport_fetch)
      })
      |> ignore
      let saved : V = call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(save, [base, v("run-human"), v("source-human"), payload])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(
            then_value(
              v(
                same(
                  opt(prop(saved, "artifact"), "artifact_type"),
                  v("human_revision"),
                ),
              ),
              () => {
                v(
                  same(
                    prop(prop(saved, "artifact"), "id"),
                    prop(prop(committed, "artifact"), "id"),
                  ),
                )
              },
            ),
            () => {
              v(
                same(
                  prop(prop(saved, "artifact"), "created_at"),
                  prop(prop(committed, "artifact"), "created_at"),
                ),
              )
            },
          ),
          v("real saved copy recovered"),
        ])
      })
      |> ignore
      let replay : V = call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(save, [base, v("run-human"), v("source-human"), payload])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(
            v(
              same(
                opt(prop(replay, "artifact"), "id"),
                prop(prop(saved, "artifact"), "id"),
              ),
            ),
            () => {
              v(
                same(
                  opt(prop(replay, "artifact"), "created_at"),
                  prop(prop(saved, "artifact"), "created_at"),
                ),
              )
            },
          ),
          v("lost acknowledgement exact replay"),
        ])
      })
      |> ignore
      let conflict : V = call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(save, [
            base,
            v("run-human"),
            v("source-human"),
            call(global_value("JSON"), "stringify", [
              merge([
                obj([]),
                call(global_value("JSON"), "parse", [payload]),
                obj([("content", v("conflict"))]),
              ]),
            ]),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          optional_method(prop(conflict, "error"), "includes", [v("different")]),
          v("conflicting same ID"),
        ])
      })
      |> ignore
      let wrong_run : V = call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(save, [base, v("wrong-run"), v("source-human"), payload])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          v(!truthy(v(!truthy(prop(wrong_run, "error"))))),
          v("wrong run"),
        ])
      })
      |> ignore
      let binary : V = wait(() => {
        invoke(global_value("fetch"), [
          combine(
            base,
            v("/v1/jobs/runs/run-human/artifacts/binary-human/human-revisions"),
          ),
          obj([
            ("method", v("POST")),
            ("headers", obj([("Content-Type", v("application/json"))])),
            ("body", payload),
          ]),
        ])
      })
      @host.checked(() => {
        invoke(check, [
          v(same(prop(binary, "status"), v(409))),
          v("binary refused"),
        ])
      })
      |> ignore
      wait(() => call(binary, "text", [])) |> ignore
      let bytes : V = wait(() => {
        invoke(global_value("fetch"), [
          combine(
            combine(
              combine(base, v("/v1/jobs/runs/run-human/artifacts/")),
              prop(prop(saved, "artifact"), "id"),
            ),
            v("/download"),
          ),
        ])
      })
      @host.checked(() => {
        invoke(check, [prop(bytes, "ok"), v("download saved exact ID")])
      })
      |> ignore
      ({
        let arguments : FixedArray[V] = [
          v(
            same(
              call(make(global_value("TextDecoder"), []), "decode", [
                wait(() => call(bytes, "arrayBuffer", [])),
              ]),
              prop(call(global_value("JSON"), "parse", [payload]), "content"),
            ),
          ),
          v("saved exact UTF8 bytes"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      let unchanged : V = wait(() => {
        invoke(global_value("fetch"), [
          combine(
            base,
            v("/v1/jobs/runs/run-human/artifacts/source-human/download"),
          ),
        ])
      })
      ({
        let arguments : FixedArray[V] = [
          v(
            same(
              wait(() => call(unchanged, "text", [])),
              v("Original source 报告\u0000\n"),
            ),
          ),
          v("source unchanged"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      return v("ACTUAL_HUMAN_GATEWAY_UI_PASSED")
    })
    optional_method(
      prop(global_value("globalThis"), "__moonclawTransport"),
      "clear",
      [],
    )
    |> ignore
    @host.checked(() => {
      call(global_value("Reflect"), "deleteProperty", [
        global_value("globalThis"),
        v("__moonclawTransport"),
      ])
    })
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "fetch", original))
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn test_dom_package_path() -> V {
  return combine(call(global_value("process"), "cwd", []), v("/package.json"))
}

///|
pub fn test_dom_snapshot(load : V, mount : V) -> V {
  return call(invoke(load, [v("#test-dom")]), "renderWithDOM", [
    v(fn(id : V) -> V {
      let win : V = prop(global_value("globalThis"), "window")
      if truthy(win) {
        put(win, "queueMicrotask", v(fn() -> V { undef() })) |> ignore
      }
      let doc : V = prop(global_value("globalThis"), "document")
      let markers : V = sequence([])
      if truthy(doc) {
        let orig_create_comment : V = call(prop(doc, "createComment"), "bind", [
          doc,
        ])
        put(
          doc,
          "createComment",
          v(fn(text : V) -> V {
            let node : V = invoke(orig_create_comment, [text])
            if truthy(
                fallback(v(same(text, v("["))), () => v(same(text, v("]")))),
              ) {
              call(markers, "push", [node]) |> ignore
            }
            return node
          }),
        )
        |> ignore
      }
      invoke(mount, [id]) |> ignore
      for node in entries(markers) {
        call(node, "remove", []) |> ignore
      }
      undef()
    }),
    v(false),
  ])
}

///|
pub fn test_command_output_gateway(install : V, verify_snapshot : V) -> V {
  promise(() => {
    let base : V = prop(
      prop(global_value("process"), "env"),
      "MOONCLAW_HTTP_FIXTURE_URL",
    )
    if truthy(
        @host.checked(() => {
          fallback(v(!truthy(base)), () => {
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [
                    v("^http:\\/\\/127\\.0\\.0\\.1:\\d+$"),
                    v(""),
                  ]),
                  "test",
                  [base],
                ),
              ),
            )
          })
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [v("Native gateway fixture required")]),
      )
    }
    let check : V = v(fn(ok : V, why : V) -> V {
      if truthy(v(!truthy(ok))) {
        return @host.throw_value(make(global_value("Error"), [why]))
      }
      undef()
    })
    let original_fetch : V = prop(global_value("globalThis"), "fetch")
    let original_document : V = prop(global_value("globalThis"), "document")
    let create : V = prop(global_value("URL"), "createObjectURL")
    let revoke : V = prop(global_value("URL"), "revokeObjectURL")
    let timer : V = prop(global_value("globalThis"), "setTimeout")
    let blobs : V = sequence([])
    let clicks : V = sequence([])
    let attempted = wrap_async(() => {
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          global_value("globalThis"),
          v("__moonclawTransport"),
        ])
      })
      |> ignore
      @host.checked(() => invoke(install, [base])) |> ignore
      let transport : V = prop(
        global_value("globalThis"),
        "__moonclawTransport",
      )
      @host.checked(() => {
        call(transport, "setToken", [base, v("fixture-only-token")])
      })
      |> ignore
      let read : V = wait(() => {
        invoke(global_value("fetch"), [
          combine(base, v("/v1/jobs/runs/run-1/ui")),
        ])
      })
      @host.checked(() => {
        invoke(check, [prop(read, "ok"), v("native run loaded")])
      })
      |> ignore
      let raw_snapshot : V = wait(() => call(read, "text", []))
      @host.checked(() => {
        invoke(check, [
          invoke(verify_snapshot, [raw_snapshot]),
          v(
            "native payload reaches shipped MoonBit snapshot decoder and command-output action",
          ),
        ])
      })
      |> ignore
      let snapshot : V = @host.checked(() => {
        prop(call(global_value("JSON"), "parse", [raw_snapshot]), "snapshot")
      })
      let output : V = @host.checked(() => {
        call(prop(snapshot, "linked_remote"), "find", [
          v(fn(r : V) -> V {
            return v(same(prop(r, "kind"), v("fort-command-output")))
          }),
        ])
      })
      @host.checked(() => {
        invoke(check, [
          then_value(
            v(same(opt(opt(output, "metadata"), "run_id"), v("run-1"))),
            () => {
              v(
                same(
                  opt(opt(output, "metadata"), "output_id"),
                  v("run-fort-cross-product"),
                ),
              )
            },
          ),
          v("actual retained output projected into run"),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(check, [
          then_value(
            v(
              !truthy(
                call(
                  call(global_value("JSON"), "stringify", [output]),
                  "includes",
                  [v("signature")],
                ),
              ),
            ),
            () => {
              v(
                !truthy(
                  call(
                    call(global_value("JSON"), "stringify", [output]),
                    "includes",
                    [v("artifact_signing_key")],
                  ),
                ),
              )
            },
          ),
          v("capability stays at trusted host"),
        ])
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "document",
          obj([
            ("body", obj([("appendChild", v(fn() -> V { undef() }))])),
            (
              "createElement",
              @host.wrap_method(fn(_receiver : V, _args_list : V) -> V {
                return obj([
                  (
                    "click",
                    @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
                      call(clicks, "push", [prop(receiver, "download")])
                      |> ignore
                      undef()
                    }),
                  ),
                  ("remove", v(fn() -> V { undef() })),
                ])
              }),
            ),
          ]),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("URL"),
          "createObjectURL",
          v(fn(blob : V) -> V {
            call(blobs, "push", [blob]) |> ignore
            return v("blob:fort-output-fixture")
          }),
        )
      })
      |> ignore
      @host.checked(() => {
        put(global_value("URL"), "revokeObjectURL", v(fn() -> V { undef() }))
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "setTimeout",
          v(fn(fn_value : V, ms : V) -> V {
            return if truthy(v(same(ms, v(30000)))) {
              invoke(timer, [fn_value, v(0)])
            } else {
              invoke(timer, [fn_value, ms])
            }
          }),
        )
      })
      |> ignore
      let result_value : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(transport, "download", [
            base,
            v("run-1"),
            prop(output, "id"),
            call(transport, "downloadEpoch", []),
            v("command-outputs"),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(prop(result_value, "ok"), () => {
            v(same(prop(clicks, "length"), v(1)))
          }),
          v("browser saved actual Fort download"),
        ])
      })
      |> ignore
      let expected : V = sequence([
        v(70),
        v(111),
        v(114),
        v(116),
        v(0),
        v(255),
        v(128),
        v(192),
        v(254),
        v(10),
        v(101),
        v(120),
        v(97),
        v(99),
        v(116),
      ])
      ({
        let arguments : FixedArray[V] = [
          v(
            same(
              invoke(global_value("String"), [
                make(global_value("Uint8Array"), [
                  wait(() => call(lookup(blobs, v(0)), "arrayBuffer", [])),
                ]),
              ]),
              invoke(global_value("String"), [expected]),
            ),
          ),
          v("Fort signed raw bytes survive process HTTP Blob save boundary"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      let repeated : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(transport, "download", [
            base,
            v("run-1"),
            prop(output, "id"),
            call(transport, "downloadEpoch", []),
            v("command-outputs"),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(prop(repeated, "ok"), () => {
            v(same(prop(clicks, "length"), v(2)))
          }),
          v("duplicate reads are safe"),
        ])
      })
      |> ignore
      let wrong : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(transport, "download", [
            base,
            v("other-run"),
            prop(output, "id"),
            call(transport, "downloadEpoch", []),
            v("command-outputs"),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(prop(wrong, "ok"))), () => {
            v(same(prop(clicks, "length"), v(2)))
          }),
          v("wrong run cannot download another run output"),
        ])
      })
      |> ignore
      let ticket : V = @host.checked(() => call(transport, "downloadEpoch", []))
      @host.checked(() => call(transport, "cancel", [])) |> ignore
      let cancelled : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(transport, "download", [
            base,
            v("run-1"),
            prop(output, "id"),
            ticket,
            v("command-outputs"),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(prop(cancelled, "ok"))), () => {
            v(same(prop(clicks, "length"), v(2)))
          }),
          v("cancel before deferred download does not save"),
        ])
      })
      |> ignore
      @host.checked(() => call(transport, "clear", [])) |> ignore
      let denied : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(transport, "download", [
            base,
            v("run-1"),
            prop(output, "id"),
            call(transport, "downloadEpoch", []),
            v("command-outputs"),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(prop(denied, "ok"))), () => {
            call(prop(denied, "error"), "includes", [v("token")])
          }),
          v("cleared gateway token denied"),
        ])
      })
      |> ignore
      return v("ACTUAL_FORT_CLAW_UI_PASSED")
    })
    optional_method(
      prop(global_value("globalThis"), "__moonclawTransport"),
      "clear",
      [],
    )
    |> ignore
    @host.checked(() => {
      call(global_value("Reflect"), "deleteProperty", [
        global_value("globalThis"),
        v("__moonclawTransport"),
      ])
    })
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "fetch", original_fetch))
    |> ignore
    @host.checked(() => {
      put(global_value("globalThis"), "document", original_document)
    })
    |> ignore
    @host.checked(() => put(global_value("URL"), "createObjectURL", create))
    |> ignore
    @host.checked(() => put(global_value("URL"), "revokeObjectURL", revoke))
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "setTimeout", timer))
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn stream_recovery_fetch_fixture() -> V {
  let before : V = prop(global_value("globalThis"), "fetch")
  put(global_value("globalThis"), "__recoveryFetchCount", v(0)) |> ignore
  put(
    global_value("globalThis"),
    "fetch",
    v(fn() -> V {
      ({
        let prior = prop(global_value("globalThis"), "__recoveryFetchCount")
        put(
          global_value("globalThis"),
          "__recoveryFetchCount",
          combine(
            prop(global_value("globalThis"), "__recoveryFetchCount"),
            v(1),
          ),
        )
        |> ignore
        prior
      })
      |> ignore
      return make(global_value("Promise"), [v(fn() -> V { undef() })])
    }),
  )
  |> ignore
  return v(fn() -> V {
    put(global_value("globalThis"), "fetch", before) |> ignore
    call(global_value("Reflect"), "deleteProperty", [
      global_value("globalThis"),
      v("__recoveryFetchCount"),
    ])
    |> ignore
    undef()
  })
}

///|
pub fn stream_recovery_fetch_count() -> V {
  return prop(global_value("globalThis"), "__recoveryFetchCount")
}

///|
pub fn fixture_command_dom_begin(load : V, mount : V, on_frame : V) -> V {
  let group_20352 : V = invoke(load, [v("jsdom")])
  let k_jsdom : V = prop(group_20352, "JSDOM")
  let dom : V = make(k_jsdom, [
    v("<!doctype html><div id=\"command-fixture\"></div>"),
    obj([("url", v("http://localhost.test/")), ("pretendToBeVisual", v(true))]),
  ])
  let win : V = prop(dom, "window")
  let old_window : V = prop(global_value("globalThis"), "window")
  let old_document : V = prop(global_value("globalThis"), "document")
  if truthy(opt(old_window, "EventSource")) {
    put(win, "EventSource", prop(old_window, "EventSource")) |> ignore
  }
  let get_value : V = call(
    prop(prop(win, "document"), "getElementById"),
    "bind",
    [prop(win, "document")],
  )
  put(
    prop(win, "document"),
    "getElementById",
    v(fn(id : V) -> V {
      return fallback(
        fallback(invoke(get_value, [id]), () => {
          optional_method(old_document, "getElementById", [id])
        }),
        () => absent,
      )
    }),
  )
  |> ignore
  let names : V = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          make(global_value("Set"), [
            sequence(
              spread([
                sequence([v("window")]),
                sequence([v("document")]),
                sequence([v("navigator")]),
                sequence([v("location")]),
                sequence([v("history")]),
                sequence([v("Node")]),
                sequence([v("Element")]),
                sequence([v("HTMLElement")]),
                sequence([v("SVGElement")]),
                sequence([v("Event")]),
                sequence([v("MouseEvent")]),
                sequence([v("KeyboardEvent")]),
                sequence([v("CustomEvent")]),
                sequence([v("Text")]),
                sequence([v("DocumentFragment")]),
                sequence([v("MutationObserver")]),
                sequence([v("requestAnimationFrame")]),
                sequence([v("cancelAnimationFrame")]),
                v(
                  call(global_value("Array"), "from", [
                    call(
                      call(global_value("Object"), "getOwnPropertyNames", [win]),
                      "filter",
                      [
                        v(fn(n : V) -> V {
                          return call(
                            make(global_value("RegExp"), [
                              v("^(HTML|SVG).+Element$"),
                              v(""),
                            ]),
                            "test",
                            [n],
                          )
                        }),
                      ],
                    ),
                  ]),
                ),
              ]).cast(),
            ),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let previous : V = make(global_value("Map"), [
    call(names, "map", [
      v(fn(n : V) -> V {
        return sequence([
          n,
          call(global_value("Object"), "getOwnPropertyDescriptor", [
            global_value("globalThis"),
            n,
          ]),
        ])
      }),
    ]),
  ])
  let old_flush : V = prop(global_value("globalThis"), "__commandFixtureFlush")
  let queue : V = sequence([])
  let frames : V = sequence([])
  let mut draining : V = v(false)
  put(
    win,
    "queueMicrotask",
    v(fn(f : V) -> V { return call(queue, "push", [f]) }),
  )
  |> ignore
  put(
    win,
    "requestAnimationFrame",
    v(fn(f : V) -> V {
      call(frames, "push", [f]) |> ignore
      return prop(frames, "length")
    }),
  )
  |> ignore
  put(win, "cancelAnimationFrame", v(fn() -> V { undef() })) |> ignore
  for n in entries(names) {
    call(global_value("Object"), "defineProperty", [
      global_value("globalThis"),
      n,
      obj([
        ("configurable", v(true)),
        ("writable", v(true)),
        (
          "value",
          if truthy(v(same(n, v("window")))) {
            win
          } else if truthy(
              fallback(v(same(n, v("requestAnimationFrame"))), () => {
                v(same(n, v("cancelAnimationFrame")))
              }),
            ) {
            call(lookup(win, n), "bind", [win])
          } else {
            lookup(win, n)
          },
        ),
      ]),
    ])
    |> ignore
  }
  let mut close : V = undef()
  close = v(fn() -> V {
    call(prop(dom, "window"), "close", []) |> ignore
    for element_21802 in entries(previous) {
      let group_21802 : V = element_21802
      let n : V = opt(group_21802, "0")
      let d : V = opt(group_21802, "1")
      if truthy(d) {
        call(global_value("Object"), "defineProperty", [
          global_value("globalThis"),
          n,
          d,
        ])
        |> ignore
      } else {
        call(global_value("Reflect"), "deleteProperty", [
          global_value("globalThis"),
          v(string(n)),
        ])
        |> ignore
      }
    }
    if truthy(old_flush) {
      put(global_value("globalThis"), "__commandFixtureFlush", old_flush)
      |> ignore
    } else {
      call(global_value("Reflect"), "deleteProperty", [
        global_value("globalThis"),
        v("__commandFixtureFlush"),
      ])
      |> ignore
    }
    undef()
  })
  put(
    global_value("globalThis"),
    "__commandFixtureFlush",
    v(fn() -> V {
      if truthy(draining) {
        return undef()
      }
      ({
        draining = v(true)
        draining
      })
      |> ignore
      let mut steps : V = v(0)
      let attempted = wrap_exception(() => {
        while truthy(
                fallback(prop(queue, "length"), () => prop(frames, "length")),
              ) {
          if truthy(
              v(
                number(
                  {
                    steps = combine(steps, v(1))
                    steps
                  },
                ) >
                1000.0,
              ),
            ) {
            return @host.throw_value(
              make(global_value("Error"), [v("Unbounded fixture command loop")]),
            )
          }
          while truthy(prop(queue, "length")) {
            invoke(call(queue, "shift", []), []) |> ignore
          }
          if truthy(prop(frames, "length")) {
            invoke(on_frame, []) |> ignore
            invoke(call(frames, "shift", []), [v(0)]) |> ignore
          }
        }
        fallthrough
      })
      ({
        draining = v(false)
        draining
      })
      |> ignore
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => return @host.throw_value(thrown)
      }
      undef()
    }),
  )
  |> ignore
  let attempted = wrap_exception(() => {
    invoke(mount, [v("command-fixture")]) |> ignore
    call(global_value("globalThis"), "__commandFixtureFlush", []) |> ignore
    return close
  })
  match attempted {
    Ok(value) => return value
    Err(thrown) => {
      let e = thrown
      invoke(close, []) |> ignore
      return @host.throw_value(e)
    }
  }
}

///|
pub fn fixture_command_flush() -> V {
  return call(global_value("globalThis"), "__commandFixtureFlush", [])
}

///|
pub fn test_book_gateway(install : V, loader : V) -> V {
  promise(() => {
    let base : V = prop(
      prop(global_value("process"), "env"),
      "MOONCLAW_BOOK_HTTP_URL",
    )
    if truthy(
        @host.checked(() => {
          fallback(v(!truthy(base)), () => {
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [
                    v("^http:\\/\\/127\\.0\\.0\\.1:\\d+$"),
                    v(""),
                  ]),
                  "test",
                  [base],
                ),
              ),
            )
          })
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [v("Native fixture gateway URL required")]),
      )
    }
    let original : V = prop(global_value("globalThis"), "fetch")
    let attempted = wrap_async(() => {
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          global_value("globalThis"),
          v("__moonclawTransport"),
        ])
      })
      |> ignore
      @host.checked(() => invoke(install, [base])) |> ignore
      let fixture_api = invoke(loader, [v("./book-outcome-http-fixture.mjs")])
      wait(() => call(fixture_api, "verifyGatewayBookHandoff", [base]))
      |> ignore
      return v("ACTUAL_BOOK_GATEWAY_UI_PASSED")
    })
    optional_method(
      prop(global_value("globalThis"), "__moonclawTransport"),
      "clear",
      [],
    )
    |> ignore
    @host.checked(() => {
      call(global_value("Reflect"), "deleteProperty", [
        global_value("globalThis"),
        v("__moonclawTransport"),
      ])
    })
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "fetch", original))
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn book_async_fixture_ticket() -> V {
  let key : V = v("__moonbookAsyncFixtureQueue")
  let queue : V = fallback(lookup(global_value("globalThis"), key), () => {
    put(
      global_value("globalThis"),
      string(key),
      obj([
        ("tail", call(global_value("Promise"), "resolve", [])),
        ("registered", v(0)),
        ("completed", v(0)),
      ]),
    )
  })
  let ready : V = prop(queue, "tail")
  let mut release : V = undef()
  put(
    queue,
    "tail",
    make(global_value("Promise"), [
      v(fn(resolve : V) -> V {
        ({
          release = resolve
          release
        })
        |> ignore
        undef()
      }),
    ]),
  )
  |> ignore
  ({
    let prior = prop(queue, "registered")
    put(queue, "registered", combine(prop(queue, "registered"), v(1))) |> ignore
    prior
  })
  |> ignore
  let mut released : V = v(false)
  return obj([
    ("ready", ready),
    (
      "release",
      v(fn() -> V {
        if truthy(released) {
          return @host.throw_value(
            make(global_value("Error"), [v("Async fixture released twice")]),
          )
        }
        ({
          released = v(true)
          released
        })
        |> ignore
        ({
          let prior = prop(queue, "completed")
          put(queue, "completed", combine(prop(queue, "completed"), v(1)))
          |> ignore
          prior
        })
        |> ignore
        invoke(release, []) |> ignore
        if truthy(v(same(prop(queue, "completed"), prop(queue, "registered")))) {
          call(global_value("console"), "log", [
            combine(
              v("BOOK_ASYNC_TESTS_COMPLETE="),
              call(global_value("JSON"), "stringify", [
                obj([
                  ("registered", prop(queue, "registered")),
                  ("completed", prop(queue, "completed")),
                ]),
              ]),
            ),
          ])
          |> ignore
          call(global_value("Reflect"), "deleteProperty", [
            global_value("globalThis"),
            v(string(key)),
          ])
          |> ignore
        }
        undef()
      }),
    ),
  ])
}

///|
pub fn ticket_ready(ticket : V) -> V {
  return prop(ticket, "ready")
}

///|
pub fn ticket_release(ticket : V) -> V {
  return call(ticket, "release", [])
}

///|
pub fn test_actual_gateway(install : V, verify_text : V) -> V {
  promise(() => {
    let base : V = prop(
      prop(global_value("process"), "env"),
      "MOONCLAW_HTTP_FIXTURE_URL",
    )
    if truthy(
        @host.checked(() => {
          fallback(v(!truthy(base)), () => {
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [
                    v("^http:\\/\\/127\\.0\\.0\\.1:\\d+$"),
                    v(""),
                  ]),
                  "test",
                  [base],
                ),
              ),
            )
          })
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [v("Native gateway fixture URL required")]),
      )
    }
    let check : V = v(fn(ok : V, message : V) -> V {
      if truthy(v(!truthy(ok))) {
        return @host.throw_value(make(global_value("Error"), [message]))
      }
      undef()
    })
    let original_fetch : V = prop(global_value("globalThis"), "fetch")
    let original_document : V = prop(global_value("globalThis"), "document")
    let create : V = prop(global_value("URL"), "createObjectURL")
    let revoke : V = prop(global_value("URL"), "revokeObjectURL")
    let timer : V = prop(global_value("globalThis"), "setTimeout")
    let blobs : V = sequence([])
    let clicks : V = sequence([])
    let attempted = wrap_async(() => {
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          global_value("globalThis"),
          v("__moonclawTransport"),
        ])
      })
      |> ignore
      @host.checked(() => invoke(install, [base])) |> ignore
      let transport : V = prop(
        global_value("globalThis"),
        "__moonclawTransport",
      )
      let denied : V = wait(() => {
        invoke(global_value("fetch"), [combine(base, v("/v1/artifacts"))])
      })
      @host.checked(() => {
        invoke(check, [
          v(same(prop(denied, "status"), v(401))),
          v("native read requires auth"),
        ])
      })
      |> ignore
      wait(() => call(denied, "text", [])) |> ignore
      @host.checked(() => {
        call(transport, "setToken", [base, v("fixture-only-token")])
      })
      |> ignore
      let read : V = wait(() => {
        invoke(global_value("fetch"), [combine(base, v("/v1/artifacts"))])
      })
      @host.checked(() => {
        invoke(check, [
          v(same(prop(read, "status"), v(200))),
          v("native authenticated read"),
        ])
      })
      |> ignore
      ({
        let arguments : FixedArray[V] = [
          call(prop(wait(() => call(read, "json", [])), "artifacts"), "some", [
            v(fn(a : V) -> V {
              return then_value(v(same(prop(a, "id"), v("artifact-exact"))), () => {
                v(same(prop(a, "run_id"), v("run-owned")))
              })
            }),
          ]),
          v("native artifact identity"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      let text : V = wait(() => {
        invoke(global_value("fetch"), [
          combine(base, v("/v1/artifacts/text-exact")),
        ])
      })
      @host.checked(() => {
        invoke(check, [
          v(same(prop(text, "status"), v(200))),
          v("native text GET"),
        ])
      })
      |> ignore
      ({
        let arguments : FixedArray[V] = [
          invoke(verify_text, [wait(() => call(text, "text", []))]),
          v("native text response reaches shipped decoder and editor unchanged"),
        ]
        @host.checked(() => invoke(check, arguments))
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "document",
          obj([
            ("body", obj([("appendChild", v(fn() -> V { undef() }))])),
            (
              "createElement",
              @host.wrap_method(fn(_receiver : V, _args_list : V) -> V {
                return obj([
                  (
                    "click",
                    @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
                      call(clicks, "push", [prop(receiver, "download")])
                      |> ignore
                      undef()
                    }),
                  ),
                  ("remove", v(fn() -> V { undef() })),
                ])
              }),
            ),
          ]),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("URL"),
          "createObjectURL",
          v(fn(blob : V) -> V {
            call(blobs, "push", [blob]) |> ignore
            return v("blob:actual-gateway-fixture")
          }),
        )
      })
      |> ignore
      @host.checked(() => {
        put(global_value("URL"), "revokeObjectURL", v(fn() -> V { undef() }))
      })
      |> ignore
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "setTimeout",
          v(fn(fn_value : V, ms : V) -> V {
            return if truthy(v(same(ms, v(30000)))) {
              invoke(timer, [fn_value, v(0)])
            } else {
              invoke(timer, [fn_value, ms])
            }
          }),
        )
      })
      |> ignore
      let result_value : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(transport, "download", [
            base,
            v("run-owned"),
            v("artifact-exact"),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(prop(result_value, "ok"), () => {
            v(same(lookup(clicks, v(0)), v("报告📄.pdf")))
          }),
          v("native download accepted by browser boundary"),
        ])
      })
      |> ignore
      let binary : V = make(global_value("Uint8Array"), [
        wait(() => call(lookup(blobs, v(0)), "arrayBuffer", [])),
      ])
      @host.checked(() => {
        invoke(check, [
          v(
            same(
              invoke(global_value("String"), [binary]),
              invoke(global_value("String"), [
                make(global_value("Uint8Array"), [
                  sequence([
                    v(37),
                    v(80),
                    v(68),
                    v(70),
                    v(45),
                    v(49),
                    v(46),
                    v(55),
                    v(0),
                    v(255),
                    v(128),
                    v(192),
                    v(254),
                    v(10),
                    v(69),
                    v(79),
                    v(70),
                  ]),
                ]),
              ]),
            ),
          ),
          v("native raw HTTP bytes preserved end to end"),
        ])
      })
      |> ignore
      let wrong : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(transport, "download", [
            base,
            v("other-run"),
            v("artifact-exact"),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(prop(wrong, "ok"))), () => {
            v(same(prop(clicks, "length"), v(1)))
          }),
          v("native wrong run refused"),
        ])
      })
      |> ignore
      @host.checked(() => call(transport, "clear", [])) |> ignore
      let unauth : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(transport, "download", [
            base,
            v("run-owned"),
            v("artifact-exact"),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          then_value(v(!truthy(prop(unauth, "ok"))), () => {
            call(prop(unauth, "error"), "includes", [v("token")])
          }),
          v("native cleared token refused"),
        ])
      })
      |> ignore
      return v("ACTUAL_GATEWAY_UI_PASSED")
    })
    optional_method(
      prop(global_value("globalThis"), "__moonclawTransport"),
      "clear",
      [],
    )
    |> ignore
    @host.checked(() => {
      call(global_value("Reflect"), "deleteProperty", [
        global_value("globalThis"),
        v("__moonclawTransport"),
      ])
    })
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "fetch", original_fetch))
    |> ignore
    @host.checked(() => {
      put(global_value("globalThis"), "document", original_document)
    })
    |> ignore
    @host.checked(() => put(global_value("URL"), "createObjectURL", create))
    |> ignore
    @host.checked(() => put(global_value("URL"), "revokeObjectURL", revoke))
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "setTimeout", timer))
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn real_recovery_ui_http(install : V, inspect : V, render : V) -> V {
  promise(() => {
    let fs : V = wait(() => {
      call(global_value("Promise"), "resolve", [
        call(global_value("process"), "getBuiltinModule", [
          v("node:fs/promises"),
        ]),
      ])
    })
    let base : V = prop(
      prop(global_value("process"), "env"),
      "MOONCLAW_HTTP_FIXTURE_URL",
    )
    if truthy(
        @host.checked(() => {
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [
                  v("^http:\\/\\/127\\.0\\.0\\.1:\\d+$"),
                  v(""),
                ]),
                "test",
                [fallback(base, () => v(""))],
              ),
            ),
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [v("private real gateway required")]),
      )
    }
    let cases : V = call(global_value("JSON"), "parse", [
      wait(() => {
        call(fs, "readFile", [
          combine(
            prop(prop(global_value("process"), "env"), "ROUND55_FIXTURE_ROOT"),
            v("/cases.json"),
          ),
          v("utf8"),
        ])
      }),
    ])
    let check : V = v(fn(ok : V, why : V) -> V {
      if truthy(v(!truthy(ok))) {
        return @host.throw_value(make(global_value("Error"), [why]))
      }
      undef()
    })
    let old_fetch : V = prop(global_value("globalThis"), "fetch")
    let attempted = wrap_async(() => {
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          global_value("globalThis"),
          v("__moonclawTransport"),
        ])
      })
      |> ignore
      @host.checked(() => invoke(install, [base])) |> ignore
      @host.checked(() => {
        call(
          prop(global_value("globalThis"), "__moonclawTransport"),
          "setToken",
          [base, v("fixture-only-token")],
        )
      })
      |> ignore
      let transport_fetch : V = prop(global_value("globalThis"), "fetch")
      let reads : V = sequence([])
      put(
        global_value("globalThis"),
        "fetch",
        @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
          promise(() => {
            let args : V = @host.call(args_list, "slice", [@host.v(0)])
            let response : V = wait(() => {
              invoke(
                transport_fetch,
                spread([v(call(global_value("Array"), "from", [args]))]).cast(),
              )
            })
            call(reads, "push", [
              obj([
                ("status", prop(response, "status")),
                (
                  "body",
                  wait(() => call(call(response, "clone", []), "text", [])),
                ),
              ]),
            ])
            |> ignore
            return response
          })
        }),
      )
      |> ignore
      for item in entries(cases) {
        let request : V = @host.checked(() => {
          obj([
            ("protocol_version", v(1)),
            ("instance_id", call(v("a"), "repeat", [v(32)])),
            ("workspace_id", v("book")),
            ("retention_id", prop(item, "retention_id")),
            ("pending_attempt_id", prop(item, "pending_attempt_id")),
            ("request_id", v("inspection-7")),
          ])
        })
        let raw_value : V = wait(() => {
          invoke(inspect, [
            base,
            call(v("b"), "repeat", [v(64)]),
            call(global_value("JSON"), "stringify", [request]),
          ])
        })
        let value : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [raw_value])
        })
        @host.checked(() => {
          invoke(check, [
            then_value(v(same(prop(value, "outcome"), prop(item, "outcome"))), () => {
              v(
                same(
                  prop(value, "pending_attempt_id"),
                  prop(request, "pending_attempt_id"),
                ),
              )
            }),
            combine(
              combine(
                combine(
                  v("actual Fort observation bound to original attempt: "),
                  prop(item, "outcome"),
                ),
                v(" / "),
              ),
              call(global_value("JSON"), "stringify", [
                call(reads, "at", [v(-1.0)]),
              ]),
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          invoke(check, [
            then_value(
              then_value(v(same(prop(value, "pending_attempt"), v(true))), () => {
                v(same(prop(value, "retry_allowed"), v(false)))
              }),
              () => {
                v(same(prop(value, "historical_success_confirmed"), v(false)))
              },
            ),
            v("read-only unresolved semantics"),
          ])
        })
        |> ignore
        @host.checked(() => {
          invoke(check, [
            then_value(v(!truthy(call(raw_value, "includes", [v("CANARY")]))), () => {
              v(
                !truthy(
                  call(raw_value, "includes", [
                    prop(
                      prop(global_value("process"), "env"),
                      "ROUND55_FIXTURE_ROOT",
                    ),
                  ]),
                ),
              )
            }),
            v("no private paths or secrets"),
          ])
        })
        |> ignore
        @host.checked(() => {
          invoke(check, [
            invoke(render, [raw_value]),
            v(
              "actual HTTP observation passes compiled UI binding and owner DOM rendering",
            ),
          ])
        })
        |> ignore
        let wrong : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(inspect, [
              base,
              call(v("b"), "repeat", [v(64)]),
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  request,
                  obj([("pending_attempt_id", v("wrong-attempt"))]),
                ]),
              ]),
            ])
          }),
        ])
        @host.checked(() => {
          invoke(check, [
            v(same(v(type_name(prop(wrong, "error"))), v("string"))),
            v("stale attempt refused"),
          ])
        })
        |> ignore
        let denied : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(inspect, [
              base,
              call(v("c"), "repeat", [v(64)]),
              call(global_value("JSON"), "stringify", [request]),
            ])
          }),
        ])
        @host.checked(() => {
          invoke(check, [
            v(same(v(type_name(prop(denied, "error"))), v("string"))),
            v("wrong execution token refused"),
          ])
        })
        |> ignore
      }
      @host.checked(() => {
        call(prop(global_value("globalThis"), "__moonclawTransport"), "clear", [])
      })
      |> ignore
      let denied : V = call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(inspect, [
            base,
            call(v("b"), "repeat", [v(64)]),
            call(global_value("JSON"), "stringify", [
              obj([
                ("protocol_version", v(1)),
                ("instance_id", call(v("a"), "repeat", [v(32)])),
                ("workspace_id", v("book")),
                ("retention_id", prop(lookup(cases, v(0)), "retention_id")),
                (
                  "pending_attempt_id",
                  prop(lookup(cases, v(0)), "pending_attempt_id"),
                ),
                ("request_id", v("inspection-7")),
              ]),
            ]),
          ])
        }),
      ])
      @host.checked(() => {
        invoke(check, [
          v(same(v(type_name(prop(denied, "error"))), v("string"))),
          v("gateway bearer token required independently"),
        ])
      })
      |> ignore
      return v("ROUND55_ACTUAL_FORT_GATEWAY_COMPILED_UI_PASSED")
    })
    optional_method(
      prop(global_value("globalThis"), "__moonclawTransport"),
      "clear",
      [],
    )
    |> ignore
    @host.checked(() => {
      call(global_value("Reflect"), "deleteProperty", [
        global_value("globalThis"),
        v("__moonclawTransport"),
      ])
    })
    |> ignore
    @host.checked(() => put(global_value("globalThis"), "fetch", old_fetch))
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}
