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
  same,
  obj,
  merge,
  sequence,
  type_name,
  wait,
  promise,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let raw_base_query : Ref[V] = Ref(undef())

///|
let dynamic_base_query : Ref[V] = Ref(undef())

///|
let api_slice : Ref[V] = Ref(undef())

///|
let use_task_query : Ref[V] = Ref(undef())

///|
let use_events_query : Ref[V] = Ref(undef())

///|
let use_task_events_query : Ref[V] = Ref(undef())

///|
let use_new_task_mutation : Ref[V] = Ref(undef())

///|
let use_post_message_mutation : Ref[V] = Ref(undef())

///|
let use_post_cancel_mutation : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  raw_base_query.val = invoke(
    prop(prop(api_bindings, "dependency_0"), "fetchBaseQuery"),
    [],
  )
  dynamic_base_query.val = v(fn(args : V, api : V, extra_options : V) -> V {
    promise(() => {
      let url : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "selectUrl"), [
          call(api, "getState", []),
        ])
      })
      let url_end : V = if truthy(v(same(v(type_name(args)), v("string")))) {
        args
      } else {
        prop(args, "url")
      }
      let adjusted_url : V = v(string(url) + "/" + string(url_end))
      let adjusted_args : V = if truthy(
          v(same(v(type_name(args)), v("string"))),
        ) {
        adjusted_url
      } else {
        merge([obj([]), args, obj([("url", adjusted_url)])])
      }
      return @host.checked(() => {
        invoke(raw_base_query.val, [adjusted_args, api, extra_options])
      })
    })
  })
  api_slice.val = invoke(
    prop(prop(api_bindings, "dependency_0"), "createApi"),
    [
      obj([
        ("reducerPath", v("api")),
        ("baseQuery", dynamic_base_query.val),
        ("tagTypes", sequence([v("Tasks")])),
        (
          "endpoints",
          v(fn(builder : V) -> V {
            return obj([
              (
                "task",
                call(builder, "query", [
                  obj([
                    (
                      "query",
                      v(fn(id : V) -> V { return v("task/" + string(id)) }),
                    ),
                    (
                      "onQueryStarted",
                      v(fn(_arg : V, arg_1 : V) -> V {
                        promise(() => {
                          let group_1034 : V = arg_1
                          let query_fulfilled : V = prop(
                            group_1034, "queryFulfilled",
                          )
                          let dispatch : V = prop(group_1034, "dispatch")
                          let res : V = wait(() => query_fulfilled)
                          let task : V = prop(prop(res, "data"), "task")
                          @host.checked(() => {
                            invoke(dispatch, [
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_1"),
                                  "setTask",
                                ),
                                [task],
                              ),
                            ])
                          })
                          |> ignore
                          undef()
                        })
                      }),
                    ),
                  ]),
                ]),
              ),
              (
                "newTask",
                call(builder, "mutation", [
                  obj([
                    (
                      "query",
                      v(fn(params : V) -> V {
                        let group_1266 : V = params
                        let message : V = prop(group_1266, "message")
                        let cwd : V = prop(group_1266, "cwd")
                        let web_search : V = prop(group_1266, "web_search")
                        return obj([
                          ("url", v("task")),
                          ("method", v("POST")),
                          (
                            "body",
                            call(global_value("JSON"), "stringify", [
                              obj([
                                ("name", message),
                                ("model", v("anthropic/claude-sonnet-4.5")),
                                (
                                  "message",
                                  obj([
                                    ("role", v("user")),
                                    ("content", message),
                                  ]),
                                ),
                                ("cwd", cwd),
                                ("web_search", web_search),
                              ]),
                            ]),
                          ),
                        ])
                      }),
                    ),
                    ("invalidatesTags", sequence([v("Tasks")])),
                  ]),
                ]),
              ),
              (
                "postMessage",
                call(builder, "mutation", [
                  obj([
                    (
                      "query",
                      v(fn(arg_0 : V) -> V {
                        let group_1742 : V = arg_0
                        let task_id : V = prop(group_1742, "taskId")
                        let content : V = prop(group_1742, "content")
                        let web_search : V = prop(group_1742, "web_search")
                        return obj([
                          ("url", v("task/" + string(task_id) + "/message")),
                          ("method", v("POST")),
                          (
                            "body",
                            call(global_value("JSON"), "stringify", [
                              obj([
                                (
                                  "message",
                                  obj([
                                    ("role", v("user")),
                                    ("content", content),
                                  ]),
                                ),
                                ("web_search", web_search),
                              ]),
                            ]),
                          ),
                        ])
                      }),
                    ),
                  ]),
                ]),
              ),
              (
                "postCancel",
                call(builder, "mutation", [
                  obj([
                    (
                      "query",
                      v(fn(arg_0 : V) -> V {
                        let group_2053 : V = arg_0
                        let task_id : V = prop(group_2053, "taskId")
                        return obj([
                          ("url", v("task/" + string(task_id) + "/cancel")),
                          ("method", v("POST")),
                        ])
                      }),
                    ),
                  ]),
                ]),
              ),
              (
                "events",
                call(builder, "query", [
                  obj([
                    (
                      "queryFn",
                      v(fn() -> V {
                        return obj([
                          (
                            "data",
                            {
                              v(0) |> ignore
                              undef()
                            },
                          ),
                        ])
                      }),
                    ),
                    ("keepUnusedDataFor", v(0)),
                    (
                      "onCacheEntryAdded",
                      v(fn(_arg : V, arg_1 : V) -> V {
                        promise(() => {
                          let group_2282 : V = arg_1
                          let cache_data_loaded : V = prop(
                            group_2282, "cacheDataLoaded",
                          )
                          let cache_entry_removed : V = prop(
                            group_2282, "cacheEntryRemoved",
                          )
                          let dispatch : V = prop(group_2282, "dispatch")
                          let get_state : V = prop(group_2282, "getState")
                          let k_base_url : V = @host.checked(() => {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "selectUrl",
                              ),
                              [invoke(get_state, [])],
                            )
                          })
                          let source : V = @host.checked(() => {
                            make(global_value("EventSource"), [
                              v(string(k_base_url) + "/events"),
                            ])
                          })
                          let attempted = wrap_async(() => {
                            wait(() => cache_data_loaded) |> ignore
                            @host.checked(() => {
                              call(source, "addEventListener", [
                                v("daemon.tasks.synchronized"),
                                v(fn(event : V) -> V {
                                  let group_2622 : V = call(
                                    global_value("JSON"),
                                    "parse",
                                    [prop(event, "data")],
                                  )
                                  let tasks : V = prop(group_2622, "tasks")
                                  invoke(dispatch, [
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_1"),
                                        "setTasks",
                                      ),
                                      [tasks],
                                    ),
                                  ])
                                  |> ignore
                                  undef()
                                }),
                              ])
                            })
                            |> ignore
                            @host.checked(() => {
                              call(source, "addEventListener", [
                                v("daemon.task.changed"),
                                v(fn(event : V) -> V {
                                  let group_2841 : V = call(
                                    global_value("JSON"),
                                    "parse",
                                    [prop(event, "data")],
                                  )
                                  let task : V = prop(group_2841, "task")
                                  invoke(dispatch, [
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_1"),
                                        "setTask",
                                      ),
                                      [task],
                                    ),
                                  ])
                                  |> ignore
                                  undef()
                                }),
                              ])
                            })
                            |> ignore
                            fallthrough
                          })
                          match attempted {
                            Ok(value) =>
                              if !same(value, fallthrough) {
                                return value
                              }
                            Err(thrown) => ignore(thrown)
                          }
                          wait(() => cache_entry_removed) |> ignore
                          @host.checked(() => call(source, "close", []))
                          |> ignore
                          undef()
                        })
                      }),
                    ),
                  ]),
                ]),
              ),
              (
                "taskEvents",
                call(builder, "query", [
                  obj([
                    (
                      "queryFn",
                      v(fn() -> V {
                        return obj([
                          (
                            "data",
                            {
                              v(0) |> ignore
                              undef()
                            },
                          ),
                        ])
                      }),
                    ),
                    ("keepUnusedDataFor", v(0)),
                    (
                      "onCacheEntryAdded",
                      v(fn(id : V, arg_1 : V) -> V {
                        promise(() => {
                          let group_3178 : V = arg_1
                          let cache_data_loaded : V = prop(
                            group_3178, "cacheDataLoaded",
                          )
                          let cache_entry_removed : V = prop(
                            group_3178, "cacheEntryRemoved",
                          )
                          let dispatch : V = prop(group_3178, "dispatch")
                          let get_state : V = prop(group_3178, "getState")
                          let k_base_url : V = @host.checked(() => {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "selectUrl",
                              ),
                              [invoke(get_state, [])],
                            )
                          })
                          let source : V = @host.checked(() => {
                            make(global_value("EventSource"), [
                              v(
                                string(k_base_url) +
                                "/task/" +
                                string(id) +
                                "/events",
                              ),
                            ])
                          })
                          let attempted = wrap_async(() => {
                            wait(() => cache_data_loaded) |> ignore
                            @host.checked(() => {
                              call(source, "addEventListener", [
                                v("moonclaw"),
                                v(fn(event : V) -> V {
                                  let task_event : V = call(
                                    global_value("JSON"),
                                    "parse",
                                    [prop(event, "data")],
                                  )
                                  let data : V = prop(task_event, "desc")
                                  let variant_code = prop(data, "msg")
                                  if same(variant_code, v("AssistantMessage")) ||
                                    same(variant_code, v("PreToolCall")) ||
                                    same(variant_code, v("PostToolCall")) ||
                                    same(variant_code, v("UserMessage")) {
                                    invoke(dispatch, [
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_1"),
                                          "pushEventForTask",
                                        ),
                                        [
                                          obj([
                                            ("taskId", id),
                                            ("event", task_event),
                                          ]),
                                        ],
                                      ),
                                    ])
                                    |> ignore
                                    return undef()
                                  } else if same(
                                      variant_code,
                                      v("MessageUnqueued"),
                                    ) {
                                    invoke(dispatch, [
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_1"),
                                          "removeFromInputQueueForTask",
                                        ),
                                        [
                                          obj([
                                            ("taskId", id),
                                            (
                                              "id",
                                              prop(prop(data, "message"), "id"),
                                            ),
                                          ]),
                                        ],
                                      ),
                                    ])
                                    |> ignore
                                    return undef()
                                  }
                                  undef()
                                }),
                              ])
                            })
                            |> ignore
                            fallthrough
                          })
                          match attempted {
                            Ok(value) =>
                              if !same(value, fallthrough) {
                                return value
                              }
                            Err(thrown) => ignore(thrown)
                          }
                          wait(() => cache_entry_removed) |> ignore
                          @host.checked(() => call(source, "close", []))
                          |> ignore
                          undef()
                        })
                      }),
                    ),
                  ]),
                ]),
              ),
            ])
          }),
        ),
      ]),
    ],
  )
  let source_4288 = api_slice.val
  use_task_query.val = prop(source_4288, "useTaskQuery")
  use_events_query.val = prop(source_4288, "useEventsQuery")
  use_task_events_query.val = prop(source_4288, "useTaskEventsQuery")
  use_new_task_mutation.val = prop(source_4288, "useNewTaskMutation")
  use_post_message_mutation.val = prop(source_4288, "usePostMessageMutation")
  use_post_cancel_mutation.val = prop(source_4288, "usePostCancelMutation")
  obj([
    ("apiSlice", api_slice.val),
    ("useEventsQuery", use_events_query.val),
    ("useNewTaskMutation", use_new_task_mutation.val),
    ("usePostCancelMutation", use_post_cancel_mutation.val),
    ("usePostMessageMutation", use_post_message_mutation.val),
    ("useTaskEventsQuery", use_task_events_query.val),
    ("useTaskQuery", use_task_query.val),
  ])
}
