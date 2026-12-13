///|
using @host {
  type V,
  v,
  prop,
  invoke,
  same,
  obj,
  without,
  merge,
  sequence,
  then_value,
  default_value,
}

///|
let api_bindings : V = obj([])

///|
fn sheet(arg_0 : V) -> V {
  let group_210 : V = arg_0
  let props : V = without(group_210, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Root"),
    merge([obj([("data-slot", v("sheet"))]), props, obj([])]),
  ])
}

///|
fn sheet_trigger(arg_0 : V) -> V {
  let group_337 : V = arg_0
  let props : V = without(group_337, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Trigger"),
    merge([obj([("data-slot", v("sheet-trigger"))]), props, obj([])]),
  ])
}

///|
fn sheet_close(arg_0 : V) -> V {
  let group_475 : V = arg_0
  let props : V = without(group_475, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Close"),
    merge([obj([("data-slot", v("sheet-close"))]), props, obj([])]),
  ])
}

///|
fn sheet_portal(arg_0 : V) -> V {
  let group_610 : V = arg_0
  let props : V = without(group_610, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Portal"),
    merge([obj([("data-slot", v("sheet-portal"))]), props, obj([])]),
  ])
}

///|
fn sheet_overlay(arg_0 : V) -> V {
  let group_748 : V = arg_0
  let class_name : V = prop(group_748, "className")
  let props : V = without(group_748, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Overlay"),
    merge([
      obj([
        ("data-slot", v("sheet-overlay")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v(
              "data-[state=open]:animate-in data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=open]:fade-in-0 fixed inset-0 z-50 bg-black/50",
            ),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([]),
    ]),
  ])
}

///|
fn sheet_content(arg_0 : V) -> V {
  let group_1139 : V = arg_0
  let class_name : V = prop(group_1139, "className")
  let children : V = prop(group_1139, "children")
  let side : V = default_value(prop(group_1139, "side"), () => v("right"))
  let props : V = without(group_1139, ["className", "children", "side"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    v(sheet_portal),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v(sheet_overlay),
            obj([]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            prop(prop(api_bindings, "dependency_1"), "Content"),
            merge([
              obj([
                ("data-slot", v("sheet-content")),
                (
                  "className",
                  invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                    v(
                      "bg-background data-[state=open]:animate-in data-[state=closed]:animate-out fixed z-50 flex flex-col gap-4 shadow-lg transition ease-in-out data-[state=closed]:duration-300 data-[state=open]:duration-500",
                    ),
                    then_value(v(same(side, v("right"))), () => {
                      v(
                        "data-[state=closed]:slide-out-to-right data-[state=open]:slide-in-from-right inset-y-0 right-0 h-full w-3/4 border-l sm:max-w-sm",
                      )
                    }),
                    then_value(v(same(side, v("left"))), () => {
                      v(
                        "data-[state=closed]:slide-out-to-left data-[state=open]:slide-in-from-left inset-y-0 left-0 h-full w-3/4 border-r sm:max-w-sm",
                      )
                    }),
                    then_value(v(same(side, v("top"))), () => {
                      v(
                        "data-[state=closed]:slide-out-to-top data-[state=open]:slide-in-from-top inset-x-0 top-0 h-auto border-b",
                      )
                    }),
                    then_value(v(same(side, v("bottom"))), () => {
                      v(
                        "data-[state=closed]:slide-out-to-bottom data-[state=open]:slide-in-from-bottom inset-x-0 bottom-0 h-auto border-t",
                      )
                    }),
                    class_name,
                  ]),
                ),
              ]),
              props,
              obj([
                (
                  "children",
                  sequence([
                    children,
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                      prop(prop(api_bindings, "dependency_1"), "Close"),
                      obj([
                        (
                          "className",
                          v(
                            "ring-offset-background focus:ring-ring data-[state=open]:bg-secondary absolute top-4 right-4 rounded-xs opacity-70 transition-opacity hover:opacity-100 focus:ring-2 focus:ring-offset-2 focus:outline-hidden disabled:pointer-events-none",
                          ),
                        ),
                        (
                          "children",
                          sequence([
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                prop(
                                  prop(api_bindings, "dependency_2"),
                                  "XIcon",
                                ),
                                obj([("className", v("size-4"))]),
                              ],
                            ),
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [
                                v("span"),
                                obj([
                                  ("className", v("sr-only")),
                                  ("children", v("Close")),
                                ]),
                              ],
                            ),
                          ]),
                        ),
                      ]),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn sheet_header(arg_0 : V) -> V {
  let group_2870 : V = arg_0
  let class_name : V = prop(group_2870, "className")
  let props : V = without(group_2870, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("sheet-header")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("flex flex-col gap-1.5 p-4"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([]),
    ]),
  ])
}

///|
fn sheet_footer(arg_0 : V) -> V {
  let group_3089 : V = arg_0
  let class_name : V = prop(group_3089, "className")
  let props : V = without(group_3089, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("sheet-footer")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("mt-auto flex flex-col gap-2 p-4"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([]),
    ]),
  ])
}

///|
fn sheet_title(arg_0 : V) -> V {
  let group_3313 : V = arg_0
  let class_name : V = prop(group_3313, "className")
  let props : V = without(group_3313, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Title"),
    merge([
      obj([
        ("data-slot", v("sheet-title")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("text-foreground font-semibold"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([]),
    ]),
  ])
}

///|
fn sheet_description(arg_0 : V) -> V {
  let group_3559 : V = arg_0
  let class_name : V = prop(group_3559, "className")
  let props : V = without(group_3559, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Description"),
    merge([
      obj([
        ("data-slot", v("sheet-description")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("text-muted-foreground text-sm"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([]),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  obj([
    ("Sheet", v(sheet)),
    ("SheetClose", v(sheet_close)),
    ("SheetContent", v(sheet_content)),
    ("SheetDescription", v(sheet_description)),
    ("SheetFooter", v(sheet_footer)),
    ("SheetHeader", v(sheet_header)),
    ("SheetTitle", v(sheet_title)),
    ("SheetTrigger", v(sheet_trigger)),
  ])
}
