///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  obj,
  merge,
  sequence,
}

///|
let api_bindings : V = obj([])

///|
let container : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_10"), "install"), []) |> ignore
  container.val = call(global_value("document"), "getElementById", [v("root")])
  root.val = invoke(prop(prop(api_bindings, "dependency_5"), "createRoot"), [
    container.val,
  ])
  call(root.val, "render", [
    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_4"), "StrictMode"),
      obj([
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_6"), "Provider"),
            obj([
              ("store", prop(prop(api_bindings, "dependency_1"), "store")),
              (
                "children",
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  prop(prop(api_bindings, "dependency_7"), "BrowserRouter"),
                  obj([
                    (
                      "children",
                      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                        prop(prop(api_bindings, "dependency_7"), "Routes"),
                        obj([
                          (
                            "children",
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsxs"),
                              [
                                prop(
                                  prop(api_bindings, "dependency_7"),
                                  "Route",
                                ),
                                obj([
                                  (
                                    "element",
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_0"),
                                        "jsx",
                                      ),
                                      [
                                        prop(
                                          prop(api_bindings, "dependency_9"),
                                          "Layout",
                                        ),
                                        obj([]),
                                      ],
                                    ),
                                  ),
                                  (
                                    "children",
                                    sequence([
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_0"),
                                          "jsx",
                                        ),
                                        [
                                          prop(
                                            prop(api_bindings, "dependency_7"),
                                            "Route",
                                          ),
                                          obj([
                                            ("index", v(true)),
                                            (
                                              "element",
                                              invoke(
                                                prop(
                                                  prop(
                                                    api_bindings, "dependency_0",
                                                  ),
                                                  "jsx",
                                                ),
                                                [
                                                  prop(
                                                    prop(
                                                      api_bindings, "dependency_2",
                                                    ),
                                                    "default",
                                                  ),
                                                  obj([]),
                                                ],
                                              ),
                                            ),
                                          ]),
                                        ],
                                      ),
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_0"),
                                          "jsx",
                                        ),
                                        [
                                          prop(
                                            prop(api_bindings, "dependency_7"),
                                            "Route",
                                          ),
                                          obj([
                                            ("path", v("/tasks/:taskId")),
                                            (
                                              "element",
                                              invoke(
                                                prop(
                                                  prop(
                                                    api_bindings, "dependency_0",
                                                  ),
                                                  "jsx",
                                                ),
                                                [
                                                  prop(
                                                    prop(
                                                      api_bindings, "dependency_3",
                                                    ),
                                                    "default",
                                                  ),
                                                  obj([]),
                                                ],
                                              ),
                                            ),
                                          ]),
                                        ],
                                      ),
                                    ]),
                                  ),
                                ]),
                              ],
                            ),
                          ),
                        ]),
                      ]),
                    ),
                  ]),
                ]),
              ),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
  |> ignore
  obj([])
}
