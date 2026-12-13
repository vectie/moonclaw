///|
using @host {
  type V,
  v,
  prop,
  undef,
  invoke,
  obj,
  without,
  merge,
  sequence,
  fallback,
  default_value,
  optional_invoke,
}

///|
let api_bindings : V = obj([])

///|
let suggestions : Ref[V] = Ref(undef())

///|
let suggestion : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  suggestions.val = v(fn(arg_0 : V) -> V {
    let group_224 : V = arg_0
    let class_name : V = prop(group_224, "className")
    let children : V = prop(group_224, "children")
    let props : V = without(group_224, ["className", "children"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_3"), "ScrollArea"),
      merge([
        obj([("className", v("w-full overflow-x-auto whitespace-nowrap"))]),
        props,
        obj([
          (
            "children",
            sequence([
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                v("div"),
                obj([
                  (
                    "className",
                    invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
                      v("flex w-max flex-nowrap items-center gap-2"),
                      class_name,
                    ]),
                  ),
                  ("children", children),
                ]),
              ]),
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_3"), "ScrollBar"),
                obj([
                  ("className", v("hidden")),
                  ("orientation", v("horizontal")),
                ]),
              ]),
            ]),
          ),
        ]),
      ]),
    ])
  })
  suggestion.val = v(fn(arg_0 : V) -> V {
    let group_606 : V = arg_0
    let suggestion : V = prop(group_606, "suggestion")
    let on_click : V = prop(group_606, "onClick")
    let class_name : V = prop(group_606, "className")
    let variant : V = default_value(prop(group_606, "variant"), () => {
      v("outline")
    })
    let size : V = default_value(prop(group_606, "size"), () => v("sm"))
    let children : V = prop(group_606, "children")
    let props : V = without(group_606, [
      "suggestion", "onClick", "className", "variant", "size", "children",
    ])
    let handle_click : V = v(fn() -> V {
      optional_invoke(on_click, [suggestion]) |> ignore
      undef()
    })
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_2"), "Button"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
              v("cursor-pointer rounded-full px-4"),
              class_name,
            ]),
          ),
          ("onClick", handle_click),
          ("size", size),
          ("type", v("button")),
          ("variant", variant),
        ]),
        props,
        obj([("children", fallback(children, () => suggestion))]),
      ]),
    ])
  })
  obj([("Suggestion", suggestion.val), ("Suggestions", suggestions.val)])
}
