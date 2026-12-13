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
  string,
  obj,
  merge,
  sequence,
  default_value,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let esbuild : Ref[V] = Ref(undef())

///|
let path : Ref[V] = Ref(undef())

///|
let cp : Ref[V] = Ref(undef())

///|
let fs : Ref[V] = Ref(undef())

///|
let production : Ref[V] = Ref(undef())

///|
let watch : Ref[V] = Ref(undef())

///|
let esbuild_problem_matcher_plugin : Ref[V] = Ref(undef())

///|
fn sh(command : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  call(cp.val, "execSync", [
    command,
    merge([obj([("stdio", v("inherit"))]), options, obj([])]),
  ])
  |> ignore
  undef()
}

///|
fn build_moonclaw() -> V {
  sh(
    v("moon build --target native --release"),
    obj([
      (
        "cwd",
        call(path.val, "join", [prop(api_bindings, "__dirname"), v("../..")]),
      ),
    ]),
  )
  |> ignore
  call(fs.val, "mkdirSync", [
    v("./bin/" + string(prop(global_value("process"), "platform"))),
    obj([("recursive", v(true))]),
  ])
  |> ignore
  call(fs.val, "copyFileSync", [
    v("../../target/native/release/build/cmd/main/main.exe"),
    v(
      "./bin/" + string(prop(global_value("process"), "platform")) + "/moonclaw",
    ),
  ])
  |> ignore
  undef()
}

///|
fn main_value() -> V {
  promise(() => {
    if truthy(
        v(
          !truthy(
            prop(prop(global_value("process"), "env"), "NO_BUILD_MOONCLAW"),
          ),
        ),
      ) {
      @host.checked(() => build_moonclaw()) |> ignore
    }
    let ctx : V = wait(() => {
      call(esbuild.val, "context", [
        obj([
          ("entryPoints", sequence([v("src/extension.js")])),
          ("bundle", v(true)),
          ("format", v("cjs")),
          ("minify", production.val),
          ("sourcemap", v(!truthy(production.val))),
          ("sourcesContent", v(false)),
          ("platform", v("node")),
          ("outfile", v("dist/extension.js")),
          ("external", sequence([v("vscode")])),
          ("logLevel", v("silent")),
          ("plugins", sequence([esbuild_problem_matcher_plugin.val])),
        ]),
      ])
    })
    if truthy(watch.val) {
      wait(() => call(ctx, "watch", [])) |> ignore
    } else {
      wait(() => call(ctx, "rebuild", [])) |> ignore
      wait(() => call(ctx, "dispose", [])) |> ignore
    }
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  esbuild.val = invoke(prop(api_bindings, "require"), [v("esbuild")])
  path.val = invoke(prop(api_bindings, "require"), [v("path")])
  cp.val = invoke(prop(api_bindings, "require"), [v("child_process")])
  fs.val = invoke(prop(api_bindings, "require"), [v("fs")])
  production.val = call(prop(global_value("process"), "argv"), "includes", [
    v("--production"),
  ])
  watch.val = call(prop(global_value("process"), "argv"), "includes", [
    v("--watch"),
  ])
  esbuild_problem_matcher_plugin.val = obj([
    ("name", v("esbuild-problem-matcher")),
    (
      "setup",
      v(fn(build : V) -> V {
        call(build, "onStart", [
          v(fn() -> V {
            call(global_value("console"), "log", [v("[watch] build started")])
            |> ignore
            undef()
          }),
        ])
        |> ignore
        call(build, "onEnd", [
          v(fn(result_value : V) -> V {
            call(prop(result_value, "errors"), "forEach", [
              v(fn(arg_0 : V) -> V {
                let group_509 : V = arg_0
                let text : V = prop(group_509, "text")
                let location : V = prop(group_509, "location")
                call(global_value("console"), "error", [
                  v("✘ [ERROR] " + string(text)),
                ])
                |> ignore
                call(global_value("console"), "error", [
                  v(
                    "    " +
                    string(prop(location, "file")) +
                    ":" +
                    string(prop(location, "line")) +
                    ":" +
                    string(prop(location, "column")) +
                    ":",
                  ),
                ])
                |> ignore
                undef()
              }),
            ])
            |> ignore
            call(global_value("console"), "log", [v("[watch] build finished")])
            |> ignore
            undef()
          }),
        ])
        |> ignore
        undef()
      }),
    ),
  ])
  call(main_value(), "catch", [
    v(fn(e : V) -> V {
      call(global_value("console"), "error", [e]) |> ignore
      call(global_value("process"), "exit", [v(1)]) |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
