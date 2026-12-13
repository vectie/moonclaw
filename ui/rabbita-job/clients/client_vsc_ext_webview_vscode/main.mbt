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
  obj,
  merge,
}

///|
let api_bindings : V = obj([])

///|
#export_name("base__VscodeApiWrapper__Object__0")
pub fn vscode_api_wrapper_init(receiver : V) -> V {
  ignore(put(receiver, "vscode", undef()))
  put(receiver, "vscode", invoke(global_value("acquireVsCodeApi"), []))
  |> ignore
  undef()
}

///|
#export_name("method__VscodeApiWrapper__postMessage__1")
pub fn vscode_api_wrapper_post_message(receiver : V, message : V) -> V {
  call(prop(receiver, "vscode"), "postMessage", [message]) |> ignore
  undef()
}

///|
let vscode_api : Ref[V] = Ref(undef())

///|
let provide_endpoint : Ref[V] = Ref(undef())

///|
let consume_endpoint : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  vscode_api.val = make(prop(api_bindings, "VscodeApiWrapper"), [])
  provide_endpoint.val = call(
    prop(api_bindings, "dependency_0"),
    "newEndpoint",
    [
      global_value("window"),
      call(prop(vscode_api.val, "postMessage"), "bind", [vscode_api.val]),
      v("webview-provider"),
    ],
  )
  consume_endpoint.val = call(
    prop(api_bindings, "dependency_0"),
    "newEndpoint",
    [
      global_value("window"),
      call(prop(vscode_api.val, "postMessage"), "bind", [vscode_api.val]),
      v("vscode-provider"),
    ],
  )
  obj([
    ("consumeEndpoint", consume_endpoint.val),
    ("provideEndpoint", provide_endpoint.val),
  ])
}
