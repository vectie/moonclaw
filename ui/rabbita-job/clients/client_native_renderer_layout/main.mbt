///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  obj,
  merge,
  sequence,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
fn sidebar(arg_0 : V) -> V {
  let group_733 : V = arg_0
  let class_name : V = prop(group_733, "className")
  let active_task_id : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "useAppSelector"),
    [prop(prop(api_bindings, "dependency_7"), "selectActiveTaskId")],
  )
  let tasks : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "useAppSelector"),
    [prop(prop(api_bindings, "dependency_7"), "selectTasks")],
  )
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_2"), "AppSidebar"),
    obj([
      ("className", class_name),
      ("activeTaskId", active_task_id),
      ("tasks", tasks),
      (
        "footer",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
          prop(prop(api_bindings, "dependency_5"), "Tooltip"),
          obj([
            (
              "children",
              sequence([
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_5"), "TooltipTrigger"),
                  obj([
                    ("asChild", v(true)),
                    (
                      "children",
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(prop(api_bindings, "dependency_3"), "Button"),
                        obj([
                          (
                            "onClick",
                            v(fn() -> V {
                              promise(() => {
                                wait(() => {
                                  call(
                                    prop(global_value("window"), "electronAPI"),
                                    "reloadApp",
                                    [],
                                  )
                                })
                                |> ignore
                                undef()
                              })
                            }),
                          ),
                          ("variant", v("ghost")),
                          ("className", v("cursor-pointer")),
                          ("size", v("icon")),
                          ("title", v("Reload")),
                          (
                            "children",
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                prop(
                                  prop(api_bindings, "dependency_8"),
                                  "RotateCw",
                                ),
                                obj([("className", v("h-4 w-4"))]),
                              ],
                            ),
                          ),
                        ]),
                      ]),
                    ),
                  ]),
                ]),
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_5"), "TooltipContent"),
                  obj([
                    (
                      "children",
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        v("p"),
                        obj([("children", v("Restart MoonClaw"))]),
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
fn layout() -> V {
  invoke(prop(prop(api_bindings, "dependency_6"), "useEventsQuery"), [])
  |> ignore
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_4"), "SidebarProvider"),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v(sidebar),
            obj([("className", v("overflow-x-hidden"))]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            prop(prop(api_bindings, "dependency_4"), "SidebarInset"),
            obj([
              ("className", v("flex h-dvh flex-col overflow-x-hidden")),
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    v("header"),
                    obj([
                      (
                        "className",
                        v(
                          "bg-background/95 supports-backdrop-filter:bg-background/60 sticky top-0 z-10 flex items-center border-b backdrop-blur md:hidden",
                        ),
                      ),
                      (
                        "children",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsxs"),
                          [
                            v("div"),
                            obj([
                              (
                                "className",
                                v("flex w-full items-center gap-3 px-4 py-3"),
                              ),
                              (
                                "children",
                                sequence([
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsx",
                                    ),
                                    [
                                      prop(
                                        prop(api_bindings, "dependency_4"),
                                        "SidebarTrigger",
                                      ),
                                      obj([("className", v("scale-150"))]),
                                    ],
                                  ),
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsx",
                                    ),
                                    [
                                      v("h1"),
                                      obj([
                                        (
                                          "className",
                                          v(
                                            "text-xl font-semibold tracking-tight",
                                          ),
                                        ),
                                        ("children", v("MoonBit Agent")),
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
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    v("div"),
                    obj([
                      ("className", v("flex min-h-0 flex-1 flex-col")),
                      (
                        "children",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [
                            prop(prop(api_bindings, "dependency_9"), "Outlet"),
                            obj([]),
                          ],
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
  obj([("Layout", v(layout))])
}
