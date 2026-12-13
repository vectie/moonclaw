///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  put,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  without,
  merge,
  sequence,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_invoke,
  type_name,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_sidebar_cookie_name : Ref[V] = Ref(undef())

///|
let k_sidebar_cookie_max_age : Ref[V] = Ref(undef())

///|
let k_sidebar_width : Ref[V] = Ref(undef())

///|
let k_sidebar_width_mobile : Ref[V] = Ref(undef())

///|
let k_sidebar_width_icon : Ref[V] = Ref(undef())

///|
let sidebar_context : Ref[V] = Ref(undef())

///|
fn use_sidebar() -> V {
  let context : V = call(prop(api_bindings, "dependency_4"), "useContext", [
    sidebar_context.val,
  ])
  if truthy(v(!truthy(context))) {
    return throw_value(
      make(global_value("Error"), [
        v("useSidebar must be used within a SidebarProvider."),
      ]),
    )
  }
  return context
}

///|
fn sidebar_provider(arg_0 : V) -> V {
  let group_1117 : V = arg_0
  let default_open : V = default_value(prop(group_1117, "defaultOpen"), () => {
    v(true)
  })
  let open_prop : V = prop(group_1117, "open")
  let set_open_prop : V = prop(group_1117, "onOpenChange")
  let class_name : V = prop(group_1117, "className")
  let style : V = prop(group_1117, "style")
  let children : V = prop(group_1117, "children")
  let props : V = without(group_1117, [
    "defaultOpen", "open", "onOpenChange", "className", "style", "children",
  ])
  let is_mobile : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "useIsMobile"),
    [],
  )
  let group_1280 : V = call(prop(api_bindings, "dependency_4"), "useState", [
    v(false),
  ])
  let open_mobile : V = opt(group_1280, "0")
  let set_open_mobile : V = opt(group_1280, "1")
  let group_1341 : V = call(prop(api_bindings, "dependency_4"), "useState", [
    default_open,
  ])
  let _open : V = opt(group_1341, "0")
  let _set_open : V = opt(group_1341, "1")
  let open_value : V = coalesce(open_prop, () => _open)
  let set_open : V = call(prop(api_bindings, "dependency_4"), "useCallback", [
    v(fn(value : V) -> V {
      let open_state : V = if truthy(
          v(same(v(type_name(value)), v("function"))),
        ) {
        invoke(value, [open_value])
      } else {
        value
      }
      if truthy(set_open_prop) {
        invoke(set_open_prop, [open_state]) |> ignore
      } else {
        invoke(_set_open, [open_state]) |> ignore
      }
      put(
        global_value("document"),
        "cookie",
        v(
          string(k_sidebar_cookie_name.val) +
          "=" +
          string(open_state) +
          "; path=/; max-age=" +
          string(k_sidebar_cookie_max_age.val),
        ),
      )
      |> ignore
      undef()
    }),
    sequence([set_open_prop, open_value]),
  ])
  let toggle_sidebar : V = call(
    prop(api_bindings, "dependency_4"),
    "useCallback",
    [
      v(fn() -> V {
        return if truthy(is_mobile) {
          invoke(set_open_mobile, [
            v(fn(open2 : V) -> V { return v(!truthy(open2)) }),
          ])
        } else {
          invoke(set_open, [v(fn(open2 : V) -> V { return v(!truthy(open2)) })])
        }
      }),
      sequence([is_mobile, set_open, set_open_mobile]),
    ],
  )
  let state : V = if truthy(open_value) {
    v("expanded")
  } else {
    v("collapsed")
  }
  let context_value : V = call(prop(api_bindings, "dependency_4"), "useMemo", [
    v(fn() -> V {
      return obj([
        ("state", state),
        ("open", open_value),
        ("setOpen", set_open),
        ("isMobile", is_mobile),
        ("openMobile", open_mobile),
        ("setOpenMobile", set_open_mobile),
        ("toggleSidebar", toggle_sidebar),
      ])
    }),
    sequence([
      state, open_value, set_open, is_mobile, open_mobile, set_open_mobile, toggle_sidebar,
    ]),
  ])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(sidebar_context.val, "Provider"),
    obj([
      ("value", context_value),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_12"), "TooltipProvider"),
          obj([
            ("delayDuration", v(0)),
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                v("div"),
                merge([
                  obj([
                    ("data-slot", v("sidebar-wrapper")),
                    (
                      "style",
                      merge([
                        obj([
                          ("--sidebar-width", k_sidebar_width.val),
                          ("--sidebar-width-icon", k_sidebar_width_icon.val),
                        ]),
                        style,
                        obj([]),
                      ]),
                    ),
                    (
                      "className",
                      invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
                        v(
                          "group/sidebar-wrapper has-data-[variant=inset]:bg-sidebar flex min-h-svh w-full",
                        ),
                        class_name,
                      ]),
                    ),
                  ]),
                  props,
                  obj([("children", children)]),
                ]),
              ]),
            ),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn sidebar(arg_0 : V) -> V {
  let group_2859 : V = arg_0
  let side : V = default_value(prop(group_2859, "side"), () => v("left"))
  let variant : V = default_value(prop(group_2859, "variant"), () => {
    v("sidebar")
  })
  let collapsible : V = default_value(prop(group_2859, "collapsible"), () => {
    v("offcanvas")
  })
  let class_name : V = prop(group_2859, "className")
  let children : V = prop(group_2859, "children")
  let props : V = without(group_2859, [
    "side", "variant", "collapsible", "className", "children",
  ])
  let group_2979 : V = use_sidebar()
  let is_mobile : V = prop(group_2979, "isMobile")
  let state : V = prop(group_2979, "state")
  let open_mobile : V = prop(group_2979, "openMobile")
  let set_open_mobile : V = prop(group_2979, "setOpenMobile")
  if truthy(v(same(collapsible, v("none")))) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          ("data-slot", v("sidebar")),
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
              v(
                "bg-sidebar text-sidebar-foreground flex h-full w-(--sidebar-width) flex-col",
              ),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([("children", children)]),
      ]),
    ])
  }
  if truthy(is_mobile) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_10"), "Sheet"),
      merge([
        obj([("open", open_mobile), ("onOpenChange", set_open_mobile)]),
        props,
        obj([
          (
            "children",
            invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
              prop(prop(api_bindings, "dependency_10"), "SheetContent"),
              obj([
                ("data-sidebar", v("sidebar")),
                ("data-slot", v("sidebar")),
                ("data-mobile", v("true")),
                (
                  "className",
                  v(
                    "bg-sidebar text-sidebar-foreground w-(--sidebar-width) p-0 [&>button]:hidden",
                  ),
                ),
                (
                  "style",
                  obj([("--sidebar-width", k_sidebar_width_mobile.val)]),
                ),
                ("side", side),
                (
                  "children",
                  sequence([
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                      prop(prop(api_bindings, "dependency_10"), "SheetHeader"),
                      obj([
                        ("className", v("sr-only")),
                        (
                          "children",
                          sequence([
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                prop(
                                  prop(api_bindings, "dependency_10"),
                                  "SheetTitle",
                                ),
                                obj([("children", v("Sidebar"))]),
                              ],
                            ),
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                prop(
                                  prop(api_bindings, "dependency_10"),
                                  "SheetDescription",
                                ),
                                obj([
                                  (
                                    "children",
                                    v("Displays the mobile sidebar."),
                                  ),
                                ]),
                              ],
                            ),
                          ]),
                        ),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("div"),
                      obj([
                        ("className", v("flex h-full w-full flex-col")),
                        ("children", children),
                      ]),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ),
        ]),
      ]),
    ])
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    v("div"),
    obj([
      ("className", v("group peer text-sidebar-foreground hidden md:block")),
      ("data-state", state),
      (
        "data-collapsible",
        if truthy(v(same(state, v("collapsed")))) {
          collapsible
        } else {
          v("")
        },
      ),
      ("data-variant", variant),
      ("data-side", side),
      ("data-slot", v("sidebar")),
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("div"),
            obj([
              ("data-slot", v("sidebar-gap")),
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
                  v(
                    "relative w-(--sidebar-width) bg-transparent transition-[width] duration-200 ease-linear",
                  ),
                  v("group-data-[collapsible=offcanvas]:w-0"),
                  v("group-data-[side=right]:rotate-180"),
                  if truthy(
                      fallback(v(same(variant, v("floating"))), () => {
                        v(same(variant, v("inset")))
                      }),
                    ) {
                    v(
                      "group-data-[collapsible=icon]:w-[calc(var(--sidebar-width-icon)+(--spacing(4)))]",
                    )
                  } else {
                    v("group-data-[collapsible=icon]:w-(--sidebar-width-icon)")
                  },
                ]),
              ),
            ]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("div"),
            merge([
              obj([
                ("data-slot", v("sidebar-container")),
                (
                  "className",
                  invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
                    v(
                      "fixed inset-y-0 z-10 hidden h-svh w-(--sidebar-width) transition-[left,right,width] duration-200 ease-linear md:flex",
                    ),
                    if truthy(v(same(side, v("left")))) {
                      v(
                        "left-0 group-data-[collapsible=offcanvas]:left-[calc(var(--sidebar-width)*-1)]",
                      )
                    } else {
                      v(
                        "right-0 group-data-[collapsible=offcanvas]:right-[calc(var(--sidebar-width)*-1)]",
                      )
                    },
                    if truthy(
                        fallback(v(same(variant, v("floating"))), () => {
                          v(same(variant, v("inset")))
                        }),
                      ) {
                      v(
                        "p-2 group-data-[collapsible=icon]:w-[calc(var(--sidebar-width-icon)+(--spacing(4))+2px)]",
                      )
                    } else {
                      v(
                        "group-data-[collapsible=icon]:w-(--sidebar-width-icon) group-data-[side=left]:border-r group-data-[side=right]:border-l",
                      )
                    },
                    class_name,
                  ]),
                ),
              ]),
              props,
              obj([
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    v("div"),
                    obj([
                      ("data-sidebar", v("sidebar")),
                      ("data-slot", v("sidebar-inner")),
                      (
                        "className",
                        v(
                          "bg-sidebar group-data-[variant=floating]:border-sidebar-border flex h-full w-full flex-col group-data-[variant=floating]:rounded-lg group-data-[variant=floating]:border group-data-[variant=floating]:shadow-sm",
                        ),
                      ),
                      ("children", children),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn sidebar_trigger(arg_0 : V) -> V {
  let group_6526 : V = arg_0
  let class_name : V = prop(group_6526, "className")
  let on_click : V = prop(group_6526, "onClick")
  let props : V = without(group_6526, ["className", "onClick"])
  let group_6576 : V = use_sidebar()
  let toggle_sidebar : V = prop(group_6576, "toggleSidebar")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_7"), "Button"),
    merge([
      obj([
        ("data-sidebar", v("trigger")),
        ("data-slot", v("sidebar-trigger")),
        ("variant", v("ghost")),
        ("size", v("icon")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("size-6"),
            class_name,
          ]),
        ),
        (
          "onClick",
          v(fn(event : V) -> V {
            optional_invoke(on_click, [event]) |> ignore
            invoke(toggle_sidebar, []) |> ignore
            undef()
          }),
        ),
      ]),
      props,
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_3"), "PanelLeftIcon"),
              obj([]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("span"),
              obj([
                ("className", v("sr-only")),
                ("children", v("Toggle Sidebar")),
              ]),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn sidebar_rail(arg_0 : V) -> V {
  let group_7118 : V = arg_0
  let class_name : V = prop(group_7118, "className")
  let props : V = without(group_7118, ["className"])
  let group_7153 : V = use_sidebar()
  let toggle_sidebar : V = prop(group_7153, "toggleSidebar")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("button"),
    merge([
      obj([
        ("data-sidebar", v("rail")),
        ("data-slot", v("sidebar-rail")),
        ("aria-label", v("Toggle Sidebar")),
        ("tabIndex", v(-1.0)),
        ("onClick", toggle_sidebar),
        ("title", v("Toggle Sidebar")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v(
              "hover:after:bg-sidebar-border absolute inset-y-0 z-20 hidden w-4 -translate-x-1/2 transition-all ease-linear group-data-[side=left]:-right-4 group-data-[side=right]:left-0 after:absolute after:inset-y-0 after:left-1/2 after:w-0.5 sm:flex",
            ),
            v(
              "in-data-[side=left]:cursor-w-resize in-data-[side=right]:cursor-e-resize",
            ),
            v(
              "[[data-side=left][data-state=collapsed]_&]:cursor-e-resize [[data-side=right][data-state=collapsed]_&]:cursor-w-resize",
            ),
            v(
              "hover:group-data-[collapsible=offcanvas]:bg-sidebar group-data-[collapsible=offcanvas]:translate-x-0 group-data-[collapsible=offcanvas]:after:left-full",
            ),
            v("[[data-side=left][data-collapsible=offcanvas]_&]:-right-2"),
            v("[[data-side=right][data-collapsible=offcanvas]_&]:-left-2"),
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
fn sidebar_inset(arg_0 : V) -> V {
  let group_8283 : V = arg_0
  let class_name : V = prop(group_8283, "className")
  let props : V = without(group_8283, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("main"),
    merge([
      obj([
        ("data-slot", v("sidebar-inset")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("bg-background relative flex flex-1 flex-col"),
            v(
              "md:peer-data-[variant=inset]:m-2 md:peer-data-[variant=inset]:ml-0 md:peer-data-[variant=inset]:rounded-xl md:peer-data-[variant=inset]:shadow-sm md:peer-data-[variant=inset]:peer-data-[state=collapsed]:ml-2",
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
fn sidebar_input(arg_0 : V) -> V {
  let group_8766 : V = arg_0
  let class_name : V = prop(group_8766, "className")
  let props : V = without(group_8766, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_8"), "Input"),
    merge([
      obj([
        ("data-slot", v("sidebar-input")),
        ("data-sidebar", v("input")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("bg-background h-8 w-full shadow-none"),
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
fn sidebar_header(arg_0 : V) -> V {
  let group_9034 : V = arg_0
  let class_name : V = prop(group_9034, "className")
  let props : V = without(group_9034, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("sidebar-header")),
        ("data-sidebar", v("header")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("flex flex-col gap-2 p-2"),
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
fn sidebar_footer(arg_0 : V) -> V {
  let group_9287 : V = arg_0
  let class_name : V = prop(group_9287, "className")
  let props : V = without(group_9287, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("sidebar-footer")),
        ("data-sidebar", v("footer")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("flex flex-col gap-2 p-2"),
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
fn sidebar_separator(arg_0 : V) -> V {
  let group_9543 : V = arg_0
  let class_name : V = prop(group_9543, "className")
  let props : V = without(group_9543, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_9"), "Separator"),
    merge([
      obj([
        ("data-slot", v("sidebar-separator")),
        ("data-sidebar", v("separator")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("bg-sidebar-border mx-2 w-auto"),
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
fn sidebar_content(arg_0 : V) -> V {
  let group_9817 : V = arg_0
  let class_name : V = prop(group_9817, "className")
  let props : V = without(group_9817, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("sidebar-content")),
        ("data-sidebar", v("content")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v(
              "flex min-h-0 flex-1 flex-col gap-2 overflow-auto group-data-[collapsible=icon]:overflow-hidden",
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
fn sidebar_group(arg_0 : V) -> V {
  let group_10166 : V = arg_0
  let class_name : V = prop(group_10166, "className")
  let props : V = without(group_10166, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("sidebar-group")),
        ("data-sidebar", v("group")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("relative flex w-full min-w-0 flex-col p-2"),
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
fn sidebar_group_label(arg_0 : V) -> V {
  let group_10439 : V = arg_0
  let class_name : V = prop(group_10439, "className")
  let as_child : V = default_value(prop(group_10439, "asChild"), () => v(false))
  let props : V = without(group_10439, ["className", "asChild"])
  let comp : V = if truthy(as_child) {
    prop(prop(api_bindings, "dependency_1"), "Slot")
  } else {
    v("div")
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    comp,
    merge([
      obj([
        ("data-slot", v("sidebar-group-label")),
        ("data-sidebar", v("group-label")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v(
              "text-sidebar-foreground/70 ring-sidebar-ring flex h-8 shrink-0 items-center rounded-md px-2 text-xs font-medium outline-hidden transition-[margin,opacity] duration-200 ease-linear focus-visible:ring-2 [&>svg]:size-4 [&>svg]:shrink-0",
            ),
            v(
              "group-data-[collapsible=icon]:-mt-8 group-data-[collapsible=icon]:opacity-0",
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
fn sidebar_group_action(arg_0 : V) -> V {
  let group_11088 : V = arg_0
  let class_name : V = prop(group_11088, "className")
  let as_child : V = default_value(prop(group_11088, "asChild"), () => v(false))
  let props : V = without(group_11088, ["className", "asChild"])
  let comp : V = if truthy(as_child) {
    prop(prop(api_bindings, "dependency_1"), "Slot")
  } else {
    v("button")
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    comp,
    merge([
      obj([
        ("data-slot", v("sidebar-group-action")),
        ("data-sidebar", v("group-action")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v(
              "text-sidebar-foreground ring-sidebar-ring hover:bg-sidebar-accent hover:text-sidebar-accent-foreground absolute top-3.5 right-3 flex aspect-square w-5 items-center justify-center rounded-md p-0 outline-hidden transition-transform focus-visible:ring-2 [&>svg]:size-4 [&>svg]:shrink-0",
            ),
            v("after:absolute after:-inset-2 md:after:hidden"),
            v("group-data-[collapsible=icon]:hidden"),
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
fn sidebar_group_content(arg_0 : V) -> V {
  let group_11870 : V = arg_0
  let class_name : V = prop(group_11870, "className")
  let props : V = without(group_11870, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("sidebar-group-content")),
        ("data-sidebar", v("group-content")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("w-full text-sm"),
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
fn sidebar_menu(arg_0 : V) -> V {
  let group_12130 : V = arg_0
  let class_name : V = prop(group_12130, "className")
  let props : V = without(group_12130, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("ul"),
    merge([
      obj([
        ("data-slot", v("sidebar-menu")),
        ("data-sidebar", v("menu")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("flex w-full min-w-0 flex-col gap-1"),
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
fn sidebar_menu_item(arg_0 : V) -> V {
  let group_12391 : V = arg_0
  let class_name : V = prop(group_12391, "className")
  let props : V = without(group_12391, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("li"),
    merge([
      obj([
        ("data-slot", v("sidebar-menu-item")),
        ("data-sidebar", v("menu-item")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("group/menu-item relative"),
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
let sidebar_menu_button_variants : Ref[V] = Ref(undef())

///|
fn sidebar_menu_button(arg_0 : V) -> V {
  let group_14069 : V = arg_0
  let as_child : V = default_value(prop(group_14069, "asChild"), () => v(false))
  let is_active : V = default_value(prop(group_14069, "isActive"), () => {
    v(false)
  })
  let variant : V = default_value(prop(group_14069, "variant"), () => {
    v("default")
  })
  let size : V = default_value(prop(group_14069, "size"), () => v("default"))
  let mut tooltip : V = prop(group_14069, "tooltip")
  let class_name : V = prop(group_14069, "className")
  let props : V = without(group_14069, [
    "asChild", "isActive", "variant", "size", "tooltip", "className",
  ])
  let comp : V = if truthy(as_child) {
    prop(prop(api_bindings, "dependency_1"), "Slot")
  } else {
    v("button")
  }
  let group_14243 : V = use_sidebar()
  let is_mobile : V = prop(group_14243, "isMobile")
  let state : V = prop(group_14243, "state")
  let button : V = invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    comp,
    merge([
      obj([
        ("data-slot", v("sidebar-menu-button")),
        ("data-sidebar", v("menu-button")),
        ("data-size", size),
        ("data-active", is_active),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            invoke(sidebar_menu_button_variants.val, [
              obj([("variant", variant), ("size", size)]),
            ]),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([]),
    ]),
  ])
  if truthy(v(!truthy(tooltip))) {
    return button
  }
  if truthy(v(same(v(type_name(tooltip)), v("string")))) {
    ({
      tooltip = obj([("children", tooltip)])
      tooltip
    })
    |> ignore
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_12"), "Tooltip"),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_12"), "TooltipTrigger"),
            obj([("asChild", v(true)), ("children", button)]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_12"), "TooltipContent"),
            merge([
              obj([
                ("side", v("right")),
                ("align", v("center")),
                (
                  "hidden",
                  fallback(v(!same(state, v("collapsed"))), () => is_mobile),
                ),
              ]),
              tooltip,
              obj([]),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn sidebar_menu_action(arg_0 : V) -> V {
  let group_15056 : V = arg_0
  let class_name : V = prop(group_15056, "className")
  let as_child : V = default_value(prop(group_15056, "asChild"), () => v(false))
  let show_on_hover : V = default_value(prop(group_15056, "showOnHover"), () => {
    v(false)
  })
  let props : V = without(group_15056, ["className", "asChild", "showOnHover"])
  let comp : V = if truthy(as_child) {
    prop(prop(api_bindings, "dependency_1"), "Slot")
  } else {
    v("button")
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    comp,
    merge([
      obj([
        ("data-slot", v("sidebar-menu-action")),
        ("data-sidebar", v("menu-action")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v(
              "text-sidebar-foreground ring-sidebar-ring hover:bg-sidebar-accent hover:text-sidebar-accent-foreground peer-hover/menu-button:text-sidebar-accent-foreground absolute top-1.5 right-1 flex aspect-square w-5 items-center justify-center rounded-md p-0 outline-hidden transition-transform focus-visible:ring-2 [&>svg]:size-4 [&>svg]:shrink-0",
            ),
            v("after:absolute after:-inset-2 md:after:hidden"),
            v("peer-data-[size=sm]/menu-button:top-1"),
            v("peer-data-[size=default]/menu-button:top-1.5"),
            v("peer-data-[size=lg]/menu-button:top-2.5"),
            v("group-data-[collapsible=icon]:hidden"),
            then_value(show_on_hover, () => {
              v(
                "peer-data-[active=true]/menu-button:text-sidebar-accent-foreground group-focus-within/menu-item:opacity-100 group-hover/menu-item:opacity-100 data-[state=open]:opacity-100 md:opacity-0",
              )
            }),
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
fn sidebar_menu_badge(arg_0 : V) -> V {
  let group_16277 : V = arg_0
  let class_name : V = prop(group_16277, "className")
  let props : V = without(group_16277, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("sidebar-menu-badge")),
        ("data-sidebar", v("menu-badge")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v(
              "text-sidebar-foreground pointer-events-none absolute right-1 flex h-5 min-w-5 items-center justify-center rounded-md px-1 text-xs font-medium tabular-nums select-none",
            ),
            v(
              "peer-hover/menu-button:text-sidebar-accent-foreground peer-data-[active=true]/menu-button:text-sidebar-accent-foreground",
            ),
            v("peer-data-[size=sm]/menu-button:top-1"),
            v("peer-data-[size=default]/menu-button:top-1.5"),
            v("peer-data-[size=lg]/menu-button:top-2.5"),
            v("group-data-[collapsible=icon]:hidden"),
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
fn sidebar_menu_skeleton(arg_0 : V) -> V {
  let group_17051 : V = arg_0
  let class_name : V = prop(group_17051, "className")
  let show_icon : V = default_value(prop(group_17051, "showIcon"), () => {
    v(false)
  })
  let props : V = without(group_17051, ["className", "showIcon"])
  let width : V = call(prop(api_bindings, "dependency_4"), "useMemo", [
    v(fn() -> V {
      return v(
        string(
          combine(
            call(global_value("Math"), "floor", [
              v(number(call(global_value("Math"), "random", [])) * 40.0),
            ]),
            v(50),
          ),
        ) +
        "%",
      )
    }),
    sequence([]),
  ])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("sidebar-menu-skeleton")),
        ("data-sidebar", v("menu-skeleton")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("flex h-8 items-center gap-2 rounded-md px-2"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([
        (
          "children",
          sequence([
            then_value(show_icon, () => {
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_11"), "Skeleton"),
                obj([
                  ("className", v("size-4 rounded-md")),
                  ("data-sidebar", v("menu-skeleton-icon")),
                ]),
              ])
            }),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_11"), "Skeleton"),
              obj([
                ("className", v("h-4 max-w-(--skeleton-width) flex-1")),
                ("data-sidebar", v("menu-skeleton-text")),
                ("style", obj([("--skeleton-width", width)])),
              ]),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn sidebar_menu_sub(arg_0 : V) -> V {
  let group_17952 : V = arg_0
  let class_name : V = prop(group_17952, "className")
  let props : V = without(group_17952, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("ul"),
    merge([
      obj([
        ("data-slot", v("sidebar-menu-sub")),
        ("data-sidebar", v("menu-sub")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v(
              "border-sidebar-border mx-3.5 flex min-w-0 translate-x-px flex-col gap-1 border-l px-2.5 py-0.5",
            ),
            v("group-data-[collapsible=icon]:hidden"),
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
fn sidebar_menu_sub_item(arg_0 : V) -> V {
  let group_18356 : V = arg_0
  let class_name : V = prop(group_18356, "className")
  let props : V = without(group_18356, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("li"),
    merge([
      obj([
        ("data-slot", v("sidebar-menu-sub-item")),
        ("data-sidebar", v("menu-sub-item")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v("group/menu-sub-item relative"),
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
fn sidebar_menu_sub_button(arg_0 : V) -> V {
  let group_18638 : V = arg_0
  let as_child : V = default_value(prop(group_18638, "asChild"), () => v(false))
  let size : V = default_value(prop(group_18638, "size"), () => v("md"))
  let is_active : V = default_value(prop(group_18638, "isActive"), () => {
    v(false)
  })
  let class_name : V = prop(group_18638, "className")
  let props : V = without(group_18638, [
    "asChild", "size", "isActive", "className",
  ])
  let comp : V = if truthy(as_child) {
    prop(prop(api_bindings, "dependency_1"), "Slot")
  } else {
    v("a")
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    comp,
    merge([
      obj([
        ("data-slot", v("sidebar-menu-sub-button")),
        ("data-sidebar", v("menu-sub-button")),
        ("data-size", size),
        ("data-active", is_active),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_6"), "cn"), [
            v(
              "text-sidebar-foreground ring-sidebar-ring hover:bg-sidebar-accent hover:text-sidebar-accent-foreground active:bg-sidebar-accent active:text-sidebar-accent-foreground [&>svg]:text-sidebar-accent-foreground flex h-7 min-w-0 -translate-x-px items-center gap-2 overflow-hidden rounded-md px-2 outline-hidden focus-visible:ring-2 disabled:pointer-events-none disabled:opacity-50 aria-disabled:pointer-events-none aria-disabled:opacity-50 [&>span:last-child]:truncate [&>svg]:size-4 [&>svg]:shrink-0",
            ),
            v(
              "data-[active=true]:bg-sidebar-accent data-[active=true]:text-sidebar-accent-foreground",
            ),
            then_value(v(same(size, v("sm"))), () => v("text-xs")),
            then_value(v(same(size, v("md"))), () => v("text-sm")),
            v("group-data-[collapsible=icon]:hidden"),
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
  k_sidebar_cookie_name.val = v("sidebar_state")
  k_sidebar_cookie_max_age.val = v(60.0 * 60.0 * 24.0 * 7.0)
  k_sidebar_width.val = v("16rem")
  k_sidebar_width_mobile.val = v("18rem")
  k_sidebar_width_icon.val = v("3rem")
  sidebar_context.val = call(
    prop(api_bindings, "dependency_4"),
    "createContext",
    [absent],
  )
  sidebar_menu_button_variants.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "cva"),
    [
      v(
        "peer/menu-button flex w-full items-center gap-2 overflow-hidden rounded-md p-2 text-left text-sm outline-hidden ring-sidebar-ring transition-[width,height,padding] hover:bg-sidebar-accent hover:text-sidebar-accent-foreground focus-visible:ring-2 active:bg-sidebar-accent active:text-sidebar-accent-foreground disabled:pointer-events-none disabled:opacity-50 group-has-data-[sidebar=menu-action]/menu-item:pr-8 aria-disabled:pointer-events-none aria-disabled:opacity-50 data-[active=true]:bg-sidebar-accent data-[active=true]:font-medium data-[active=true]:text-sidebar-accent-foreground data-[state=open]:hover:bg-sidebar-accent data-[state=open]:hover:text-sidebar-accent-foreground group-data-[collapsible=icon]:size-8! group-data-[collapsible=icon]:p-2! [&>span:last-child]:truncate [&>svg]:size-4 [&>svg]:shrink-0",
      ),
      obj([
        (
          "variants",
          obj([
            (
              "variant",
              obj([
                (
                  "default",
                  v(
                    "hover:bg-sidebar-accent hover:text-sidebar-accent-foreground",
                  ),
                ),
                (
                  "outline",
                  v(
                    "bg-background shadow-[0_0_0_1px_hsl(var(--sidebar-border))] hover:bg-sidebar-accent hover:text-sidebar-accent-foreground hover:shadow-[0_0_0_1px_hsl(var(--sidebar-accent))]",
                  ),
                ),
              ]),
            ),
            (
              "size",
              obj([
                ("default", v("h-8 text-sm")),
                ("sm", v("h-7 text-xs")),
                ("lg", v("h-12 text-sm group-data-[collapsible=icon]:p-0!")),
              ]),
            ),
          ]),
        ),
        (
          "defaultVariants",
          obj([("variant", v("default")), ("size", v("default"))]),
        ),
      ]),
    ],
  )
  obj([
    ("Sidebar", v(sidebar)),
    ("SidebarContent", v(sidebar_content)),
    ("SidebarFooter", v(sidebar_footer)),
    ("SidebarGroup", v(sidebar_group)),
    ("SidebarGroupAction", v(sidebar_group_action)),
    ("SidebarGroupContent", v(sidebar_group_content)),
    ("SidebarGroupLabel", v(sidebar_group_label)),
    ("SidebarHeader", v(sidebar_header)),
    ("SidebarInput", v(sidebar_input)),
    ("SidebarInset", v(sidebar_inset)),
    ("SidebarMenu", v(sidebar_menu)),
    ("SidebarMenuAction", v(sidebar_menu_action)),
    ("SidebarMenuBadge", v(sidebar_menu_badge)),
    ("SidebarMenuButton", v(sidebar_menu_button)),
    ("SidebarMenuItem", v(sidebar_menu_item)),
    ("SidebarMenuSkeleton", v(sidebar_menu_skeleton)),
    ("SidebarMenuSub", v(sidebar_menu_sub)),
    ("SidebarMenuSubButton", v(sidebar_menu_sub_button)),
    ("SidebarMenuSubItem", v(sidebar_menu_sub_item)),
    ("SidebarProvider", v(sidebar_provider)),
    ("SidebarRail", v(sidebar_rail)),
    ("SidebarSeparator", v(sidebar_separator)),
    ("SidebarTrigger", v(sidebar_trigger)),
    ("useSidebar", v(use_sidebar)),
  ])
}
