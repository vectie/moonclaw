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
  lookup,
  truthy,
  string,
  same,
  obj,
  merge,
  sequence,
  then_value,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn w_d_selector(arg_0 : V) -> V {
  let group_1077 : V = arg_0
  let cwd : V = prop(group_1077, "cwd")
  let dispatch : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "useAppDispatch"),
    [],
  )
  let base_cwd : V = if truthy(cwd) {
    invoke(prop(prop(api_bindings, "dependency_13"), "base"), [cwd])
  } else {
    v(0) |> ignore
    undef()
  }
  let ral : V = invoke(prop(prop(api_bindings, "dependency_12"), "RAL"), [])
  return if truthy(v(same(prop(ral, "platform"), v("electron")))) {
    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_7"), "Tooltip"),
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_7"), "TooltipTrigger"),
              obj([
                ("asChild", v(true)),
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "PromptInputButton",
                    ),
                    obj([
                      ("className", v("cursor-pointer")),
                      (
                        "onClick",
                        v(fn() -> V {
                          promise(() => {
                            let result_value : V = wait(() => {
                              call(
                                prop(ral, "electronAPI"),
                                "selectDirectory",
                                [],
                              )
                            })
                            if truthy(
                                then_value(
                                  v(
                                    same(
                                      prop(result_value, "canceled"),
                                      v(false),
                                    ),
                                  ),
                                  () => {
                                    v(
                                      scalar(
                                        prop(result_value, "filePaths"),
                                        "length",
                                      ) >
                                      0.0,
                                    )
                                  },
                                ),
                              ) {
                              @host.checked(() => {
                                invoke(dispatch, [
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_10"),
                                      "setCwd",
                                    ),
                                    [
                                      lookup(
                                        prop(result_value, "filePaths"),
                                        v(0),
                                      ),
                                    ],
                                  ),
                                ])
                              })
                              |> ignore
                            }
                            undef()
                          })
                        }),
                      ),
                      (
                        "children",
                        sequence([
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(prop(api_bindings, "dependency_1"), "Folder"),
                              obj([("size", v(16))]),
                            ],
                          ),
                          then_value(base_cwd, () => {
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [v("span"), obj([("children", base_cwd)])],
                            )
                          }),
                          then_value(base_cwd, () => {
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                v("button"),
                                obj([
                                  ("className", v("hover:text-destructive")),
                                  (
                                    "onClick",
                                    v(fn(e : V) -> V {
                                      call(e, "stopPropagation", []) |> ignore
                                      invoke(dispatch, [
                                        invoke(
                                          prop(
                                            prop(api_bindings, "dependency_10"),
                                            "setCwd",
                                          ),
                                          [
                                            {
                                              v(0) |> ignore
                                              undef()
                                            },
                                          ],
                                        ),
                                      ])
                                      |> ignore
                                      undef()
                                    }),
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
                                          prop(api_bindings, "dependency_1"),
                                          "X",
                                        ),
                                        obj([]),
                                      ],
                                    ),
                                  ),
                                ]),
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
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_7"), "TooltipContent"),
              obj([
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    v("p"),
                    obj([("children", v("Choose a working directory"))]),
                  ]),
                ),
              ]),
            ]),
          ]),
        ),
      ]),
    ])
  } else {
    absent
  }
}

