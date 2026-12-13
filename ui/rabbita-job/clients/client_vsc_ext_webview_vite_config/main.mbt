///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  invoke,
  truthy,
  obj,
  merge,
  sequence,
}

///|
let api_bindings : V = obj([])

///|
let dev : Ref[V] = Ref(undef())

///|
let stdin_default : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  dev.val = v(
    !truthy(v(!truthy(prop(prop(global_value("process"), "env"), "DEV")))),
  )
  stdin_default.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "defineConfig"),
    [
      v(fn() -> V {
        return obj([
          (
            "plugins",
            sequence([
              invoke(prop(prop(api_bindings, "dependency_1"), "default"), []),
              invoke(prop(prop(api_bindings, "dependency_0"), "default"), []),
            ]),
          ),
          ("resolve", obj([("dedupe", sequence([v("react"), v("react-dom")]))])),
          ("base", v("./")),
          (
            "build",
            obj([
              ("minify", v(!truthy(dev.val))),
              ("emptyOutDir", v(true)),
              ("assetsDir", v("")),
              ("outDir", v("../vsc-ext/webview")),
              (
                "rollupOptions",
                obj([
                  (
                    "output",
                    obj([
                      ("entryFileNames", v("[name].js")),
                      ("chunkFileNames", v("[name].js")),
                      ("assetFileNames", v("[name].[ext]")),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
        ])
      }),
    ],
  )
  obj([("default", stdin_default.val)])
}
