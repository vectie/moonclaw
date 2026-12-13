///|
using @host {type V, v, prop, invoke, obj, merge}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    (
      "default",
      invoke(prop(prop(api_bindings, "dependency_0"), "defineConfig"), [
        obj([("files", v("out/test/**/*.test.js"))]),
      ]),
    ),
  ])
}
