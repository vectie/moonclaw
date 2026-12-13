///|
using @host {
  type V,
  v,
  prop,
  invoke,
  obj,
  without,
  merge,
  sequence,
  default_value,
}

///|
let api_bindings : V = obj([])

///|
fn tooltip_provider(arg_0 : V) -> V {
  let group_171 : V = arg_0
  let delay_duration : V = default_value(prop(group_171, "delayDuration"), () => {
    v(0)
  })
  let props : V = without(group_171, ["delayDuration"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Provider"),
    merge([
      obj([
        ("data-slot", v("tooltip-provider")),
        ("delayDuration", delay_duration),
      ]),
      props,
      obj([]),
    ]),
  ])
}

///|
fn tooltip(arg_0 : V) -> V {
  let group_382 : V = arg_0
  let props : V = without(group_382, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v(tooltip_provider),
    obj([
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "Root"),
          merge([obj([("data-slot", v("tooltip"))]), props, obj([])]),
        ]),
      ),
    ]),
  ])
}

///|
fn tooltip_trigger(arg_0 : V) -> V {
  let group_569 : V = arg_0
  let props : V = without(group_569, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Trigger"),
    merge([obj([("data-slot", v("tooltip-trigger"))]), props, obj([])]),
  ])
}

///|
fn tooltip_content(arg_0 : V) -> V {
  let group_715 : V = arg_0
  let class_name : V = prop(group_715, "className")
  let side_offset : V = default_value(prop(group_715, "sideOffset"), () => v(0))
  let children : V = prop(group_715, "children")
  let props : V = without(group_715, ["className", "sideOffset", "children"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Portal"),
    obj([
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
          prop(prop(api_bindings, "dependency_1"), "Content"),
          merge([
            obj([
              ("data-slot", v("tooltip-content")),
              ("sideOffset", side_offset),
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
                  v(
                    "bg-foreground text-background animate-in fade-in-0 zoom-in-95 data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=closed]:zoom-out-95 data-[side=bottom]:slide-in-from-top-2 data-[side=left]:slide-in-from-right-2 data-[side=right]:slide-in-from-left-2 data-[side=top]:slide-in-from-bottom-2 z-50 w-fit origin-(--radix-tooltip-content-transform-origin) rounded-md px-3 py-1.5 text-xs text-balance",
                  ),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([
              (
                "children",
                sequence([
                  children,
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_1"), "Arrow"),
                    obj([
                      (
                        "className",
                        v(
                          "bg-foreground fill-foreground z-50 size-2.5 translate-y-[calc(-50%_-_2px)] rotate-45 rounded-[2px]",
                        ),
                      ),
                    ]),
                  ]),
                ]),
              ),
            ]),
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
    ("Tooltip", v(tooltip)),
    ("TooltipContent", v(tooltip_content)),
    ("TooltipProvider", v(tooltip_provider)),
    ("TooltipTrigger", v(tooltip_trigger)),
  ])
}
