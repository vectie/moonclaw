///|
using @host {type V, v, prop, call, obj, merge}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  call(
    prop(prop(api_bindings, "dependency_0"), "contextBridge"),
    "exposeInMainWorld",
    [
      v("electronAPI"),
      obj([
        (
          "selectDirectory",
          v(fn() -> V {
            return call(
              prop(prop(api_bindings, "dependency_0"), "ipcRenderer"),
              "invoke",
              [v("select-directory")],
            )
          }),
        ),
        (
          "getUrl",
          v(fn() -> V {
            return call(
              prop(prop(api_bindings, "dependency_0"), "ipcRenderer"),
              "invoke",
              [v("get-url")],
            )
          }),
        ),
        (
          "moonclawReady",
          v(fn() -> V {
            return call(
              prop(prop(api_bindings, "dependency_0"), "ipcRenderer"),
              "invoke",
              [v("moonclaw-ready")],
            )
          }),
        ),
        (
          "reloadApp",
          v(fn() -> V {
            return call(
              prop(prop(api_bindings, "dependency_0"), "ipcRenderer"),
              "invoke",
              [v("reload-app")],
            )
          }),
        ),
        (
          "openPathInFileExplorer",
          v(fn(path : V) -> V {
            return call(
              prop(prop(api_bindings, "dependency_0"), "ipcRenderer"),
              "invoke",
              [v("open-path-in-file-explorer"), path],
            )
          }),
        ),
      ]),
    ],
  )
  |> ignore
  obj([])
}
