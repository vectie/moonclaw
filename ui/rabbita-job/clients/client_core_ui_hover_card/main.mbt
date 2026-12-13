///|
using @host {type V, v, prop, invoke, obj, without, merge, default_value}

///|
let api_bindings : V = obj([])

///|
fn hover_card(arg_0 : V) -> V {
  let group_164 : V = arg_0
  let props : V = without(group_164, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Root"),
    merge([obj([("data-slot", v("hover-card"))]), props, obj([])]),
  ])
}

///|
fn hover_card_trigger(arg_0 : V) -> V {
  let group_306 : V = arg_0
  let props : V = without(group_306, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Trigger"),
    merge([obj([("data-slot", v("hover-card-trigger"))]), props, obj([])]),
  ])
}

///|
fn hover_card_content(arg_0 : V) -> V {
  let group_459 : V = arg_0
  let class_name : V = prop(group_459, "className")
  let align : V = default_value(prop(group_459, "align"), () => v("center"))
  let side_offset : V = default_value(prop(group_459, "sideOffset"), () => v(4))
  let props : V = without(group_459, ["className", "align", "sideOffset"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Portal"),
    obj([
      ("data-slot", v("hover-card-portal")),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "Content"),
          merge([
            obj([
              ("data-slot", v("hover-card-content")),
              ("align", align),
              ("sideOffset", side_offset),
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
                  v(
                    "bg-popover text-popover-foreground data-[state=open]:animate-in data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=open]:fade-in-0 data-[state=closed]:zoom-out-95 data-[state=open]:zoom-in-95 data-[side=bottom]:slide-in-from-top-2 data-[side=left]:slide-in-from-right-2 data-[side=right]:slide-in-from-left-2 data-[side=top]:slide-in-from-bottom-2 z-50 w-64 origin-(--radix-hover-card-content-transform-origin) rounded-md border p-4 shadow-md outline-hidden",
                  ),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    ("HoverCard", v(hover_card)),
    ("HoverCardContent", v(hover_card_content)),
    ("HoverCardTrigger", v(hover_card_trigger)),
  ])
}
