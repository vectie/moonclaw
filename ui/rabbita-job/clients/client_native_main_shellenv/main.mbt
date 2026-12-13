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
  string,
  same,
  obj,
  merge,
  sequence,
  spread,
  fallback,
  coalesce,
  wait,
  promise,
  wrap_exception,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
fn with_async_body(body_fn : V) -> V {
  return make(global_value("Promise"), [
    v(fn(resolve : V, reject : V) -> V {
      promise(() => {
        let attempted = wrap_async(() => {
          wait(() => invoke(body_fn, [resolve, reject])) |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            @host.checked(() => invoke(reject, [error_value])) |> ignore
          }
        }
        undef()
      })
    }),
  ])
}

///|
let unix_shell_env_promise : Ref[V] = Ref(undef())

///|
fn get_resolved_shell_env() -> V {
  promise(() => {
    if truthy(
        @host.checked(() => {
          v(
            same(
              call(prop(api_bindings, "dependency_2"), "platform", []),
              v("win32"),
            ),
          )
        }),
      ) {
      return prop(global_value("process"), "env")
    } else {
      if truthy(v(!truthy(unix_shell_env_promise.val))) {
        ({
          unix_shell_env_promise.val = with_async_body(
            v(fn(resolve : V, reject : V) -> V {
              promise(() => {
                let timeout_value : V = v(10000)
                let timeout : V = @host.checked(() => {
                  invoke(global_value("setTimeout"), [
                    v(fn() -> V {
                      invoke(reject, [
                        make(global_value("Error"), [
                          v(
                            "Unable to resolve your shell environment in a reasonable time. Please review your shell configuration and restart.",
                          ),
                        ]),
                      ])
                      |> ignore
                      undef()
                    }),
                    timeout_value,
                  ])
                })
                let finalized = wrap_async(() => {
                  let attempted = wrap_async(() => {
                    ({
                      let arguments : FixedArray[V] = [
                        wait(() => do_resolve_unix_shell_env()),
                      ]
                      @host.checked(() => invoke(resolve, arguments))
                    })
                    |> ignore
                    fallthrough
                  })
                  match attempted {
                    Ok(value) => value
                    Err(thrown) => {
                      let _error_value = thrown
                      @host.checked(() => {
                        invoke(reject, [
                          make(global_value("Error"), [
                            v("Unable to resolve your shell environment"),
                          ]),
                        ])
                      })
                      |> ignore
                      fallthrough
                    }
                  }
                })
                @host.checked(() => {
                  invoke(global_value("clearTimeout"), [timeout])
                })
                |> ignore
                match finalized {
                  Ok(value) => if !same(value, fallthrough) { return value }
                  Err(thrown) => return @host.reject(thrown)
                }
                undef()
              })
            }),
          )
          unix_shell_env_promise.val
        })
        |> ignore
      }
      return unix_shell_env_promise.val
    }
  })
}

///|
/// Ignore startup messages and any incomplete record after the final NUL.
/// Object.fromEntries creates own data properties even for "__proto__".
fn decode_environment(raw : String, mark : String) -> V {
  let entries : Array[V] = []
  if raw.split_once(mark) is Some((_, body)) {
    let mut rest = body
    while rest.split_once("\u0000") is Some((record, tail)) {
      if record.split_once("=") is Some((key, value)) && !key.is_empty() {
        entries.push(sequence([v(key.to_owned()), v(value.to_owned())]))
      }
      rest = tail
    }
  }
  call(global_value("Object"), "fromEntries", [
    sequence(FixedArray::from_array(entries)),
  ])
}

