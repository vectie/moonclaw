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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn get_status_icon(status : V) -> V {
  let variant_code = status
  if same(variant_code, v("Completed")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_1"), "CheckCircle2"),
      obj([("className", v("h-3.5 w-3.5 text-green-600"))]),
    ])
  } else if same(variant_code, v("InProgress")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_1"), "Clock"),
      obj([("className", v("h-3.5 w-3.5 text-blue-600"))]),
    ])
  } else if same(variant_code, v("Pending")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_1"), "Circle"),
      obj([("className", v("h-3.5 w-3.5 text-gray-400"))]),
    ])
  }
  undef()
}

///|
fn get_status_color(status : V) -> V {
  let variant_code = status
  if same(variant_code, v("Completed")) {
    return v("bg-green-50/50 dark:bg-green-950/20")
  } else if same(variant_code, v("InProgress")) {
    return v("bg-blue-50/50 dark:bg-blue-950/20")
  } else if same(variant_code, v("Pending")) {
    return v("bg-muted/50")
  }
  undef()
}

///|
fn get_priority_color(priority : V) -> V {
  let variant_code = priority
  if same(variant_code, v("High")) {
    return v("bg-red-100 dark:bg-red-900/40 text-red-800 dark:text-red-200")
  } else if same(variant_code, v("Medium")) {
    return v(
      "bg-yellow-100 dark:bg-yellow-900/40 text-yellow-800 dark:text-yellow-200",
    )
  } else if same(variant_code, v("Low")) {
    return v(
      "bg-green-100 dark:bg-green-900/40 text-green-800 dark:text-green-200",
    )
  }
  undef()
}

///|
fn compute_todo_metrics(todos : V) -> V {
  let mut completed : V = v(0)
  let mut in_progress : V = v(0)
  let mut pending : V = v(0)
  for todo in entries(todos) {
    let variant_code = prop(todo, "status")
    if same(variant_code, v("Completed")) {
      ({
        let prior = completed
        ({
          completed = combine(completed, v(1))
          completed
        })
        |> ignore
        prior
      })
      |> ignore
    } else if same(variant_code, v("InProgress")) {
      ({
        let prior = in_progress
        ({
          in_progress = combine(in_progress, v(1))
          in_progress
        })
        |> ignore
        prior
      })
      |> ignore
    } else if same(variant_code, v("Pending")) {
      ({
        let prior = pending
        ({
          pending = combine(pending, v(1))
          pending
        })
        |> ignore
        prior
      })
      |> ignore
    }
  }
  return obj([
    ("completed", completed),
    ("inProgress", in_progress),
    ("pending", pending),
  ])
}

