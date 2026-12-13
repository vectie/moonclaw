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
  put,
  truthy,
  number,
  same,
  obj,
  without,
  merge,
  sequence,
  fallback,
  coalesce,
  then_value,
  default_value,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let reasoning_context : Ref[V] = Ref(undef())

///|
let use_reasoning : Ref[V] = Ref(undef())

///|
let k_auto_close_delay : Ref[V] = Ref(undef())

///|
let reasoning : Ref[V] = Ref(undef())

///|
let reasoning_trigger : Ref[V] = Ref(undef())

///|
let reasoning_content : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  reasoning_context.val = invoke(
    prop(prop(api_bindings, "dependency_3"), "createContext"),
    [absent],
  )
  use_reasoning.val = v(fn() -> V {
    let context : V = invoke(
      prop(prop(api_bindings, "dependency_3"), "useContext"),
      [reasoning_context.val],
    )
    if truthy(v(!truthy(context))) {
      return throw_value(
        make(global_value("Error"), [
          v("Reasoning components must be used within Reasoning"),
        ]),
      )
    }
    return context
  })
  k_auto_close_delay.val = v(1000)
  reasoning.val = invoke(prop(prop(api_bindings, "dependency_3"), "memo"), [
    v(fn(arg_0 : V) -> V {
      let group_763 : V = arg_0
      let class_name : V = prop(group_763, "className")
      let is_streaming : V = default_value(prop(group_763, "isStreaming"), () => {
        v(false)
      })
      let open_value : V = prop(group_763, "open")
      let default_open : V = default_value(prop(group_763, "defaultOpen"), () => {
        v(false)
      })
      let on_open_change : V = prop(group_763, "onOpenChange")
      let duration_prop : V = prop(group_763, "duration")
      let children : V = prop(group_763, "children")
      let props : V = without(group_763, [
        "className", "isStreaming", "open", "defaultOpen", "onOpenChange", "duration",
        "children",
      ])
      let group_933 : V = invoke(
        prop(prop(api_bindings, "dependency_1"), "useControllableState"),
        [
          obj([
            ("prop", open_value),
            ("defaultProp", default_open),
            ("onChange", on_open_change),
          ]),
        ],
      )
      let is_open : V = opt(group_933, "0")
      let set_is_open : V = opt(group_933, "1")
      let group_1075 : V = invoke(
        prop(prop(api_bindings, "dependency_1"), "useControllableState"),
        [obj([("prop", duration_prop), ("defaultProp", v(0))])],
      )
      let duration : V = opt(group_1075, "0")
      let set_duration : V = opt(group_1075, "1")
      let group_1189 : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "useState"),
        [v(false)],
      )
      let has_auto_closed_ref : V = opt(group_1189, "0")
      let set_has_auto_closed_ref : V = opt(group_1189, "1")
      let group_1258 : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "useState"),
        [absent],
      )
      let start_time : V = opt(group_1258, "0")
      let set_start_time : V = opt(group_1258, "1")
      invoke(prop(prop(api_bindings, "dependency_3"), "useEffect"), [
        v(fn() -> V {
          if truthy(is_streaming) {
            if truthy(v(same(start_time, absent))) {
              invoke(set_start_time, [call(global_value("Date"), "now", [])])
              |> ignore
            }
          } else if truthy(v(!same(start_time, absent))) {
            invoke(set_duration, [
              call(global_value("Math"), "round", [
                v(
                  (
                    number(call(global_value("Date"), "now", [])) -
                    number(start_time)
                  ) /
                  1000.0,
                ),
              ]),
            ])
            |> ignore
            invoke(set_start_time, [absent]) |> ignore
          }
          undef()
        }),
        sequence([is_streaming, start_time, set_duration]),
      ])
      |> ignore
      invoke(prop(prop(api_bindings, "dependency_3"), "useEffect"), [
        v(fn() -> V {
          if truthy(then_value(is_streaming, () => v(!truthy(is_open)))) {
            invoke(set_is_open, [v(true)]) |> ignore
          } else if truthy(
              then_value(
                then_value(
                  then_value(v(!truthy(is_streaming)), () => is_open),
                  () => v(!truthy(default_open)),
                ),
                () => v(!truthy(has_auto_closed_ref)),
              ),
            ) {
            let timer : V = invoke(global_value("setTimeout"), [
              v(fn() -> V {
                invoke(set_is_open, [v(false)]) |> ignore
                invoke(set_has_auto_closed_ref, [v(true)]) |> ignore
                undef()
              }),
              k_auto_close_delay.val,
            ])
            return v(fn() -> V {
              return invoke(global_value("clearTimeout"), [timer])
            })
          }
          undef()
        }),
        sequence([
          is_streaming, is_open, default_open, set_is_open, has_auto_closed_ref,
        ]),
      ])
      |> ignore
      let handle_open_change : V = v(fn(new_open : V) -> V {
        invoke(set_is_open, [new_open]) |> ignore
        undef()
      })
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        prop(reasoning_context.val, "Provider"),
        obj([
          (
            "value",
            obj([
              ("isStreaming", is_streaming),
              ("isOpen", is_open),
              ("setIsOpen", set_is_open),
              ("duration", duration),
            ]),
          ),
          (
            "children",
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_5"), "Collapsible"),
              merge([
                obj([
                  (
                    "className",
                    invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
                      v("not-prose mb-4"),
                      class_name,
                    ]),
                  ),
                  ("onOpenChange", handle_open_change),
                  ("open", is_open),
                ]),
                props,
                obj([("children", children)]),
              ]),
            ]),
          ),
        ]),
      ])
    }),
  ])
  reasoning_trigger.val = invoke(
    prop(prop(api_bindings, "dependency_3"), "memo"),
    [
      v(fn(arg_0 : V) -> V {
        let group_2570 : V = arg_0
        let class_name : V = prop(group_2570, "className")
        let _title : V = default_value(prop(group_2570, "title"), () => {
          v("Reasoning")
        })
        let children : V = prop(group_2570, "children")
        let props : V = without(group_2570, ["className", "title", "children"])
        let group_2659 : V = invoke(use_reasoning.val, [])
        let is_streaming : V = prop(group_2659, "isStreaming")
        let is_open : V = prop(group_2659, "isOpen")
        let duration : V = prop(group_2659, "duration")
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_5"), "CollapsibleTrigger"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
                  v("text-muted-foreground flex items-center gap-2 text-sm"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([
              (
                "children",
                coalesce(children, () => {
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                    prop(prop(api_bindings, "dependency_0"), "Fragment"),
                    obj([
                      (
                        "children",
                        sequence([
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "BrainIcon",
                              ),
                              obj([("className", v("size-4"))]),
                            ],
                          ),
                          if truthy(
                              fallback(is_streaming, () => {
                                v(same(duration, v(0)))
                              }),
                            ) {
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [v("p"), obj([("children", v("Thinking..."))])],
                            )
                          } else {
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsxs"),
                              [
                                v("p"),
                                obj([
                                  (
                                    "children",
                                    sequence([
                                      v("Thought for "),
                                      duration,
                                      v(" seconds"),
                                    ]),
                                  ),
                                ]),
                              ],
                            )
                          },
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "ChevronDownIcon",
                              ),
                              obj([
                                (
                                  "className",
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_4"),
                                      "cn",
                                    ),
                                    [
                                      v(
                                        "text-muted-foreground size-4 transition-transform",
                                      ),
                                      if truthy(is_open) {
                                        v("rotate-180")
                                      } else {
                                        v("rotate-0")
                                      },
                                    ],
                                  ),
                                ),
                              ]),
                            ],
                          ),
                        ]),
                      ),
                    ]),
                  ])
                }),
              ),
            ]),
          ]),
        ])
      }),
    ],
  )
  reasoning_content.val = invoke(
    prop(prop(api_bindings, "dependency_3"), "memo"),
    [
      v(fn(arg_0 : V) -> V {
        let group_3619 : V = arg_0
        let class_name : V = prop(group_3619, "className")
        let children : V = prop(group_3619, "children")
        let props : V = without(group_3619, ["className", "children"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_5"), "CollapsibleContent"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
                  v("mt-4 text-sm"),
                  v(
                    "data-[state=closed]:fade-out-0 data-[state=closed]:slide-out-to-top-2 data-[state=open]:slide-in-from-top-2 text-popover-foreground data-[state=closed]:animate-out data-[state=open]:animate-in outline-none",
                  ),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([
              (
                "children",
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_6"), "Response"),
                  obj([("className", v("grid gap-2")), ("children", children)]),
                ]),
              ),
            ]),
          ]),
        ])
      }),
    ],
  )
  put(reasoning.val, "displayName", v("Reasoning")) |> ignore
  put(reasoning_trigger.val, "displayName", v("ReasoningTrigger")) |> ignore
  put(reasoning_content.val, "displayName", v("ReasoningContent")) |> ignore
  obj([
    ("Reasoning", reasoning.val),
    ("ReasoningContent", reasoning_content.val),
    ("ReasoningTrigger", reasoning_trigger.val),
  ])
}
