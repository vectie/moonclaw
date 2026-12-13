///|
using @host {type V, v, prop, invoke, lookup, obj, merge, sequence}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    (
      "default",
      invoke(prop(prop(api_bindings, "dependency_3"), "defineConfig"), [
        sequence([
          invoke(prop(prop(api_bindings, "dependency_3"), "globalIgnores"), [
            sequence([v("dist")]),
          ]),
          obj([
            ("files", sequence([v("**/*.{ts,tsx}")])),
            (
              "extends",
              sequence([
                prop(
                  prop(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "configs",
                  ),
                  "recommended",
                ),
                prop(
                  prop(
                    prop(prop(api_bindings, "dependency_5"), "default"),
                    "configs",
                  ),
                  "recommended",
                ),
                lookup(
                  prop(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "configs",
                  ),
                  v("recommended-latest"),
                ),
                prop(
                  prop(
                    prop(prop(api_bindings, "dependency_2"), "default"),
                    "configs",
                  ),
                  "vite",
                ),
              ]),
            ),
            (
              "languageOptions",
              obj([
                ("ecmaVersion", v(2020)),
                (
                  "globals",
                  prop(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "browser",
                  ),
                ),
                (
                  "parserOptions",
                  obj([
                    ("projectService", v(true)),
                    (
                      "tsconfigRootDir",
                      prop(prop(api_bindings, "meta"), "dirname"),
                    ),
                  ]),
                ),
              ]),
            ),
          ]),
        ]),
      ]),
    ),
  ])
}
