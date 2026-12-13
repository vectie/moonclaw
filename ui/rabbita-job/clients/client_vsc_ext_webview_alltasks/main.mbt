///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  truthy,
  string,
  number,
  same,
  obj,
  merge,
  sequence,
}

///|
let api_bindings : V = obj([])

///|
fn format_date(timestamp : V) -> V {
  let date : V = make(global_value("Date"), [v(number(timestamp) * 1000.0)])
  let now : V = make(global_value("Date"), [])
  let diff_in_ms : V = v(
    number(call(now, "getTime", [])) - number(call(date, "getTime", [])),
  )
  let diff_in_minutes : V = call(global_value("Math"), "floor", [
    v(number(diff_in_ms) / 60000.0),
  ])
  let diff_in_hours : V = call(global_value("Math"), "floor", [
    v(number(diff_in_ms) / 3600000.0),
  ])
  let diff_in_days : V = call(global_value("Math"), "floor", [
    v(number(diff_in_ms) / 86400000.0),
  ])
  if truthy(v(number(diff_in_minutes) < 1.0)) {
    return v("just now")
  }
  if truthy(v(number(diff_in_minutes) < 60.0)) {
    return v(string(diff_in_minutes) + "m ago")
  }
  if truthy(v(number(diff_in_hours) < 24.0)) {
    return v(string(diff_in_hours) + "h ago")
  }
  if truthy(v(number(diff_in_days) < 7.0)) {
    return v(string(diff_in_days) + "d ago")
  }
  return call(date, "toLocaleDateString", [])
}

