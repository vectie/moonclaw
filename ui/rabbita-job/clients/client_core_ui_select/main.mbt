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
fn select_control(arg_0 : V) -> V {
  let group_234 : V = arg_0
  let props : V = without(group_234, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Root"),
    merge([obj([("data-slot", v("select"))]), props, obj([])]),
  ])
}

///|
fn select_group(arg_0 : V) -> V {
  let group_364 : V = arg_0
  let props : V = without(group_364, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Group"),
    merge([obj([("data-slot", v("select-group"))]), props, obj([])]),
  ])
}

///|
fn select_value(arg_0 : V) -> V {
  let group_501 : V = arg_0
  let props : V = without(group_501, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Value"),
    merge([obj([("data-slot", v("select-value"))]), props, obj([])]),
  ])
}

///|
fn select_trigger(arg_0 : V) -> V {
  let group_640 : V = arg_0
  let class_name : V = prop(group_640, "className")
  let size : V = default_value(prop(group_640, "size"), () => v("default"))
  let children : V = prop(group_640, "children")
  let props : V = without(group_640, ["className", "size", "children"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_1"), "Trigger"),
    merge([
      obj([
        ("data-slot", v("select-trigger")),
        ("data-size", size),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v(
              "border-input data-[placeholder]:text-muted-foreground [&_svg:not([class*='text-'])]:text-muted-foreground focus-visible:border-ring focus-visible:ring-ring/50 aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive dark:bg-input/30 dark:hover:bg-input/50 flex w-fit items-center justify-between gap-2 rounded-md border bg-transparent px-3 py-2 text-sm whitespace-nowrap shadow-xs transition-[color,box-shadow] outline-none focus-visible:ring-[3px] disabled:cursor-not-allowed disabled:opacity-50 data-[size=default]:h-9 data-[size=sm]:h-8 *:data-[slot=select-value]:line-clamp-1 *:data-[slot=select-value]:flex *:data-[slot=select-value]:items-center *:data-[slot=select-value]:gap-2 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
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
              prop(prop(api_bindings, "dependency_1"), "Icon"),
              obj([
                ("asChild", v(true)),
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_2"), "ChevronDownIcon"),
                    obj([("className", v("size-4 opacity-50"))]),
                  ]),
                ),
              ]),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn select_content(arg_0 : V) -> V {
  let group_1952 : V = arg_0
  let class_name : V = prop(group_1952, "className")
  let children : V = prop(group_1952, "children")
  let position : V = default_value(prop(group_1952, "position"), () => {
    v("popper")
  })
  let align : V = default_value(prop(group_1952, "align"), () => v("center"))
  let props : V = without(group_1952, [
    "className", "children", "position", "align",
  ])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Portal"),
    obj([
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
          prop(prop(api_bindings, "dependency_1"), "Content"),
          merge([
            obj([
              ("data-slot", v("select-content")),
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                  v(
                    "bg-popover text-popover-foreground data-[state=open]:animate-in data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=open]:fade-in-0 data-[state=closed]:zoom-out-95 data-[state=open]:zoom-in-95 data-[side=bottom]:slide-in-from-top-2 data-[side=left]:slide-in-from-right-2 data-[side=right]:slide-in-from-left-2 data-[side=top]:slide-in-from-bottom-2 relative z-50 max-h-(--radix-select-content-available-height) min-w-[8rem] origin-(--radix-select-content-transform-origin) overflow-x-hidden overflow-y-auto rounded-md border shadow-md",
                  ),
                  then_value(v(same(position, v("popper"))), () => {
                    v(
                      "data-[side=bottom]:translate-y-1 data-[side=left]:-translate-x-1 data-[side=right]:translate-x-1 data-[side=top]:-translate-y-1",
                    )
                  }),
                  class_name,
                ]),
              ),
              ("position", position),
              ("align", align),
            ]),
            props,
            obj([
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    v(select_scroll_up_button),
                    obj([]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_1"), "Viewport"),
                    obj([
                      (
                        "className",
                        invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                          v("p-1"),
                          then_value(v(same(position, v("popper"))), () => {
                            v(
                              "h-[var(--radix-select-trigger-height)] w-full min-w-[var(--radix-select-trigger-width)] scroll-my-1",
                            )
                          }),
                        ]),
                      ),
                      ("children", children),
                    ]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    v(select_scroll_down_button),
                    obj([]),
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
fn select_label(arg_0 : V) -> V {
  let group_3522 : V = arg_0
  let class_name : V = prop(group_3522, "className")
  let props : V = without(group_3522, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Label"),
    merge([
      obj([
        ("data-slot", v("select-label")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("text-muted-foreground px-2 py-1.5 text-xs"),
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
fn select_item(arg_0 : V) -> V {
  let group_3776 : V = arg_0
  let class_name : V = prop(group_3776, "className")
  let children : V = prop(group_3776, "children")
  let props : V = without(group_3776, ["className", "children"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_1"), "Item"),
    merge([
      obj([
        ("data-slot", v("select-item")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v(
              "focus:bg-accent focus:text-accent-foreground [&_svg:not([class*='text-'])]:text-muted-foreground relative flex w-full cursor-default items-center gap-2 rounded-sm py-1.5 pr-8 pl-2 text-sm outline-hidden select-none data-[disabled]:pointer-events-none data-[disabled]:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4 *:[span]:last:flex *:[span]:last:items-center *:[span]:last:gap-2",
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
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("span"),
              obj([
                (
                  "className",
                  v(
                    "absolute right-2 flex size-3.5 items-center justify-center",
                  ),
                ),
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_1"), "ItemIndicator"),
                    obj([
                      (
                        "children",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [
                            prop(
                              prop(api_bindings, "dependency_2"),
                              "CheckIcon",
                            ),
                            obj([("className", v("size-4"))]),
                          ],
                        ),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_1"), "ItemText"),
              obj([("children", children)]),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn select_separator(arg_0 : V) -> V {
  let group_4796 : V = arg_0
  let class_name : V = prop(group_4796, "className")
  let props : V = without(group_4796, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Separator"),
    merge([
      obj([
        ("data-slot", v("select-separator")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("bg-border pointer-events-none -mx-1 my-1 h-px"),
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
fn select_scroll_up_button(arg_0 : V) -> V {
  let group_5072 : V = arg_0
  let class_name : V = prop(group_5072, "className")
  let props : V = without(group_5072, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "ScrollUpButton"),
    merge([
      obj([
        ("data-slot", v("select-scroll-up-button")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("flex cursor-default items-center justify-center py-1"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_2"), "ChevronUpIcon"),
            obj([("className", v("size-4"))]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn select_scroll_down_button(arg_0 : V) -> V {
  let group_5470 : V = arg_0
  let class_name : V = prop(group_5470, "className")
  let props : V = without(group_5470, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "ScrollDownButton"),
    merge([
      obj([
        ("data-slot", v("select-scroll-down-button")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("flex cursor-default items-center justify-center py-1"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_2"), "ChevronDownIcon"),
            obj([("className", v("size-4"))]),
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
  obj([
    ("Select", v(select_control)),
    ("SelectContent", v(select_content)),
    ("SelectGroup", v(select_group)),
    ("SelectItem", v(select_item)),
    ("SelectLabel", v(select_label)),
    ("SelectScrollDownButton", v(select_scroll_down_button)),
    ("SelectScrollUpButton", v(select_scroll_up_button)),
    ("SelectSeparator", v(select_separator)),
    ("SelectTrigger", v(select_trigger)),
    ("SelectValue", v(select_value)),
  ])
}