///|
fn home() -> V {
  let input : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "useAppSelector"),
    [prop(prop(api_bindings, "dependency_10"), "selectInput")],
  )
  let web_search_enabled : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "useAppSelector"),
    [prop(prop(api_bindings, "dependency_10"), "selectWebSearchEnabled")],
  )
  let cwd : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "useAppSelector"),
    [prop(prop(api_bindings, "dependency_10"), "selectCwd")],
  )
  let dynamic_variables : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "useAppSelector"),
    [prop(prop(api_bindings, "dependency_10"), "selectDynamicVariables")],
  )
  let navigate : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "useNavigate"),
    [],
  )
  let ref_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "useRef"),
    [absent],
  )
  let ral : V = invoke(prop(prop(api_bindings, "dependency_12"), "RAL"), [])
  let group_2655 : V = invoke(
    prop(prop(api_bindings, "dependency_9"), "useNewTaskMutation"),
    [],
  )
  let post_new_task : V = opt(group_2655, "0")
  let dispatch : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "useAppDispatch"),
    [],
  )
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      if truthy(prop(ref_value, "current")) {
        call(prop(ref_value, "current"), "focus", []) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      invoke(dispatch, [
        invoke(prop(prop(api_bindings, "dependency_11"), "setActiveTaskId"), [
          {
            v(0) |> ignore
            undef()
          },
        ]),
      ])
      |> ignore
      undef()
    }),
    sequence([dispatch]),
  ])
  |> ignore
  let handle_submit : V = v(fn() -> V {
    promise(() => {
      @host.checked(() => {
        invoke(dispatch, [
          invoke(prop(prop(api_bindings, "dependency_10"), "setInput"), [v("")]),
        ])
      })
      |> ignore
      if truthy(v(!same(prop(ral, "platform"), v("vsc-webview")))) {
        @host.checked(() => {
          invoke(dispatch, [
            invoke(prop(prop(api_bindings, "dependency_10"), "setCwd"), [
              {
                v(0) |> ignore
                undef()
              },
            ]),
          ])
        })
        |> ignore
      }
      let message : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_13"), "composeMessage"), [
          input, dynamic_variables,
        ])
      })
      @host.checked(() => call(global_value("console"), "log", [message]))
      |> ignore
      let group_3131 : V = wait(() => {
        invoke(post_new_task, [
          obj([
            ("message", message),
            ("cwd", cwd),
            ("web_search", web_search_enabled),
          ]),
        ])
      })
      let data : V = prop(group_3131, "data")
      if truthy(data) {
        let group_3259 : V = prop(data, "task")
        let id : V = prop(group_3259, "id")
        @host.checked(() => {
          invoke(dispatch, [
            invoke(prop(prop(api_bindings, "dependency_11"), "setTask"), [
              prop(data, "task"),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => invoke(navigate, [v("/tasks/" + string(id))]))
        |> ignore
      } else {

      }
      undef()
    })
  })
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    obj([
      (
        "className",
        v(
          "relative m-auto flex min-h-0 w-full max-w-4xl flex-1 flex-col justify-end",
        ),
      ),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("div"),
          obj([
            ("className", v("p-4")),
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_5"), "TaskPromptInput"),
                obj([
                  ("ref", ref_value),
                  (
                    "onChange",
                    v(fn(value : V) -> V {
                      return invoke(dispatch, [
                        invoke(
                          prop(prop(api_bindings, "dependency_10"), "setInput"),
                          [value],
                        ),
                      ])
                    }),
                  ),
                  ("onSubmit", handle_submit),
                  (
                    "onAddDynamicVariable",
                    v(fn(variable : V) -> V {
                      invoke(dispatch, [
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_10"),
                            "addDynamicVariable",
                          ),
                          [variable],
                        ),
                      ])
                      |> ignore
                      undef()
                    }),
                  ),
                  (
                    "onUpdateDynamicVariableRanges",
                    v(fn(new_ranges : V) -> V {
                      invoke(dispatch, [
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_10"),
                            "updateDynamicVariableRanges",
                          ),
                          [new_ranges],
                        ),
                      ])
                      |> ignore
                      undef()
                    }),
                  ),
                  ("dynamicVariables", dynamic_variables),
                  ("placeholder", v("Input your task...")),
                  (
                    "inputTools",
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "PromptInputTools",
                      ),
                      obj([
                        (
                          "children",
                          sequence([
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [v(w_d_selector), obj([("cwd", cwd)])],
                            ),
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                prop(
                                  prop(api_bindings, "dependency_8"),
                                  "WebSearchToggleTool",
                                ),
                                obj([
                                  (
                                    "onClick",
                                    v(fn() -> V {
                                      invoke(dispatch, [
                                        invoke(
                                          prop(
                                            prop(api_bindings, "dependency_10"),
                                            "toggleWebSearchEnabled",
                                          ),
                                          [],
                                        ),
                                      ])
                                      |> ignore
                                      undef()
                                    }),
                                  ),
                                  ("webSearchEnabled", web_search_enabled),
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
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("default", v(home))])
}
