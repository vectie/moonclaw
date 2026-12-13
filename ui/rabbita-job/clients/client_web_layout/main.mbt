///|
using @host {type V, v, prop, invoke, obj, merge, sequence}

///|
let api_bindings : V = obj([])

///|
fn sidebar(arg_0 : V) -> V {
  let group_522 : V = arg_0
  let class_name : V = prop(group_522, "className")
  let active_task_id : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "useAppSelector"),
    [prop(prop(api_bindings, "dependency_5"), "selectActiveTaskId")],
  )
  let tasks : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "useAppSelector"),
    [prop(prop(api_bindings, "dependency_5"), "selectTasks")],
  )
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_2"), "AppSidebar"),
    obj([
      ("className", class_name),
      ("activeTaskId", active_task_id),
      ("tasks", tasks),
    ]),
  ])
}

///|
fn layout() -> V {
  invoke(prop(prop(api_bindings, "dependency_4"), "useEventsQuery"), [])
  |> ignore
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_3"), "SidebarProvider"),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v(sidebar),
            obj([("className", v("overflow-x-hidden"))]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            prop(prop(api_bindings, "dependency_3"), "SidebarInset"),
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
                                        prop(api_bindings, "dependency_3"),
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
                            prop(prop(api_bindings, "dependency_6"), "Outlet"),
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