///|
fn todo_item(arg_0 : V) -> V {
  let group_1841 : V = arg_0
  let todo : V = prop(group_1841, "todo")
  let is_expanded : V = prop(group_1841, "isExpanded")
  let on_toggle_expanded : V = prop(group_1841, "onToggleExpanded")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_5"), "Collapsible"),
    obj([
      ("open", is_expanded),
      ("onOpenChange", on_toggle_expanded),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
          v("div"),
          obj([
            (
              "className",
              invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                v("flex items-start gap-2 p-2 shadow-sm transition-colors"),
                get_status_color(prop(todo, "status")),
              ]),
            ),
            (
              "children",
              sequence([
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  v("div"),
                  obj([
                    ("className", v("mt-0.5")),
                    ("children", get_status_icon(prop(todo, "status"))),
                  ]),
                ]),
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_5"), "CollapsibleTrigger"),
                  obj([
                    ("className", v("min-w-0 flex-1 text-left")),
                    (
                      "children",
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                        v("div"),
                        obj([
                          ("className", v("flex items-start gap-1.5")),
                          (
                            "children",
                            sequence([
                              invoke(
                                prop(prop(api_bindings, "dependency_0"), "jsx"),
                                [
                                  v("div"),
                                  obj([
                                    ("className", v("flex-1")),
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
                                              invoke(
                                                prop(
                                                  prop(
                                                    api_bindings, "dependency_3",
                                                  ),
                                                  "cn",
                                                ),
                                                [
                                                  v("text-sm wrap-break-word"),
                                                  then_value(
                                                    v(!truthy(is_expanded)),
                                                    () => v("line-clamp-1"),
                                                  ),
                                                  then_value(
                                                    v(
                                                      same(
                                                        prop(todo, "status"),
                                                        v("Completed"),
                                                      ),
                                                    ),
                                                    () => {
                                                      v(
                                                        "text-muted-foreground line-through",
                                                      )
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ("children", prop(todo, "content")),
                                          ]),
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
                                    prop(api_bindings, "dependency_4"),
                                    "Badge",
                                  ),
                                  obj([
                                    ("variant", v("outline")),
                                    (
                                      "className",
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_3"),
                                          "cn",
                                        ),
                                        [
                                          get_priority_color(
                                            prop(todo, "priority"),
                                          ),
                                          v("px-1 py-0.5 text-xs"),
                                        ],
                                      ),
                                    ),
                                    ("children", prop(todo, "priority")),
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
              ]),
            ),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn agent_todos(arg_0 : V) -> V {
  let group_3221 : V = arg_0
  let todos : V = prop(group_3221, "todos")
  let group_3242 : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "useState"),
    [v(true)],
  )
  let expand_todos : V = opt(group_3242, "0")
  let set_expand_todos : V = opt(group_3242, "1")
  let group_3298 : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "useState"),
    [make(global_value("Set"), [])],
  )
  let expanded_ids : V = opt(group_3298, "0")
  let set_expanded_ids : V = opt(group_3298, "1")
  if truthy(
      fallback(
        v(
          same(
            todos,
            {
              v(0) |> ignore
              undef()
            },
          ),
        ),
        () => v(same(prop(todos, "length"), v(0))),
      ),
    ) {
    return absent
  }
  let group_3444 : V = compute_todo_metrics(todos)
  let completed : V = prop(group_3444, "completed")
  let in_progress : V = prop(group_3444, "inProgress")
  let pending : V = prop(group_3444, "pending")
  let toggle_expanded : V = v(fn(id : V) -> V {
    invoke(set_expanded_ids, [
      v(fn(prev : V) -> V {
        let next : V = make(global_value("Set"), [prev])
        if truthy(call(next, "has", [id])) {
          call(next, "delete", [id]) |> ignore
        } else {
          call(next, "add", [id]) |> ignore
        }
        return next
      }),
    ])
    |> ignore
    undef()
  })
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    obj([
      ("className", v("px-4 pt-2")),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
          prop(prop(api_bindings, "dependency_5"), "Collapsible"),
          obj([
            ("className", v("mx-auto max-w-4xl")),
            ("open", expand_todos),
            (
              "onOpenChange",
              v(fn() -> V {
                return invoke(set_expand_todos, [v(!truthy(expand_todos))])
              }),
            ),
            (
              "children",
              sequence([
                invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                  prop(prop(api_bindings, "dependency_5"), "CollapsibleTrigger"),
                  obj([
                    ("className", v("flex w-full items-center gap-1.5 pb-2")),
                    (
                      "children",
                      sequence([
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [
                            v("div"),
                            obj([
                              ("className", v("text-foreground font-semibold")),
                              ("children", v("Todos")),
                            ]),
                          ],
                        ),
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsxs"),
                          [
                            prop(prop(api_bindings, "dependency_4"), "Badge"),
                            obj([
                              ("variant", v("outline")),
                              ("className", v("p1")),
                              (
                                "children",
                                sequence([completed, v(" Completed")]),
                              ),
                            ]),
                          ],
                        ),
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsxs"),
                          [
                            prop(prop(api_bindings, "dependency_4"), "Badge"),
                            obj([
                              ("variant", v("outline")),
                              ("className", v("p1")),
                              (
                                "children",
                                sequence([in_progress, v(" In Progress")]),
                              ),
                            ]),
                          ],
                        ),
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsxs"),
                          [
                            prop(prop(api_bindings, "dependency_4"), "Badge"),
                            obj([
                              ("variant", v("outline")),
                              ("className", v("p1")),
                              ("children", sequence([pending, v(" Pending")])),
                            ]),
                          ],
                        ),
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [
                            prop(
                              prop(api_bindings, "dependency_1"),
                              "ChevronDown",
                            ),
                            obj([
                              (
                                "className",
                                invoke(
                                  prop(prop(api_bindings, "dependency_3"), "cn"),
                                  [
                                    v("ml-auto size-3.5 transition-transform"),
                                    then_value(expand_todos, () => {
                                      v("rotate-180")
                                    }),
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
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_5"), "CollapsibleContent"),
                  obj([
                    (
                      "children",
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(prop(api_bindings, "dependency_6"), "ScrollArea"),
                        obj([
                          (
                            "className",
                            v(
                              "max-h-3/5 overflow-y-auto rounded-lg border shadow-sm",
                            ),
                          ),
                          (
                            "children",
                            call(todos, "map", [
                              v(fn(todo : V, index : V) -> V {
                                return invoke(
                                  prop(
                                    prop(api_bindings, "dependency_0"),
                                    "jsxs",
                                  ),
                                  [
                                    prop(
                                      prop(api_bindings, "dependency_2"),
                                      "Fragment",
                                    ),
                                    obj([
                                      (
                                        "children",
                                        sequence([
                                          invoke(
                                            prop(
                                              prop(api_bindings, "dependency_0"),
                                              "jsx",
                                            ),
                                            [
                                              v(todo_item),
                                              obj([
                                                ("todo", todo),
                                                (
                                                  "isExpanded",
                                                  call(expanded_ids, "has", [
                                                    prop(todo, "id"),
                                                  ]),
                                                ),
                                                (
                                                  "onToggleExpanded",
                                                  v(fn() -> V {
                                                    return invoke(
                                                      toggle_expanded,
                                                      [prop(todo, "id")],
                                                    )
                                                  }),
                                                ),
                                              ]),
                                            ],
                                          ),
                                          then_value(
                                            v(
                                              number(index) <
                                              scalar(todos, "length") - 1.0,
                                            ),
                                            () => {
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
                                                      api_bindings, "dependency_7",
                                                    ),
                                                    "Separator",
                                                  ),
                                                  obj([
                                                    (
                                                      "className",
                                                      v("bg-border/30"),
                                                    ),
                                                  ]),
                                                ],
                                              )
                                            },
                                          ),
                                        ]),
                                      ),
                                    ]),
                                    prop(todo, "id"),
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
  obj([("AgentTodos", v(agent_todos))])
}
