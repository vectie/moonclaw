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
  number,
  same,
  obj,
  merge,
  sequence,
  fallback,
  coalesce,
  then_value,
  optional_method,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn use_set_active_task_id(task_id : V) -> V {
  let dispatch : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "useDispatch"),
    [],
  )
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      invoke(dispatch, [
        invoke(prop(prop(api_bindings, "dependency_15"), "setActiveTaskId"), [
          task_id,
        ]),
      ])
      |> ignore
      undef()
    }),
    sequence([task_id, dispatch]),
  ])
  |> ignore
  undef()
}

///|
fn prompt_input(arg_0 : V) -> V {
  let group_1702 : V = arg_0
  let task_id : V = prop(group_1702, "taskId")
  let dispatch : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "useDispatch"),
    [],
  )
  let web_search_enabled : V = coalesce(
    invoke(prop(prop(api_bindings, "dependency_5"), "useAppSelector"), [
      v(fn(state : V) -> V {
        return invoke(
          prop(
            prop(api_bindings, "dependency_15"),
            "selectWebSearchEnabledForTask",
          ),
          [state, task_id],
        )
      }),
    ]),
    () => v(false),
  )
  let ref_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "useRef"),
    [absent],
  )
  let group_1895 : V = invoke(
    prop(prop(api_bindings, "dependency_14"), "usePostMessageMutation"),
    [],
  )
  let post_message : V = opt(group_1895, "0")
  let group_1945 : V = invoke(
    prop(prop(api_bindings, "dependency_14"), "usePostCancelMutation"),
    [],
  )
  let post_cancel : V = opt(group_1945, "0")
  let input : V = coalesce(
    invoke(prop(prop(api_bindings, "dependency_5"), "useAppSelector"), [
      v(fn(state : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_15"), "selectTaskInput"),
          [state, task_id],
        )
      }),
    ]),
    () => v(""),
  )
  let dynamic_variables : V = coalesce(
    invoke(prop(prop(api_bindings, "dependency_5"), "useAppSelector"), [
      v(fn(state : V) -> V {
        return invoke(
          prop(
            prop(api_bindings, "dependency_15"),
            "selectDynamicVariablesForTask",
          ),
          [state, task_id],
        )
      }),
    ]),
    () => sequence([]),
  )
  invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
    v(fn() -> V {
      optional_method(prop(ref_value, "current"), "focus", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  let task_status : V = coalesce(
    invoke(prop(prop(api_bindings, "dependency_5"), "useAppSelector"), [
      v(fn(state : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_15"), "selectConversationStatus"),
          [state, task_id],
        )
      }),
    ]),
    () => v("idle"),
  )
  let mut chat_status : V = undef()
  if truthy(
      fallback(v(same(task_status, v("idle"))), () => {
        then_value(v(same(task_status, v("generating"))), () => {
          v(!same(call(v(input), "trim", []), v("")))
        })
      }),
    ) {
    ({
      chat_status = v("ready")
      chat_status
    })
    |> ignore
  } else {
    ({
      chat_status = v("streaming")
      chat_status
    })
    |> ignore
  }
  fn set_input(input2 : V) -> V {
    invoke(dispatch, [
      invoke(prop(prop(api_bindings, "dependency_15"), "setInputForTask"), [
        obj([("taskId", task_id), ("input", input2)]),
      ]),
    ])
    |> ignore
    undef()
  }
  fn add_message() -> V {
    promise(() => {
      let content : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_17"), "composeMessage"), [
          call(v(input), "trim", []),
          dynamic_variables,
        ])
      })
      let group_2699 : V = wait(() => {
        invoke(post_message, [
          obj([
            ("taskId", task_id),
            ("content", content),
            ("web_search", web_search_enabled),
          ]),
        ])
      })
      let data : V = prop(group_2699, "data")
      let error_value : V = prop(group_2699, "error")
      if truthy(data) {
        let group_2837 : V = data
        let id : V = prop(group_2837, "id")
        let queued : V = prop(group_2837, "queued")
        if truthy(queued) {
          @host.checked(() => {
            invoke(dispatch, [
              invoke(
                prop(
                  prop(api_bindings, "dependency_15"),
                  "addToInputQueueForTask",
                ),
                [
                  obj([
                    ("taskId", task_id),
                    ("message", obj([("id", id), ("content", content)])),
                  ]),
                ],
              ),
            ])
          })
          |> ignore
        }
      } else if truthy(error_value) {
        @host.checked(() => {
          call(global_value("console"), "error", [error_value])
        })
        |> ignore
      }
      optional_method(prop(ref_value, "current"), "clear", []) |> ignore
      @host.checked(() => set_input(v(""))) |> ignore
      undef()
    })
  }
  fn handle_submit() -> V {
    promise(() => {
      if truthy(v(same(task_status, v("idle")))) {
        wait(() => add_message()) |> ignore
      } else if truthy(
          @host.checked(() => {
            then_value(v(same(task_status, v("generating"))), () => {
              v(!same(call(v(input), "trim", []), v("")))
            })
          }),
        ) {
        wait(() => add_message()) |> ignore
      } else if truthy(v(same(task_status, v("generating")))) {
        let group_3320 : V = wait(() => {
          invoke(post_cancel, [obj([("taskId", task_id)])])
        })
        let data : V = prop(group_3320, "data")
        let error_value : V = prop(group_3320, "error")
        if truthy(
            fallback(
              v(
                !same(
                  data,
                  {
                    v(0) |> ignore
                    undef()
                  },
                ),
              ),
              () => {
                v(
                  !same(
                    error_value,
                    {
                      v(0) |> ignore
                      undef()
                    },
                  ),
                )
              },
            ),
          ) {
          @host.checked(() => {
            invoke(dispatch, [
              invoke(
                prop(prop(api_bindings, "dependency_15"), "setStatusForTask"),
                [obj([("taskId", task_id), ("status", v("idle"))])],
              ),
            ])
          })
          |> ignore
        }
      }
      undef()
    })
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_8"), "TaskPromptInput"),
    obj([
      ("ref", ref_value),
      ("onChange", v(set_input)),
      ("onSubmit", v(handle_submit)),
      (
        "onAddDynamicVariable",
        v(fn(v_value : V) -> V {
          invoke(dispatch, [
            invoke(
              prop(
                prop(api_bindings, "dependency_15"),
                "addDynamicVariablesForTask",
              ),
              [obj([("taskId", task_id), ("variable", v_value)])],
            ),
          ])
          |> ignore
          undef()
        }),
      ),
      ("dynamicVariables", dynamic_variables),
      (
        "onUpdateDynamicVariableRanges",
        v(fn(new_ranges : V) -> V {
          invoke(dispatch, [
            invoke(
              prop(
                prop(api_bindings, "dependency_15"),
                "updateDynamicVariableRangesForTask",
              ),
              [obj([("taskId", task_id), ("newRanges", new_ranges)])],
            ),
          ])
          |> ignore
          undef()
        }),
      ),
      ("chatStatus", chat_status),
      (
        "placeholder",
        if truthy(v(same(task_status, v("generating")))) {
          v("Agent is working...")
        } else {
          v("Input your task...")
        },
      ),
      (
        "inputTools",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
          prop(prop(api_bindings, "dependency_11"), "PromptInputTools"),
          obj([
            (
              "children",
              sequence([
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  v(open_cwd),
                  obj([("taskId", task_id)]),
                ]),
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(
                    prop(api_bindings, "dependency_13"),
                    "WebSearchToggleTool",
                  ),
                  obj([
                    ("webSearchEnabled", web_search_enabled),
                    (
                      "onClick",
                      v(fn() -> V {
                        invoke(dispatch, [
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_15"),
                              "toggleWebSearchForTask",
                            ),
                            [obj([("taskId", task_id)])],
                          ),
                        ])
                        |> ignore
                        undef()
                      }),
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
fn open_cwd(arg_0 : V) -> V {
  let group_4406 : V = arg_0
  let task_id : V = prop(group_4406, "taskId")
  let cwd : V = coalesce(
    invoke(prop(prop(api_bindings, "dependency_5"), "useAppSelector"), [
      v(fn(state : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_15"), "selectTaskCwd"),
          [state, task_id],
        )
      }),
    ]),
    () => v(""),
  )
  let base_cwd : V = invoke(prop(prop(api_bindings, "dependency_17"), "base"), [
    cwd,
  ])
  let ral : V = invoke(prop(prop(api_bindings, "dependency_16"), "RAL"), [])
  let content : V = if truthy(v(same(prop(ral, "platform"), v("electron")))) {
    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      v("p"),
      obj([
        (
          "children",
          sequence([
            v("Open "),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("code"),
              obj([("children", cwd)]),
            ]),
          ]),
        ),
      ]),
    ])
  } else {
    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("p"),
      obj([
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("code"),
            obj([("children", cwd)]),
          ]),
        ),
      ]),
    ])
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_12"), "Tooltip"),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_12"), "TooltipTrigger"),
            obj([
              ("asChild", v(true)),
              (
                "children",
                invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                  prop(prop(api_bindings, "dependency_11"), "PromptInputButton"),
                  obj([
                    ("className", v("cursor-pointer")),
                    (
                      "onClick",
                      v(fn() -> V {
                        promise(() => {
                          if truthy(
                              v(same(prop(ral, "platform"), v("electron"))),
                            ) {
                            wait(() => {
                              call(
                                prop(ral, "electronAPI"),
                                "openPathInFileExplorer",
                                [cwd],
                              )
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
                      ]),
                    ),
                  ]),
                ]),
              ),
            ]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_12"), "TooltipContent"),
            obj([("children", content)]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn queued_messages(arg_0 : V) -> V {
  let group_5440 : V = arg_0
  let input_queue : V = prop(group_5440, "inputQueue")
  if truthy(v(same(prop(input_queue, "length"), v(0)))) {
    return absent
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    v("div"),
    obj([
      (
        "className",
        v(
          "animate-in fade-in slide-in-from-bottom-0 mx-auto mb-2 min-h-0 w-full max-w-4xl duration-300",
        ),
      ),
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            v("div"),
            obj([
              (
                "className",
                v(
                  "text-muted-foreground mb-2 flex items-center gap-2 px-1 text-sm font-medium",
                ),
              ),
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_1"), "Clock"),
                    obj([("className", v("h-3.5 w-3.5"))]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                    v("span"),
                    obj([
                      (
                        "children",
                        sequence([
                          prop(input_queue, "length"),
                          v(" queued"),
                          v(" "),
                          if truthy(v(same(prop(input_queue, "length"), v(1)))) {
                            v("message")
                          } else {
                            v("messages")
                          },
                        ]),
                      ),
                    ]),
                  ]),
                ]),
              ),
            ]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_9"), "ScrollArea"),
            obj([
              (
                "className",
                v(
                  "bg-muted/30 border-border/50 max-h-32 overflow-y-auto rounded-lg border shadow-sm",
                ),
              ),
              (
                "children",
                call(input_queue, "map", [
                  v(fn(arg_0 : V, index : V) -> V {
                    let group_6216 : V = arg_0
                    let id : V = prop(group_6216, "id")
                    let content : V = prop(group_6216, "content")
                    return invoke(
                      prop(prop(api_bindings, "dependency_0"), "jsxs"),
                      [
                        prop(prop(api_bindings, "dependency_2"), "Fragment"),
                        obj([
                          (
                            "children",
                            sequence([
                              invoke(
                                prop(prop(api_bindings, "dependency_0"), "jsx"),
                                [
                                  v("div"),
                                  obj([
                                    (
                                      "className",
                                      v(
                                        "group hover:bg-muted/60 flex items-center gap-3 px-2 py-1 transition-colors",
                                      ),
                                    ),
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
                                            ("className", v("min-w-0 flex-1")),
                                            (
                                              "children",
                                              invoke(
                                                prop(
                                                  prop(
                                                    api_bindings, "dependency_0",
                                                  ),
                                                  "jsx",
                                                ),
                                                [
                                                  v("p"),
                                                  obj([
                                                    (
                                                      "className",
                                                      v(
                                                        "text-foreground/80 truncate leading-relaxed",
                                                      ),
                                                    ),
                                                    ("children", content),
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
                              then_value(
                                v(
                                  number(index) <
                                  scalar(input_queue, "length") - 1.0,
                                ),
                                () => {
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsx",
                                    ),
                                    [
                                      prop(
                                        prop(api_bindings, "dependency_10"),
                                        "Separator",
                                      ),
                                      obj([("className", v("bg-border/30"))]),
                                    ],
                                  )
                                },
                              ),
                            ]),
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
        ]),
      ),
    ]),
  ])
}

///|
fn input(arg_0 : V) -> V {
  let group_6747 : V = arg_0
  let task_id : V = prop(group_6747, "taskId")
  let input_queue : V = coalesce(
    invoke(prop(prop(api_bindings, "dependency_5"), "useAppSelector"), [
      v(fn(state : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_15"), "selectInputQueue"),
          [state, task_id],
        )
      }),
    ]),
    () => sequence([]),
  )
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    v("div"),
    obj([
      ("className", v("flex flex-col p-4")),
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v(queued_messages),
            obj([("inputQueue", input_queue)]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v(prompt_input),
            obj([("taskId", task_id)]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn todos(arg_0 : V) -> V {
  let group_7062 : V = arg_0
  let task_id : V = prop(group_7062, "taskId")
  let todos : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "useAppSelector"),
    [
      v(fn(state : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_15"), "selectTaskTodos"),
          [state, task_id],
        )
      }),
    ],
  )
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_6"), "AgentTodos"),
    obj([("todos", v(todos))]),
  ])
}

///|
fn events(arg_0 : V) -> V {
  let group_7222 : V = arg_0
  let task_id : V = prop(group_7222, "taskId")
  let events : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "useAppSelector"),
    [
      v(fn(state : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_15"), "selectTaskEvents"),
          [state, task_id],
        )
      }),
    ],
  )
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_7"), "EventsDisplay"),
    obj([("events", coalesce(v(events), () => sequence([])))]),
  ])
}

///|
fn task() -> V {
  let params : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "useParams"),
    [],
  )
  let task_id : V = prop(params, "taskId")
  use_set_active_task_id(task_id) |> ignore
  let group_7504 : V = invoke(
    prop(prop(api_bindings, "dependency_14"), "useTaskQuery"),
    [task_id],
  )
  let is_loading : V = prop(group_7504, "isLoading")
  let is_success : V = prop(group_7504, "isSuccess")
  invoke(prop(prop(api_bindings, "dependency_14"), "useTaskEventsQuery"), [
    task_id,
    obj([("skip", v(!truthy(is_success)))]),
  ])
  |> ignore
  if truthy(is_loading) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      obj([
        ("className", v("relative flex min-h-0 flex-1 flex-col justify-end")),
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v(input),
            obj([("taskId", task_id)]),
          ]),
        ),
      ]),
    ])
  }
  if truthy(is_success) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      v("div"),
      obj([
        ("className", v("relative flex min-h-0 flex-1 flex-col justify-end")),
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v(todos),
              obj([("taskId", task_id)]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v(events),
              obj([("taskId", task_id)]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v(input),
              obj([("taskId", task_id)]),
            ]),
          ]),
        ),
      ]),
    ])
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("default", v(task))])
}
