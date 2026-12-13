///|
using @host {type V, v, prop, undef, call, invoke, obj, merge, sequence}

///|
let api_bindings : V = obj([])

///|
fn layout() -> V {
  invoke(prop(prop(api_bindings, "dependency_1"), "useEventsQuery"), [])
  |> ignore
  let router_nav : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "useNavigate"),
    [],
  )
  invoke(prop(prop(api_bindings, "dependency_3"), "useEffect"), [
    v(fn() -> V {
      let webview_api : V = obj([
        (
          "navigate",
          v(fn(path : V) -> V {
            invoke(router_nav, [path]) |> ignore
            undef()
          }),
        ),
      ])
      call(prop(api_bindings, "dependency_2"), "expose", [
        webview_api,
        prop(prop(api_bindings, "dependency_5"), "provideEndpoint"),
      ])
      |> ignore
      undef()
    }),
    sequence([router_nav]),
  ])
  |> ignore
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    obj([
      ("className", v("flex h-full min-h-0 flex-col overflow-x-hidden")),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_4"), "Outlet"),
          obj([]),
        ]),
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("default", v(layout))])
}
