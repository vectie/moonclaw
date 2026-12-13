///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  truthy,
  obj,
  merge,
  sequence,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let esbuild : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  esbuild.val = invoke(prop(api_bindings, "require"), [v("esbuild")])
  invoke(
    v(fn() -> V {
      promise(() => {
        let ctx : V = wait(() => {
          call(esbuild.val, "context", [
            obj([
              ("entryPoints", sequence([v("./preload.js")])),
              ("external", sequence([v("electron")])),
              ("outdir", v("../../dist/preload")),
              ("bundle", v(true)),
              ("format", v("cjs")),
              ("platform", v("node")),
            ]),
          ])
        })
        if truthy(
            @host.checked(() => {
              call(prop(global_value("process"), "argv"), "includes", [
                v("--watch"),
              ])
            }),
          ) {
          wait(() => call(ctx, "watch", [])) |> ignore
        } else {
          wait(() => call(ctx, "rebuild", [])) |> ignore
          @host.checked(() => call(global_value("process"), "exit", [v(0)]))
          |> ignore
        }
        undef()
      })
    }),
    [],
  )
  |> ignore
  obj([])
}
