///|
using @host {
  type V,
  v,
  prop,
  invoke,
  same,
  obj,
  without,
  merge,
  sequence,
  then_value,
  default_value,
}

///|
let api_bindings : V = obj([])

///|
fn scroll_area(arg_0 : V) -> V {
  let group_173 : V = arg_0
  let class_name : V = prop(group_173, "className")
  let children : V = prop(group_173, "children")
  let props : V = without(group_173, ["className", "children"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_1"), "Root"),
    merge([
      obj([
        ("data-slot", v("scroll-area")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
            v("relative"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_1"), "Viewport"),
              obj([
                ("data-slot", v("scroll-area-viewport")),
                (
                  "className",
                  v(
                    "focus-visible:ring-ring/50 size-full rounded-[inherit] transition-[color,box-shadow] outline-none focus-visible:ring-[3px] focus-visible:outline-1",
                  ),
                ),
                ("children", children),
              ]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v(scroll_bar),
              obj([]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_1"), "Corner"),
              obj([]),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn scroll_bar(arg_0 : V) -> V {
  let group_886 : V = arg_0
  let class_name : V = prop(group_886, "className")
  let orientation : V = default_value(prop(group_886, "orientation"), () => {
    v("vertical")
  })
  let props : V = without(group_886, ["className", "orientation"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "ScrollAreaScrollbar"),
    merge([
      obj([
        ("data-slot", v("scroll-area-scrollbar")),
        ("orientation", orientation),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
            v("flex touch-none p-px transition-colors select-none"),
            then_value(v(same(orientation, v("vertical"))), () => {
              v("h-full w-2.5 border-l border-l-transparent")
            }),
            then_value(v(same(orientation, v("horizontal"))), () => {
              v("h-2.5 flex-col border-t border-t-transparent")
            }),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_1"), "ScrollAreaThumb"),
            obj([
              ("data-slot", v("scroll-area-thumb")),
              ("className", v("bg-border relative flex-1 rounded-full")),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("ScrollArea", v(scroll_area)), ("ScrollBar", v(scroll_bar))])
}
