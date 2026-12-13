///|
using @host {type V, v, prop, invoke, truthy, obj, merge, sequence}

///|
let api_bindings : V = obj([])

///|
fn web_search_toggle_tool(props : V) -> V {
  let group_306 : V = props
  let web_search_enabled : V = prop(group_306, "webSearchEnabled")
  let on_click : V = prop(group_306, "onClick")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_4"), "Tooltip"),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_4"), "TooltipTrigger"),
            obj([
              ("asChild", v(true)),
              (
                "children",
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_3"), "PromptInputButton"),
                  obj([
                    ("className", v("cursor-pointer")),
                    ("onClick", on_click),
                    (
                      "children",
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(prop(api_bindings, "dependency_1"), "Globe"),
                        obj([
                          (
                            "className",
                            invoke(
                              prop(prop(api_bindings, "dependency_2"), "cn"),
                              [
                                if truthy(web_search_enabled) {
                                  v("text-blue-500")
                                } else {
                                  v("")
                                },
                              ],
                            ),
                          ),
                          ("size", v(16)),
                        ]),
                      ]),
                    ),
                  ]),
                ]),
              ),
            ]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_4"), "TooltipContent"),
            obj([
              (
                "children",
                invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                  v("p"),
                  obj([
                    (
                      "children",
                      sequence([
                        v("Web Search "),
                        if truthy(web_search_enabled) {
                          v("Enabled")
                        } else {
                          v("Disabled")
                        },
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
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("WebSearchToggleTool", v(web_search_toggle_tool))])
}
