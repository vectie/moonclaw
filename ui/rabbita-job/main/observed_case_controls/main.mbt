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
  scalar,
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
let fields : Ref[V] = Ref(undef())

///|
fn mount_observed_cases(document : V, anchor : V) -> V {
  let panel : V = call(document, "createElement", [v("details")])
  put(panel, "id", v("claw-cases-panel")) |> ignore
  put(panel, "className", v("procedure-panel")) |> ignore
  let add : V = v(fn(tag : V, key : V, text : V) -> V {
    let node : V = call(document, "createElement", [tag])
    if truthy(key) {
      put(node, "id", combine(v("claw-cases-"), key)) |> ignore
    }
    put(node, "textContent", text) |> ignore
    call(panel, "appendChild", [node]) |> ignore
    return node
  })
  let button : V = v(fn(key : V, text : V) -> V {
    let node : V = invoke(add, [v("button"), key, text])
    put(node, "type", v("button")) |> ignore
    undef()
  })
  invoke(add, [v("summary"), v(""), v("Teach from observed outputs")]) |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Turn exact retained outputs into 1–6 operator-labeled examples for MoonBook correction rehearsal. Choose useful or adverse yourself; runtime success does not decide either. This exports a local CSV for explicit import, without creating an accepted lesson.",
    ),
  ])
  |> ignore
  invoke(button, [v("load"), v("Load linked case outputs")]) |> ignore
  let choice_label : V = invoke(add, [v("label"), v(""), v("Retained output")])
  put(choice_label, "htmlFor", v("claw-cases-choice")) |> ignore
  invoke(add, [v("select"), v("choice"), v("")]) |> ignore
  invoke(button, [v("inspect"), v("Inspect case source")]) |> ignore
  invoke(add, [
    v("pre"),
    v("evidence"),
    v(
      "Choose a terminal linked run and inspect a retained UTF-8 output of at most 32 KiB.",
    ),
  ])
  |> ignore
  invoke(add, [v("pre"), v("original"), v("")]) |> ignore
  for
    element_1513 in entries(
      sequence([
        sequence([v("start"), v("First source line")]),
        sequence([v("end"), v("Last source line")]),
      ]),
    ) {
    let group_1513 : V = element_1513
    let key : V = opt(group_1513, "0")
    let title : V = opt(group_1513, "1")
    let label : V = invoke(add, [v("label"), v(""), title])
    put(label, "htmlFor", combine(v("claw-cases-"), key)) |> ignore
    let input : V = invoke(add, [v("input"), key, v("")])
    put(input, "type", v("number")) |> ignore
    put(input, "min", v("1")) |> ignore
    put(input, "step", v("1")) |> ignore
  }
  invoke(button, [v("excerpt"), v("Preview exact source lines")]) |> ignore
  invoke(add, [v("pre"), v("excerpt-preview"), v("")]) |> ignore
  let kind_label : V = invoke(add, [v("label"), v(""), v("Observed outcome")])
  put(kind_label, "htmlFor", v("claw-cases-kind")) |> ignore
  let kind : V = invoke(add, [v("select"), v("kind"), v("")])
  for
    element_2001 in entries(
      sequence([
        sequence([v(""), v("Choose an observed outcome")]),
        sequence([v("useful"), v("Useful example")]),
        sequence([v("adverse"), v("Adverse example")]),
      ]),
    ) {
    let group_2001 : V = element_2001
    let value : V = opt(group_2001, "0")
    let text : V = opt(group_2001, "1")
    let option : V = call(document, "createElement", [v("option")])
    put(option, "value", value) |> ignore
    put(option, "textContent", text) |> ignore
    call(kind, "appendChild", [option]) |> ignore
  }
  for
    element_2258 in entries(
      sequence([
        sequence([v("name"), v("Case name"), v(80)]),
        sequence([
          v("input"),
          v("Observed task input (copy the actual task)"),
          v(8192),
        ]),
        sequence([
          v("revised"),
          v("Revised output (optional; leave blank until available)"),
          v(8192),
        ]),
        sequence([
          v("required"),
          v("Required literal fragments (one per line)"),
          v(5140),
        ]),
        sequence([
          v("forbidden"),
          v("Forbidden literal fragments (one per line)"),
          v(5140),
        ]),
      ]),
    ) {
    let group_2258 : V = element_2258
    let key : V = opt(group_2258, "0")
    let title : V = opt(group_2258, "1")
    let max : V = opt(group_2258, "2")
    let label : V = invoke(add, [v("label"), v(""), title])
    put(label, "htmlFor", combine(v("claw-cases-"), key)) |> ignore
    let node : V = invoke(add, [v("textarea"), key, v("")])
    put(node, "maxLength", max) |> ignore
  }
  invoke(button, [v("add"), v("Add inspected case")]) |> ignore
  invoke(add, [v("div"), v("list"), v("")]) |> ignore
  invoke(button, [v("preview"), v("Preview MoonBook case CSV")]) |> ignore
  invoke(add, [v("pre"), v("csv"), v("")]) |> ignore
  invoke(button, [v("download"), v("Download inspected case CSV")]) |> ignore
  invoke(button, [v("cancel"), v("Cancel pending case read")]) |> ignore
  invoke(button, [v("clear"), v("Clear case set")]) |> ignore
  let status : V = invoke(add, [
    v("p"),
    v("status"),
    v(
      "Unexported cases remain only in this page and current work context; reload discards them.",
    ),
  ])
  call(status, "setAttribute", [v("role"), v("status")]) |> ignore
  call(status, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "In MoonBook, open an existing lesson correction → contrasting revision rehearsal → Import a CSV teaching-case set. Open the CSV as text, then paste, preview and explicitly import it. Formula-looking data is preserved literally, not neutralized for spreadsheets. Book requires useful and adverse coverage plus revised outputs for comparison. Literal checks are narrow operator observations; review remains separate. Source identity is included in each case name as text, not Book-verified provenance. Review private text before sharing the file.",
    ),
  ])
  |> ignore
  call(anchor, "insertAdjacentElement", [v("afterend"), panel]) |> ignore
  return panel
}

