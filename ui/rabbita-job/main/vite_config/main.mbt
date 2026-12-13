///|
using @host {type V, v, prop, undef, call, invoke, truthy, obj, merge, sequence}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  let plugin = invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    obj([("mainPkgDir", v("main"))]),
  ])
  // Rabbita 0.2 rebuilds on every unrelated .js import. Only the application
  // entry belongs to this plugin. Vite resolves the other generated modules.
  let resolve = prop(plugin, "resolveId")
  @host.put(
    plugin,
    "resolveId",
    @host.wrap_method((receiver, args) => {
      let source = @host.string(prop(args, "0")).split("?").next().unwrap()
      if source == "/main.js" || source == "main.js" {
        call(resolve, "apply", [receiver, args])
      } else {
        @host.absent
      }
    }),
  )
  |> ignore
  obj([
    (
      "default",
      invoke(prop(prop(api_bindings, "dependency_0"), "defineConfig"), [
        obj([
          ("plugins", sequence([plugin])),
          (
            "build",
            obj([
              (
                "rollupOptions",
                obj([
                  (
                    "output",
                    obj([
                      (
                        "manualChunks",
                        v(fn(id : V) -> V {
                          if truthy(call(id, "includes", [v("node_modules")])) {
                            if truthy(call(id, "includes", [v("@rabbita")])) {
                              return v("rabbita-vendor")
                            }
                            return v("vendor")
                          }
                          undef()
                        }),
                      ),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
          (
            "server",
            obj([
              ("host", v(true)),
              (
                "fs",
                obj([("allow", sequence([v(".."), v("../.."), v("../../..")]))]),
              ),
            ]),
          ),
        ]),
      ]),
    ),
  ])
}
