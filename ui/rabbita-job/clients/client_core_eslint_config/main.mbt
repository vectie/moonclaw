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
      invoke(prop(prop(api_bindings, "dependency_2"), "defineConfig"), [
        sequence([
          invoke(prop(prop(api_bindings, "dependency_2"), "globalIgnores"), [
            sequence([v("dist"), v("node_modules")]),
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
                    prop(prop(api_bindings, "dependency_4"), "default"),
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
              ]),
            ),
            (
              "languageOptions",
              obj([
                ("ecmaVersion", v(2020)),
                (
                  "globals",
                  prop(
                    prop(prop(api_bindings, "dependency_3"), "default"),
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
            ("rules", obj([("@typescript-eslint/no-unused-vars", v("off"))])),
          ]),
        ]),
      ]),
    ),
  ])
}