///|
fn bind_observed_cases(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-cases-"), key)])
  })
  let root : V = invoke(node, [v("panel")])
  if truthy(
      fallback(v(!truthy(root)), () => prop(prop(root, "dataset"), "bound")),
    ) {
    return absent
  }
  put(prop(root, "dataset"), "bound", v("true")) |> ignore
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
  let mut cases : V = sequence([])
  let mut preview : V = v("")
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
  let invalidate : V = v(fn() -> V {
    ({
      preview = v("")
      preview
    })
    |> ignore
    put(invoke(node, [v("csv")]), "textContent", v("")) |> ignore
    undef()
  })
  let mut sync : V = undef()
  let mut render_cases : V = undef()
  render_cases = v(fn() -> V {
    call(invoke(node, [v("list")]), "replaceChildren", []) |> ignore
    for item in entries(cases) {
      let section : V = call(document, "createElement", [v("details")])
      let summary : V = call(document, "createElement", [v("summary")])
      let text : V = call(document, "createElement", [v("pre")])
      let remove : V = call(document, "createElement", [v("button")])
      put(
        summary,
        "textContent",
        combine(
          combine(prop(prop(item, "row"), "kind"), v(" · ")),
          prop(prop(item, "row"), "name"),
        ),
      )
      |> ignore
      put(
        text,
        "textContent",
        call(global_value("JSON"), "stringify", [
          prop(item, "row"),
          absent,
          v(2),
        ]),
      )
      |> ignore
      put(
        remove,
        "textContent",
        combine(v("Remove case "), prop(prop(item, "fields"), "name")),
      )
      |> ignore
      put(remove, "type", v("button")) |> ignore
      call(remove, "addEventListener", [
        v("click"),
        v(fn() -> V {
          invoke(sync, []) |> ignore
          if truthy(v(!truthy(call(cases, "includes", [item])))) {
            return undef()
          }
          invoke(cancel, []) |> ignore
          ({
            cases = call(cases, "filter", [
              v(fn(entry : V) -> V { return v(!same(entry, item)) }),
            ])
            cases
          })
          |> ignore
          invoke(invalidate, []) |> ignore
          invoke(render_cases, []) |> ignore
          invoke(status, [v("Case removed. Preview the changed set again.")])
          |> ignore
          undef()
        }),
        obj([("signal", prop(events, "signal"))]),
      ])
      |> ignore
      call(section, "appendChild", [summary]) |> ignore
      call(section, "appendChild", [text]) |> ignore
      call(section, "appendChild", [remove]) |> ignore
      call(invoke(node, [v("list")]), "appendChild", [section]) |> ignore
    }
    undef()
  })
  let clear_source : V = v(fn() -> V {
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
    put(invoke(node, [v("excerpt-preview")]), "textContent", v("")) |> ignore
    put(
      invoke(node, [v("evidence")]),
      "textContent",
      v("Load and inspect the current linked output."),
    )
    |> ignore
    undef()
  })
  let clear : V = v(fn() -> V {
    invoke(cancel, []) |> ignore
    invoke(clear_source, []) |> ignore
    ({
      cases = sequence([])
      cases
    })
    |> ignore
    invoke(invalidate, []) |> ignore
    invoke(render_cases, []) |> ignore
    for key in entries(fields.val) {
      put(invoke(node, [key]), "value", v("")) |> ignore
    }
    undef()
  })
  sync = v(fn() -> V {
    if truthy(
        fallback(
          fallback(v(!same(scope, invoke(context_text, []))), () => {
            v(!same(gateway, invoke(base, [])))
          }),
          () => v(!same(access, invoke(epoch, []))),
        ),
      ) {
      invoke(clear, []) |> ignore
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
          "Work thread, run, folder or access changed. The old case set was cleared; load the current output.",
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
      let result_value : V = wait(() => call(response, "json", []))
      @host.checked(() => {
        invoke(need.val, [
          prop(response, "ok"),
          fallback(opt(prop(result_value, "error"), "message"), () => {
            v("Could not read retained output")
          }),
        ])
      })
      |> ignore
      return result_value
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
            v("Case context changed; operation cancelled"),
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
                  "Select a work thread with a linked run and connect the gateway",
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
                      v("Could not prepare cases")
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
  let selected_fields : V = v(fn() -> V {
    return merge([
      obj([]),
      call(global_value("Object"), "fromEntries", [
        call(fields.val, "map", [
          v(fn(key : V) -> V {
            return sequence([key, prop(invoke(node, [key]), "value")])
          }),
        ]),
      ]),
      obj([
        (
          "start",
          invoke(global_value("Number"), [
            prop(invoke(node, [v("start")]), "value"),
          ]),
        ),
        (
          "end",
          invoke(global_value("Number"), [
            prop(invoke(node, [v("end")]), "value"),
          ]),
        ),
      ]),
    ])
  })
  invoke(listen, [
    invoke(node, [v("load")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, base : V, signal : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => invoke(clear_source, [])) |> ignore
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
              v(
                "Run " +
                string(prop(prop(detail, "run"), "id")) +
                ": " +
                string(prop(prop(detail, "run"), "status")) +
                ". Choose and inspect an output; queued cases are preserved.",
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
      invoke(sync, []) |> ignore
      invoke(cancel, []) |> ignore
      ({
        source = absent
        source
      })
      |> ignore
      put(invoke(node, [v("original")]), "textContent", v("")) |> ignore
      put(invoke(node, [v("excerpt-preview")]), "textContent", v("")) |> ignore
      invoke(status, [v("Inspect the selected source before adding a case.")])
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
            put(invoke(node, [v("excerpt-preview")]), "textContent", v(""))
          })
          |> ignore
          let selected : V = wait(() => {
            invoke(artifact, [
              base,
              prop(invoke(node, [v("choice")]), "value"),
              detail,
              signal,
            ])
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
          @host.checked(() => put(invoke(node, [v("start")]), "value", v("1")))
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("end")]),
              "value",
              invoke(global_value("String"), [
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_1"), "sourceLines"),
                    [source],
                  ),
                  "length",
                ),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("evidence")]),
              "textContent",
              v(
                string(prop(source, "run_id")) +
                " / " +
                string(prop(source, "artifact_id")) +
                " @" +
                string(prop(source, "version")) +
                "\n" +
                string(prop(source, "sha256")) +
                "\nRecorded run status: " +
                string(prop(prop(detail, "run"), "status")) +
                ". This does not establish usefulness or acceptance.",
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Select source lines up to 8,192 characters, name the observed task and outcome, and specify literal checks.",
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
    invoke(node, [v("excerpt")]),
    v("click"),
    v(fn() -> V {
      invoke(sync, []) |> ignore
      let attempted = wrap_exception(() => {
        invoke(need.val, [source, v("Inspect a source first")]) |> ignore
        put(
          invoke(node, [v("excerpt-preview")]),
          "textContent",
          invoke(prop(prop(api_bindings, "dependency_1"), "sourceExcerpt"), [
            source,
            invoke(global_value("Number"), [
              prop(invoke(node, [v("start")]), "value"),
            ]),
            invoke(global_value("Number"), [
              prop(invoke(node, [v("end")]), "value"),
            ]),
          ]),
        )
        |> ignore
        invoke(status, [
          v("Exact source lines shown. No text was truncated or normalized."),
        ])
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          put(invoke(node, [v("excerpt-preview")]), "textContent", v(""))
          |> ignore
          invoke(status, [prop(error_value, "message")]) |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  for key in entries(fields.val) {
    invoke(listen, [
      invoke(node, [key]),
      if truthy(v(same(key, v("kind")))) {
        v("change")
      } else {
        v("input")
      },
      v(fn() -> V {
        invoke(sync, []) |> ignore
        invoke(cancel, []) |> ignore
        invoke(invalidate, []) |> ignore
        if truthy(call(sequence([v("start"), v("end")]), "includes", [key])) {
          put(invoke(node, [v("excerpt-preview")]), "textContent", v(""))
          |> ignore
        }
        invoke(status, [
          v(
            "Inputs changed. Add the inspected case, then preview the case set.",
          ),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(node, [v("add")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, _base : V, _signal : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [source, v("Inspect a retained source first")])
          })
          |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(scalar(cases, "length") < 6.0),
              v("Export at most six cases"),
            ])
          })
          |> ignore
          let item : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_1"), "createObservedCase"),
              [ctx, detail, source, invoke(selected_fields, [])],
            )
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(
                !truthy(
                  call(cases, "some", [
                    v(fn(other : V) -> V {
                      return v(
                        same(
                          call(prop(prop(other, "row"), "input"), "trim", []),
                          call(prop(prop(item, "row"), "input"), "trim", []),
                        ),
                      )
                    }),
                  ]),
                ),
              ),
              v(
                "This task input is already in the case set. Remove its old case before replacing it.",
              ),
            ])
          })
          |> ignore
          @host.checked(() => call(cases, "push", [item])) |> ignore
          @host.checked(() => invoke(invalidate, [])) |> ignore
          @host.checked(() => invoke(render_cases, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                string(prop(cases, "length")) +
                " observed case(s) queued. Preview the exact CSV before downloading.",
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
    invoke(node, [v("preview")]),
    v("click"),
    invoke(perform, [
      v(fn(_ctx : V, _base : V, _signal : V, valid : V) -> V {
        promise(() => {
          let csv : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_1"), "exportObservedCases"),
              [cases],
            )
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            preview = csv
            preview
          })
          |> ignore
          @host.checked(() => put(invoke(node, [v("csv")]), "textContent", csv))
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Review the exact case CSV. Download rechecks every retained source before requesting a local file.",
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
    invoke(node, [v("download")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, base : V, signal : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              preview,
              v("Preview the current case CSV before downloading"),
            ])
          })
          |> ignore
          let exact : V = preview
          let selected : V = @host.checked(() => {
            sequence(
              spread([v(call(global_value("Array"), "from", [cases]))]).cast(),
            )
          })
          let fresh_run : V = wait(() => invoke(run, [ctx, base, signal]))
          @host.checked(() => invoke(valid, [])) |> ignore
          for item in entries(selected) {
            @host.checked(() => {
              invoke(need.val, [
                v(
                  same(
                    prop(prop(fresh_run, "run"), "status"),
                    prop(prop(prop(item, "detail"), "run"), "status"),
                  ),
                ),
                v("Run status changed; inspect and rebuild the case set"),
              ])
            })
            |> ignore
            let fresh : V = wait(() => {
              invoke(artifact, [
                base,
                prop(prop(item, "source"), "artifact_id"),
                fresh_run,
                signal,
              ])
            })
            @host.checked(() => invoke(valid, [])) |> ignore
            @host.checked(() => {
              invoke(need.val, [
                v(
                  same(
                    call(global_value("JSON"), "stringify", [fresh]),
                    call(global_value("JSON"), "stringify", [
                      prop(item, "source"),
                    ]),
                  ),
                ),
                v(
                  "A selected source changed; the old case set is preserved. Remove that case and inspect the new revision.",
                ),
              ])
            })
            |> ignore
          }
          ({
            let arguments : FixedArray[V] = [
              v(
                same(
                  wait(() => {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_1"),
                        "exportObservedCases",
                      ),
                      [selected],
                    )
                  }),
                  exact,
                ),
              ),
              v("Case preview changed; preview again"),
            ]
            @host.checked(() => invoke(need.val, arguments))
          })
          |> ignore
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(
              fallback(prop(options, "download"), () => {
                v(fn(csv : V) -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_1"),
                      "downloadObservedCases",
                    ),
                    [csv, document],
                  )
                })
              }),
              [exact],
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Local CSV download requested. Check browser downloads, then paste into MoonBook’s CSV teaching-case import and review there. No lesson was submitted or accepted.",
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
      invoke(status, [
        v(
          "Pending case read cancelled. Current source, fields and queued cases are preserved.",
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("clear")]),
    v("click"),
    v(fn() -> V {
      invoke(clear, []) |> ignore
      invoke(status, [
        v("Case set cleared. No files, runs or Book records were changed."),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  return accessor(
    accessor(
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
      "cases",
      v(fn() -> V { return invoke(global_value("structuredClone"), [cases]) }),
    ),
    "source",
    v(fn() -> V { return source }),
  )
}

///|
fn install_observed_cases(document : V) -> V {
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
        root = if truthy(next) {
          mount_observed_cases(document, next)
        } else {
          absent
        }
        root
      })
      |> ignore
      ({
        binding = if truthy(root) {
          bind_observed_cases(document, undef())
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
  fields.val = sequence([
    v("kind"),
    v("name"),
    v("input"),
    v("revised"),
    v("required"),
    v("forbidden"),
    v("start"),
    v("end"),
  ])
  obj([
    ("mountObservedCases", v(mount_observed_cases)),
    ("bindObservedCases", v(bind_observed_cases)),
    ("installObservedCases", v(install_observed_cases)),
  ])
}
