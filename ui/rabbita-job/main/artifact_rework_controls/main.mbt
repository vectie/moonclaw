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
let fields : Ref[V] = Ref(undef())

///|
fn mount_rework(document : V, anchor : V) -> V {
  let panel : V = call(document, "createElement", [v("details")])
  put(panel, "id", v("claw-rework-panel")) |> ignore
  put(panel, "className", v("procedure-panel")) |> ignore
  let add : V = v(fn(tag : V, key : V, text : V) -> V {
    let node : V = call(document, "createElement", [tag])
    if truthy(key) {
      put(node, "id", combine(v("claw-rework-"), key)) |> ignore
    }
    put(node, "textContent", text) |> ignore
    call(panel, "appendChild", [node]) |> ignore
    return node
  })
  invoke(add, [v("summary"), v(""), v("Revise an exact output")]) |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Inspect a retained result and turn specific changes into a new reviewed task. Original outputs stay unchanged. Failed and cancelled runs remain labelled as such.",
    ),
  ])
  |> ignore
  let button : V = v(fn(key : V, label : V) -> V {
    let node : V = invoke(add, [v("button"), key, label])
    put(node, "type", v("button")) |> ignore
    undef()
  })
  invoke(button, [v("load"), v("Load linked outputs")]) |> ignore
  let label : V = invoke(add, [v("label"), v(""), v("Retained text output")])
  put(label, "htmlFor", v("claw-rework-choice")) |> ignore
  invoke(add, [v("select"), v("choice"), v("")]) |> ignore
  invoke(button, [v("inspect"), v("Inspect selected revision")]) |> ignore
  invoke(add, [
    v("pre"),
    v("evidence"),
    v("Load the linked run, then inspect a text output of at most 32 KiB."),
  ])
  |> ignore
  invoke(add, [v("pre"), v("original"), v("")]) |> ignore
  for
    element_1245 in entries(
      sequence([
        sequence([v("changes"), v("What should change?")]),
        sequence([v("preserve"), v("What must stay unchanged?")]),
        sequence([v("verify"), v("How will you check the revised result?")]),
      ]),
    ) {
    let group_1245 : V = element_1245
    let key : V = opt(group_1245, "0")
    let title : V = opt(group_1245, "1")
    let label : V = invoke(add, [v("label"), v(""), title])
    put(label, "htmlFor", combine(v("claw-rework-"), key)) |> ignore
    invoke(add, [v("textarea"), key, v("")]) |> ignore
  }
  invoke(button, [v("apply"), v("Put revision task in draft")]) |> ignore
  invoke(button, [v("cancel"), v("Interrupt pending read")]) |> ignore
  let status : V = invoke(add, [
    v("p"),
    v("status"),
    v(
      "Unsent selections and form fields are lost on reload. Sent packets persist with the ordinary plan request.",
    ),
  ])
  call(status, "setAttribute", [v("role"), v("status")]) |> ignore
  call(status, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Use Plan, Preview, Promote and Confirm to approve the new task. This panel only reads and prepares a draft; it never starts a run or accepts output.",
    ),
  ])
  |> ignore
  call(anchor, "insertAdjacentElement", [v("afterend"), panel]) |> ignore
  return panel
}

