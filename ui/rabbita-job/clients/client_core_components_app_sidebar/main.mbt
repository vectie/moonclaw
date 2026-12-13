///|
using @host {
  type V,
  v,
  prop,
  undef,
  invoke,
  truthy,
  same,
  obj,
  without,
  merge,
  sequence,
}

///|
let api_bindings : V = obj([])

///|
fn app_sidebar(props : V) -> V {
  let group_402 : V = props
  let active_task_id : V = prop(group_402, "activeTaskId")
  let tasks : V = prop(group_402, "tasks")
  let footer : V = prop(group_402, "footer")
  let sidebar_props : V = without(group_402, ["activeTaskId", "tasks", "footer"])
  let group_468 : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "useSidebar"),
    [],
  )
  let is_mobile : V = prop(group_468, "isMobile")
  let set_open_mobile : V = prop(group_468, "setOpenMobile")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_4"), "Sidebar"),
    merge([
      obj([("collapsible", v("icon"))]),
      sidebar_props,
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_4"), "SidebarHeader"),
              obj([]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
              prop(prop(api_bindings, "dependency_4"), "SidebarContent"),
              obj([
                (
                  "children",
                  sequence([
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      prop(prop(api_bindings, "dependency_4"), "SidebarGroup"),
                      obj([
                        (
                          "children",
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_4"),
                                "SidebarMenu",
                              ),
                              obj([
                                (
                                  "children",
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsx",
                                    ),
                                    [
                                      prop(
                                        prop(api_bindings, "dependency_4"),
                                        "SidebarMenuItem",
                                      ),
                                      obj([
                                        (
                                          "children",
                                          invoke(
                                            prop(
                                              prop(api_bindings, "dependency_0"),
                                              "jsx",
                                            ),
                                            [
                                              prop(
                                                prop(
                                                  api_bindings, "dependency_4",
                                                ),
                                                "SidebarMenuButton",
                                              ),
                                              obj([
                                                ("className", v("text-base")),
                                                ("tooltip", v("New Task")),
                                                (
                                                  "isActive",
                                                  v(
                                                    same(
                                                      active_task_id,
                                                      {
                                                        v(0) |> ignore
                                                        undef()
                                                      },
                                                    ),
                                                  ),
                                                ),
                                                (
                                                  "onClick",
                                                  v(fn() -> V {
                                                    if truthy(is_mobile) {
                                                      invoke(set_open_mobile, [
                                                        v(false),
                                                      ])
                                                      |> ignore
                                                    }
                                                    undef()
                                                  }),
                                                ),
                                                ("asChild", v(true)),
                                                (
                                                  "children",
                                                  invoke(
                                                    prop(
                                                      prop(
                                                        api_bindings, "dependency_0",
                                                      ),
                                                      "jsxs",
                                                    ),
                                                    [
                                                      prop(
                                                        prop(
                                                          api_bindings, "dependency_2",
                                                        ),
                                                        "Link",
                                                      ),
                                                      obj([
                                                        ("to", v("/")),
                                                        (
                                                          "children",
                                                          sequence([
                                                            invoke(
                                                              prop(
                                                                prop(
                                                                  api_bindings, "dependency_0",
                                                                ),
                                                                "jsx",
                                                              ),
                                                              [
                                                                prop(
                                                                  prop(
                                                                    api_bindings,
                                                                    "dependency_1",
                                                                  ),
                                                                  "SquareTerminal",
                                                                ),
                                                                obj([]),
                                                              ],
                                                            ),
                                                            invoke(
                                                              prop(
                                                                prop(
                                                                  api_bindings, "dependency_0",
                                                                ),
                                                                "jsx",
                                                              ),
                                                              [
                                                                v("span"),
                                                                obj([
                                                                  (
                                                                    "children",
                                                                    v(
                                                                      "New Task",
                                                                    ),
                                                                  ),
                                                                ]),
                                                              ],
                                                            ),
                                                          ]),
                                                        ),
                                                      ]),
                                                    ],
                                                  ),
                                                ),
                                              ]),
                                            ],
                                          ),
                                        ),
                                      ]),
                                      v("New Task"),
                                    ],
                                  ),
                                ),
                              ]),
                            ],
                          ),
                        ),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      prop(prop(api_bindings, "dependency_3"), "NavTasks"),
                      obj([("activeTaskId", active_task_id), ("tasks", tasks)]),
                    ]),
                  ]),
                ),
              ]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_4"), "SidebarFooter"),
              obj([("children", footer)]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_4"), "SidebarRail"),
              obj([]),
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
  obj([("AppSidebar", v(app_sidebar))])
}
