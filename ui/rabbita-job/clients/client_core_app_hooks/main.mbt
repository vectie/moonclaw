///|
using @host {type V, prop, undef, call, obj, merge}

///|
let api_bindings : V = obj([])

///|
let use_app_dispatch : Ref[V] = Ref(undef())

///|
let use_app_selector : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  use_app_dispatch.val = call(
    prop(prop(api_bindings, "dependency_0"), "useDispatch"),
    "withTypes",
    [],
  )
  use_app_selector.val = call(
    prop(prop(api_bindings, "dependency_0"), "useSelector"),
    "withTypes",
    [],
  )
  obj([
    ("useAppDispatch", use_app_dispatch.val),
    ("useAppSelector", use_app_selector.val),
  ])
}