///|
fn all_tasks() -> V {
  let tasks : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "useAppSelector"),
    [prop(prop(api_bindings, "dependency_4"), "selectTasks")],
  )
  let navigate : V = invoke(
    prop(prop(api_bindings, "dependency_7"), "useNavigate"),
    [],
  )
  let handle_task_click : V = v(fn(task_id : V) -> V {
    invoke(navigate, [v("/tasks/" + string(task_id))]) |> ignore
    undef()
  })
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    obj([
      ("className", v("m-auto flex min-h-0 w-full max-w-4xl flex-1 flex-col")),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_3"), "ScrollArea"),
          obj([
            ("className", v("flex-1")),
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                v("div"),
                obj([
                  ("className", v("space-y-4 p-6")),
                  (
                    "children",
                    sequence([
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                        v("div"),
                        obj([
                          (
                            "children",
                            sequence([
                              invoke(
                                prop(prop(api_bindings, "dependency_0"), "jsx"),
                                [
                                  v("h1"),
                                  obj([
                                    (
                                      "className",
                                      v("text-3xl font-bold tracking-tight"),
                                    ),
                                    ("children", v("All Tasks")),
                                  ]),
                                ],
                              ),
                              invoke(
                                prop(prop(api_bindings, "dependency_0"), "jsx"),
                                [
                                  v("p"),
                                  obj([
                                    (
                                      "className",
                                      v("text-muted-foreground mt-2"),
                                    ),
                                    (
                                      "children",
                                      if truthy(
                                          v(same(prop(tasks, "length"), v(0))),
                                        ) {
                                        v("No tasks yet.")
                                      } else {
                                        v(
                                          string(prop(tasks, "length")) +
                                          " " +
                                          string(
                                            if truthy(
                                                v(
                                                  same(
                                                    prop(tasks, "length"),
                                                    v(1),
                                                  ),
                                                ),
                                              ) {
                                              v("task")
                                            } else {
                                              v("tasks")
                                            },
                                          ) +
                                          " in total",
                                        )
                                      },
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
                          ("className", v("space-y-3")),
                          (
                            "children",
                            call(tasks, "map", [
                              v(fn(task : V) -> V {
                                return invoke(
                                  prop(
                                    prop(api_bindings, "dependency_0"),
                                    "jsx",
                                  ),
                                  [
                                    prop(
                                      prop(api_bindings, "dependency_2"),
                                      "Card",
                                    ),
                                    obj([
                                      (
                                        "className",
                                        v(
                                          "hover:bg-accent/50 cursor-pointer transition-colors",
                                        ),
                                      ),
                                      (
                                        "onClick",
                                        v(fn() -> V {
                                          return invoke(handle_task_click, [
                                            prop(task, "id"),
                                          ])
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
                                              prop(api_bindings, "dependency_2"),
                                              "CardHeader",
                                            ),
                                            obj([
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
                                                    v("div"),
                                                    obj([
                                                      (
                                                        "className",
                                                        v(
                                                          "flex items-start justify-between gap-4",
                                                        ),
                                                      ),
                                                      (
                                                        "children",
                                                        sequence([
                                                          invoke(
                                                            prop(
                                                              prop(
                                                                api_bindings, "dependency_0",
                                                              ),
                                                              "jsxs",
                                                            ),
                                                            [
                                                              v("div"),
                                                              obj([
                                                                (
                                                                  "className",
                                                                  v(
                                                                    "min-w-0 flex-1",
                                                                  ),
                                                                ),
                                                                (
                                                                  "children",
                                                                  sequence([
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
                                                                          "CardTitle",
                                                                        ),
                                                                        obj([
                                                                          (
                                                                            "className",
                                                                            v(
                                                                              "line-clamp-2 text-lg",
                                                                            ),
                                                                          ),
                                                                          (
                                                                            "children",
                                                                            prop(
                                                                              task,
                                                                              "name",
                                                                            ),
                                                                          ),
                                                                        ]),
                                                                      ],
                                                                    ),
                                                                    invoke(
                                                                      prop(
                                                                        prop(
                                                                          api_bindings,
                                                                          "dependency_0",
                                                                        ),
                                                                        "jsxs",
                                                                      ),
                                                                      [
                                                                        prop(
                                                                          prop(
                                                                            api_bindings,
                                                                            "dependency_2",
                                                                          ),
                                                                          "CardDescription",
                                                                        ),
                                                                        obj([
                                                                          (
                                                                            "className",
                                                                            v(
                                                                              "mt-2 flex flex-wrap items-center gap-3",
                                                                            ),
                                                                          ),
                                                                          (
                                                                            "children",
                                                                            sequence([
                                                                                invoke(
                                                                                  prop(
                                                                                    prop(
                                                                                      api_bindings,
                                                                                      "dependency_0",
                                                                                    ),
                                                                                    "jsxs",
                                                                                  ),
                                                                                  [
                                                                                    v(
                                                                                      "span",
                                                                                    ),
                                                                                    obj([
                                                                                        (
                                                                                          "className",
                                                                                          v(
                                                                                            "flex items-center gap-1",
                                                                                          ),
                                                                                        ),
                                                                                        (
                                                                                          "children",
                                                                                          sequence([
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
                                                                                                      "dependency_6",
                                                                                                    ),
                                                                                                    "Clock",
                                                                                                  ),
                                                                                                  obj([
                                                                                                      (
                                                                                                        "className",
                                                                                                        v(
                                                                                                          "h-3 w-3",
                                                                                                        ),
                                                                                                      ),
                                                                                                    ],
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                              format_date(
                                                                                                prop(
                                                                                                  task,
                                                                                                  "created",
                                                                                                ),
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                                invoke(
                                                                                  prop(
                                                                                    prop(
                                                                                      api_bindings,
                                                                                      "dependency_0",
                                                                                    ),
                                                                                    "jsxs",
                                                                                  ),
                                                                                  [
                                                                                    v(
                                                                                      "span",
                                                                                    ),
                                                                                    obj([
                                                                                        (
                                                                                          "className",
                                                                                          v(
                                                                                            "flex items-center gap-1",
                                                                                          ),
                                                                                        ),
                                                                                        (
                                                                                          "children",
                                                                                          sequence([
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
                                                                                                      "dependency_6",
                                                                                                    ),
                                                                                                    "Folder",
                                                                                                  ),
                                                                                                  obj([
                                                                                                      (
                                                                                                        "className",
                                                                                                        v(
                                                                                                          "h-3 w-3",
                                                                                                        ),
                                                                                                      ),
                                                                                                    ],
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                              invoke(
                                                                                                prop(
                                                                                                  prop(
                                                                                                    api_bindings,
                                                                                                    "dependency_0",
                                                                                                  ),
                                                                                                  "jsx",
                                                                                                ),
                                                                                                [
                                                                                                  v(
                                                                                                    "span",
                                                                                                  ),
                                                                                                  obj([
                                                                                                      (
                                                                                                        "className",
                                                                                                        v(
                                                                                                          "max-w-[200px] truncate",
                                                                                                        ),
                                                                                                      ),
                                                                                                      (
                                                                                                        "title",
                                                                                                        prop(
                                                                                                          task,
                                                                                                          "cwd",
                                                                                                        ),
                                                                                                      ),
                                                                                                      (
                                                                                                        "children",
                                                                                                        prop(
                                                                                                          task,
                                                                                                          "cwd",
                                                                                                        ),
                                                                                                      ),
                                                                                                    ],
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ],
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
                                                          invoke(
                                                            prop(
                                                              prop(
                                                                api_bindings, "dependency_5",
                                                              ),
                                                              "getTaskIcon",
                                                            ),
                                                            [
                                                              prop(
                                                                task, "status",
                                                              ),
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
                                    prop(task, "id"),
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
  obj([("default", v(all_tasks))])
}
