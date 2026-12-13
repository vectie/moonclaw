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
fn dropdown_menu(arg_0 : V) -> V {
  let group_251 : V = arg_0
  let props : V = without(group_251, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Root"),
    merge([obj([("data-slot", v("dropdown-menu"))]), props, obj([])]),
  ])
}

///|
fn dropdown_menu_portal(arg_0 : V) -> V {
  let group_401 : V = arg_0
  let props : V = without(group_401, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Portal"),
    merge([obj([("data-slot", v("dropdown-menu-portal"))]), props, obj([])]),
  ])
}

///|
fn dropdown_menu_trigger(arg_0 : V) -> V {
  let group_561 : V = arg_0
  let props : V = without(group_561, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Trigger"),
    merge([obj([("data-slot", v("dropdown-menu-trigger"))]), props, obj([])]),
  ])
}

///|
fn dropdown_menu_content(arg_0 : V) -> V {
  let group_751 : V = arg_0
  let class_name : V = prop(group_751, "className")
  let side_offset : V = default_value(prop(group_751, "sideOffset"), () => v(4))
  let props : V = without(group_751, ["className", "sideOffset"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Portal"),
    obj([
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "Content"),
          merge([
            obj([
              ("data-slot", v("dropdown-menu-content")),
              ("sideOffset", side_offset),
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                  v(
                    "bg-popover text-popover-foreground data-[state=open]:animate-in data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=open]:fade-in-0 data-[state=closed]:zoom-out-95 data-[state=open]:zoom-in-95 data-[side=bottom]:slide-in-from-top-2 data-[side=left]:slide-in-from-right-2 data-[side=right]:slide-in-from-left-2 data-[side=top]:slide-in-from-bottom-2 z-50 max-h-(--radix-dropdown-menu-content-available-height) min-w-[8rem] origin-(--radix-dropdown-menu-content-transform-origin) overflow-x-hidden overflow-y-auto rounded-md border p-1 shadow-md",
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
fn dropdown_menu_group(arg_0 : V) -> V {
  let group_1679 : V = arg_0
  let props : V = without(group_1679, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Group"),
    merge([obj([("data-slot", v("dropdown-menu-group"))]), props, obj([])]),
  ])
}

///|
fn dropdown_menu_item(arg_0 : V) -> V {
  let group_1834 : V = arg_0
  let class_name : V = prop(group_1834, "className")
  let inset : V = prop(group_1834, "inset")
  let variant : V = default_value(prop(group_1834, "variant"), () => {
    v("default")
  })
  let props : V = without(group_1834, ["className", "inset", "variant"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Item"),
    merge([
      obj([
        ("data-slot", v("dropdown-menu-item")),
        ("data-inset", inset),
        ("data-variant", variant),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v(
              "focus:bg-accent focus:text-accent-foreground data-[variant=destructive]:text-destructive data-[variant=destructive]:focus:bg-destructive/10 dark:data-[variant=destructive]:focus:bg-destructive/20 data-[variant=destructive]:focus:text-destructive data-[variant=destructive]:*:[svg]:!text-destructive [&_svg:not([class*='text-'])]:text-muted-foreground relative flex cursor-default items-center gap-2 rounded-sm px-2 py-1.5 text-sm outline-hidden select-none data-[disabled]:pointer-events-none data-[disabled]:opacity-50 data-[inset]:pl-8 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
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
fn dropdown_menu_checkbox_item(arg_0 : V) -> V {
  let group_2805 : V = arg_0
  let class_name : V = prop(group_2805, "className")
  let children : V = prop(group_2805, "children")
  let checked_value : V = prop(group_2805, "checked")
  let props : V = without(group_2805, ["className", "children", "checked"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_1"), "CheckboxItem"),
    merge([
      obj([
        ("data-slot", v("dropdown-menu-checkbox-item")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v(
              "focus:bg-accent focus:text-accent-foreground relative flex cursor-default items-center gap-2 rounded-sm py-1.5 pr-2 pl-8 text-sm outline-hidden select-none data-[disabled]:pointer-events-none data-[disabled]:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
            ),
            class_name,
          ]),
        ),
        ("checked", checked_value),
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
                    "pointer-events-none absolute left-2 flex size-3.5 items-center justify-center",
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
            children,
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn dropdown_menu_radio_group(arg_0 : V) -> V {
  let group_3737 : V = arg_0
  let props : V = without(group_3737, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "RadioGroup"),
    merge([obj([("data-slot", v("dropdown-menu-radio-group"))]), props, obj([])]),
  ])
}

///|
fn dropdown_menu_radio_item(arg_0 : V) -> V {
  let group_3936 : V = arg_0
  let class_name : V = prop(group_3936, "className")
  let children : V = prop(group_3936, "children")
  let props : V = without(group_3936, ["className", "children"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_1"), "RadioItem"),
    merge([
      obj([
        ("data-slot", v("dropdown-menu-radio-item")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v(
              "focus:bg-accent focus:text-accent-foreground relative flex cursor-default items-center gap-2 rounded-sm py-1.5 pr-2 pl-8 text-sm outline-hidden select-none data-[disabled]:pointer-events-none data-[disabled]:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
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
                    "pointer-events-none absolute left-2 flex size-3.5 items-center justify-center",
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
                              "CircleIcon",
                            ),
                            obj([("className", v("size-2 fill-current"))]),
                          ],
                        ),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
            children,
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn dropdown_menu_label(arg_0 : V) -> V {
  let group_4845 : V = arg_0
  let class_name : V = prop(group_4845, "className")
  let inset : V = prop(group_4845, "inset")
  let props : V = without(group_4845, ["className", "inset"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Label"),
    merge([
      obj([
        ("data-slot", v("dropdown-menu-label")),
        ("data-inset", inset),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("px-2 py-1.5 text-sm font-medium data-[inset]:pl-8"),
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
fn dropdown_menu_separator(arg_0 : V) -> V {
  let group_5191 : V = arg_0
  let class_name : V = prop(group_5191, "className")
  let props : V = without(group_5191, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Separator"),
    merge([
      obj([
        ("data-slot", v("dropdown-menu-separator")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("bg-border -mx-1 my-1 h-px"),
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
fn dropdown_menu_shortcut(arg_0 : V) -> V {
  let group_5460 : V = arg_0
  let class_name : V = prop(group_5460, "className")
  let props : V = without(group_5460, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("span"),
    merge([
      obj([
        ("data-slot", v("dropdown-menu-shortcut")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("text-muted-foreground ml-auto text-xs tracking-widest"),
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
fn dropdown_menu_sub(arg_0 : V) -> V {
  let group_5750 : V = arg_0
  let props : V = without(group_5750, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Sub"),
    merge([obj([("data-slot", v("dropdown-menu-sub"))]), props, obj([])]),
  ])
}

///|
fn dropdown_menu_sub_trigger(arg_0 : V) -> V {
  let group_5907 : V = arg_0
  let class_name : V = prop(group_5907, "className")
  let inset : V = prop(group_5907, "inset")
  let children : V = prop(group_5907, "children")
  let props : V = without(group_5907, ["className", "inset", "children"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_1"), "SubTrigger"),
    merge([
      obj([
        ("data-slot", v("dropdown-menu-sub-trigger")),
        ("data-inset", inset),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v(
              "focus:bg-accent focus:text-accent-foreground data-[state=open]:bg-accent data-[state=open]:text-accent-foreground [&_svg:not([class*='text-'])]:text-muted-foreground flex cursor-default items-center gap-2 rounded-sm px-2 py-1.5 text-sm outline-hidden select-none data-[inset]:pl-8 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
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
              prop(prop(api_bindings, "dependency_2"), "ChevronRightIcon"),
              obj([("className", v("ml-auto size-4"))]),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn dropdown_menu_sub_content(arg_0 : V) -> V {
  let group_6715 : V = arg_0
  let class_name : V = prop(group_6715, "className")
  let props : V = without(group_6715, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "SubContent"),
    merge([
      obj([
        ("data-slot", v("dropdown-menu-sub-content")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v(
              "bg-popover text-popover-foreground data-[state=open]:animate-in data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=open]:fade-in-0 data-[state=closed]:zoom-out-95 data-[state=open]:zoom-in-95 data-[side=bottom]:slide-in-from-top-2 data-[side=left]:slide-in-from-right-2 data-[side=right]:slide-in-from-left-2 data-[side=top]:slide-in-from-bottom-2 z-50 min-w-[8rem] origin-(--radix-dropdown-menu-content-transform-origin) overflow-hidden rounded-md border p-1 shadow-lg",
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
  obj([
    ("DropdownMenu", v(dropdown_menu)),
    ("DropdownMenuCheckboxItem", v(dropdown_menu_checkbox_item)),
    ("DropdownMenuContent", v(dropdown_menu_content)),
    ("DropdownMenuGroup", v(dropdown_menu_group)),
    ("DropdownMenuItem", v(dropdown_menu_item)),
    ("DropdownMenuLabel", v(dropdown_menu_label)),
    ("DropdownMenuPortal", v(dropdown_menu_portal)),
    ("DropdownMenuRadioGroup", v(dropdown_menu_radio_group)),
    ("DropdownMenuRadioItem", v(dropdown_menu_radio_item)),
    ("DropdownMenuSeparator", v(dropdown_menu_separator)),
    ("DropdownMenuShortcut", v(dropdown_menu_shortcut)),
    ("DropdownMenuSub", v(dropdown_menu_sub)),
    ("DropdownMenuSubContent", v(dropdown_menu_sub_content)),
    ("DropdownMenuSubTrigger", v(dropdown_menu_sub_trigger)),
    ("DropdownMenuTrigger", v(dropdown_menu_trigger)),
  ])
}
