///|
using @host {type V, v, prop, global_value, undef, call, invoke, obj, merge}

///|
let api_bindings : V = obj([])

///|
let container : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  container.val = call(global_value("document"), "getElementById", [v("root")])
  root.val = invoke(prop(prop(api_bindings, "dependency_2"), "createRoot"), [
    container.val,
  ])
  call(root.val, "render", [
    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_1"), "StrictMode"),
      obj([]),
    ]),
  ])
  |> ignore
  obj([])
}
