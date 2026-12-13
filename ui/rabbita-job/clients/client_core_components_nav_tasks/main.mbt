///|
using @host {
  type V,
  v,
  prop,
  undef,
  call,
  invoke,
  truthy,
  string,
  same,
  obj,
  merge,
  sequence,
  coalesce,
}

///|
let api_bindings : V = obj([])

///|
fn get_task_icon(status : V) -> V {
  let variant_code = status
  if same(variant_code, v("generating")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_1"), "Loader2"),
      obj([("className", v("ml-auto h-4 w-4 animate-spin"))]),
    ])
  } else if same(variant_code, v("idle")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_1"), "CheckCircle2"),
      obj([("className", v("ml-auto h-4 w-4 text-green-600"))]),
    ])
  }
  undef()
}

///|
fn nav_tasks(props : V) -> V {
  let group_746 : V = props
  let active_task_id : V = prop(group_746, "activeTaskId")
  let tasks : V = prop(group_746, "tasks")
  let group_787 : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "useSidebar"),
    [],
  )
  let is_mobile : V = prop(group_787, "isMobile")
  let set_open_mobile : V = prop(group_787, "setOpenMobile")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_4"), "Collapsible"),
    obj([
      ("defaultOpen", v(true)),
      ("className", v("group/collapsible")),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
          prop(prop(api_bindings, "dependency_5"), "SidebarGroup"),
          obj([
            ("className", v("group-data-[collapsible=icon]:hidden")),
            (
              "children",
              sequence([
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_5"), "SidebarGroupLabel"),
                  obj([
                    ("className", v("text-base font-normal opacity-60")),
                    ("asChild", v(true)),
                    (
                      "children",
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                        prop(
                          prop(api_bindings, "dependency_4"),
                          "CollapsibleTrigger",
                        ),
                        obj([
                          ("className", v("cursor-pointer")),
                          (
                            "children",
                            sequence([
                              v("Tasks"),
                              invoke(
                                prop(prop(api_bindings, "dependency_0"), "jsx"),
                                [
                                  prop(
                                    prop(api_bindings, "dependency_1"),
                                    "ChevronRight",
                                  ),
                                  obj([
                                    (
                                      "className",
                                      v(
                                        "ml-auto transition-transform duration-200 group-data-[state=open]/collapsible:rotate-90",
                                      ),
                                    ),
                                  ]),
                                ],
                              ),
                            ]),
                          ),
                        ]),
                      ]),
                    ),
                  ]),
                ]),
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_4"), "CollapsibleContent"),
                  obj([
                    (
                      "children",
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(prop(api_bindings, "dependency_5"), "SidebarMenu"),
                        obj([
                          (
                            "children",
                            call(tasks, "map", [
                              v(fn(arg_0 : V) -> V {
                                let group_1523 : V = arg_0
                                let name : V = prop(group_1523, "name")
                                let id : V = prop(group_1523, "id")
                                let status : V = prop(group_1523, "status")
                                let title : V = coalesce(name, () => v("..."))
                                let path : V = v("/tasks/" + string(id))
                                let is_active : V = v(same(active_task_id, id))
                                return invoke(
                                  prop(
                                    prop(api_bindings, "dependency_0"),
                                    "jsx",
                                  ),
                                  [
                                    prop(
                                      prop(api_bindings, "dependency_5"),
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
                                              prop(api_bindings, "dependency_5"),
                                              "SidebarMenuButton",
                                            ),
                                            obj([
                                              ("className", v("text-base")),
                                              ("tooltip", title),
                                              ("asChild", v(true)),
                                              ("isActive", is_active),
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
                                                        api_bindings, "dependency_3",
                                                      ),
                                                      "Link",
                                                    ),
                                                    obj([
                                                      ("to", path),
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
                                                              v("div"),
                                                              obj([
                                                                (
                                                                  "className",
                                                                  v("truncate"),
                                                                ),
                                                                (
                                                                  "children",
                                                                  invoke(
                                                                    prop(
                                                                      prop(
                                                                        api_bindings,
                                                                        "dependency_0",
                                                                      ),
                                                                      "jsx",
                                                                    ),
                                                                    [
                                                                      prop(
                                                                        prop(
                                                                          api_bindings,
                                                                          "dependency_2",
                                                                        ),
                                                                        "default",
                                                                      ),
                                                                      obj([
                                                                        (
                                                                          "children",
                                                                          title,
                                                                        ),
                                                                      ]),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ]),
                                                            ],
                                                          ),
                                                          get_task_icon(status),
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
                                    id,
                                  ],
                                )
                              }),
                            ]),
                          ),
                        ]),
                      ]),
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

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("NavTasks", v(nav_tasks)), ("getTaskIcon", v(get_task_icon))])
}
