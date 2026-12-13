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
  truthy,
  same,
  obj,
  merge,
  optional_lookup,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
fn activate(context : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "set"), [
        v("context"),
        context,
      ])
    })
    |> ignore
    let cwd : V = opt(
      opt(
        optional_lookup(
          prop(
            prop(prop(api_bindings, "dependency_0"), "workspace"),
            "workspaceFolders",
          ),
          v(0),
        ),
        "uri",
      ),
      "fsPath",
    )
    if truthy(
        v(
          same(
            cwd,
            {
              v(0) |> ignore
              undef()
            },
          ),
        ),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v(
            "No workspace folder found. Please open a folder in VSCode to use moonclaw.",
          ),
        ]),
      )
    }
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "set"), [v("cwd"), cwd])
    })
    |> ignore
    let view_provider : V = wait(() => {
      call(
        prop(prop(api_bindings, "dependency_3"), "MoonBitAgentViewProvider"),
        "instance",
        [cwd],
      )
    })
    @host.checked(() => {
      call(prop(context, "subscriptions"), "push", [
        call(
          prop(prop(api_bindings, "dependency_0"), "window"),
          "registerWebviewViewProvider",
          [
            prop(
              prop(
                prop(api_bindings, "dependency_3"),
                "MoonBitAgentViewProvider",
              ),
              "viewType",
            ),
            view_provider,
            obj([
              ("webviewOptions", obj([("retainContextWhenHidden", v(true))])),
            ]),
          ],
        ),
        call(
          prop(prop(api_bindings, "dependency_0"), "commands"),
          "registerCommand",
          [
            v("moonbit-agent.taskView"),
            prop(prop(api_bindings, "dependency_1"), "taskView"),
          ],
        ),
      ])
    })
    |> ignore
    undef()
  })
}

///|
fn deactivate() -> V {
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("activate", v(activate)), ("deactivate", v(deactivate))])
}
