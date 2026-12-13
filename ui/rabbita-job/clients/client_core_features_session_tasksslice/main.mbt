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
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  obj,
  merge,
  sequence,
  entries,
  then_value,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
fn default_task(params : V) -> V {
  return merge([
    obj([
      ("todos", sequence([])),
      ("chatInput", v("")),
      ("inputQueue", sequence([])),
      ("events", sequence([])),
      ("eventIds", obj([])),
      ("webSearchEnabled", v(false)),
      ("dynamicVariables", sequence([])),
    ]),
    params,
    obj([]),
  ])
}

///|
let initial_state : Ref[V] = Ref(undef())

///|
let tasks_slice : Ref[V] = Ref(undef())

///|
let set_task : Ref[V] = Ref(undef())

///|
let set_tasks : Ref[V] = Ref(undef())

///|
let set_active_task_id : Ref[V] = Ref(undef())

///|
let set_input_for_task : Ref[V] = Ref(undef())

///|
let set_status_for_task : Ref[V] = Ref(undef())

///|
let add_to_input_queue_for_task : Ref[V] = Ref(undef())

///|
let remove_from_input_queue_for_task : Ref[V] = Ref(undef())

///|
let push_event_for_task : Ref[V] = Ref(undef())

///|
let toggle_web_search_for_task : Ref[V] = Ref(undef())

///|
let add_dynamic_variables_for_task : Ref[V] = Ref(undef())

///|
let update_dynamic_variable_ranges_for_task : Ref[V] = Ref(undef())

///|
let select_task : Ref[V] = Ref(undef())

///|
let select_active_task_id : Ref[V] = Ref(undef())

///|
let select_task_input : Ref[V] = Ref(undef())

///|
let select_conversation_status : Ref[V] = Ref(undef())

///|
let select_input_queue : Ref[V] = Ref(undef())

///|
let select_task_events : Ref[V] = Ref(undef())

///|
let select_task_todos : Ref[V] = Ref(undef())

///|
let select_task_cwd : Ref[V] = Ref(undef())

///|
let select_web_search_enabled_for_task : Ref[V] = Ref(undef())

///|
let select_dynamic_variables_for_task : Ref[V] = Ref(undef())

