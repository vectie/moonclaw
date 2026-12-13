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
}

///|
let api_bindings : V = obj([])

///|
let sources : Ref[V] = Ref(undef())

///|
let sources_trigger : Ref[V] = Ref(undef())

///|
let sources_content : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  sources.val = v(fn(arg_0 : V) -> V {
    let group_285 : V = arg_0
    let class_name : V = prop(group_285, "className")
    let props : V = without(group_285, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_3"), "Collapsible"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v("not-prose text-primary mb-4 text-xs"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  sources_trigger.val = v(fn(arg_0 : V) -> V {
    let group_466 : V = arg_0
    let _class_name : V = prop(group_466, "className")
    let count : V = prop(group_466, "count")
    let children : V = prop(group_466, "children")
    let props : V = without(group_466, ["className", "count", "children"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_3"), "CollapsibleTrigger"),
      merge([
        obj([("className", v("flex items-center gap-2"))]),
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
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                        v("p"),
                        obj([
                          ("className", v("font-medium")),
                          (
                            "children",
                            sequence([v("Used "), count, v(" sources")]),
                          ),
                        ]),
                      ]),
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(
                          prop(api_bindings, "dependency_1"),
                          "ChevronDownIcon",
                        ),
                        obj([("className", v("h-4 w-4"))]),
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
  sources_content.val = v(fn(arg_0 : V) -> V {
    let group_889 : V = arg_0
    let class_name : V = prop(group_889, "className")
    let props : V = without(group_889, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_3"), "CollapsibleContent"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
              v("mt-3 flex w-fit flex-col gap-2"),
              v(
                "data-[state=closed]:fade-out-0 data-[state=closed]:slide-out-to-top-2 data-[state=open]:slide-in-from-top-2 data-[state=closed]:animate-out data-[state=open]:animate-in outline-none",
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
  source.val = v(fn(arg_0 : V) -> V {
    let group_1277 : V = arg_0
    let href : V = prop(group_1277, "href")
    let title : V = prop(group_1277, "title")
    let children : V = prop(group_1277, "children")
    let props : V = without(group_1277, ["href", "title", "children"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("a"),
      merge([
        obj([
          ("className", v("flex items-center gap-2")),
          ("href", href),
          ("rel", v("noreferrer")),
          ("target", v("_blank")),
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
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(prop(api_bindings, "dependency_1"), "BookIcon"),
                        obj([("className", v("h-4 w-4"))]),
                      ]),
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        v("span"),
                        obj([
                          ("className", v("block font-medium")),
                          ("children", title),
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
  obj([
    ("Source", source.val),
    ("Sources", sources.val),
    ("SourcesContent", sources_content.val),
    ("SourcesTrigger", sources_trigger.val),
  ])
}
