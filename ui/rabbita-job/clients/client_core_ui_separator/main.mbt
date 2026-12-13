///|
using @host {type V, v, prop, invoke, obj, without, merge, default_value}

///|
let api_bindings : V = obj([])

///|
fn separator(arg_0 : V) -> V {
  let group_163 : V = arg_0
  let class_name : V = prop(group_163, "className")
  let orientation : V = default_value(prop(group_163, "orientation"), () => {
    v("horizontal")
  })
  let decorative : V = default_value(prop(group_163, "decorative"), () => {
    v(true)
  })
  let props : V = without(group_163, ["className", "orientation", "decorative"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Root"),
    merge([
      obj([
        ("data-slot", v("separator")),
        ("decorative", decorative),
        ("orientation", orientation),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
            v(
              "bg-border shrink-0 data-[orientation=horizontal]:h-px data-[orientation=horizontal]:w-full data-[orientation=vertical]:h-full data-[orientation=vertical]:w-px",
            ),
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
  obj([("Separator", v(separator))])
}