///|
let select_tasks : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  initial_state.val = obj([
    (
      "activeTask",
      {
        v(0) |> ignore
        undef()
      },
    ),
    ("tasks", obj([])),
  ])
  tasks_slice.val = invoke(
    prop(prop(api_bindings, "dependency_1"), "createAppSlice"),
    [
      obj([
        ("name", v("tasks")),
        ("initialState", initial_state.val),
        (
          "reducers",
          obj([
            (
              "setActiveTaskId",
              v(fn(state : V, action : V) -> V {
                put(state, "activeTask", prop(action, "payload")) |> ignore
                undef()
              }),
            ),
            (
              "setStatusForTask",
              v(fn(state : V, action : V) -> V {
                let group_651 : V = prop(action, "payload")
                let task_id : V = prop(group_651, "taskId")
                let status : V = prop(group_651, "status")
                let task : V = lookup(prop(state, "tasks"), task_id)
                if truthy(task) {
                  put(task, "status", status) |> ignore
                }
                undef()
              }),
            ),
            (
              "setTask",
              v(fn(state : V, action : V) -> V {
                let t : V = prop(action, "payload")
                let task : V = lookup(prop(state, "tasks"), prop(t, "id"))
                if truthy(task) {
                  put(task, "name", prop(t, "name")) |> ignore
                  put(task, "status", prop(t, "status")) |> ignore
                } else {
                  put(
                    prop(state, "tasks"),
                    string(prop(t, "id")),
                    default_task(t),
                  )
                  |> ignore
                }
                undef()
              }),
            ),
            (
              "setTasks",
              v(fn(state : V, action : V) -> V {
                for t in entries(prop(action, "payload")) {
                  if truthy(
                      v(!truthy(lookup(prop(state, "tasks"), prop(t, "id")))),
                    ) {
                    put(
                      prop(state, "tasks"),
                      string(prop(t, "id")),
                      default_task(t),
                    )
                    |> ignore
                  }
                }
                undef()
              }),
            ),
            (
              "setInputForTask",
              v(fn(state : V, action : V) -> V {
                let group_1266 : V = prop(action, "payload")
                let task_id : V = prop(group_1266, "taskId")
                let input : V = prop(group_1266, "input")
                let task : V = lookup(prop(state, "tasks"), task_id)
                if truthy(task) {
                  put(task, "chatInput", input) |> ignore
                }
                undef()
              }),
            ),
            (
              "toggleWebSearchForTask",
              v(fn(state : V, action : V) -> V {
                let group_1463 : V = prop(action, "payload")
                let task_id : V = prop(group_1463, "taskId")
                let task : V = lookup(prop(state, "tasks"), task_id)
                if truthy(task) {
                  put(
                    task,
                    "webSearchEnabled",
                    v(!truthy(prop(task, "webSearchEnabled"))),
                  )
                  |> ignore
                }
                undef()
              }),
            ),
            (
              "addToInputQueueForTask",
              v(fn(state : V, action : V) -> V {
                let group_1677 : V = prop(action, "payload")
                let task_id : V = prop(group_1677, "taskId")
                let message : V = prop(group_1677, "message")
                let task : V = lookup(prop(state, "tasks"), task_id)
                if truthy(task) {
                  call(prop(task, "inputQueue"), "push", [message]) |> ignore
                }
                undef()
              }),
            ),
            (
              "removeFromInputQueueForTask",
              v(fn(state : V, action : V) -> V {
                let group_1888 : V = prop(action, "payload")
                let task_id : V = prop(group_1888, "taskId")
                let id : V = prop(group_1888, "id")
                let task : V = lookup(prop(state, "tasks"), task_id)
                if truthy(task) {
                  put(
                    task,
                    "inputQueue",
                    call(prop(task, "inputQueue"), "filter", [
                      v(fn(message : V) -> V {
                        return v(!same(prop(message, "id"), id))
                      }),
                    ]),
                  )
                  |> ignore
                }
                undef()
              }),
            ),
            (
              "addDynamicVariablesForTask",
              v(fn(state : V, action : V) -> V {
                let group_2156 : V = prop(action, "payload")
                let task_id : V = prop(group_2156, "taskId")
                let variable : V = prop(group_2156, "variable")
                let task : V = lookup(prop(state, "tasks"), task_id)
                if truthy(task) {
                  call(prop(api_bindings, "dependency_2"), "add", [
                    task, variable,
                  ])
                  |> ignore
                }
                undef()
              }),
            ),
            (
              "updateDynamicVariableRangesForTask",
              v(fn(state : V, action : V) -> V {
                let group_2382 : V = prop(action, "payload")
                let task_id : V = prop(group_2382, "taskId")
                let task : V = lookup(prop(state, "tasks"), task_id)
                if truthy(task) {
                  let new_ranges : V = prop(
                    prop(action, "payload"),
                    "newRanges",
                  )
                  call(prop(api_bindings, "dependency_2"), "updateRanges", [
                    task, new_ranges,
                  ])
                  |> ignore
                }
                undef()
              }),
            ),
            (
              "pushEventForTask",
              v(fn(state : V, action : V) -> V {
                let group_2642 : V = prop(action, "payload")
                let task_id : V = prop(group_2642, "taskId")
                let event : V = prop(group_2642, "event")
                let task : V = lookup(prop(state, "tasks"), task_id)
                if truthy(task) {
                  if truthy(lookup(prop(task, "eventIds"), prop(event, "id"))) {
                    return undef()
                  }
                  if truthy(
                      v(
                        same(
                          prop(prop(event, "desc"), "msg"),
                          v("PostToolCall"),
                        ),
                      ),
                    ) {
                    let desc : V = prop(event, "desc")
                    if truthy(
                        then_value(v(same(prop(desc, "name"), v("todo"))), () => {
                          prop(desc, "result")
                        }),
                      ) {
                      let todo_tool : V = desc
                      put(
                        task,
                        "todos",
                        prop(lookup(prop(todo_tool, "result"), v(1)), "todos"),
                      )
                      |> ignore
                    }
                    let tool_call_id : V = prop(prop(desc, "tool_call"), "id")
                    let mut found : V = v(false)
                    for i = v(scalar(prop(task, "events"), "length") - 1.0)
                        truthy(v(number(i) >= 0.0))
                        i = v(number(i) - 1.0) {
                      let e : V = lookup(prop(task, "events"), i)
                      if truthy(
                          then_value(
                            v(
                              same(
                                prop(prop(e, "desc"), "msg"),
                                v("PreToolCall"),
                              ),
                            ),
                            () => {
                              v(
                                same(
                                  prop(prop(prop(e, "desc"), "tool_call"), "id"),
                                  tool_call_id,
                                ),
                              )
                            },
                          ),
                        ) {
                        ({
                          found = v(true)
                          found
                        })
                        |> ignore
                        put(prop(task, "events"), string(i), event) |> ignore
                        put(
                          prop(task, "eventIds"),
                          string(prop(event, "id")),
                          v(true),
                        )
                        |> ignore
                        break
                      }
                    }
                    if truthy(v(!truthy(found))) {
                      call(prop(task, "events"), "push", [event]) |> ignore
                      put(
                        prop(task, "eventIds"),
                        string(prop(event, "id")),
                        v(true),
                      )
                      |> ignore
                    }
                  } else {
                    call(prop(task, "events"), "push", [event]) |> ignore
                    put(
                      prop(task, "eventIds"),
                      string(prop(event, "id")),
                      v(true),
                    )
                    |> ignore
                  }
                }
                undef()
              }),
            ),
          ]),
        ),
        (
          "selectors",
          obj([
            (
              "selectTask",
              v(fn(state : V, task_id : V) -> V {
                return lookup(prop(state, "tasks"), task_id)
              }),
            ),
            (
              "selectTaskEvents",
              v(fn(state : V, task_id : V) -> V {
                return opt(lookup(prop(state, "tasks"), task_id), "events")
              }),
            ),
            (
              "selectActiveTaskId",
              v(fn(state : V) -> V { return prop(state, "activeTask") }),
            ),
            (
              "selectTaskCwd",
              v(fn(state : V, task_id : V) -> V {
                return opt(lookup(prop(state, "tasks"), task_id), "cwd")
              }),
            ),
            (
              "selectTaskTodos",
              v(fn(state : V, task_id : V) -> V {
                return opt(lookup(prop(state, "tasks"), task_id), "todos")
              }),
            ),
            (
              "selectTaskInput",
              v(fn(state : V, task_id : V) -> V {
                return opt(lookup(prop(state, "tasks"), task_id), "chatInput")
              }),
            ),
            (
              "selectConversationStatus",
              v(fn(state : V, task_id : V) -> V {
                return opt(lookup(prop(state, "tasks"), task_id), "status")
              }),
            ),
            (
              "selectInputQueue",
              v(fn(state : V, task_id : V) -> V {
                let task : V = lookup(prop(state, "tasks"), task_id)
                return opt(task, "inputQueue")
              }),
            ),
            (
              "selectWebSearchEnabledForTask",
              v(fn(state : V, task_id : V) -> V {
                return opt(
                  lookup(prop(state, "tasks"), task_id),
                  "webSearchEnabled",
                )
              }),
            ),
            (
              "selectDynamicVariablesForTask",
              v(fn(state : V, task_id : V) -> V {
                let task : V = lookup(prop(state, "tasks"), task_id)
                if truthy(v(!truthy(task))) {
                  return {
                    v(0) |> ignore
                    undef()
                  }
                }
                return call(prop(api_bindings, "dependency_2"), "get", [task])
              }),
            ),
          ]),
        ),
      ]),
    ],
  )
  let source_4723 = prop(tasks_slice.val, "actions")
  set_task.val = prop(source_4723, "setTask")
  set_tasks.val = prop(source_4723, "setTasks")
  set_active_task_id.val = prop(source_4723, "setActiveTaskId")
  set_input_for_task.val = prop(source_4723, "setInputForTask")
  set_status_for_task.val = prop(source_4723, "setStatusForTask")
  add_to_input_queue_for_task.val = prop(source_4723, "addToInputQueueForTask")
  remove_from_input_queue_for_task.val = prop(
    source_4723, "removeFromInputQueueForTask",
  )
  push_event_for_task.val = prop(source_4723, "pushEventForTask")
  toggle_web_search_for_task.val = prop(source_4723, "toggleWebSearchForTask")
  add_dynamic_variables_for_task.val = prop(
    source_4723, "addDynamicVariablesForTask",
  )
  update_dynamic_variable_ranges_for_task.val = prop(
    source_4723, "updateDynamicVariableRangesForTask",
  )
  let source_5006 = prop(tasks_slice.val, "selectors")
  select_task.val = prop(source_5006, "selectTask")
  select_active_task_id.val = prop(source_5006, "selectActiveTaskId")
  select_task_input.val = prop(source_5006, "selectTaskInput")
  select_conversation_status.val = prop(source_5006, "selectConversationStatus")
  select_input_queue.val = prop(source_5006, "selectInputQueue")
  select_task_events.val = prop(source_5006, "selectTaskEvents")
  select_task_todos.val = prop(source_5006, "selectTaskTodos")
  select_task_cwd.val = prop(source_5006, "selectTaskCwd")
  select_web_search_enabled_for_task.val = prop(
    source_5006, "selectWebSearchEnabledForTask",
  )
  select_dynamic_variables_for_task.val = prop(
    source_5006, "selectDynamicVariablesForTask",
  )
  select_tasks.val = invoke(
    prop(prop(api_bindings, "dependency_0"), "createSelector"),
    [
      sequence([
        v(fn(state : V) -> V { return prop(prop(state, "tasks"), "tasks") }),
      ]),
      v(fn(tasks : V) -> V {
        return call(call(global_value("Object"), "values", [tasks]), "sort", [
          v(fn(a : V, b : V) -> V {
            return v(number(prop(b, "created")) - number(prop(a, "created")))
          }),
        ])
      }),
    ],
  )
  obj([
    ("addDynamicVariablesForTask", add_dynamic_variables_for_task.val),
    ("addToInputQueueForTask", add_to_input_queue_for_task.val),
    ("defaultTask", v(default_task)),
    ("pushEventForTask", push_event_for_task.val),
    ("removeFromInputQueueForTask", remove_from_input_queue_for_task.val),
    ("selectActiveTaskId", select_active_task_id.val),
    ("selectConversationStatus", select_conversation_status.val),
    ("selectDynamicVariablesForTask", select_dynamic_variables_for_task.val),
    ("selectInputQueue", select_input_queue.val),
    ("selectTask", select_task.val),
    ("selectTaskCwd", select_task_cwd.val),
    ("selectTaskEvents", select_task_events.val),
    ("selectTaskInput", select_task_input.val),
    ("selectTaskTodos", select_task_todos.val),
    ("selectTasks", select_tasks.val),
    ("selectWebSearchEnabledForTask", select_web_search_enabled_for_task.val),
    ("setActiveTaskId", set_active_task_id.val),
    ("setInputForTask", set_input_for_task.val),
    ("setStatusForTask", set_status_for_task.val),
    ("setTask", set_task.val),
    ("setTasks", set_tasks.val),
    ("tasksSlice", tasks_slice.val),
    ("toggleWebSearchForTask", toggle_web_search_for_task.val),
    (
      "updateDynamicVariableRangesForTask",
      update_dynamic_variable_ranges_for_task.val,
    ),
  ])
}
