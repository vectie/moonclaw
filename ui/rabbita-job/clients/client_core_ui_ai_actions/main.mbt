///|
using @host {
  type V,
  v,
  prop,
  undef,
  invoke,
  truthy,
  obj,
  without,
  merge,
  sequence,
  fallback,
  default_value,
}

///|
let api_bindings : V = obj([])

///|
let actions : Ref[V] = Ref(undef())

///|
let action : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  actions.val = v(fn(arg_0 : V) -> V {
    let group_259 : V = arg_0
    let class_name : V = prop(group_259, "className")
    let children : V = prop(group_259, "children")
    let props : V = without(group_259, ["className", "children"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
              v("flex items-center gap-1"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([("children", children)]),
      ]),
    ])
  })
  action.val = v(fn(arg_0 : V) -> V {
    let group_418 : V = arg_0
    let tooltip : V = prop(group_418, "tooltip")
    let children : V = prop(group_418, "children")
    let label : V = prop(group_418, "label")
    let class_name : V = prop(group_418, "className")
    let variant : V = default_value(prop(group_418, "variant"), () => v("ghost"))
    let size : V = default_value(prop(group_418, "size"), () => v("sm"))
    let props : V = without(group_418, [
      "tooltip", "children", "label", "className", "variant", "size",
    ])
    let button : V = invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_2"), "Button"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
              v("text-muted-foreground hover:text-foreground size-9 p-1.5"),
              class_name,
            ]),
          ),
          ("size", size),
          ("type", v("button")),
          ("variant", variant),
        ]),
        props,
        obj([
          (
            "children",
            sequence([
              children,
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                v("span"),
                obj([
                  ("className", v("sr-only")),
                  ("children", fallback(label, () => tooltip)),
                ]),
              ]),
            ]),
          ),
        ]),
      ]),
    ])
    if truthy(tooltip) {
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        prop(prop(api_bindings, "dependency_3"), "TooltipProvider"),
        obj([
          (
            "children",
            invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
              prop(prop(api_bindings, "dependency_3"), "Tooltip"),
              obj([
                (
                  "children",
                  sequence([
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      prop(prop(api_bindings, "dependency_3"), "TooltipTrigger"),
                      obj([("asChild", v(true)), ("children", button)]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      prop(prop(api_bindings, "dependency_3"), "TooltipContent"),
                      obj([
                        (
                          "children",
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [v("p"), obj([("children", tooltip)])],
                          ),
                        ),
                      ]),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ),
        ]),
      ])
    }
    return button
  })
  obj([("Action", action.val), ("Actions", actions.val)])
}
