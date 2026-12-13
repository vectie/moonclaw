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
  accessor,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  default_value,
  optional_invoke,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let source_path : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
fn ffi(name : V, arg_1 : V) -> V {
  let text : V = default_value(arg_1, () => source.val)
  let start : V = call(text, "indexOf", [
    v("extern \"js\" fn " + string(name) + "("),
  ])
  call(prop(prop(api_bindings, "dependency_1"), "default"), "notEqual", [
    start,
    v(-1.0),
    v("Missing FFI " + string(name)),
  ])
  |> ignore
  let block : V = lookup(
    call(call(text, "slice", [start]), "split", [v("\n///|")]),
    v(0),
  )
  return call(
    call(
      call(call(block, "split", [v("\n")]), "filter", [
        v(fn(line : V) -> V {
          return call(call(line, "trimStart", []), "startsWith", [v("#|")])
        }),
      ]),
      "map",
      [
        v(fn(line : V) -> V {
          return call(line, "slice", [
            combine(call(line, "indexOf", [v("#|")]), v(2)),
          ])
        }),
      ],
    ),
    "join",
    [v("\n")],
  )
}

///|
fn harness(kind : V, arg_1 : V) -> V {
  let text : V = default_value(arg_1, () => source.val)
  let mut now : V = v(0)
  let mut next_id_value : V = v(0)
  let mut scheduled : V = v(0)
  let mut fired : V = v(0)
  let timers : V = make(global_value("Map"), [])
  let sources : V = sequence([])
  let window : V = obj([])
  let mock_event_source : V = @host.wrap_constructor(fn(args : V) -> V {
    let url = prop(args, "0")
    let mut stream : V = undef()
    stream = obj([
      ("url", url),
      ("handlers", make(global_value("Map"), [])),
      ("closed", v(false)),
      (
        "addEventListener",
        v(fn(name : V, fn_value : V) -> V {
          call(prop(stream, "handlers"), "set", [name, fn_value]) |> ignore
          undef()
        }),
      ),
      (
        "close",
        v(fn() -> V {
          put(stream, "closed", v(true)) |> ignore
          undef()
        }),
      ),
      (
        "emit",
        v(fn(name : V, arg_1 : V) -> V {
          let data : V = default_value(arg_1, () => v(""))
          optional_invoke(call(prop(stream, "handlers"), "get", [name]), [
            obj([("data", data)]),
          ])
          |> ignore
          undef()
        }),
      ),
    ])
    call(sources, "push", [stream]) |> ignore
    return stream
  })
  let context : V = call(
    prop(prop(api_bindings, "dependency_6"), "default"),
    "createContext",
    [
      obj([
        ("window", window),
        ("EventSource", mock_event_source),
        ("JSON", global_value("JSON")),
        (
          "setTimeout",
          v(fn(fn_value : V, delay : V) -> V {
            let id : V = {
              next_id_value = combine(next_id_value, v(1))
              next_id_value
            }
            ({
              let prior = scheduled
              ({
                scheduled = combine(scheduled, v(1))
                scheduled
              })
              |> ignore
              prior
            })
            |> ignore
            call(timers, "set", [
              id,
              obj([("at", combine(now, delay)), ("fn", fn_value)]),
            ])
            |> ignore
            return id
          }),
        ),
        (
          "clearTimeout",
          v(fn(id : V) -> V {
            call(timers, "delete", [id]) |> ignore
            undef()
          }),
        ),
      ]),
    ],
  )
  let prefix : V = if truthy(v(same(kind, v("job")))) {
    v("job")
  } else {
    v("acp")
  }
  let load : V = v(fn(action : V) -> V {
    let symbol : V = combine(
      combine(combine(action, v("_")), prefix),
      v("_ui_event_stream"),
    )
    if truthy(v(!same(text, source.val))) {
      return call(
        prop(prop(api_bindings, "dependency_6"), "default"),
        "runInContext",
        [combine(combine(v("("), ffi(symbol, text)), v(")")), context],
      )
    }
    return call(lookup(prop(api_bindings, "dependency_0"), symbol), "bind", [
      absent, context,
    ])
  })
  let start : V = invoke(load, [v("start")])
  let stop : V = invoke(load, [v("stop")])
  let take : V = invoke(load, [v("drain")])
  return accessor(
    accessor(
      accessor(
        accessor(
          obj([
            ("start", start),
            ("stop", stop),
            (
              "take",
              v(fn() -> V {
                return call(global_value("JSON"), "parse", [invoke(take, [])])
              }),
            ),
            ("sources", sources),
            (
              "advance",
              v(fn(target : V) -> V {
                while true {
                  let next : V = lookup(
                    call(
                      call(
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [timers])),
                          ]).cast(),
                        ),
                        "filter",
                        [
                          v(fn(arg_0 : V) -> V {
                            let group_2295 : V = arg_0
                            let timer : V = opt(group_2295, "1")
                            return v(
                              number(prop(timer, "at")) <= number(target),
                            )
                          }),
                        ],
                      ),
                      "sort",
                      [
                        v(fn(a : V, b : V) -> V {
                          return fallback(
                            v(
                              number(prop(lookup(a, v(1)), "at")) -
                              number(prop(lookup(b, v(1)), "at")),
                            ),
                            () => {
                              v(
                                number(lookup(a, v(0))) -
                                number(lookup(b, v(0))),
                              )
                            },
                          )
                        }),
                      ],
                    ),
                    v(0),
                  )
                  if truthy(v(!truthy(next))) {
                    break
                  }
                  let group_2422 : V = next
                  let id : V = opt(group_2422, "0")
                  let timer : V = opt(group_2422, "1")
                  call(timers, "delete", [id]) |> ignore
                  ({
                    now = prop(timer, "at")
                    now
                  })
                  |> ignore
                  ({
                    let prior = fired
                    ({
                      fired = combine(fired, v(1))
                      fired
                    })
                    |> ignore
                    prior
                  })
                  |> ignore
                  call(timer, "fn", []) |> ignore
                }
                ({
                  now = target
                  now
                })
                |> ignore
                undef()
              }),
            ),
          ]),
          "now",
          v(fn() -> V { return now }),
        ),
        "pending",
        v(fn() -> V { return prop(timers, "size") }),
      ),
      "scheduled",
      v(fn() -> V { return scheduled }),
    ),
    "fired",
    v(fn() -> V { return fired }),
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  source_path.val = invoke(
    prop(prop(api_bindings, "dependency_3"), "fileURLToPath"),
    [
      make(global_value("URL"), [
        v("./main/routing_effects.mbt"),
        prop(prop(api_bindings, "meta"), "url"),
      ]),
    ],
  )
  source.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "readFileSync"),
    [source_path.val, v("utf8")],
  )
  for kind in entries(sequence([v("job"), v("acp")])) {
    let event : V = v(string(kind) + "_ui_event")
    let complete : V = v(string(kind) + "_ui_complete")
    invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
      v(
        string(kind) +
        ": idle stream schedules nothing; burst drains once in order",
      ),
      v(fn() -> V {
        let h : V = harness(kind, undef())
        let calls : V = sequence([])
        call(h, "start", [
          v("/events"),
          v(fn() -> V {
            return call(calls, "push", [
              obj([("at", prop(h, "now")), ("payload", call(h, "take", []))]),
            ])
          }),
        ])
        |> ignore
        call(h, "advance", [v(5000)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "scheduled"),
          v(0),
        ])
        |> ignore
        let rows : V = call(global_value("Array"), "from", [
          obj([("length", v(1000))]),
          v(fn(__value : V, i : V) -> V {
            return call(global_value("JSON"), "stringify", [obj([("id", i)])])
          }),
        ])
        for row in entries(rows) {
          call(lookup(prop(h, "sources"), v(0)), "emit", [event, row]) |> ignore
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "scheduled"),
          v(1),
        ])
        |> ignore
        call(h, "advance", [v(5015)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(calls, "length"),
          v(0),
        ])
        |> ignore
        call(h, "advance", [v(5016)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(calls, "length"),
          v(1),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(lookup(calls, v(0)), "payload"),
          obj([("entries", rows), ("closed", v(false)), ("error", absent)]),
        ])
        |> ignore
        call(h, "advance", [v(20000)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "pending"),
          v(0),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "scheduled"),
          v(1),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
      v(string(kind) + ": completion drains final queued event before disposal"),
      v(fn() -> V {
        let h : V = harness(kind, undef())
        let calls : V = sequence([])
        call(h, "start", [
          v("/events"),
          v(fn() -> V { return call(calls, "push", [call(h, "take", [])]) }),
        ])
        |> ignore
        call(lookup(prop(h, "sources"), v(0)), "emit", [event, v("last")])
        |> ignore
        call(lookup(prop(h, "sources"), v(0)), "emit", [complete]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(lookup(prop(h, "sources"), v(0)), "closed"),
          v(true),
        ])
        |> ignore
        call(h, "advance", [v(16)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          calls,
          sequence([
            obj([
              ("entries", sequence([v("last")])),
              ("closed", v(true)),
              ("error", absent),
            ]),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          call(h, "take", []),
          obj([
            ("entries", sequence([])),
            ("closed", v(true)),
            ("error", absent),
          ]),
        ])
        |> ignore
        call(h, "advance", [v(10000)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(calls, "length"),
          v(1),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "pending"),
          v(0),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
      v(
        string(kind) +
        ": replacement and stop cancel pending callbacks and stale events",
      ),
      v(fn() -> V {
        let h : V = harness(kind, undef())
        let calls : V = sequence([])
        call(h, "start", [
          v("/old"),
          v(fn() -> V { return call(calls, "push", [v("old")]) }),
        ])
        |> ignore
        let old : V = lookup(prop(h, "sources"), v(0))
        call(old, "emit", [event, v("old")]) |> ignore
        call(h, "start", [
          v("/new"),
          v(fn() -> V { return call(calls, "push", [call(h, "take", [])]) }),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(old, "closed"),
          v(true),
        ])
        |> ignore
        call(old, "emit", [event, v("late")]) |> ignore
        call(old, "onerror", []) |> ignore
        call(h, "advance", [v(20)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          calls,
          sequence([]),
        ])
        |> ignore
        call(lookup(prop(h, "sources"), v(1)), "emit", [event, v("new")])
        |> ignore
        call(h, "advance", [v(36)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          calls,
          sequence([
            obj([
              ("entries", sequence([v("new")])),
              ("closed", v(false)),
              ("error", absent),
            ]),
          ]),
        ])
        |> ignore
        call(lookup(prop(h, "sources"), v(1)), "emit", [event, v("stopped")])
        |> ignore
        call(h, "stop", []) |> ignore
        call(h, "advance", [v(10000)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(calls, "length"),
          v(1),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "pending"),
          v(0),
        ])
        |> ignore
        call(lookup(prop(h, "sources"), v(1)), "emit", [event, v("after-stop")])
        |> ignore
        call(h, "advance", [v(20000)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(calls, "length"),
          v(1),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "pending"),
          v(0),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
      v(string(kind) + ": error is delivered once without idle retry drains"),
      v(fn() -> V {
        let h : V = harness(kind, undef())
        let calls : V = sequence([])
        call(h, "start", [
          v("/events"),
          v(fn() -> V { return call(calls, "push", [call(h, "take", [])]) }),
        ])
        |> ignore
        call(lookup(prop(h, "sources"), v(0)), "emit", [event, v("queued")])
        |> ignore
        call(lookup(prop(h, "sources"), v(0)), "onerror", []) |> ignore
        call(h, "advance", [v(16)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          calls,
          sequence([
            obj([
              ("entries", sequence([v("queued")])),
              ("closed", v(true)),
              ("error", v("stream_error")),
            ]),
          ]),
        ])
        |> ignore
        call(h, "advance", [v(10000)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(calls, "length"),
          v(1),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "pending"),
          v(0),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
      v(
        string(kind) +
        ": sustained 50-event/s delivery has bounded callbacks and 16ms modeled delay",
      ),
      v(fn() -> V {
        let h : V = harness(kind, undef())
        let deliveries : V = sequence([])
        call(h, "start", [
          v("/events"),
          v(fn() -> V {
            for row in entries(prop(call(h, "take", []), "entries")) {
              call(deliveries, "push", [
                obj([
                  ("emitted", invoke(global_value("Number"), [row])),
                  ("at", prop(h, "now")),
                ]),
              ])
              |> ignore
            }
            undef()
          }),
        ])
        |> ignore
        for i = v(0); truthy(v(number(i) < 500.0)); i = v(number(i) + 1.0) {
          let time : V = combine(v(35), v(number(i) * 20.0))
          call(h, "advance", [time]) |> ignore
          call(lookup(prop(h, "sources"), v(0)), "emit", [
            event,
            invoke(global_value("String"), [time]),
          ])
          |> ignore
        }
        call(h, "advance", [v(11000)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(deliveries, "length"),
          v(500),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(deliveries, "every", [
            v(fn(row : V) -> V {
              return v(
                same(
                  v(number(prop(row, "at")) - number(prop(row, "emitted"))),
                  v(16),
                ),
              )
            }),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "scheduled"),
          v(500),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "fired"),
          v(500),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "pending"),
          v(0),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
      v(string(kind) + ": callback CPU replay for 10,000 events in 100 bursts"),
      v(fn() -> V {
        let h : V = harness(kind, undef())
        let mut received : V = v(0)
        call(h, "start", [
          v("/events"),
          v(fn() -> V {
            ({
              received = combine(
                received,
                prop(prop(call(h, "take", []), "entries"), "length"),
              )
              received
            })
            |> ignore
            undef()
          }),
        ])
        |> ignore
        let start : V = call(
          prop(prop(api_bindings, "dependency_4"), "performance"),
          "now",
          [],
        )
        for burst = v(0)
            truthy(v(number(burst) < 100.0))
            burst = v(number(burst) + 1.0) {
          call(h, "advance", [v(number(burst) * 100.0)]) |> ignore
          for i = v(0); truthy(v(number(i) < 100.0)); i = v(number(i) + 1.0) {
            call(lookup(prop(h, "sources"), v(0)), "emit", [event, v("delta")])
            |> ignore
          }
          call(h, "advance", [combine(v(number(burst) * 100.0), v(16))])
          |> ignore
        }
        let elapsed : V = v(
          number(
            call(
              prop(prop(api_bindings, "dependency_4"), "performance"),
              "now",
              [],
            ),
          ) -
          number(start),
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          received,
          v(10000),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "fired"),
          v(100),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(h, "pending"),
          v(0),
        ])
        |> ignore
        call(global_value("console"), "log", [
          call(global_value("JSON"), "stringify", [
            obj([
              ("kind", v("isolated-ffi-cpu-replay-not-browser-frame-time")),
              ("stream", kind),
              ("events", received),
              ("callbacks", prop(h, "fired")),
              ("cpu_wall_ms", elapsed),
              ("modeled_queue_delay_ms", v(16)),
            ]),
          ]),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("Rabbita updater no longer restarts stream drain timers"),
    v(fn() -> V {
      let update : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "readFileSync"),
        [
          make(global_value("URL"), [
            v("./main/update.mbt"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ],
      )
      call(
        prop(prop(api_bindings, "dependency_1"), "default"),
        "doesNotMatch",
        [
          update,
          make(global_value("RegExp"), [
            v(
              "@rabbita\\.delay\\(dispatch\\(Pump(?:AcpStream|Stream\\(run_id\\))\\)",
            ),
            v(""),
          ]),
        ],
      )
      |> ignore
      call(
        prop(prop(api_bindings, "dependency_1"), "default"),
        "doesNotMatch",
        [
          source.val,
          make(global_value("RegExp"), [
            v(
              "@rabbita\\.delay\\(dispatch\\(Pump(?:AcpStream|Stream\\(run_id\\))\\)",
            ),
            v(""),
          ]),
        ],
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  if truthy(
      prop(prop(global_value("process"), "env"), "STREAM_DRAIN_BASELINE_SOURCE"),
    ) {
    let baseline : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "readFileSync"),
      [
        prop(
          prop(global_value("process"), "env"),
          "STREAM_DRAIN_BASELINE_SOURCE",
        ),
        v("utf8"),
      ],
    )
    for
      element_7228 in entries(
        sequence([
          sequence([v("idle-60s"), sequence([]), v(60000)]),
          sequence([
            v("50-events-per-second-10s"),
            call(global_value("Array"), "from", [
              obj([("length", v(500))]),
              v(fn(__value : V, i : V) -> V {
                return combine(v(35), v(number(i) * 20.0))
              }),
            ]),
            v(11000),
          ]),
          sequence([
            v("100-bursts-of-100-events"),
            call(global_value("Array"), "from", [
              obj([("length", v(10000))]),
              v(fn(__value : V, i : V) -> V {
                return combine(
                  v(35),
                  v(
                    number(
                      call(global_value("Math"), "floor", [v(number(i) / 100.0)]),
                    ) *
                    700.0,
                  ),
                )
              }),
            ]),
            v(70000),
          ]),
        ]),
      ) {
      let group_7228 : V = element_7228
      let name : V = opt(group_7228, "0")
      let arrivals : V = opt(group_7228, "1")
      let horizon : V = opt(group_7228, "2")
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v("retained baseline comparison: " + string(name)),
        v(fn() -> V {
          let results : V = sequence([])
          for
            element_7603 in entries(
              sequence([
                sequence([v("baseline"), baseline]),
                sequence([v("candidate"), source.val]),
              ]),
            ) {
            let group_7603 : V = element_7603
            let label : V = opt(group_7603, "0")
            let text : V = opt(group_7603, "1")
            let h : V = harness(v("job"), text)
            let delays : V = sequence([])
            let mut drains : V = v(0)
            let drain : V = v(fn() -> V {
              ({
                let prior = drains
                ({
                  drains = combine(drains, v(1))
                  drains
                })
                |> ignore
                prior
              })
              |> ignore
              for row in entries(prop(call(h, "take", []), "entries")) {
                call(delays, "push", [
                  v(
                    number(prop(h, "now")) -
                    number(invoke(global_value("Number"), [row])),
                  ),
                ])
                |> ignore
              }
              undef()
            })
            call(h, "start", [v("/events"), drain]) |> ignore
            let start : V = call(
              prop(prop(api_bindings, "dependency_4"), "performance"),
              "now",
              [],
            )
            if truthy(v(same(label, v("baseline")))) {
              let mut next : V = v(500)
              for arrival in entries(arrivals) {
                while truthy(v(number(next) <= number(arrival))) {
                  call(h, "advance", [next]) |> ignore
                  invoke(drain, []) |> ignore
                  ({
                    next = combine(next, v(500))
                    next
                  })
                  |> ignore
                }
                call(h, "advance", [arrival]) |> ignore
                call(lookup(prop(h, "sources"), v(0)), "emit", [
                  v("job_ui_event"),
                  invoke(global_value("String"), [arrival]),
                ])
                |> ignore
              }
              while truthy(v(number(next) <= number(horizon))) {
                call(h, "advance", [next]) |> ignore
                invoke(drain, []) |> ignore
                ({
                  next = combine(next, v(500))
                  next
                })
                |> ignore
              }
            } else {
              for arrival in entries(arrivals) {
                call(h, "advance", [arrival]) |> ignore
                call(lookup(prop(h, "sources"), v(0)), "emit", [
                  v("job_ui_event"),
                  invoke(global_value("String"), [arrival]),
                ])
                |> ignore
              }
              call(h, "advance", [horizon]) |> ignore
            }
            let cpu_wall_ms : V = v(
              number(
                call(
                  prop(prop(api_bindings, "dependency_4"), "performance"),
                  "now",
                  [],
                ),
              ) -
              number(start),
            )
            call(delays, "sort", [
              v(fn(a : V, b : V) -> V { return v(number(a) - number(b)) }),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(delays, "length"),
              prop(arrivals, "length"),
            ])
            |> ignore
            call(results, "push", [
              obj([
                ("label", label),
                ("callbacks", drains),
                ("ffi_timer_callbacks", prop(h, "fired")),
                ("pending_timers", prop(h, "pending")),
                (
                  "mean_modeled_queue_ms",
                  if truthy(prop(delays, "length")) {
                    v(
                      number(
                        call(delays, "reduce", [
                          v(fn(a : V, b : V) -> V { return combine(a, b) }),
                          v(0),
                        ]),
                      ) /
                      scalar(delays, "length"),
                    )
                  } else {
                    v(0)
                  },
                ),
                (
                  "p95_modeled_queue_ms",
                  coalesce(
                    lookup(
                      delays,
                      call(global_value("Math"), "floor", [
                        v(scalar(delays, "length") * 0.95),
                      ]),
                    ),
                    () => v(0),
                  ),
                ),
                ("isolated_ffi_cpu_wall_ms", cpu_wall_ms),
              ]),
            ])
            |> ignore
          }
          call(global_value("console"), "log", [
            call(global_value("JSON"), "stringify", [
              obj([
                ("kind", v("retained-source-ffi-comparison-not-e2e")),
                ("workload", name),
                ("events", prop(arrivals, "length")),
                ("results", results),
              ]),
            ]),
          ])
          |> ignore
          undef()
        }),
      ])
      |> ignore
    }
  }
  obj([])
}
