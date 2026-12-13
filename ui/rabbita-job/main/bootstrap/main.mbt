///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  put,
  truthy,
  obj,
  merge,
}

///|
let api_bindings : V = obj([])

///|
let app : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  app.val = call(global_value("document"), "getElementById", [v("app")])
  if truthy(app.val) {
    put(
      app.val,
      "innerHTML",
      v(
        "\n    <div class=\"shell\">\n      <header class=\"topbar\">\n        <div>\n          <p class=\"eyebrow\">MoonClaw Console</p>\n          <h1 class=\"headline\">Loading Rabbita</h1>\n          <p class=\"subline\">Preparing cowork, jobs, and ACP surfaces.</p>\n        </div>\n      </header>\n    </div>\n  ",
      ),
    )
    |> ignore
  }
  invoke(prop(api_bindings, "load_0"), []) |> ignore
  obj([])
}
