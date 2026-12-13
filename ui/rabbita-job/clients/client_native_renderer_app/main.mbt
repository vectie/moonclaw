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
  truthy,
  obj,
  merge,
  sequence,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let moonclaw_ready_promise : Ref[V] = Ref(undef())

///|
fn app() -> V {
  let url : V = invoke(prop(prop(api_bindings, "dependency_5"), "use"), [
    moonclaw_ready_promise.val,
  ])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_7"), "Provider"),
    obj([
      (
        "store",
        invoke(prop(prop(api_bindings, "dependency_1"), "makeStore"), [
          obj([("url", obj([("url", url)]))]),
        ]),
      ),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_8"), "MemoryRouter"),
          obj([
            ("initialEntries", sequence([v("/")])),
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_8"), "Routes"),
                obj([
                  (
                    "children",
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                      prop(prop(api_bindings, "dependency_8"), "Route"),
                      obj([
                        (
                          "element",
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_10"),
                                "Layout",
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
                                  prop(api_bindings, "dependency_8"),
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
                                          prop(api_bindings, "dependency_3"),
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
                                  prop(api_bindings, "dependency_8"),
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
fn loading_fallback() -> V {
  let group_1302 : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "useState"),
    [v(false)],
  )
  let show_loading : V = opt(group_1302, "0")
  let set_show_loading : V = opt(group_1302, "1")
  invoke(prop(prop(api_bindings, "dependency_5"), "useEffect"), [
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
let container : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  moonclaw_ready_promise.val = invoke(
    v(fn() -> V {
      promise(() => {
        wait(() => {
          call(prop(global_value("window"), "electronAPI"), "moonclawReady", [])
        })
        |> ignore
        return wait(() => {
          call(prop(global_value("window"), "electronAPI"), "getUrl", [])
        })
      })
    }),
    [],
  )
  invoke(prop(prop(api_bindings, "dependency_11"), "install"), []) |> ignore
  container.val = call(global_value("document"), "getElementById", [v("root")])
  root.val = invoke(prop(prop(api_bindings, "dependency_6"), "createRoot"), [
    container.val,
  ])
  call(root.val, "render", [
    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_5"), "StrictMode"),
      obj([
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_5"), "Suspense"),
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
