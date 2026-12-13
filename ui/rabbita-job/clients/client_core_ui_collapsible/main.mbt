///|
using @host {type V, v, prop, invoke, obj, without, merge}

///|
let api_bindings : V = obj([])

///|
fn collapsible(arg_0 : V) -> V {
  let group_145 : V = arg_0
  let props : V = without(group_145, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Root"),
    merge([obj([("data-slot", v("collapsible"))]), props, obj([])]),
  ])
}

///|
fn collapsible_trigger(arg_0 : V) -> V {
  let group_292 : V = arg_0
  let props : V = without(group_292, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "CollapsibleTrigger"),
    merge([obj([("data-slot", v("collapsible-trigger"))]), props, obj([])]),
  ])
}

///|
fn collapsible_content(arg_0 : V) -> V {
  let group_489 : V = arg_0
  let props : V = without(group_489, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "CollapsibleContent"),
    merge([obj([("data-slot", v("collapsible-content"))]), props, obj([])]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  obj([
    ("Collapsible", v(collapsible)),
    ("CollapsibleContent", v(collapsible_content)),
    ("CollapsibleTrigger", v(collapsible_trigger)),
  ])
}
