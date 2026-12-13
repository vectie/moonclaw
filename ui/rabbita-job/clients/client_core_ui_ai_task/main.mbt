///|
using @host {
  type V,
  v,
  prop,
  undef,
  invoke,
  obj,
  without,
  merge,
  sequence,
  coalesce,
  default_value,
}

///|
let api_bindings : V = obj([])

///|
let task_item_file : Ref[V] = Ref(undef())

///|
let task_item : Ref[V] = Ref(undef())

///|
let task : Ref[V] = Ref(undef())

///|
let task_trigger : Ref[V] = Ref(undef())

///|
let task_content : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  task_item_file.val = v(fn(arg_0 : V) -> V {
    let group_282 : V = arg_0
    let children : V = prop(group_282, "children")
    let class_name : V = prop(group_282, "className")
    let props : V = without(group_282, ["children", "className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v(
                "bg-secondary text-foreground inline-flex items-center gap-1 rounded-md border px-1.5 py-0.5 text-xs",
              ),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([("children", children)]),
      ]),
    ])
  })
  task_item.val = v(fn(arg_0 : V) -> V {
    let group_563 : V = arg_0
    let children : V = prop(group_563, "children")
    let class_name : V = prop(group_563, "className")
    let props : V = without(group_563, ["children", "className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v("text-muted-foreground text-sm"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([("children", children)]),
      ]),
    ])
  })
  task.val = v(fn(arg_0 : V) -> V {
    let group_726 : V = arg_0
    let default_open : V = default_value(prop(group_726, "defaultOpen"), () => {
      v(true)
    })
    let class_name : V = prop(group_726, "className")
    let props : V = without(group_726, ["defaultOpen", "className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_3"), "Collapsible"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v(
                "data-[state=closed]:fade-out-0 data-[state=closed]:slide-out-to-top-2 data-[state=open]:slide-in-from-top-2 data-[state=closed]:animate-out data-[state=open]:animate-in",
              ),
              class_name,
            ]),
          ),
          ("defaultOpen", default_open),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  task_trigger.val = v(fn(arg_0 : V) -> V {
    let group_1098 : V = arg_0
    let children : V = prop(group_1098, "children")
    let class_name : V = prop(group_1098, "className")
    let title : V = prop(group_1098, "title")
    let props : V = without(group_1098, ["children", "className", "title"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_3"), "CollapsibleTrigger"),
      merge([
        obj([
          ("asChild", v(true)),
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v("group"),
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
                v("div"),
                obj([
                  (
                    "className",
                    v(
                      "text-muted-foreground hover:text-foreground flex cursor-pointer items-center gap-2",
                    ),
                  ),
                  (
                    "children",
                    sequence([
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(prop(api_bindings, "dependency_1"), "SearchIcon"),
                        obj([("className", v("size-4"))]),
                      ]),
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        v("p"),
                        obj([("className", v("text-sm")), ("children", title)]),
                      ]),
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(
                          prop(api_bindings, "dependency_1"),
                          "ChevronDownIcon",
                        ),
                        obj([
                          (
                            "className",
                            v(
                              "size-4 transition-transform group-data-[state=open]:rotate-180",
                            ),
                          ),
                        ]),
                      ]),
                    ]),
                  ),
                ]),
              ])
            }),
          ),
        ]),
      ]),
    ])
  })
  task_content.val = v(fn(arg_0 : V) -> V {
    let group_1695 : V = arg_0
    let children : V = prop(group_1695, "children")
    let class_name : V = prop(group_1695, "className")
    let props : V = without(group_1695, ["children", "className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_3"), "CollapsibleContent"),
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
        obj([
          (
            "children",
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("div"),
              obj([
                ("className", v("border-muted mt-4 space-y-2 border-l-2 pl-4")),
                ("children", children),
              ]),
            ]),
          ),
        ]),
      ]),
    ])
  })
  obj([
    ("Task", task.val),
    ("TaskContent", task_content.val),
    ("TaskItem", task_item.val),
    ("TaskItemFile", task_item_file.val),
    ("TaskTrigger", task_trigger.val),
  ])
}
