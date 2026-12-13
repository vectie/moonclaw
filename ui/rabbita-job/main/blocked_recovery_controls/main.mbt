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
  same,
  combine,
  obj,
  accessor,
  merge,
  sequence,
  fallback,
  then_value,
  default_value,
  optional_method,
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
fn bind_blocked_recovery(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-recovery-"), key)])
  })
  let root : V = invoke(node, [v("panel")])
  if truthy(
      fallback(v(!truthy(root)), () => prop(prop(root, "dataset"), "bound")),
    ) {
    return absent
  }
  put(prop(root, "dataset"), "bound", v("true")) |> ignore
  let events : V = make(global_value("AbortController"), [])
  let listen : V = v(fn(key : V, type_value : V, callback : V) -> V {
    return call(invoke(node, [key]), "addEventListener", [
      type_value,
      callback,
      obj([("signal", prop(events, "signal"))]),
    ])
  })
  let transport : V = fallback(prop(options, "transport"), () => {
    v(fn() -> V {
      return prop(global_value("globalThis"), "__moonclawTransport")
    })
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
  let context_text : V = v(fn() -> V {
    return fallback(opt(invoke(node, [v("context")]), "textContent"), () => {
      v("")
    })
  })
  let mut scope : V = v("")
  let mut session : V = absent
  let mut pending : V = v(false)
  let mut controller : V = absent
  let mut generation : V = v(0)
  let mut access : V = invoke(epoch, [])
  let mut storage_error : V = v("")
  let mut storage_blocked : V = v(false)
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
  let status : V = v(fn(message : V) -> V {
    put(
      invoke(node, [v("status")]),
      "textContent",
      combine(
        message,
        if truthy(storage_error) {
          combine(v("\n"), storage_error)
        } else {
          v("")
        },
      ),
    )
    |> ignore
    undef()
  })
  let key : V = v(fn() -> V {
    return combine(
      combine(
        combine(v("moonclaw-blocked-recovery:"), invoke(base, [])),
        v(":"),
      ),
      invoke(context_text, []),
    )
  })
  let persist : V = v(fn() -> V {
    if truthy(storage_blocked) {
      return undef()
    }
    let attempted = wrap_exception(() => {
      invoke(need.val, [storage, v("storage unavailable")]) |> ignore
      call(storage, "setItem", [
        invoke(key, []),
        call(global_value("JSON"), "stringify", [prop(session, "state")]),
      ])
      |> ignore
      ({
        storage_error = v("")
        storage_error
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let __value = thrown
        ({
          storage_error = v(
            "Browser storage is unavailable. Keep a copy of the answer before closing this page; reload recovery is not guaranteed.",
          )
          storage_error
        })
        |> ignore
      }
    }
    undef()
  })
  let render : V = v(fn() -> V {
    put(
      invoke(node, [v("answer")]),
      "value",
      prop(prop(session, "state"), "draft"),
    )
    |> ignore
    put(
      invoke(node, [v("answer")]),
      "readOnly",
      v(!same(prop(prop(session, "state"), "phase"), v("draft"))),
    )
    |> ignore
    put(
      invoke(node, [v("evidence")]),
      "textContent",
      if truthy(prop(session, "snapshot")) {
        invoke(prop(prop(api_bindings, "dependency_0"), "describeRecovery"), [
          prop(session, "snapshot"),
        ])
      } else {
        v(
          "Refresh to inspect the exact retained run. No execution is started by loading.",
        )
      },
    )
    |> ignore
    put(
      invoke(node, [v("resume")]),
      "disabled",
      fallback(
        fallback(
          fallback(pending, () => {
            v(!truthy(opt(prop(session, "snapshot"), "can_resume")))
          }),
          () => {
            v(
              !same(
                prop(prop(session, "snapshot"), "checkpoint"),
                prop(prop(session, "state"), "checkpoint"),
              ),
            )
          },
        ),
        () => {
          v(
            !truthy(
              call(sequence([v("draft"), v("uncertain")]), "includes", [
                prop(prop(session, "state"), "phase"),
              ]),
            ),
          )
        },
      ),
    )
    |> ignore
    put(
      invoke(node, [v("resume")]),
      "textContent",
      if truthy(v(same(prop(prop(session, "state"), "phase"), v("uncertain")))) {
        v("Retry same checkpoint safely")
      } else {
        v("Continue this blocked step")
      },
    )
    |> ignore
    put(
      invoke(node, [v("adopt")]),
      "disabled",
      fallback(
        fallback(
          fallback(pending, () => {
            v(!truthy(opt(prop(session, "snapshot"), "can_resume")))
          }),
          () => v(same(prop(prop(session, "state"), "phase"), v("uncertain"))),
        ),
        () => {
          then_value(
            v(same(prop(prop(session, "state"), "phase"), v("submitted"))),
            () => {
              v(
                same(
                  prop(prop(session, "snapshot"), "checkpoint"),
                  prop(prop(session, "state"), "checkpoint"),
                ),
              )
            },
          )
        },
      ),
    )
    |> ignore
    undef()
  })
  let interrupt : V = v(fn() -> V {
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
    optional_method(controller, "abort", []) |> ignore
    ({
      controller = absent
      controller
    })
    |> ignore
    ({
      pending = v(false)
      pending
    })
    |> ignore
    undef()
  })
  let sync : V = v(fn() -> V {
    let next : V = combine(
      combine(invoke(base, []), v(":")),
      invoke(context_text, []),
    )
    if truthy(
        then_value(v(same(next, scope)), () => {
          v(same(access, invoke(epoch, [])))
        }),
      ) {
      return undef()
    }
    invoke(interrupt, []) |> ignore
    ({
      scope = next
      scope
    })
    |> ignore
    ({
      access = invoke(epoch, [])
      access
    })
    |> ignore
    let mut saved : V = absent
    let attempted = wrap_exception(() => {
      let raw_value : V = optional_method(storage, "getItem", [invoke(key, [])])
      if truthy(raw_value) {
        ({
          saved = call(global_value("JSON"), "parse", [raw_value])
          saved
        })
        |> ignore
      }
      ({
        session = make(
          prop(prop(api_bindings, "dependency_0"), "BlockedRecovery"),
          [saved],
        )
        session
      })
      |> ignore
      ({
        storage_error = v("")
        storage_error
      })
      |> ignore
      ({
        storage_blocked = v(false)
        storage_blocked
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let __value = thrown
        ({
          session = make(
            prop(prop(api_bindings, "dependency_0"), "BlockedRecovery"),
            [],
          )
          session
        })
        |> ignore
        ({
          storage_blocked = v(true)
          storage_blocked
        })
        |> ignore
        ({
          storage_error = v(
            "Saved answer could not be read and was left untouched. Do not submit until its earlier outcome is checked.",
          )
          storage_error
        })
        |> ignore
        put(prop(session, "state"), "phase", v("uncertain")) |> ignore
      }
    }
    invoke(render, []) |> ignore
    invoke(status, [
      if truthy(v(same(prop(prop(session, "state"), "phase"), v("uncertain")))) {
        v(
          "An earlier submission may have reached the gateway. Refresh to reconcile it before doing anything else.",
        )
      } else {
        v(
          "Your answer is kept for this gateway, work thread and run in this browser tab.",
        )
      },
    ])
    |> ignore
    undef()
  })
  let request : V = v(fn(url : V, init_value : V) -> V {
    promise(() => {
      let response : V = wait(() => {
        invoke(
          fallback(prop(options, "fetch"), () => {
            prop(global_value("globalThis"), "fetch")
          }),
          [
            url,
            merge([
              obj([("cache", v("no-store")), ("redirect", v("error"))]),
              init_value,
              obj([]),
            ]),
          ],
        )
      })
      let value : V = wait(() => call(response, "json", []))
      if truthy(v(!truthy(prop(response, "ok")))) {
        let error_value : V = @host.checked(() => {
          make(global_value("Error"), [
            fallback(opt(prop(value, "error"), "message"), () => {
              v("Gateway request failed; refresh the retained run")
            }),
          ])
        })
        @host.checked(() => {
          put(error_value, "code", opt(prop(value, "error"), "code"))
        })
        |> ignore
        return @host.reject(error_value)
      }
      return value
    })
  })
  let perform : V = v(fn(fn_value : V) -> V {
    return v(fn() -> V {
      promise(() => {
        @host.checked(() => invoke(sync, [])) |> ignore
        if truthy(pending) {
          return undef()
        }
        @host.checked(() => {
          pending = v(true)
          pending
        })
        |> ignore
        let ticket : V = {
          generation = combine(generation, v(1))
          generation
        }
        let text : V = @host.checked(() => invoke(context_text, []))
        let gateway : V = @host.checked(() => invoke(base, []))
        let started_epoch : V = @host.checked(() => invoke(epoch, []))
        @host.checked(() => {
          controller = make(global_value("AbortController"), [])
          controller
        })
        |> ignore
        let signal : V = prop(controller, "signal")
        let valid : V = v(fn() -> V {
          return invoke(need.val, [
            then_value(
              then_value(
                then_value(
                  then_value(
                    then_value(v(same(ticket, generation)), () => {
                      v(!same(prop(root, "isConnected"), v(false)))
                    }),
                    () => v(same(invoke(context_text, []), text)),
                  ),
                  () => v(same(invoke(base, []), gateway)),
                ),
                () => v(same(invoke(epoch, []), started_epoch)),
              ),
              () => v(!truthy(prop(signal, "aborted"))),
            ),
            v("Context or gateway access changed; the answer was kept"),
          ])
        })
        @host.checked(() => invoke(render, [])) |> ignore
        let finalized = wrap_async(() => {
          let attempted = wrap_async(() => {
            let context : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [text])
            })
            @host.checked(() => {
              invoke(need.val, [
                then_value(gateway, () => prop(context, "run_id")),
                v("Choose an existing linked run and connect its gateway"),
              ])
            })
            |> ignore
            @host.checked(() => {
              invoke(need.val, [
                fallback(v(!truthy(prop(context, "cwd_override"))), () => {
                  v(same(prop(context, "cwd_override"), prop(context, "cwd")))
                }),
                v("Save the work-folder change before continuing"),
              ])
            })
            |> ignore
            let path : V = @host.checked(() => {
              combine(
                combine(
                  combine(
                    combine(gateway, v("/v1/cowork/sessions/")),
                    invoke(global_value("encodeURIComponent"), [
                      prop(context, "session_key"),
                    ]),
                  ),
                  v("/runs/"),
                ),
                invoke(global_value("encodeURIComponent"), [
                  prop(context, "run_id"),
                ]),
              )
            })
            wait(() => {
              invoke(fn_value, [
                obj([
                  ("context", context),
                  ("path", path),
                  ("signal", signal),
                  ("valid", valid),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => invoke(valid, [])) |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => value
            Err(thrown) => {
              let error_value = thrown
              if truthy(
                  then_value(v(same(ticket, generation)), () => {
                    v(!same(prop(root, "isConnected"), v(false)))
                  }),
                ) {
                @host.checked(() => {
                  invoke(status, [
                    combine(
                      prop(error_value, "message"),
                      if truthy(
                          v(
                            same(
                              prop(prop(session, "state"), "phase"),
                              v("uncertain"),
                            ),
                          ),
                        ) {
                        v(
                          "\nSubmission may have reached the gateway. Refresh before retrying; never start a replacement run.",
                        )
                      } else {
                        v("")
                      },
                    ),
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
          @host.checked(() => {
            controller = absent
            controller
          })
          |> ignore
          @host.checked(() => invoke(render, [])) |> ignore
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
    v("refresh"),
    v("click"),
    invoke(perform, [
      v(fn(arg_0 : V) -> V {
        promise(() => {
          let group_5097 : V = arg_0
          let context : V = prop(group_5097, "context")
          let path : V = prop(group_5097, "path")
          let signal : V = prop(group_5097, "signal")
          let valid : V = prop(group_5097, "valid")
          let value : V = wait(() => {
            invoke(request, [
              combine(path, v("/recovery")),
              obj([
                ("signal", signal),
                (
                  "headers",
                  obj([
                    (
                      "X-Moonclaw-Recovery-Checkpoint",
                      prop(prop(session, "state"), "checkpoint"),
                    ),
                  ]),
                ),
              ]),
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => call(session, "observe", [value, context]))
          |> ignore
          @host.checked(() => invoke(persist, [])) |> ignore
          @host.checked(() => invoke(render, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              if truthy(
                  v(
                    same(prop(prop(session, "state"), "phase"), v("superseded")),
                  ),
                ) {
                v(
                  "A different answer was recorded for the earlier checkpoint. Your answer is retained; review the current checkpoint before using it.",
                )
              } else if truthy(
                  v(same(prop(prop(session, "state"), "phase"), v("submitted"))),
                ) {
                v(
                  "The gateway recorded this answer. Inspect the same run for actual progress; a saved answer alone does not prove execution.",
                )
              } else if truthy(
                  v(
                    !same(
                      prop(prop(session, "state"), "checkpoint"),
                      prop(value, "checkpoint"),
                    ),
                  ),
                ) {
                v(
                  "The checkpoint changed. Your earlier answer is retained; inspect the new evidence before using it.",
                )
              } else if truthy(
                  v(same(prop(prop(session, "state"), "phase"), v("uncertain"))),
                ) {
                v(
                  "The original checkpoint is still current. You may explicitly retry the same conditional submission; a duplicate or changed checkpoint will be refused.",
                )
              } else {
                v(
                  "Checkpoint refreshed. Check what is missing, then supply only the permitted input.",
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
    v("answer"),
    v("input"),
    v(fn() -> V {
      if truthy(pending) {
        invoke(interrupt, []) |> ignore
      }
      let attempted = wrap_exception(() => {
        call(session, "edit", [prop(invoke(node, [v("answer")]), "value")])
        |> ignore
        invoke(persist, []) |> ignore
        invoke(render, []) |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          invoke(status, [prop(error_value, "message")]) |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    v("adopt"),
    v("click"),
    v(fn() -> V {
      if truthy(pending) {
        return undef()
      }
      let attempted = wrap_exception(() => {
        call(session, "adopt", []) |> ignore
        invoke(persist, []) |> ignore
        invoke(render, []) |> ignore
        invoke(status, [
          v(
            "Answer is now scoped to the reviewed checkpoint. Edit it as needed, then explicitly continue.",
          ),
        ])
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          invoke(status, [prop(error_value, "message")]) |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    v("resume"),
    v("click"),
    invoke(perform, [
      v(fn(arg_0 : V) -> V {
        promise(() => {
          let group_6605 : V = arg_0
          let context : V = prop(group_6605, "context")
          let path : V = prop(group_6605, "path")
          let signal : V = prop(group_6605, "signal")
          let valid : V = prop(group_6605, "valid")
          let fresh : V = wait(() => {
            invoke(request, [
              combine(path, v("/recovery")),
              obj([
                ("signal", signal),
                (
                  "headers",
                  obj([
                    (
                      "X-Moonclaw-Recovery-Checkpoint",
                      prop(prop(session, "state"), "checkpoint"),
                    ),
                  ]),
                ),
              ]),
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => call(session, "observe", [fresh, context]))
          |> ignore
          @host.checked(() => invoke(persist, [])) |> ignore
          let body : V = @host.checked(() => call(session, "request", []))
          @host.checked(() => invoke(valid, [])) |> ignore
          let before_send : V = prop(prop(session, "state"), "phase")
          let digest : V = wait(() => call(session, "prepare", []))
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => call(session, "sending", [digest])) |> ignore
          @host.checked(() => invoke(persist, [])) |> ignore
          @host.checked(() => invoke(render, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Submitting to the same run. If interrupted, refresh to reconcile the answer.",
              ),
            ])
          })
          |> ignore
          let mut value : V = undef()
          let attempted = wrap_async(() => {
            ({
              value = wait(() => {
                invoke(request, [
                  combine(path, v("/resume")),
                  obj([
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    ("body", call(global_value("JSON"), "stringify", [body])),
                    ("signal", signal),
                  ]),
                ])
              })
              value
            })
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let error_value = thrown
              @host.checked(() => invoke(valid, [])) |> ignore
              if truthy(
                  then_value(v(same(before_send, v("draft"))), () => {
                    v(
                      same(prop(error_value, "code"), v("resume_not_submitted")),
                    )
                  }),
                ) {
                @host.checked(() => {
                  put(prop(session, "state"), "phase", v("draft"))
                })
                |> ignore
                @host.checked(() => invoke(persist, [])) |> ignore
              }
              return @host.reject(error_value)
            }
          }
          @host.checked(() => invoke(valid, [])) |> ignore
          let detail : V = prop(value, "session")
          @host.checked(() => {
            invoke(need.val, [
              then_value(
                v(
                  same(
                    opt(opt(detail, "session"), "session_key"),
                    prop(context, "session_key"),
                  ),
                ),
                () => {
                  v(
                    same(
                      opt(
                        if truthy(
                            call(global_value("Array"), "isArray", [
                              prop(detail, "linked_run"),
                            ]),
                          ) {
                          lookup(prop(detail, "linked_run"), v(0))
                        } else {
                          prop(detail, "linked_run")
                        },
                        "id",
                      ),
                      prop(context, "run_id"),
                    ),
                  )
                },
              ),
              v("Resume acknowledgement belongs to another run"),
            ])
          })
          |> ignore
          @host.checked(() => call(session, "acknowledged", [])) |> ignore
          @host.checked(() => invoke(persist, [])) |> ignore
          @host.checked(() => invoke(render, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Answer recorded and continuation requested for the same run. Refresh to inspect progress; completed artifacts remain available.",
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
    v("cancel"),
    v("click"),
    v(fn() -> V {
      invoke(interrupt, []) |> ignore
      invoke(render, []) |> ignore
      invoke(status, [
        if truthy(
            v(same(prop(prop(session, "state"), "phase"), v("uncertain"))),
          ) {
          v(
            "Stopped waiting for the response. This does not cancel execution. Refresh the same run before retrying.",
          )
        } else {
          v("Read interrupted. Your answer is retained.")
        },
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(sync, []) |> ignore
  return accessor(
    obj([
      ("sync", sync),
      (
        "dispose",
        v(fn() -> V {
          invoke(interrupt, []) |> ignore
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
    "session",
    v(fn() -> V { return session }),
  )
}

///|
fn install_blocked_recovery(document : V) -> V {
  let mut binding : V = absent
  let mut mounted : V = absent
  let mut sync : V = undef()
  sync = v(fn() -> V {
    let root : V = call(document, "getElementById", [v("claw-recovery-panel")])
    if truthy(v(!same(root, mounted))) {
      optional_method(binding, "dispose", []) |> ignore
      ({
        mounted = root
        mounted
      })
      |> ignore
      ({
        binding = if truthy(root) {
          bind_blocked_recovery(document, undef())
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
    ("bindBlockedRecovery", v(bind_blocked_recovery)),
    ("installBlockedRecovery", v(install_blocked_recovery)),
  ])
}
