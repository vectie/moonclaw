///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  lookup,
  truthy,
  obj,
  without,
  merge,
  sequence,
  fallback,
  then_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let tool : Ref[V] = Ref(undef())

///|
let get_status_badge : Ref[V] = Ref(undef())

///|
let tool_header : Ref[V] = Ref(undef())

///|
let tool_content : Ref[V] = Ref(undef())

///|
let tool_input : Ref[V] = Ref(undef())

///|
let tool_output : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  tool.val = v(fn(arg_0 : V) -> V {
    let group_419 : V = arg_0
    let class_name : V = prop(group_419, "className")
    let props : V = without(group_419, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_4"), "Collapsible"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v("not-prose mb-4 w-full rounded-md border"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  get_status_badge.val = v(fn(status : V) -> V {
    let labels : V = obj([
      ("input-streaming", v("Pending")),
      ("input-available", v("Running")),
      ("output-available", v("Completed")),
      ("output-error", v("Error")),
    ])
    let icons : V = obj([
      (
        "input-streaming",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "CircleIcon"),
          obj([("className", v("size-4"))]),
        ]),
      ),
      (
        "input-available",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "ClockIcon"),
          obj([("className", v("size-4 animate-pulse"))]),
        ]),
      ),
      (
        "output-available",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "CheckCircleIcon"),
          obj([("className", v("size-4 text-green-600"))]),
        ]),
      ),
      (
        "output-error",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "XCircleIcon"),
          obj([("className", v("size-4 text-red-600"))]),
        ]),
      ),
    ])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_3"), "Badge"),
      obj([
        ("className", v("rounded-full text-xs")),
        ("variant", v("secondary")),
        ("children", sequence([lookup(icons, status), lookup(labels, status)])),
      ]),
    ])
  })
  tool_header.val = v(fn(arg_0 : V) -> V {
    let group_1342 : V = arg_0
    let class_name : V = prop(group_1342, "className")
    let type_value : V = prop(group_1342, "type")
    let state : V = prop(group_1342, "state")
    let props : V = without(group_1342, ["className", "type", "state"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_4"), "CollapsibleTrigger"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v("group flex w-full items-center justify-between gap-4 p-3"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([
          (
            "children",
            sequence([
              invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                v("div"),
                obj([
                  ("className", v("flex items-center gap-2 overflow-x-hidden")),
                  (
                    "children",
                    sequence([
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(prop(api_bindings, "dependency_1"), "WrenchIcon"),
                        obj([
                          (
                            "className",
                            v("text-muted-foreground size-4 shrink-0"),
                          ),
                        ]),
                      ]),
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        v("span"),
                        obj([
                          ("className", v("text-sm font-medium")),
                          ("children", type_value),
                        ]),
                      ]),
                      invoke(get_status_badge.val, [state]),
                    ]),
                  ),
                ]),
              ]),
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_1"), "ChevronRightIcon"),
                obj([
                  (
                    "className",
                    v(
                      "text-muted-foreground size-4 transition-transform group-data-[state=open]:rotate-90",
                    ),
                  ),
                ]),
              ]),
            ]),
          ),
        ]),
      ]),
    ])
  })
  tool_content.val = v(fn(arg_0 : V) -> V {
    let group_2091 : V = arg_0
    let class_name : V = prop(group_2091, "className")
    let props : V = without(group_2091, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_4"), "CollapsibleContent"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v(
                "data-[state=closed]:fade-out-0 data-[state=closed]:slide-out-to-top-2 data-[state=open]:slide-in-from-top-2 text-popover-foreground data-[state=closed]:animate-out data-[state=open]:animate-in outline-none",
              ),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  tool_input.val = v(fn(arg_0 : V) -> V {
    let group_2462 : V = arg_0
    let class_name : V = prop(group_2462, "className")
    let input : V = prop(group_2462, "input")
    let props : V = without(group_2462, ["className", "input"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v("space-y-2 overflow-hidden p-4"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([
          (
            "children",
            sequence([
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                v("h4"),
                obj([
                  (
                    "className",
                    v(
                      "text-muted-foreground text-xs font-medium tracking-wide uppercase",
                    ),
                  ),
                  ("children", v("Parameters")),
                ]),
              ]),
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                v("div"),
                obj([
                  ("className", v("bg-muted/50 rounded-md")),
                  (
                    "children",
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      prop(prop(api_bindings, "dependency_5"), "CodeBlock"),
                      obj([
                        (
                          "code",
                          call(global_value("JSON"), "stringify", [
                            input,
                            absent,
                            v(2),
                          ]),
                        ),
                        ("language", v("json")),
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
  tool_output.val = v(fn(arg_0 : V) -> V {
    let group_2943 : V = arg_0
    let class_name : V = prop(group_2943, "className")
    let output : V = prop(group_2943, "output")
    let error_text : V = prop(group_2943, "errorText")
    let props : V = without(group_2943, ["className", "output", "errorText"])
    if truthy(v(!truthy(fallback(output, () => error_text)))) {
      return absent
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v("space-y-2 p-4"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([
          (
            "children",
            sequence([
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                v("h4"),
                obj([
                  (
                    "className",
                    v(
                      "text-muted-foreground text-xs font-medium tracking-wide uppercase",
                    ),
                  ),
                  (
                    "children",
                    if truthy(error_text) {
                      v("Error")
                    } else {
                      v("Result")
                    },
                  ),
                ]),
              ]),
              invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                v("div"),
                obj([
                  (
                    "className",
                    invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
                      v("overflow-x-auto rounded-md text-xs [&_table]:w-full"),
                      if truthy(error_text) {
                        v("bg-destructive/10 text-destructive")
                      } else {
                        v("bg-muted/50 text-foreground")
                      },
                    ]),
                  ),
                  (
                    "children",
                    sequence([
                      then_value(error_text, () => {
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [v("div"), obj([("children", error_text)])],
                        )
                      }),
                      then_value(output, () => {
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [v("div"), obj([("children", output)])],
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
    ])
  })
  obj([
    ("Tool", tool.val),
    ("ToolContent", tool_content.val),
    ("ToolHeader", tool_header.val),
    ("ToolInput", tool_input.val),
    ("ToolOutput", tool_output.val),
  ])
}
