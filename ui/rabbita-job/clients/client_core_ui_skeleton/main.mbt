///|
using @host {type V, v, prop, invoke, obj, without, merge}

///|
let api_bindings : V = obj([])

///|
fn skeleton(arg_0 : V) -> V {
  let group_97 : V = arg_0
  let class_name : V = prop(group_97, "className")
  let props : V = without(group_97, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("skeleton")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v("bg-accent animate-pulse rounded-md"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([]),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("Skeleton", v(skeleton))])
}
