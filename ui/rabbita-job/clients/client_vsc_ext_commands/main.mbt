///|
using @host {
  type V,
  v,
  prop,
  undef,
  opt,
  call,
  truthy,
  string,
  same,
  obj,
  merge,
  optional_method,
  optional_lookup,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
fn get_webview_api() -> V {
  let webview_api : V = call(prop(api_bindings, "dependency_2"), "get", [
    v("webviewApi"),
  ])
  if truthy(
      v(
        same(
          webview_api,
          {
            v(0) |> ignore
            undef()
          },
        ),
      ),
    ) {
    call(
      prop(prop(api_bindings, "dependency_0"), "window"),
      "showErrorMessage",
      [v("Moon Agent webview is not initialized.")],
    )
    |> ignore
    return undef()
  }
  return webview_api
}

///|
fn task_view() -> V {
  promise(() => {
    let webview_api : V = @host.checked(() => get_webview_api())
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
      wait(() => optional_method(webview_api, "navigate", [v("/")])) |> ignore
    } else {
      let daemon_service : V = wait(() => {
        call(
          prop(prop(api_bindings, "dependency_1"), "DaemonService"),
          "instance",
          [],
        )
      })
      let task_id : V = wait(() => call(daemon_service, "getTaskIdOfDir", [cwd]))
      if truthy(
          v(
            same(
              task_id,
              {
                v(0) |> ignore
                undef()
              },
            ),
          ),
        ) {
        wait(() => optional_method(webview_api, "navigate", [v("/")])) |> ignore
      } else {
        wait(() => {
          optional_method(webview_api, "navigate", [
            v("/tasks/" + string(task_id)),
          ])
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("taskView", v(task_view))])
}
