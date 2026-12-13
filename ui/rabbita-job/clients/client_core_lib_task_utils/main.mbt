///|
using @host {type V, v, prop, undef, invoke, same, obj, merge}

///|
let api_bindings : V = obj([])

///|
fn get_task_icon(status : V) -> V {
  let variant_code = status
  if same(variant_code, v("generating")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_1"), "Loader2"),
      obj([("className", v("ml-auto h-4 w-4 animate-spin"))]),
    ])
  } else if same(variant_code, v("idle")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_1"), "CheckCircle2"),
      obj([("className", v("ml-auto h-4 w-4 text-green-600"))]),
    ])
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("getTaskIcon", v(get_task_icon))])
}
