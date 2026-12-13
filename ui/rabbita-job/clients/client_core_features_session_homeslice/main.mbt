///|
using @host {
  type V,
  v,
  prop,
  undef,
  call,
  invoke,
  put,
  truthy,
  obj,
  merge,
  sequence,
}

///|
let api_bindings : V = obj([])

///|
let initial_state : Ref[V] = Ref(undef())

///|
let home_slice : Ref[V] = Ref(undef())

///|
let set_input : Ref[V] = Ref(undef())

///|
let set_cwd : Ref[V] = Ref(undef())

///|
let toggle_web_search_enabled : Ref[V] = Ref(undef())

///|
let add_dynamic_variable : Ref[V] = Ref(undef())

///|
let update_dynamic_variable_ranges : Ref[V] = Ref(undef())

///|
let select_input : Ref[V] = Ref(undef())

///|
let select_cwd : Ref[V] = Ref(undef())

///|
let select_web_search_enabled : Ref[V] = Ref(undef())

///|
let select_dynamic_variables : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  initial_state.val = obj([
    ("input", v("")),
    (
      "cwd",
      {
        v(0) |> ignore
        undef()
      },
    ),
    ("webSearchEnabled", v(false)),
    ("dynamicVariables", sequence([])),
  ])
  home_slice.val = invoke(
    prop(prop(api_bindings, "dependency_0"), "createAppSlice"),
    [
      obj([
        ("name", v("home")),
        ("initialState", initial_state.val),
        (
          "reducers",
          obj([
            (
              "setInput",
              v(fn(state : V, action : V) -> V {
                put(state, "input", prop(action, "payload")) |> ignore
                undef()
              }),
            ),
            (
              "setCwd",
              v(fn(state : V, action : V) -> V {
                put(state, "cwd", prop(action, "payload")) |> ignore
                undef()
              }),
            ),
            (
              "toggleWebSearchEnabled",
              v(fn(state : V) -> V {
                put(
                  state,
                  "webSearchEnabled",
                  v(!truthy(prop(state, "webSearchEnabled"))),
                )
                |> ignore
                undef()
              }),
            ),
            (
              "addDynamicVariable",
              v(fn(state : V, action : V) -> V {
                call(prop(api_bindings, "dependency_1"), "add", [
                  state,
                  prop(action, "payload"),
                ])
                |> ignore
                undef()
              }),
            ),
            (
              "updateDynamicVariableRanges",
              v(fn(state : V, action : V) -> V {
                call(prop(api_bindings, "dependency_1"), "updateRanges", [
                  state,
                  prop(action, "payload"),
                ])
                |> ignore
                undef()
              }),
            ),
          ]),
        ),
        (
          "selectors",
          obj([
            (
              "selectInput",
              v(fn(state : V) -> V { return prop(state, "input") }),
            ),
            ("selectCwd", v(fn(state : V) -> V { return prop(state, "cwd") })),
            (
              "selectWebSearchEnabled",
              v(fn(state : V) -> V { return prop(state, "webSearchEnabled") }),
            ),
            (
              "selectDynamicVariables",
              v(fn(state : V) -> V {
                return call(prop(api_bindings, "dependency_1"), "get", [state])
              }),
            ),
          ]),
        ),
      ]),
    ],
  )
  let source_1065 = prop(home_slice.val, "actions")
  set_input.val = prop(source_1065, "setInput")
  set_cwd.val = prop(source_1065, "setCwd")
  toggle_web_search_enabled.val = prop(source_1065, "toggleWebSearchEnabled")
  add_dynamic_variable.val = prop(source_1065, "addDynamicVariable")
  update_dynamic_variable_ranges.val = prop(
    source_1065, "updateDynamicVariableRanges",
  )
  let source_1196 = prop(home_slice.val, "selectors")
  select_input.val = prop(source_1196, "selectInput")
  select_cwd.val = prop(source_1196, "selectCwd")
  select_web_search_enabled.val = prop(source_1196, "selectWebSearchEnabled")
  select_dynamic_variables.val = prop(source_1196, "selectDynamicVariables")
  obj([
    ("addDynamicVariable", add_dynamic_variable.val),
    ("homeSlice", home_slice.val),
    ("initialState", initial_state.val),
    ("selectCwd", select_cwd.val),
    ("selectDynamicVariables", select_dynamic_variables.val),
    ("selectInput", select_input.val),
    ("selectWebSearchEnabled", select_web_search_enabled.val),
    ("setCwd", set_cwd.val),
    ("setInput", set_input.val),
    ("toggleWebSearchEnabled", toggle_web_search_enabled.val),
    ("updateDynamicVariableRanges", update_dynamic_variable_ranges.val),
  ])
}
