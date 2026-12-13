///|
using @host {type V, v, prop, global_value, undef, call, put, obj, merge}

///|
let api_bindings : V = obj([])

///|
let _ril : Ref[V] = Ref(undef())

///|
fn install() -> V {
  call(prop(api_bindings, "dependency_0"), "install", [_ril.val]) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  put(
    global_value("window"),
    "vscodeApi",
    call(prop(api_bindings, "dependency_1"), "wrap", [
      prop(prop(api_bindings, "dependency_2"), "consumeEndpoint"),
    ]),
  )
  |> ignore
  _ril.val = obj([
    ("platform", v("vsc-webview")),
    ("vscodeApi", prop(global_value("window"), "vscodeApi")),
  ])
  obj([("install", v(install))])
}
