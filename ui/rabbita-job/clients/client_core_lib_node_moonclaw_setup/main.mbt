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
  lookup,
  truthy,
  string,
  same,
  obj,
  merge,
  sequence,
  coalesce,
  then_value,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let setup_moonclaw_promises : Ref[V] = Ref(undef())

///|
fn setup_moonclaw_process(moonclaw_path : V, workspace_root : V, env : V) -> V {
  promise(() => {
    let setup_key : V = v(string(moonclaw_path) + "\n" + string(workspace_root))
    let existing : V = @host.checked(() => {
      call(setup_moonclaw_promises.val, "get", [setup_key])
    })
    if truthy(existing) {
      return wait(() => existing)
    }
    let promise_value : V = @host.checked(() => {
      do_setup_moonclaw_process(
        moonclaw_path,
        workspace_root,
        coalesce(env, () => prop(global_value("process"), "env")),
      )
    })
    @host.checked(() => {
      call(setup_moonclaw_promises.val, "set", [setup_key, promise_value])
    })
    |> ignore
    return wait(() => promise_value)
  })
}

///|
fn do_setup_moonclaw_process(
  moonclaw_path : V,
  workspace_root : V,
  env : V,
) -> V {
  promise(() => {
    let exit_code : V = wait(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V, reject : V) -> V {
          let moonclaw : V = call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "spawn",
            [
              moonclaw_path,
              sequence([
                v("daemon"),
                v("--port"),
                v("0"),
                v("--serve"),
                workspace_root,
                v("--detach"),
              ]),
              obj([("stdio", v("ignore")), ("env", env)]),
            ],
          )
          call(moonclaw, "on", [v("error"), reject]) |> ignore
          call(moonclaw, "on", [
            v("exit"),
            v(fn(code : V) -> V {
              invoke(resolve, [code]) |> ignore
              undef()
            }),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    if truthy(v(!same(exit_code, v(0)))) {
      if truthy(
          then_value(
            v(
              same(
                lookup(
                  prop(global_value("process"), "env"),
                  v("OPENAI_API_KEY"),
                ),
                {
                  v(0) |> ignore
                  undef()
                },
              ),
            ),
            () => {
              v(
                same(
                  lookup(
                    prop(global_value("process"), "env"),
                    v("OPENROUTER_API_KEY"),
                  ),
                  {
                    v(0) |> ignore
                    undef()
                  },
                ),
              )
            },
          ),
        ) {
        return @host.checked(() => {
          sequence([
            {
              v(0) |> ignore
              undef()
            },
            make(global_value("Error"), [
              v(
                "OPENAI_API_KEY or OPENROUTER_API_KEY is not set in the shell environment",
              ),
            ]),
          ])
        })
      }
      return @host.checked(() => {
        sequence([
          {
            v(0) |> ignore
            undef()
          },
          make(global_value("Error"), [
            v("moonclaw daemon exited with code " + string(exit_code)),
          ]),
        ])
      })
    }
    return sequence([
      {
        v(0) |> ignore
        undef()
      },
      {
        v(0) |> ignore
        undef()
      },
    ])
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  setup_moonclaw_promises.val = make(global_value("Map"), [])
  obj([("setupMoonclawProcess", v(setup_moonclaw_process))])
}
