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
  truthy,
  string,
  same,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  optional_method,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let task_id : Ref[V] = Ref(undef())

///|
let cwd : Ref[V] = Ref(undef())

///|
fn update_body_dark_class() -> V {
  let theme_kind : V = prop(
    prop(prop(global_value("document"), "body"), "dataset"),
    "vscodeThemeKind",
  )
  let is_dark : V = fallback(v(same(theme_kind, v("vscode-dark"))), () => {
    v(same(theme_kind, v("vscode-high-contrast")))
  })
  if truthy(is_dark) {
    call(prop(prop(global_value("document"), "body"), "classList"), "add", [
      v("dark"),
    ])
    |> ignore
  } else {
    call(prop(prop(global_value("document"), "body"), "classList"), "remove", [
      v("dark"),
    ])
    |> ignore
  }
  undef()
}

///|
let body_observer : Ref[V] = Ref(undef())

///|
let initial_entries : Ref[V] = Ref(undef())

///|
let container : Ref[V] = Ref(undef())

///|
let moonclaw_ready_promise : Ref[V] = Ref(undef())

///|
fn loading_fallback() -> V {
  let group_1781 : V = invoke(
    prop(prop(api_bindings, "dependency_6"), "useState"),
    [v(false)],
  )
  let show_loading : V = opt(group_1781, "0")
  let set_show_loading : V = opt(group_1781, "1")
  invoke(prop(prop(api_bindings, "dependency_6"), "useEffect"), [
    v(fn() -> V {
      let timer : V = invoke(global_value("setTimeout"), [
        v(fn() -> V { return invoke(set_show_loading, [v(true)]) }),
        v(200),
      ])
      return v(fn() -> V {
        return invoke(global_value("clearTimeout"), [timer])
      })
    }),
    sequence([]),
  ])
  |> ignore
  if truthy(v(!truthy(show_loading))) {
    return absent
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    v("div"),
    obj([
      ("className", v("bg-background flex h-screen w-screen")),
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            v("div"),
            obj([
              (
                "className",
                v(
                  "border-sidebar-border bg-sidebar hidden w-64 flex-col gap-4 border-r p-4 md:flex",
                ),
              ),
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                    v("div"),
                    obj([
                      ("className", v("flex items-center gap-2")),
                      (
                        "children",
                        sequence([
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "Skeleton",
                              ),
                              obj([("className", v("h-8 w-8 rounded-md"))]),
                            ],
                          ),
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "Skeleton",
                              ),
                              obj([("className", v("h-5 flex-1"))]),
                            ],
                          ),
                        ]),
                      ),
                    ]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_2"), "Skeleton"),
                    obj([("className", v("h-10 w-full rounded-md"))]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                    v("div"),
                    obj([
                      ("className", v("flex-1 space-y-2")),
                      (
                        "children",
                        sequence([
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "Skeleton",
                              ),
                              obj([("className", v("h-9 w-full rounded-md"))]),
                            ],
                          ),
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "Skeleton",
                              ),
                              obj([("className", v("h-9 w-full rounded-md"))]),
                            ],
                          ),
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "Skeleton",
                              ),
                              obj([("className", v("h-9 w-3/4 rounded-md"))]),
                            ],
                          ),
                        ]),
                      ),
                    ]),
                  ]),
                ]),
              ),
            ]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            v("div"),
            obj([
              ("className", v("flex flex-1 flex-col")),
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    v("div"),
                    obj([
                      ("className", v("border-b p-3 md:hidden")),
                      (
                        "children",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsxs"),
                          [
                            v("div"),
                            obj([
                              ("className", v("flex items-center gap-3")),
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
                                        prop(api_bindings, "dependency_2"),
                                        "Skeleton",
                                      ),
                                      obj([("className", v("h-6 w-6"))]),
                                    ],
                                  ),
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsx",
                                    ),
                                    [
                                      prop(
                                        prop(api_bindings, "dependency_2"),
                                        "Skeleton",
                                      ),
                                      obj([("className", v("h-6 w-32"))]),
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
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                    v("div"),
                    obj([
                      ("className", v("relative flex min-h-0 flex-1 flex-col")),
                      (
                        "children",
                        sequence([
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [v("div"), obj([("className", v("flex-1"))])],
                          ),
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              v("div"),
                              obj([
                                ("className", v("p-4")),
                                (
                                  "children",
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsx",
                                    ),
                                    [
                                      v("div"),
                                      obj([
                                        (
                                          "className",
                                          v("m-auto w-full max-w-4xl"),
                                        ),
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
                                                  api_bindings, "dependency_2",
                                                ),
                                                "Skeleton",
                                              ),
                                              obj([
                                                (
                                                  "className",
                                                  v("h-24 w-full rounded-xl"),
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
                            ],
                          ),
                        ]),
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
fn app() -> V {
  let url : V = invoke(prop(prop(api_bindings, "dependency_6"), "use"), [
    moonclaw_ready_promise.val,
  ])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_8"), "Provider"),
    obj([
      (
        "store",
        invoke(prop(prop(api_bindings, "dependency_1"), "makeStore"), [
          obj([
            (
              "home",
              merge([
                obj([]),
                prop(prop(api_bindings, "dependency_3"), "initialState"),
                obj([("cwd", cwd.val)]),
              ]),
            ),
            ("url", obj([("url", url)])),
          ]),
        ]),
      ),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_9"), "MemoryRouter"),
          obj([
            ("initialEntries", initial_entries.val),
            ("initialIndex", v(0)),
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_9"), "Routes"),
                obj([
                  (
                    "children",
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                      prop(prop(api_bindings, "dependency_9"), "Route"),
                      obj([
                        (
                          "element",
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_11"),
                                "default",
                              ),
                              obj([]),
                            ],
                          ),
                        ),
                        (
                          "children",
                          sequence([
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                prop(
                                  prop(api_bindings, "dependency_9"),
                                  "Route",
                                ),
                                obj([
                                  ("index", v(true)),
                                  (
                                    "element",
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_0"),
                                        "jsx",
                                      ),
                                      [
                                        prop(
                                          prop(api_bindings, "dependency_4"),
                                          "default",
                                        ),
                                        obj([]),
                                      ],
                                    ),
                                  ),
                                ]),
                              ],
                            ),
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                prop(
                                  prop(api_bindings, "dependency_9"),
                                  "Route",
                                ),
                                obj([
                                  ("path", v("/tasks/:taskId")),
                                  (
                                    "element",
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_0"),
                                        "jsx",
                                      ),
                                      [
                                        prop(
                                          prop(api_bindings, "dependency_5"),
                                          "default",
                                        ),
                                        obj([]),
                                      ],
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
            ),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
let root : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_12"), "install"), []) |> ignore
  task_id.val = invoke(prop(prop(api_bindings, "dependency_13"), "rootData"), [
    v("task-id"),
  ])
  cwd.val = invoke(prop(prop(api_bindings, "dependency_13"), "rootData"), [
    v("cwd"),
  ])
  update_body_dark_class() |> ignore
  body_observer.val = make(global_value("MutationObserver"), [
    v(fn(mutations : V) -> V {
      for mutation in entries(mutations) {
        if truthy(
            then_value(
              then_value(v(same(prop(mutation, "type"), v("attributes"))), () => {
                v(
                  same(
                    prop(mutation, "attributeName"),
                    v("data-vscode-theme-kind"),
                  ),
                )
              }),
              () => {
                call(
                  prop(@host.global_value("HTMLBodyElement"), "prototype"),
                  "isPrototypeOf",
                  [prop(mutation, "target")],
                )
              },
            ),
          ) {
          update_body_dark_class() |> ignore
        }
      }
      undef()
    }),
  ])
  call(body_observer.val, "observe", [
    prop(global_value("document"), "body"),
    obj([
      ("attributes", v(true)),
      ("attributeFilter", sequence([v("data-vscode-theme-kind")])),
    ]),
  ])
  |> ignore
  initial_entries.val = if truthy(
      v(
        same(
          task_id.val,
          {
            v(0) |> ignore
            undef()
          },
        ),
      ),
    ) {
    sequence([v("/")])
  } else {
    sequence([v("/tasks/" + string(task_id.val))])
  }
  optional_method(
    call(global_value("document"), "getElementById", [v("_defaultStyles")]),
    "remove",
    [],
  )
  |> ignore
  container.val = call(global_value("document"), "getElementById", [v("root")])
  moonclaw_ready_promise.val = invoke(
    v(fn() -> V {
      promise(() => {
        return wait(() => {
          call(prop(global_value("window"), "vscodeApi"), "getUrl", [])
        })
      })
    }),
    [],
  )
  root.val = invoke(prop(prop(api_bindings, "dependency_7"), "createRoot"), [
    container.val,
  ])
  call(root.val, "render", [
    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_6"), "StrictMode"),
      obj([
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_6"), "Suspense"),
            obj([
              (
                "fallback",
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  v(loading_fallback),
                  obj([]),
                ]),
              ),
              (
                "children",
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  v(app),
                  obj([]),
                ]),
              ),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
  |> ignore
  obj([])
}
