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
  without,
  merge,
  sequence,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_invoke,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let web_preview_context : Ref[V] = Ref(undef())

///|
let use_web_preview : Ref[V] = Ref(undef())

///|
let web_preview : Ref[V] = Ref(undef())

///|
let web_preview_navigation : Ref[V] = Ref(undef())

///|
let web_preview_navigation_button : Ref[V] = Ref(undef())

///|
let web_preview_url : Ref[V] = Ref(undef())

///|
let web_preview_body : Ref[V] = Ref(undef())

///|
let web_preview_console : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  web_preview_context.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "createContext"),
    [absent],
  )
  use_web_preview.val = v(fn() -> V {
    let context : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useContext"),
      [web_preview_context.val],
    )
    if truthy(v(!truthy(context))) {
      return throw_value(
        make(global_value("Error"), [
          v("WebPreview components must be used within a WebPreview"),
        ]),
      )
    }
    return context
  })
  web_preview.val = v(fn(arg_0 : V) -> V {
    let group_751 : V = arg_0
    let class_name : V = prop(group_751, "className")
    let children : V = prop(group_751, "children")
    let default_url : V = default_value(prop(group_751, "defaultUrl"), () => {
      v("")
    })
    let on_url_change : V = prop(group_751, "onUrlChange")
    let props : V = without(group_751, [
      "className", "children", "defaultUrl", "onUrlChange",
    ])
    let group_839 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useState"),
      [default_url],
    )
    let url : V = opt(group_839, "0")
    let set_url : V = opt(group_839, "1")
    let group_885 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useState"),
      [v(false)],
    )
    let console_open : V = opt(group_885, "0")
    let set_console_open : V = opt(group_885, "1")
    let handle_url_change : V = v(fn(new_url : V) -> V {
      invoke(set_url, [new_url]) |> ignore
      optional_invoke(on_url_change, [new_url]) |> ignore
      undef()
    })
    let context_value : V = obj([
      ("url", url),
      ("setUrl", handle_url_change),
      ("consoleOpen", console_open),
      ("setConsoleOpen", set_console_open),
    ])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(web_preview_context.val, "Provider"),
      obj([
        ("value", context_value),
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("div"),
            merge([
              obj([
                (
                  "className",
                  invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                    v("bg-card flex size-full flex-col rounded-lg border"),
                    class_name,
                  ]),
                ),
              ]),
              props,
              obj([("children", children)]),
            ]),
          ]),
        ),
      ]),
    ])
  })
  web_preview_navigation.val = v(fn(arg_0 : V) -> V {
    let group_1445 : V = arg_0
    let class_name : V = prop(group_1445, "className")
    let children : V = prop(group_1445, "children")
    let props : V = without(group_1445, ["className", "children"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("flex items-center gap-1 border-b p-2"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([("children", children)]),
      ]),
    ])
  })
  web_preview_navigation_button.val = v(fn(arg_0 : V) -> V {
    let group_1663 : V = arg_0
    let on_click : V = prop(group_1663, "onClick")
    let disabled : V = prop(group_1663, "disabled")
    let tooltip : V = prop(group_1663, "tooltip")
    let children : V = prop(group_1663, "children")
    let props : V = without(group_1663, [
      "onClick", "disabled", "tooltip", "children",
    ])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_7"), "TooltipProvider"),
      obj([
        (
          "children",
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
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [
                            prop(prop(api_bindings, "dependency_4"), "Button"),
                            merge([
                              obj([
                                (
                                  "className",
                                  v("hover:text-foreground h-8 w-8 p-0"),
                                ),
                                ("disabled", disabled),
                                ("onClick", on_click),
                                ("size", v("sm")),
                                ("variant", v("ghost")),
                              ]),
                              props,
                              obj([("children", children)]),
                            ]),
                          ],
                        ),
                      ),
                    ]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_7"), "TooltipContent"),
                    obj([
                      (
                        "children",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [v("p"), obj([("children", tooltip)])],
                        ),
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
  })
  web_preview_url.val = v(fn(arg_0 : V) -> V {
    let group_2230 : V = arg_0
    let value : V = prop(group_2230, "value")
    let on_change : V = prop(group_2230, "onChange")
    let on_key_down : V = prop(group_2230, "onKeyDown")
    let props : V = without(group_2230, ["value", "onChange", "onKeyDown"])
    let group_2293 : V = invoke(use_web_preview.val, [])
    let url : V = prop(group_2293, "url")
    let set_url : V = prop(group_2293, "setUrl")
    let handle_key_down : V = v(fn(event : V) -> V {
      if truthy(prop(prop(event, "nativeEvent"), "isComposing")) {
        optional_invoke(on_key_down, [event]) |> ignore
        return undef()
      }
      if truthy(v(same(prop(event, "key"), v("Enter")))) {
        let target : V = prop(event, "target")
        invoke(set_url, [prop(target, "value")]) |> ignore
      }
      optional_invoke(on_key_down, [event]) |> ignore
      undef()
    })
    let handle_change : V = v(fn(event : V) -> V {
      optional_invoke(on_change, [event]) |> ignore
      undef()
    })
    if truthy(then_value(v(!truthy(on_change)), () => v(!truthy(value)))) {
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        prop(prop(api_bindings, "dependency_6"), "Input"),
        merge([
          obj([
            ("className", v("h-8 flex-1 text-sm")),
            ("defaultValue", url),
            ("onKeyDown", handle_key_down),
            ("placeholder", v("Enter URL...")),
          ]),
          props,
          obj([]),
        ]),
      ])
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_6"), "Input"),
      merge([
        obj([
          ("className", v("h-8 flex-1 text-sm")),
          ("onChange", handle_change),
          ("onKeyDown", handle_key_down),
          ("placeholder", v("Enter URL...")),
          ("value", coalesce(value, () => url)),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  web_preview_body.val = v(fn(arg_0 : V) -> V {
    let group_3167 : V = arg_0
    let class_name : V = prop(group_3167, "className")
    let loading : V = prop(group_3167, "loading")
    let src : V = prop(group_3167, "src")
    let props : V = without(group_3167, ["className", "loading", "src"])
    let group_3227 : V = invoke(use_web_preview.val, [])
    let url : V = prop(group_3227, "url")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      v("div"),
      obj([
        ("className", v("flex-1")),
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("iframe"),
              merge([
                obj([
                  (
                    "className",
                    invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                      v("size-full"),
                      class_name,
                    ]),
                  ),
                  (
                    "sandbox",
                    v(
                      "allow-scripts allow-same-origin allow-forms allow-popups allow-presentation",
                    ),
                  ),
                  (
                    "src",
                    fallback(coalesce(src, () => url), () => {
                      v(0) |> ignore
                      undef()
                    }),
                  ),
                  ("title", v("Preview")),
                ]),
                props,
                obj([]),
              ]),
            ]),
            loading,
          ]),
        ),
      ]),
    ])
  })
  web_preview_console.val = v(fn(arg_0 : V) -> V {
    let group_3663 : V = arg_0
    let class_name : V = prop(group_3663, "className")
    let logs : V = default_value(prop(group_3663, "logs"), () => sequence([]))
    let children : V = prop(group_3663, "children")
    let props : V = without(group_3663, ["className", "logs", "children"])
    let group_3730 : V = invoke(use_web_preview.val, [])
    let console_open : V = prop(group_3730, "consoleOpen")
    let set_console_open : V = prop(group_3730, "setConsoleOpen")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_5"), "Collapsible"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("bg-muted/50 border-t font-mono text-sm"),
              class_name,
            ]),
          ),
          ("onOpenChange", set_console_open),
          ("open", console_open),
        ]),
        props,
        obj([
          (
            "children",
            sequence([
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_5"), "CollapsibleTrigger"),
                obj([
                  ("asChild", v(true)),
                  (
                    "children",
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                      prop(prop(api_bindings, "dependency_4"), "Button"),
                      obj([
                        (
                          "className",
                          v(
                            "hover:bg-muted/50 flex w-full items-center justify-between p-4 text-left font-medium",
                          ),
                        ),
                        ("variant", v("ghost")),
                        (
                          "children",
                          sequence([
                            v("Console"),
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                prop(
                                  prop(api_bindings, "dependency_1"),
                                  "ChevronDownIcon",
                                ),
                                obj([
                                  (
                                    "className",
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_3"),
                                        "cn",
                                      ),
                                      [
                                        v(
                                          "h-4 w-4 transition-transform duration-200",
                                        ),
                                        then_value(console_open, () => {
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
                  ),
                ]),
              ]),
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_5"), "CollapsibleContent"),
                obj([
                  (
                    "className",
                    invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                      v("px-4 pb-4"),
                      v(
                        "data-[state=closed]:fade-out-0 data-[state=open]:fade-in-0 data-[state=closed]:zoom-out-95 data-[state=open]:zoom-in-95 data-[side=bottom]:slide-in-from-top-2 data-[side=left]:slide-in-from-right-2 data-[side=right]:slide-in-from-left-2 data-[side=top]:slide-in-from-bottom-2 data-[state=closed]:animate-out data-[state=open]:animate-in outline-none",
                      ),
                    ]),
                  ),
                  (
                    "children",
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                      v("div"),
                      obj([
                        ("className", v("max-h-48 space-y-1 overflow-y-auto")),
                        (
                          "children",
                          sequence([
                            if truthy(v(same(prop(logs, "length"), v(0)))) {
                              invoke(
                                prop(prop(api_bindings, "dependency_0"), "jsx"),
                                [
                                  v("p"),
                                  obj([
                                    ("className", v("text-muted-foreground")),
                                    ("children", v("No console output")),
                                  ]),
                                ],
                              )
                            } else {
                              call(logs, "map", [
                                v(fn(log : V, index : V) -> V {
                                  return invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsxs",
                                    ),
                                    [
                                      v("div"),
                                      obj([
                                        (
                                          "className",
                                          invoke(
                                            prop(
                                              prop(api_bindings, "dependency_3"),
                                              "cn",
                                            ),
                                            [
                                              v("text-xs"),
                                              then_value(
                                                v(
                                                  same(
                                                    prop(log, "level"),
                                                    v("error"),
                                                  ),
                                                ),
                                                () => v("text-destructive"),
                                              ),
                                              then_value(
                                                v(
                                                  same(
                                                    prop(log, "level"),
                                                    v("warn"),
                                                  ),
                                                ),
                                                () => v("text-yellow-600"),
                                              ),
                                              then_value(
                                                v(
                                                  same(
                                                    prop(log, "level"),
                                                    v("log"),
                                                  ),
                                                ),
                                                () => v("text-foreground"),
                                              ),
                                            ],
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
                                                "jsx",
                                              ),
                                              [
                                                v("span"),
                                                obj([
                                                  (
                                                    "className",
                                                    v("text-muted-foreground"),
                                                  ),
                                                  (
                                                    "children",
                                                    call(
                                                      prop(log, "timestamp"),
                                                      "toLocaleTimeString",
                                                      [],
                                                    ),
                                                  ),
                                                ]),
                                              ],
                                            ),
                                            v(" "),
                                            prop(log, "message"),
                                          ]),
                                        ),
                                      ]),
                                      v(
                                        string(
                                          call(
                                            prop(log, "timestamp"),
                                            "getTime",
                                            [],
                                          ),
                                        ) +
                                        "-" +
                                        string(index),
                                      ),
                                    ],
                                  )
                                }),
                              ])
                            },
                            children,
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
    ])
  })
  obj([
    ("WebPreview", web_preview.val),
    ("WebPreviewBody", web_preview_body.val),
    ("WebPreviewConsole", web_preview_console.val),
    ("WebPreviewNavigation", web_preview_navigation.val),
    ("WebPreviewNavigationButton", web_preview_navigation_button.val),
    ("WebPreviewUrl", web_preview_url.val),
  ])
}