///|
fn bind_rework(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-rework-"), key)])
  })
  let root : V = invoke(node, [v("panel")])
  if truthy(
      fallback(v(!truthy(root)), () => prop(prop(root, "dataset"), "bound")),
    ) {
    return absent
  }
  put(prop(root, "dataset"), "bound", v("true")) |> ignore
  let composer : V = v(fn() -> V {
    return call(document, "getElementById", [v("claw-procedure-composer")])
  })
  let context_text : V = v(fn() -> V {
    return fallback(
      opt(
        call(document, "getElementById", [v("claw-procedure-context")]),
        "textContent",
      ),
      () => v(""),
    )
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
  let events : V = make(global_value("AbortController"), [])
  let listen : V = v(fn(target : V, type_value : V, fn_value : V) -> V {
    return call(target, "addEventListener", [
      type_value,
      fn_value,
      obj([("signal", prop(events, "signal"))]),
    ])
  })
  let mut detail : V = absent
  let mut source : V = absent
  let mut generation : V = v(0)
  let mut pending : V = v(false)
  let mut controller : V = absent
  let mut scope : V = invoke(context_text, [])
  let mut gateway : V = invoke(base, [])
  let mut access : V = invoke(epoch, [])
  let status : V = v(fn(message : V) -> V {
    if truthy(
        v(!same(prop(invoke(node, [v("status")]), "textContent"), message)),
      ) {
      put(invoke(node, [v("status")]), "textContent", message) |> ignore
    }
    undef()
  })
  let cancel : V = v(fn() -> V {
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
    ({
      pending = v(false)
      pending
    })
    |> ignore
    optional_method(controller, "abort", []) |> ignore
    ({
      controller = absent
      controller
    })
    |> ignore
    undef()
  })
  let clear : V = v(fn() -> V {
    ({
      detail = absent
      detail
    })
    |> ignore
    ({
      source = absent
      source
    })
    |> ignore
    call(invoke(node, [v("choice")]), "replaceChildren", []) |> ignore
    put(invoke(node, [v("original")]), "textContent", v("")) |> ignore
    put(
      invoke(node, [v("evidence")]),
      "textContent",
      v("Reload and inspect the current linked output."),
    )
    |> ignore
    undef()
  })
  let sync : V = v(fn() -> V {
    if truthy(
        fallback(
          fallback(v(!same(scope, invoke(context_text, []))), () => {
            v(!same(gateway, invoke(base, [])))
          }),
          () => v(!same(access, invoke(epoch, []))),
        ),
      ) {
      invoke(cancel, []) |> ignore
      invoke(clear, []) |> ignore
      for key in entries(fields.val) {
        put(invoke(node, [key]), "value", v("")) |> ignore
      }
      ({
        scope = invoke(context_text, [])
        scope
      })
      |> ignore
      ({
        gateway = invoke(base, [])
        gateway
      })
      |> ignore
      ({
        access = invoke(epoch, [])
        access
      })
      |> ignore
      invoke(status, [
        v(
          "Work thread, proposal, folder or access changed. Select and inspect the current output again.",
        ),
      ])
      |> ignore
    }
    undef()
  })
  let get_value : V = v(fn(url : V, signal : V) -> V {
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
            v("Could not read retained output; check gateway access")
          }),
        ])
      })
      |> ignore
      return value
    })
  })
  let perform : V = v(fn(operation : V) -> V {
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
        let start_base : V = @host.checked(() => invoke(base, []))
        let start_epoch : V = @host.checked(() => invoke(epoch, []))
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
                    () => v(same(text, invoke(context_text, []))),
                  ),
                  () => v(same(start_base, invoke(base, []))),
                ),
                () => v(same(start_epoch, invoke(epoch, []))),
              ),
              () => v(!truthy(prop(signal, "aborted"))),
            ),
            v("Context or input changed; draft kept"),
          ])
        })
        let finalized = wrap_async(() => {
          let attempted = wrap_async(() => {
            let ctx : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [text])
            })
            @host.checked(() => {
              invoke(need.val, [
                then_value(start_base, () => prop(ctx, "run_id")),
                v(
                  "Choose a work thread with an existing linked run and connect the gateway",
                ),
              ])
            })
            |> ignore
            @host.checked(() => {
              invoke(need.val, [
                fallback(v(!truthy(prop(ctx, "cwd_override"))), () => {
                  v(same(prop(ctx, "cwd_override"), prop(ctx, "cwd")))
                }),
                v("Save the work folder change first"),
              ])
            })
            |> ignore
            wait(() => invoke(operation, [ctx, start_base, signal, valid]))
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
        }
        match finalized {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => return @host.reject(thrown)
        }
        undef()
      })
    })
  })
  let run : V = v(fn(ctx : V, base : V, signal : V) -> V {
    promise(() => {
      return {
        let arguments : FixedArray[V] = [
          wait(() => {
            invoke(get_value, [
              combine(
                combine(base, v("/v1/jobs/runs/")),
                invoke(global_value("encodeURIComponent"), [prop(ctx, "run_id")]),
              ),
              signal,
            ])
          }),
          ctx,
        ]
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_0"), "readRun"), arguments)
        })
      }
    })
  })
  let artifact : V = v(fn(base : V, id : V, detail : V, signal : V) -> V {
    promise(() => {
      return {
        let arguments : FixedArray[V] = [
          wait(() => {
            invoke(get_value, [
              combine(
                combine(base, v("/v1/artifacts/")),
                invoke(global_value("encodeURIComponent"), [id]),
              ),
              signal,
            ])
          }),
          detail,
          id,
        ]
        @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_0"), "readSource"),
            arguments,
          )
        })
      }
    })
  })
  invoke(listen, [
    invoke(node, [v("load")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, base : V, signal : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => invoke(clear, [])) |> ignore
          let fresh : V = wait(() => invoke(run, [ctx, base, signal]))
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            detail = fresh
            detail
          })
          |> ignore
          let placeholder : V = @host.checked(() => {
            call(document, "createElement", [v("option")])
          })
          @host.checked(() => put(placeholder, "value", v(""))) |> ignore
          @host.checked(() => {
            put(placeholder, "textContent", v("Choose an output"))
          })
          |> ignore
          @host.checked(() => {
            call(invoke(node, [v("choice")]), "appendChild", [placeholder])
          })
          |> ignore
          for
            item in entries(
              invoke(
                prop(prop(api_bindings, "dependency_0"), "textArtifacts"),
                [detail],
              ),
            ) {
            let option : V = @host.checked(() => {
              call(document, "createElement", [v("option")])
            })
            @host.checked(() => put(option, "value", prop(item, "id")))
            |> ignore
            @host.checked(() => {
              put(
                option,
                "textContent",
                combine(
                  combine(prop(item, "id"), v(" · revision ")),
                  prop(item, "version"),
                ),
              )
            })
            |> ignore
            @host.checked(() => {
              call(invoke(node, [v("choice")]), "appendChild", [option])
            })
            |> ignore
          }
          @host.checked(() => {
            invoke(status, [
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(v("Run "), prop(prop(detail, "run"), "id")),
                        v(": "),
                      ),
                      prop(prop(detail, "run"), "status"),
                    ),
                    v(". "),
                  ),
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "textArtifacts"),
                      [detail],
                    ),
                    "length",
                  ),
                ),
                v(
                  " retained text outputs. Inspect one before requesting changes.",
                ),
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
    invoke(node, [v("choice")]),
    v("change"),
    v(fn() -> V {
      invoke(cancel, []) |> ignore
      ({
        source = absent
        source
      })
      |> ignore
      put(invoke(node, [v("original")]), "textContent", v("")) |> ignore
      invoke(status, [
        v("Inspect the selected revision before preparing its task."),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("inspect")]),
    v("click"),
    invoke(perform, [
      v(fn(_ctx : V, base : V, signal : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [detail, v("Load linked outputs first")])
          })
          |> ignore
          let id : V = @host.checked(() => {
            prop(invoke(node, [v("choice")]), "value")
          })
          @host.checked(() => {
            source = absent
            source
          })
          |> ignore
          @host.checked(() => {
            put(invoke(node, [v("original")]), "textContent", v(""))
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("evidence")]),
              "textContent",
              v("Reading the selected exact revision…"),
            )
          })
          |> ignore
          let selected : V = wait(() => {
            invoke(artifact, [base, id, detail, signal])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            source = selected
            source
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("original")]),
              "textContent",
              prop(source, "content_utf8"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("evidence")]),
              "textContent",
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(prop(source, "artifact_id"), v(" @")),
                          prop(source, "version"),
                        ),
                        v("\n"),
                      ),
                      prop(source, "sha256"),
                    ),
                    v("\nRun state: "),
                  ),
                  prop(prop(detail, "run"), "status"),
                ),
                v("; correctness and acceptance are not established."),
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Inspect the exact source above, then describe changes, preserved constraints and verification.",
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
  for key in entries(fields.val) {
    invoke(listen, [
      invoke(node, [key]),
      v("input"),
      v(fn() -> V {
        if truthy(pending) {
          invoke(cancel, []) |> ignore
          invoke(status, [
            v("Input changed; pending read stopped. Apply again when ready."),
          ])
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(composer, []),
    v("input"),
    v(fn() -> V {
      if truthy(pending) {
        invoke(cancel, []) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("apply")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, base : V, signal : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [source, v("Inspect a retained revision first")])
          })
          |> ignore
          let selected : V = source
          let draft : V = @host.checked(() => {
            prop(invoke(composer, []), "value")
          })
          let values : V = @host.checked(() => {
            call(fields.val, "map", [
              v(fn(key : V) -> V { return prop(invoke(node, [key]), "value") }),
            ])
          })
          let fresh_run : V = wait(() => invoke(run, [ctx, base, signal]))
          @host.checked(() => invoke(valid, [])) |> ignore
          let fresh_source : V = wait(() => {
            invoke(artifact, [
              base,
              prop(selected, "artifact_id"),
              fresh_run,
              signal,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(
                same(
                  call(global_value("JSON"), "stringify", [fresh_source]),
                  call(global_value("JSON"), "stringify", [selected]),
                ),
              ),
              v("Selected source changed; load and inspect again. Draft kept"),
            ])
          })
          |> ignore
          let packet : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_0"), "createPacket"),
              spread([
                sequence([ctx]),
                sequence([fresh_run]),
                sequence([fresh_source]),
                v(call(global_value("Array"), "from", [values])),
              ]).cast(),
            )
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          let next : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "composeRework"), [
              draft, packet,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(same(prop(invoke(composer, []), "value"), draft)),
              v("Main draft changed; apply again"),
            ])
          })
          |> ignore
          @host.checked(() => put(invoke(composer, []), "value", next))
          |> ignore
          @host.checked(() => {
            pending = v(false)
            pending
          })
          |> ignore
          @host.checked(() => {
            call(invoke(composer, []), "dispatchEvent", [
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
                "Exact source and revision instructions placed in the draft. Review Plan and Preview, then Promote and Confirm only the new work you approve.",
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
      invoke(cancel, []) |> ignore
      invoke(status, [v("Pending read interrupted; main work draft unchanged.")])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  return accessor(
    obj([
      ("sync", sync),
      (
        "dispose",
        v(fn() -> V {
          invoke(cancel, []) |> ignore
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
    "source",
    v(fn() -> V { return source }),
  )
}

///|
fn install_rework(document : V) -> V {
  let mut anchor : V = absent
  let mut root : V = absent
  let mut binding : V = absent
  let mut sync : V = undef()
  sync = v(fn() -> V {
    let next : V = call(document, "getElementById", [v("claw-procedure-panel")])
    if truthy(
        fallback(v(!same(next, anchor)), () => {
          then_value(root, () => v(same(prop(root, "isConnected"), v(false))))
        }),
      ) {
      optional_method(binding, "dispose", []) |> ignore
      optional_method(root, "remove", []) |> ignore
      ({
        anchor = next
        anchor
      })
      |> ignore
      ({
        root = if truthy(next) { mount_rework(document, next) } else { absent }
        root
      })
      |> ignore
      ({
        binding = if truthy(root) {
          bind_rework(document, undef())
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
    optional_method(root, "remove", []) |> ignore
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
  fields.val = sequence([v("changes"), v("preserve"), v("verify")])
  obj([
    ("mountRework", v(mount_rework)),
    ("bindRework", v(bind_rework)),
    ("installRework", v(install_rework)),
  ])
}
