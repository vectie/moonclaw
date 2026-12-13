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
  wait,
  promise,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let __filename : Ref[V] = Ref(undef())

///|
let __dirname : Ref[V] = Ref(undef())

///|
let logger : Ref[V] = Ref(undef())

///|
let app : Ref[V] = Ref(undef())

///|
let k_port : Ref[V] = Ref(undef())

///|
let task : Ref[V] = Ref(undef())

///|
let long_task : Ref[V] = Ref(undef())

///|
let tasks : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  __filename.val = invoke(
    prop(prop(api_bindings, "dependency_5"), "fileURLToPath"),
    [prop(prop(api_bindings, "meta"), "url")],
  )
  __dirname.val = call(
    prop(prop(api_bindings, "dependency_3"), "default"),
    "dirname",
    [__filename.val],
  )
  logger.val = obj([
    (
      "log",
      @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
        let level : V = @host.prop(args_list, "0")
        let message : V = @host.prop(args_list, "1")
        let args : V = @host.call(args_list, "slice", [@host.v(2)])
        let timestamp : V = call(
          make(global_value("Date"), []),
          "toISOString",
          [],
        )
        let prefix : V = v(
          "[" +
          string(timestamp) +
          "] [" +
          string(call(level, "toUpperCase", [])) +
          "]",
        )
        call(
          global_value("console"),
          "log",
          spread([
            sequence([prefix]),
            sequence([message]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        )
        |> ignore
        undef()
      }),
    ),
    (
      "info",
      @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
        let message : V = @host.prop(args_list, "0")
        let args : V = @host.call(args_list, "slice", [@host.v(1)])
        return call(
          logger.val,
          "log",
          spread([
            sequence([v("info")]),
            sequence([message]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        )
      }),
    ),
    (
      "warn",
      @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
        let message : V = @host.prop(args_list, "0")
        let args : V = @host.call(args_list, "slice", [@host.v(1)])
        return call(
          logger.val,
          "log",
          spread([
            sequence([v("warn")]),
            sequence([message]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        )
      }),
    ),
    (
      "error",
      @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
        let message : V = @host.prop(args_list, "0")
        let args : V = @host.call(args_list, "slice", [@host.v(1)])
        return call(
          logger.val,
          "log",
          spread([
            sequence([v("error")]),
            sequence([message]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        )
      }),
    ),
    (
      "debug",
      @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
        let message : V = @host.prop(args_list, "0")
        let args : V = @host.call(args_list, "slice", [@host.v(1)])
        return call(
          logger.val,
          "log",
          spread([
            sequence([v("debug")]),
            sequence([message]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        )
      }),
    ),
  ])
  // Express belongs to the core client. Resolve through its package root.
  let package_path = call(
    prop(prop(api_bindings, "dependency_3"), "default"),
    "resolve",
    [__dirname.val, v("../core/package.json")],
  )
  let resolve_package = invoke(
    prop(prop(api_bindings, "dependency_1"), "createRequire"),
    [package_path],
  )
  app.val = invoke(invoke(resolve_package, [v("express")]), [])
  k_port.val = fallback(prop(prop(global_value("process"), "env"), "PORT"), () => {
    v(8090)
  })
  call(app.val, "use", [
    v(fn(req : V, res : V, next : V) -> V {
      let start : V = call(global_value("Date"), "now", [])
      call(res, "on", [
        v("finish"),
        v(fn() -> V {
          let duration : V = v(
            number(call(global_value("Date"), "now", [])) - number(start),
          )
          call(logger.val, "info", [
            v(
              string(prop(req, "method")) +
              " " +
              string(prop(req, "url")) +
              " " +
              string(prop(res, "statusCode")) +
              " - " +
              string(duration) +
              "ms",
            ),
          ])
          |> ignore
          undef()
        }),
      ])
      |> ignore
      invoke(next, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(app.val, "use", [
    v(fn(_req : V, res : V, next : V) -> V {
      call(res, "header", [v("Access-Control-Allow-Origin"), v("*")]) |> ignore
      call(res, "header", [
        v("Access-Control-Allow-Methods"),
        v("GET, POST, OPTIONS"),
      ])
      |> ignore
      call(res, "header", [v("Access-Control-Allow-Headers"), v("Content-Type")])
      |> ignore
      invoke(next, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  task.val = obj([
    ("name", v("Test Task")),
    ("id", v("test")),
    ("status", v("generating")),
    ("cwd", v("/home/user/test")),
  ])
  long_task.val = obj([
    (
      "name",
      v(
        "A very long task name, to test UI handling of long names in various components",
      ),
    ),
    ("id", v("long-task")),
    ("status", v("generating")),
    ("cwd", v("/home/user/long-task")),
  ])
  tasks.val = sequence([task.val, long_task.val])
  call(app.val, "get", [
    v("/v1/tasks"),
    v(fn(_req : V, res : V) -> V {
      call(res, "writeHead", [v(200), v("OK")]) |> ignore
      call(res, "write", [
        call(global_value("JSON"), "stringify", [obj([("tasks", tasks.val)])]),
      ])
      |> ignore
      call(res, "end", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(app.val, "get", [
    v("/v1/events"),
    v(fn(req : V, res : V) -> V {
      call(res, "setHeader", [v("Content-Type"), v("text/event-stream")])
      |> ignore
      call(res, "setHeader", [v("Cache-Control"), v("no-cache")]) |> ignore
      call(res, "setHeader", [v("Connection"), v("keep-alive")]) |> ignore
      call(res, "setHeader", [v("X-Accel-Buffering"), v("no")]) |> ignore
      call(res, "write", [
        v(
          "event: daemon.tasks.synchronized\ndata: " +
          string(
            call(global_value("JSON"), "stringify", [
              obj([("tasks", tasks.val)]),
            ]),
          ) +
          "\n\n",
        ),
      ])
      |> ignore
      let changed_interval : V = invoke(global_value("setInterval"), [
        v(fn() -> V {
          call(res, "write", [
            v(
              "event: daemon.tasks.changed\ndata: " +
              string(
                call(global_value("JSON"), "stringify", [
                  obj([
                    (
                      "task",
                      merge([
                        obj([]),
                        long_task.val,
                        obj([("status", v("idle"))]),
                      ]),
                    ),
                  ]),
                ]),
              ) +
              "\n\n",
            ),
          ])
          |> ignore
          undef()
        }),
        v(500),
      ])
      call(req, "on", [
        v("close"),
        v(fn() -> V {
          invoke(global_value("clearInterval"), [changed_interval]) |> ignore
          call(res, "end", []) |> ignore
          undef()
        }),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  for t in entries(tasks.val) {
    call(app.val, "get", [
      v("/v1/task/" + string(prop(t, "id"))),
      v(fn(_req : V, res : V) -> V {
        call(res, "writeHead", [v(200), v("OK")]) |> ignore
        call(res, "write", [
          call(global_value("JSON"), "stringify", [obj([("task", t)])]),
        ])
        |> ignore
        call(res, "end", []) |> ignore
        undef()
      }),
    ])
    |> ignore
    call(app.val, "post", [
      v("/v1/task/" + string(prop(t, "id")) + "/message"),
      v(fn(_req : V, res : V) -> V {
        call(res, "writeHead", [v(200), v("OK")]) |> ignore
        call(res, "end", []) |> ignore
        undef()
      }),
    ])
    |> ignore
    call(app.val, "post", [
      v("/v1/task/" + string(prop(t, "id")) + "/cancel"),
      v(fn(_req : V, res : V) -> V {
        call(logger.val, "info", [
          v("Task " + string(prop(t, "id")) + " cancelled"),
        ])
        |> ignore
        call(res, "writeHead", [v(200), v("OK")]) |> ignore
        call(res, "end", []) |> ignore
        undef()
      }),
    ])
    |> ignore
    call(app.val, "get", [
      v("/v1/task/" + string(prop(t, "id")) + "/events"),
      v(fn(req : V, res : V) -> V {
        promise(() => {
          @host.checked(() => {
            call(res, "setHeader", [v("Content-Type"), v("text/event-stream")])
          })
          |> ignore
          @host.checked(() => {
            call(res, "setHeader", [v("Cache-Control"), v("no-cache")])
          })
          |> ignore
          @host.checked(() => {
            call(res, "setHeader", [v("Connection"), v("keep-alive")])
          })
          |> ignore
          @host.checked(() => {
            call(res, "setHeader", [v("X-Accel-Buffering"), v("no")])
          })
          |> ignore
          @host.checked(() => {
            call(res, "write", [
              combine(
                combine(
                  v(
                    "event: moonclaw\ndata: {\"type\":\"connected\",\"timestamp\":",
                  ),
                  call(global_value("Date"), "now", []),
                ),
                v("}\n\n"),
              ),
            ])
          })
          |> ignore
          let log_file_path : V = @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              __dirname.val,
              v("log.jsonl"),
            ])
          })
          let attempted = wrap_async(() => {
            if truthy(
                @host.checked(() => {
                  v(
                    !truthy(
                      call(
                        prop(prop(api_bindings, "dependency_2"), "default"),
                        "existsSync",
                        [log_file_path],
                      ),
                    ),
                  )
                }),
              ) {
              @host.checked(() => {
                call(res, "write", [
                  v(
                    "event: moonclaw\ndata: {\"type\":\"error\",\"message\":\"Log file not found\"}\n\n",
                  ),
                ])
              })
              |> ignore
              return undef()
            }
            let file_stream : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "createReadStream",
                [log_file_path],
              )
            })
            let rl : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "createInterface",
                [
                  obj([
                    ("input", file_stream),
                    ("crlfDelay", global_value("Infinity")),
                  ]),
                ],
              )
            })
            let mut line_count : V = v(0)
            let stream = @host.async_iterator(rl)
            while true {
              let next_entry = wait(() => call(stream, "next", []))
              if truthy(prop(next_entry, "done")) {
                break
              }
              let line = prop(next_entry, "value")
              if truthy(@host.checked(() => call(line, "trim", []))) {
                let attempted = wrap_async(() => {
                  let json : V = @host.checked(() => {
                    call(global_value("JSON"), "parse", [line])
                  })
                  @host.checked(() => {
                    put(
                      json,
                      "id",
                      call(
                        prop(prop(api_bindings, "dependency_0"), "default"),
                        "randomUUID",
                        [],
                      ),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    call(res, "write", [
                      v(
                        "event: moonclaw\ndata: " +
                        string(call(global_value("JSON"), "stringify", [json])) +
                        "\n\n",
                      ),
                    ])
                  })
                  |> ignore
                  ({
                    let prior = line_count
                    ({
                      line_count = combine(line_count, v(1))
                      line_count
                    })
                    |> ignore
                    prior
                  })
                  |> ignore
                  wait(() => {
                    make(global_value("Promise"), [
                      v(fn(resolve : V) -> V {
                        return invoke(global_value("setTimeout"), [
                          resolve,
                          v(500),
                        ])
                      }),
                    ])
                  })
                  |> ignore
                  fallthrough
                })
                match attempted {
                  Ok(value) => if !same(value, fallthrough) { return value }
                  Err(thrown) => {
                    let parse_error = thrown
                    @host.checked(() => {
                      call(logger.val, "error", [
                        v("Invalid JSON line:"),
                        prop(parse_error, "message"),
                      ])
                    })
                    |> ignore
                  }
                }
              }
            }
            @host.checked(() => {
              call(logger.val, "info", [
                v("Sent " + string(line_count) + " events"),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(res, "write", [
                combine(
                  combine(
                    v(
                      "event: moonclaw\ndata: {\"type\":\"completed\",\"count\":",
                    ),
                    line_count,
                  ),
                  v("}\n\n"),
                ),
              ])
            })
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let error_value = thrown
              @host.checked(() => {
                call(logger.val, "error", [
                  v("Error reading log file:"),
                  error_value,
                ])
              })
              |> ignore
              @host.checked(() => {
                call(res, "write", [
                  combine(
                    combine(
                      v(
                        "event: moonclaw\ndata: {\"type\":\"error\",\"message\":\"",
                      ),
                      prop(error_value, "message"),
                    ),
                    v("\"}\n\n"),
                  ),
                ])
              })
              |> ignore
            }
          }
          @host.checked(() => {
            call(req, "on", [
              v("close"),
              v(fn() -> V {
                call(logger.val, "info", [v("Client disconnected")]) |> ignore
                undef()
              }),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
  }
  call(app.val, "get", [
    v("/health"),
    v(fn(_req : V, res : V) -> V {
      call(res, "json", [
        obj([
          ("status", v("ok")),
          ("timestamp", call(global_value("Date"), "now", [])),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(app.val, "listen", [
    k_port.val,
    v(fn() -> V {
      call(logger.val, "info", [
        v("Dev API server running on http://localhost:" + string(k_port.val)),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
