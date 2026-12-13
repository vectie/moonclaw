///|
using @host {type V, v, prop, undef, invoke, put, obj, merge, fallback}

///|
let api_bindings : V = obj([])

///|
let initial_state : Ref[V] = Ref(undef())

///|
let url_slice : Ref[V] = Ref(undef())

///|
let set_url : Ref[V] = Ref(undef())

///|
let select_url : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  initial_state.val = obj([
    (
      "url",
      fallback(
        prop(prop(prop(api_bindings, "meta"), "env"), "VITE_API_BASE_URL"),
        () => v("http://localhost:8090/v1"),
      ),
    ),
  ])
  url_slice.val = invoke(
    prop(prop(api_bindings, "dependency_0"), "createAppSlice"),
    [
      obj([
        ("name", v("url")),
        ("initialState", initial_state.val),
        (
          "reducers",
          obj([
            (
              "setUrl",
              v(fn(state : V, action : V) -> V {
                put(state, "url", prop(action, "payload")) |> ignore
                undef()
              }),
            ),
          ]),
        ),
        (
          "selectors",
          obj([
            ("selectUrl", v(fn(state : V) -> V { return prop(state, "url") })),
          ]),
        ),
      ]),
    ],
  )
  let source_390 = prop(url_slice.val, "actions")
  set_url.val = prop(source_390, "setUrl")
  let source_427 = prop(url_slice.val, "selectors")
  select_url.val = prop(source_427, "selectUrl")
  obj([
    ("selectUrl", select_url.val),
    ("setUrl", set_url.val),
    ("urlSlice", url_slice.val),
  ])
}
