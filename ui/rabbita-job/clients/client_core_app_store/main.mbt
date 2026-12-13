///|
using @host {type V, v, prop, undef, call, invoke, obj, merge}

///|
let api_bindings : V = obj([])

///|
let root_reducer : Ref[V] = Ref(undef())

///|
let make_store : Ref[V] = Ref(undef())

///|
let store : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  root_reducer.val = invoke(
    prop(prop(api_bindings, "dependency_0"), "combineSlices"),
    [
      prop(prop(api_bindings, "dependency_3"), "homeSlice"),
      prop(prop(api_bindings, "dependency_4"), "tasksSlice"),
      prop(prop(api_bindings, "dependency_5"), "urlSlice"),
      prop(prop(api_bindings, "dependency_2"), "apiSlice"),
    ],
  )
  make_store.val = v(fn(preloaded_state : V) -> V {
    let store2 : V = invoke(
      prop(prop(api_bindings, "dependency_0"), "configureStore"),
      [
        obj([
          ("reducer", root_reducer.val),
          (
            "middleware",
            v(fn(get_default_middleware : V) -> V {
              return call(invoke(get_default_middleware, []), "concat", [
                prop(
                  prop(prop(api_bindings, "dependency_2"), "apiSlice"),
                  "middleware",
                ),
              ])
            }),
          ),
          ("preloadedState", preloaded_state),
        ]),
      ],
    )
    invoke(prop(prop(api_bindings, "dependency_1"), "setupListeners"), [
      prop(store2, "dispatch"),
    ])
    |> ignore
    return store2
  })
  store.val = invoke(make_store.val, [])
  obj([("makeStore", make_store.val), ("store", store.val)])
}
