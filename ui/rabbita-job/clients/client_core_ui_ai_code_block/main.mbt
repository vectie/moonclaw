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
  type_name,
  wait,
  promise,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let code_block_context : Ref[V] = Ref(undef())

///|
let code_block : Ref[V] = Ref(undef())

///|
let code_block_copy_button : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  code_block_context.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "createContext"),
    [obj([("code", v(""))])],
  )
  code_block.val = v(fn(arg_0 : V) -> V {
    let group_491 : V = arg_0
    let code : V = prop(group_491, "code")
    let language : V = prop(group_491, "language")
    let show_line_numbers : V = default_value(
      prop(group_491, "showLineNumbers"),
      () => v(false),
    )
    let class_name : V = prop(group_491, "className")
    let children : V = prop(group_491, "children")
    let props : V = without(group_491, [
      "code", "language", "showLineNumbers", "className", "children",
    ])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(code_block_context.val, "Provider"),
      obj([
        ("value", obj([("code", code)])),
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("div"),
            merge([
              obj([
                (
                  "className",
                  invoke(prop(prop(api_bindings, "dependency_5"), "cn"), [
                    v(
                      "bg-background text-foreground relative w-full overflow-hidden rounded-md border",
                    ),
                    class_name,
                  ]),
                ),
              ]),
              props,
              obj([
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                    v("div"),
                    obj([
                      ("className", v("relative")),
                      (
                        "children",
                        sequence([
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(prop(api_bindings, "dependency_3"), "Prism"),
                              obj([
                                ("className", v("overflow-hidden dark:hidden")),
                                (
                                  "codeTagProps",
                                  obj([("className", v("font-mono text-sm"))]),
                                ),
                                (
                                  "customStyle",
                                  obj([
                                    ("margin", v(0)),
                                    ("padding", v("1rem")),
                                    ("fontSize", v("0.875rem")),
                                    ("background", v("hsl(var(--background))")),
                                    ("color", v("hsl(var(--foreground))")),
                                  ]),
                                ),
                                ("language", language),
                                (
                                  "lineNumberStyle",
                                  obj([
                                    ("color", v("hsl(var(--muted-foreground))")),
                                    ("paddingRight", v("1rem")),
                                    ("minWidth", v("2.5rem")),
                                  ]),
                                ),
                                ("showLineNumbers", show_line_numbers),
                                (
                                  "style",
                                  prop(
                                    prop(api_bindings, "dependency_4"),
                                    "oneLight",
                                  ),
                                ),
                                ("children", code),
                              ]),
                            ],
                          ),
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [
                              prop(prop(api_bindings, "dependency_3"), "Prism"),
                              obj([
                                (
                                  "className",
                                  v("hidden overflow-hidden dark:block"),
                                ),
                                (
                                  "codeTagProps",
                                  obj([("className", v("font-mono text-sm"))]),
                                ),
                                (
                                  "customStyle",
                                  obj([
                                    ("margin", v(0)),
                                    ("padding", v("1rem")),
                                    ("fontSize", v("0.875rem")),
                                    ("background", v("hsl(var(--background))")),
                                    ("color", v("hsl(var(--foreground))")),
                                  ]),
                                ),
                                ("language", language),
                                (
                                  "lineNumberStyle",
                                  obj([
                                    ("color", v("hsl(var(--muted-foreground))")),
                                    ("paddingRight", v("1rem")),
                                    ("minWidth", v("2.5rem")),
                                  ]),
                                ),
                                ("showLineNumbers", show_line_numbers),
                                (
                                  "style",
                                  prop(
                                    prop(api_bindings, "dependency_4"),
                                    "oneDark",
                                  ),
                                ),
                                ("children", code),
                              ]),
                            ],
                          ),
                          then_value(children, () => {
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                v("div"),
                                obj([
                                  (
                                    "className",
                                    v(
                                      "absolute top-2 right-2 flex items-center gap-2",
                                    ),
                                  ),
                                  ("children", children),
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
          ]),
        ),
      ]),
    ])
  })
  code_block_copy_button.val = v(fn(arg_0 : V) -> V {
    let group_2473 : V = arg_0
    let on_copy : V = prop(group_2473, "onCopy")
    let on_error : V = prop(group_2473, "onError")
    let timeout : V = default_value(prop(group_2473, "timeout"), () => v(2000))
    let children : V = prop(group_2473, "children")
    let class_name : V = prop(group_2473, "className")
    let props : V = without(group_2473, [
      "onCopy", "onError", "timeout", "children", "className",
    ])
    let group_2565 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useState"),
      [v(false)],
    )
    let is_copied : V = opt(group_2565, "0")
    let set_is_copied : V = opt(group_2565, "1")
    let group_2616 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useContext"),
      [code_block_context.val],
    )
    let code : V = prop(group_2616, "code")
    let copy_to_clipboard : V = v(fn() -> V {
      promise(() => {
        if truthy(
            fallback(
              v(same(v(type_name(global_value("window"))), v("undefined"))),
              () => {
                v(
                  !truthy(
                    prop(
                      prop(global_value("navigator"), "clipboard"),
                      "writeText",
                    ),
                  ),
                )
              },
            ),
          ) {
          @host.checked(() => {
            optional_invoke(on_error, [
              make(global_value("Error"), [v("Clipboard API not available")]),
            ])
          })
          |> ignore
          return undef()
        }
        let attempted = wrap_async(() => {
          wait(() => {
            call(prop(global_value("navigator"), "clipboard"), "writeText", [
              code,
            ])
          })
          |> ignore
          @host.checked(() => invoke(set_is_copied, [v(true)])) |> ignore
          @host.checked(() => optional_invoke(on_copy, [])) |> ignore
          @host.checked(() => {
            invoke(global_value("setTimeout"), [
              v(fn() -> V { return invoke(set_is_copied, [v(false)]) }),
              timeout,
            ])
          })
          |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            @host.checked(() => optional_invoke(on_error, [error_value]))
            |> ignore
          }
        }
        undef()
      })
    })
    let icon : V = if truthy(is_copied) {
      prop(prop(api_bindings, "dependency_1"), "CheckIcon")
    } else {
      prop(prop(api_bindings, "dependency_1"), "CopyIcon")
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_6"), "Button"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_5"), "cn"), [
              v("shrink-0"),
              class_name,
            ]),
          ),
          ("onClick", copy_to_clipboard),
          ("size", v("icon")),
          ("variant", v("ghost")),
        ]),
        props,
        obj([
          (
            "children",
            coalesce(children, () => {
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                icon,
                obj([("size", v(14))]),
              ])
            }),
          ),
        ]),
      ]),
    ])
  })
  obj([
    ("CodeBlock", code_block.val),
    ("CodeBlockCopyButton", code_block_copy_button.val),
  ])
}
