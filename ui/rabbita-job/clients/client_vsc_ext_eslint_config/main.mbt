///|
using @host {type V, v, prop, obj, merge, sequence}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    (
      "default",
      sequence([
        obj([("files", sequence([v("**/*.js")]))]),
        obj([
          (
            "plugins",
            obj([
              (
                "@typescript-eslint",
                prop(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "plugin",
                ),
              ),
            ]),
          ),
          (
            "languageOptions",
            obj([
              (
                "parser",
                prop(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "parser",
                ),
              ),
              ("ecmaVersion", v(2022)),
              ("sourceType", v("module")),
              (
                "parserOptions",
                obj([
                  ("projectService", v(false)),
                  (
                    "tsconfigRootDir",
                    prop(prop(api_bindings, "meta"), "dirname"),
                  ),
                ]),
              ),
            ]),
          ),
          (
            "rules",
            obj([
              (
                "@typescript-eslint/naming-convention",
                sequence([
                  v("warn"),
                  obj([
                    ("selector", v("import")),
                    ("format", sequence([v("camelCase"), v("PascalCase")])),
                  ]),
                ]),
              ),
              ("curly", v("warn")),
              ("eqeqeq", v("warn")),
              ("no-throw-literal", v("warn")),
              ("semi", v("warn")),
            ]),
          ),
        ]),
      ]),
    ),
  ])
}
