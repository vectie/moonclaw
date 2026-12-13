///|
using @host {type V, v, prop, global_value, undef, call, obj, merge}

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
  _ril.val = obj([
    ("platform", v("electron")),
    ("electronAPI", prop(global_value("window"), "electronAPI")),
  ])
  obj([("install", v(install))])
}