///|
fn do_resolve_unix_shell_env() -> V {
  promise(() => {
    let run_as_node : V = lookup(
      prop(global_value("process"), "env"),
      v("ELECTRON_RUN_AS_NODE"),
    )
    let no_attach : V = lookup(
      prop(global_value("process"), "env"),
      v("ELECTRON_NO_ATTACH_CONSOLE"),
    )
    let mark : V = @host.checked(() => {
      call(
        call(
          call(prop(api_bindings, "dependency_1"), "randomUUID", []),
          "replace",
          [make(global_value("RegExp"), [v("-"), v("g")]), v("")],
        ),
        "substring",
        [v(0), v(12)],
      )
    })
    let env : V = merge([
      obj([]),
      prop(global_value("process"), "env"),
      obj([
        ("ELECTRON_RUN_AS_NODE", v("1")),
        ("ELECTRON_NO_ATTACH_CONSOLE", v("1")),
      ]),
    ])
    let system_shell_unix : V = @host.checked(() => {
      coalesce(
        prop(call(prop(api_bindings, "dependency_2"), "userInfo", []), "shell"),
        () => v("/bin/bash"),
      )
    })
    return @host.checked(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V, reject : V) -> V {
          let name : V = call(prop(api_bindings, "dependency_3"), "basename", [
            system_shell_unix,
          ])
          // Only the random hex marker is interpolated. Native env prints
          // NUL-separated records, including values containing newlines.
          let shell_args = match string(name) {
            "pwsh" | "powershell" | "pwsh-preview" | "powershell-preview" =>
              sequence([v("-Login"), v("-Command")])
            "tcsh" | "csh" => sequence([v("-ic")])
            _ => sequence([v("-i"), v("-l"), v("-c")])
          }
          let command = v(
            "/usr/bin/printf '" + string(mark) + "'; /usr/bin/env -0",
          )
          let child : V = invoke(
            prop(prop(api_bindings, "dependency_0"), "spawn"),
            [
              system_shell_unix,
              sequence(
                spread([
                  v(call(global_value("Array"), "from", [shell_args])),
                  sequence([command]),
                ]).cast(),
              ),
              obj([
                ("detached", v(true)),
                ("stdio", sequence([v("ignore"), v("pipe"), v("pipe")])),
                ("env", env),
              ]),
            ],
          )
          call(child, "on", [
            v("error"),
            v(fn(err : V) -> V {
              invoke(reject, [err]) |> ignore
              undef()
            }),
          ])
          |> ignore
          let buffers : V = sequence([])
          call(prop(child, "stdout"), "on", [
            v("data"),
            v(fn(b : V) -> V { return call(buffers, "push", [b]) }),
          ])
          |> ignore
          let stderr : V = sequence([])
          call(prop(child, "stderr"), "on", [
            v("data"),
            v(fn(b : V) -> V { return call(stderr, "push", [b]) }),
          ])
          |> ignore
          call(child, "on", [
            v("close"),
            v(fn(code : V, signal : V) -> V {
              let raw_value : V = call(
                call(global_value("Buffer"), "concat", [buffers]),
                "toString",
                [v("utf8")],
              )
              let _stderr_str : V = call(
                call(global_value("Buffer"), "concat", [stderr]),
                "toString",
                [v("utf8")],
              )
              if truthy(fallback(code, () => signal)) {
                return invoke(reject, [
                  make(global_value("Error"), [
                    v(
                      "Unexpected exit code from spawned shell (code " +
                      string(code) +
                      ", signal " +
                      string(signal) +
                      ")",
                    ),
                  ]),
                ])
              }
              let attempted = wrap_exception(() => {
                let env2 = decode_environment(string(raw_value), string(mark))
                if truthy(run_as_node) {
                  put(env2, string(v("ELECTRON_RUN_AS_NODE")), run_as_node)
                  |> ignore
                } else {
                  call(global_value("Reflect"), "deleteProperty", [
                    env2,
                    v(string(v("ELECTRON_RUN_AS_NODE"))),
                  ])
                  |> ignore
                }
                if truthy(no_attach) {
                  put(env2, string(v("ELECTRON_NO_ATTACH_CONSOLE")), no_attach)
                  |> ignore
                } else {
                  call(global_value("Reflect"), "deleteProperty", [
                    env2,
                    v(string(v("ELECTRON_NO_ATTACH_CONSOLE"))),
                  ])
                  |> ignore
                }
                call(global_value("Reflect"), "deleteProperty", [
                  env2,
                  v(string(v("XDG_RUNTIME_DIR"))),
                ])
                |> ignore
                invoke(resolve, [env2]) |> ignore
                fallthrough
              })
              match attempted {
                Ok(value) => if !same(value, fallthrough) { return value }
                Err(thrown) => {
                  let err = thrown
                  invoke(reject, [err]) |> ignore
                }
              }
              undef()
            }),
          ])
          |> ignore
          undef()
        }),
      ])
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  unix_shell_env_promise.val = {
    v(0) |> ignore
    undef()
  }
  obj([("getResolvedShellEnv", v(get_resolved_shell_env))])
}
