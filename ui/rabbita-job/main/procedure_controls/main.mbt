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
  truthy,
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
let need : Ref[V] = Ref(undef())

///|
fn bind_procedures(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-procedure-"), key)])
  })
  let root : V = invoke(node, [v("panel")])
  if truthy(
      fallback(v(!truthy(root)), () => prop(prop(root, "dataset"), "bound")),
    ) {
    return absent
  }
  put(prop(root, "dataset"), "bound", v("true")) |> ignore
  let events : V = make(global_value("AbortController"), [])
  let session : V = make(
    prop(prop(api_bindings, "dependency_0"), "ProcedureSession"),
    [],
  )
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
  let context_text : V = v(fn() -> V {
    return fallback(opt(invoke(node, [v("context")]), "textContent"), () => {
      v("")
    })
  })
  let context : V = v(fn() -> V {
    return call(global_value("JSON"), "parse", [invoke(context_text, [])])
  })
  let mut base : V = undef()
  base = v(fn() -> V {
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
  let mut controller : V = absent
  let mut bound_context : V = invoke(context_text, [])
  let mut bound_epoch : V = invoke(epoch, [])
  let status : V = v(fn(message : V) -> V {
    put(invoke(node, [v("status")]), "textContent", message) |> ignore
    undef()
  })
  let evidence : V = v(fn() -> V {
    let record : V = optional_method(
      opt(prop(session, "inventory"), "records"),
      "find",
      [
        v(fn(item : V) -> V {
          return v(
            same(prop(item, "path"), prop(invoke(node, [v("choice")]), "value")),
          )
        }),
      ],
    )
    if truthy(v(!truthy(record))) {
      put(
        invoke(node, [v("evidence")]),
        "textContent",
        v("No matching procedure selected"),
      )
      |> ignore
      put(invoke(node, [v("original")]), "textContent", v("")) |> ignore
      return undef()
    }
    let description : V = invoke(
      prop(prop(api_bindings, "dependency_0"), "describeProcedure"),
      [record],
    )
    put(
      invoke(node, [v("evidence")]),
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
                        combine(
                          combine(
                            combine(
                              prop(description, "title"),
                              v("\nApplicability: "),
                            ),
                            prop(description, "applicability"),
                          ),
                          v("\nRecorded outcome: "),
                        ),
                        prop(description, "outcome"),
                      ),
                      v("\nRecorded effort: "),
                    ),
                    prop(description, "effort"),
                  ),
                  v("\nVerification: "),
                ),
                prop(description, "verification"),
              ),
              v("\nExact record: "),
            ),
            prop(record, "path"),
          ),
          v("\n"),
        ),
        prop(record, "sha256"),
      ),
    )
    |> ignore
    put(
      invoke(node, [v("original")]),
      "textContent",
      prop(record, "content_utf8"),
    )
    |> ignore
    undef()
  })
  let choices : V = v(fn() -> V {
    let selected : V = prop(invoke(node, [v("choice")]), "value")
    call(invoke(node, [v("choice")]), "replaceChildren", []) |> ignore
    let records : V = invoke(
      prop(prop(api_bindings, "dependency_0"), "matchingProcedures"),
      [
        fallback(opt(prop(session, "inventory"), "records"), () => sequence([])),
        prop(invoke(node, [v("query")]), "value"),
      ],
    )
    for
      element_1953 in entries(
        sequence(
          spread([
            sequence([
              sequence([
                v(""),
                if truthy(prop(records, "length")) {
                  v("Choose a procedure after inspecting its conditions")
                } else {
                  v("No matching accepted procedure")
                },
              ]),
            ]),
            v(
              call(global_value("Array"), "from", [
                call(records, "map", [
                  v(fn(record : V) -> V {
                    return sequence([
                      prop(record, "path"),
                      prop(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_0"),
                            "describeProcedure",
                          ),
                          [record],
                        ),
                        "title",
                      ),
                    ])
                  }),
                ]),
              ]),
            ),
          ]).cast(),
        ),
      ) {
      let group_1953 : V = element_1953
      let value : V = opt(group_1953, "0")
      let label : V = opt(group_1953, "1")
      let option : V = call(document, "createElement", [v("option")])
      put(option, "value", value) |> ignore
      put(option, "textContent", label) |> ignore
      call(invoke(node, [v("choice")]), "appendChild", [option]) |> ignore
    }
    put(
      invoke(node, [v("choice")]),
      "value",
      if truthy(
          call(records, "some", [
            v(fn(record : V) -> V {
              return v(same(prop(record, "path"), selected))
            }),
          ]),
        ) {
        selected
      } else {
        v("")
      },
    )
    |> ignore
    invoke(evidence, []) |> ignore
    undef()
  })
  let read_j_s_o_n : V = v(fn(url : V, signal : V) -> V {
    promise(() => {
      let response : V = wait(() => {
        invoke(
          fallback(prop(options, "fetch"), () => {
            prop(global_value("globalThis"), "fetch")
          }),
          [
            url,
            obj([
              ("cache", v("no-store")),
              ("redirect", v("error")),
              ("signal", signal),
            ]),
          ],
        )
      })
      let value : V = wait(() => call(response, "json", []))
      @host.checked(() => {
        invoke(need.val, [
          prop(response, "ok"),
          fallback(opt(prop(value, "error"), "message"), () => {
            v("Could not read the selected work context; check gateway access")
          }),
        ])
      })
      |> ignore
      return value
    })
  })
  let inventory : V = v(fn(ctx : V, gateway : V, signal : V) -> V {
    return invoke(read_j_s_o_n, [
      combine(
        combine(
          combine(gateway, v("/v1/cowork/sessions/")),
          invoke(global_value("encodeURIComponent"), [prop(ctx, "session_key")]),
        ),
        v("/procedures"),
      ),
      signal,
    ])
  })
  let perform : V = v(fn(operation : V) -> V {
    return v(fn() -> V {
      promise(() => {
        let text : V = @host.checked(() => invoke(context_text, []))
        let ctx : V = @host.checked(() => invoke(context, []))
        let gateway : V = @host.checked(() => invoke(base, []))
        let started_epoch : V = @host.checked(() => invoke(epoch, []))
        if truthy(prop(session, "pending")) {
          return undef()
        }
        let active_controller : V = @host.checked(() => {
          make(global_value("AbortController"), [])
        })
        @host.checked(() => {
          controller = active_controller
          controller
        })
        |> ignore
        let signal : V = prop(active_controller, "signal")
        let current_value : V = v(fn() -> V {
          return invoke(need.val, [
            then_value(
              then_value(
                then_value(
                  then_value(v(!same(prop(root, "isConnected"), v(false))), () => {
                    v(same(invoke(context_text, []), text))
                  }),
                  () => v(same(invoke(base, []), gateway)),
                ),
                () => v(same(invoke(epoch, []), started_epoch)),
              ),
              () => v(!truthy(prop(signal, "aborted"))),
            ),
            v(
              "Work thread, folder or gateway access changed; the draft was kept",
            ),
          ])
        })
        let finalized = wrap_async(() => {
          let attempted = wrap_async(() => {
            @host.checked(() => {
              invoke(need.val, [gateway, v("Connect the current gateway first")])
            })
            |> ignore
            @host.checked(() => {
              invoke(need.val, [
                fallback(v(!truthy(prop(ctx, "cwd_override"))), () => {
                  v(same(prop(ctx, "cwd_override"), prop(ctx, "cwd")))
                }),
                v(
                  "Save the work folder change before loading or selecting a procedure",
                ),
              ])
            })
            |> ignore
            ({
              let pending_item = call(session, "transaction", [
                v(fn(valid : V) -> V {
                  promise(() => {
                    let checked_value : V = v(fn() -> V {
                      invoke(valid, []) |> ignore
                      invoke(current_value, []) |> ignore
                      undef()
                    })
                    wait(() => {
                      invoke(operation, [ctx, gateway, signal, checked_value])
                    })
                    |> ignore
                    @host.checked(() => invoke(checked_value, [])) |> ignore
                    undef()
                  })
                }),
              ])
              wait(() => pending_item)
            })
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => value
            Err(thrown) => {
              let error_value = thrown
              if truthy(v(!same(prop(root, "isConnected"), v(false)))) {
                if truthy(
                    @host.checked(() => {
                      v(
                        same(
                          prop(invoke(node, [v("comparison")]), "textContent"),
                          v("Refreshing the exact linked result…"),
                        ),
                      )
                    }),
                  ) {
                  @host.checked(() => {
                    put(
                      invoke(node, [v("comparison")]),
                      "textContent",
                      v(
                        "Comparison unavailable; retained work is unchanged. See the status below",
                      ),
                    )
                  })
                  |> ignore
                }
                @host.checked(() => {
                  invoke(status, [
                    fallback(prop(error_value, "message"), () => {
                      v("Read failed; draft kept")
                    }),
                  ])
                })
                |> ignore
              }
              fallthrough
            }
          }
        })
        if truthy(v(same(controller, active_controller))) {
          @host.checked(() => {
            controller = absent
            controller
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
  invoke(listen, [
    invoke(node, [v("load")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, gateway : V, signal : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => put(session, "inventory", absent)) |> ignore
          @host.checked(() => invoke(choices, [])) |> ignore
          let value : V = {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_0"), "readProcedures"),
              [wait(() => invoke(inventory, [ctx, gateway, signal])), ctx],
            )
            wait(() => pending_item)
          }
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => put(session, "inventory", value)) |> ignore
          @host.checked(() => invoke(choices, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              if truthy(prop(prop(value, "records"), "length")) {
                v(
                  "Inspect the original method, select it, then explain applicability and expected result",
                )
              } else {
                combine(
                  combine(
                    v("No accepted procedure available ("),
                    prop(value, "status"),
                  ),
                  v(
                    "). Ordinary work remains available; no method was invented",
                  ),
                )
              },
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
    invoke(node, [v("query")]),
    v("input"),
    v(fn() -> V {
      call(session, "cancel", []) |> ignore
      optional_method(controller, "abort", []) |> ignore
      invoke(choices, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("choice")]),
    v("change"),
    v(fn() -> V {
      call(session, "cancel", []) |> ignore
      optional_method(controller, "abort", []) |> ignore
      invoke(evidence, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  for key in entries(sequence([v("why"), v("expected"), v("composer")])) {
    invoke(listen, [
      invoke(node, [key]),
      v("input"),
      v(fn() -> V {
        if truthy(prop(session, "pending")) {
          call(session, "cancel", []) |> ignore
          optional_method(controller, "abort", []) |> ignore
        }
        undef()
      }),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(node, [v("apply")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, gateway : V, signal : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              prop(session, "inventory"),
              v("Load accepted procedures first"),
            ])
          })
          |> ignore
          let draft : V = @host.checked(() => {
            prop(invoke(node, [v("composer")]), "value")
          })
          let path : V = @host.checked(() => {
            prop(invoke(node, [v("choice")]), "value")
          })
          let why : V = @host.checked(() => {
            prop(invoke(node, [v("why")]), "value")
          })
          let expected : V = @host.checked(() => {
            prop(invoke(node, [v("expected")]), "value")
          })
          let choice : V = {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_0"), "chooseProcedure"),
              [
                prop(session, "inventory"),
                path,
                why,
                expected,
                wait(() => invoke(inventory, [ctx, gateway, signal])),
              ],
            )
            wait(() => pending_item)
          }
          @host.checked(() => invoke(valid, [])) |> ignore
          let composed : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_0"), "composeProcedureDraft"),
              [draft, choice],
            )
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(same(prop(invoke(node, [v("composer")]), "value"), draft)),
              v("Work draft changed during the read; apply again when ready"),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(invoke(node, [v("composer")]), "value", composed)
          })
          |> ignore
          @host.checked(() => put(session, "pending", v(false))) |> ignore
          @host.checked(() => {
            call(invoke(node, [v("composer")]), "dispatchEvent", [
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
                "Approach placed in the work draft with its exact source. Choose Plan, inspect Preview, Promote, then Confirm only the work you approve",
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
    invoke(node, [v("compare")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, gateway : V, signal : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => {
            put(
              invoke(node, [v("comparison")]),
              "textContent",
              v("Refreshing the exact linked result…"),
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(need.val, [
              prop(ctx, "run_id"),
              v("Confirm the reviewed proposal and wait for its linked run"),
            ])
          })
          |> ignore
          let detail : V = wait(() => {
            invoke(read_j_s_o_n, [
              combine(
                combine(gateway, v("/v1/jobs/runs/")),
                invoke(global_value("encodeURIComponent"), [prop(ctx, "run_id")]),
              ),
              signal,
            ])
          })
          let result_value : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_0"), "compareProcedure"),
              [ctx, detail],
            )
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          let prior : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_0"), "describeProcedure"),
              [prop(prop(result_value, "choice"), "record")],
            )
          })
          @host.checked(() => {
            put(
              invoke(node, [v("comparison")]),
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
                                combine(
                                  combine(
                                    combine(
                                      combine(
                                        combine(
                                          combine(
                                            combine(
                                              combine(
                                                combine(
                                                  combine(
                                                    combine(
                                                      combine(
                                                        combine(
                                                          v(
                                                            "Selected approach: ",
                                                          ),
                                                          prop(prior, "title"),
                                                        ),
                                                        v("\nWhy it applies: "),
                                                      ),
                                                      prop(
                                                        prop(
                                                          result_value, "choice",
                                                        ),
                                                        "applicability_reason",
                                                      ),
                                                    ),
                                                    v("\nExpected: "),
                                                  ),
                                                  prop(
                                                    prop(result_value, "choice"),
                                                    "expected_result",
                                                  ),
                                                ),
                                                v(
                                                  "\nHistorical recorded outcome: ",
                                                ),
                                              ),
                                              prop(prior, "outcome"),
                                            ),
                                            v("\nHistorical recorded effort: "),
                                          ),
                                          prop(prior, "effort"),
                                        ),
                                        v("\nCurrent run: "),
                                      ),
                                      prop(ctx, "run_id"),
                                    ),
                                    v(" · "),
                                  ),
                                  prop(result_value, "status"),
                                ),
                                v("\nDelivered summary: "),
                              ),
                              prop(result_value, "summary"),
                            ),
                            if truthy(prop(result_value, "error")) {
                              combine(
                                v("\nError: "),
                                prop(result_value, "error"),
                              )
                            } else {
                              v("")
                            },
                          ),
                          v("\nRecorded elapsed runtime: "),
                        ),
                        if truthy(
                            v(same(prop(result_value, "elapsed_ms"), absent)),
                          ) {
                          v("Unknown")
                        } else {
                          combine(prop(result_value, "elapsed_ms"), v(" ms"))
                        },
                      ),
                      v(
                        "\nTokens and cost: not measured by this comparison\nRetained artifacts: ",
                      ),
                    ),
                    fallback(
                      call(
                        call(prop(result_value, "artifacts"), "map", [
                          v(fn(item : V) -> V {
                            return combine(
                              combine(prop(item, "logical_key"), v(" @")),
                              prop(item, "version"),
                            )
                          }),
                        ]),
                        "join",
                        [v(", ")],
                      ),
                      () => v("None recorded"),
                    ),
                  ),
                  v("\n"),
                ),
                prop(result_value, "assessment"),
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              if truthy(prop(result_value, "terminal")) {
                v(
                  "Compare the expected result with the retained artifacts in the Artifacts tab. Book learning and final acceptance still require their own review",
                )
              } else {
                v(
                  "The linked run is still pending; refresh the comparison after it finishes",
                )
              },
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
      call(session, "cancel", []) |> ignore
      optional_method(controller, "abort", []) |> ignore
      invoke(status, [
        v("Pending read interrupted; your work draft is unchanged"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  return obj([
    ("session", session),
    (
      "sync",
      v(fn() -> V {
        if truthy(
            fallback(v(!same(bound_context, invoke(context_text, []))), () => {
              v(!same(bound_epoch, invoke(epoch, [])))
            }),
          ) {
          call(session, "cancel", []) |> ignore
          optional_method(controller, "abort", []) |> ignore
          put(session, "inventory", absent) |> ignore
          invoke(choices, []) |> ignore
          put(
            invoke(node, [v("comparison")]),
            "textContent",
            v(
              "Context changed. Refresh the linked result; earlier observations are not current",
            ),
          )
          |> ignore
          ({
            bound_context = invoke(context_text, [])
            bound_context
          })
          |> ignore
          ({
            bound_epoch = invoke(epoch, [])
            bound_epoch
          })
          |> ignore
        }
        undef()
      }),
    ),
    (
      "dispose",
      v(fn() -> V {
        call(session, "cancel", []) |> ignore
        optional_method(controller, "abort", []) |> ignore
        call(events, "abort", []) |> ignore
        call(global_value("Reflect"), "deleteProperty", [
          prop(root, "dataset"),
          v("bound"),
        ])
        |> ignore
        undef()
      }),
    ),
  ])
}

///|
fn install_procedures(document : V) -> V {
  let mut binding : V = absent
  let mut mounted : V = absent
  let mut sync : V = undef()
  sync = v(fn() -> V {
    let root : V = call(document, "getElementById", [v("claw-procedure-panel")])
    if truthy(v(!same(root, mounted))) {
      optional_method(binding, "dispose", []) |> ignore
      ({
        mounted = root
        mounted
      })
      |> ignore
      ({
        binding = if truthy(root) {
          bind_procedures(document, undef())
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
    ("bindProcedures", v(bind_procedures)),
    ("installProcedures", v(install_procedures)),
  ])
}
