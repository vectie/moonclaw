///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  string,
  combine,
  obj,
  merge,
  default_value,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let cp : Ref[V] = Ref(undef())

///|
let fs : Ref[V] = Ref(undef())

///|
let path : Ref[V] = Ref(undef())

///|
let packager : Ref[V] = Ref(undef())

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
fn build_u_i() -> V {
  sh(v("pnpm build"), undef()) |> ignore
  undef()
}

///|
fn build_moonclaw() -> V {
  sh(
    v("moon build --target native --release"),
    obj([
      (
        "cwd",
        call(path.val, "join", [prop(api_bindings, "__dirname"), v("..")]),
      ),
    ]),
  )
  |> ignore
  call(fs.val, "mkdirSync", [v("./dist/bin"), obj([("recursive", v(true))])])
  |> ignore
  call(fs.val, "copyFileSync", [
    v("../../target/native/release/build/cmd/main/main.exe"),
    v("./dist/bin/moonclaw"),
  ])
  |> ignore
  undef()
}

///|
fn date_string() -> V {
  let now : V = make(global_value("Date"), [])
  let year : V = call(now, "getFullYear", [])
  let month : V = call(
    invoke(global_value("String"), [combine(call(now, "getMonth", []), v(1))]),
    "padStart",
    [v(2), v("0")],
  )
  let day : V = call(
    invoke(global_value("String"), [call(now, "getDate", [])]),
    "padStart",
    [v(2), v("0")],
  )
  return v(string(year) + "-" + string(month) + "-" + string(day))
}

///|
let today : Ref[V] = Ref(undef())

///|
fn main_value() -> V {
  promise(() => {
    @host.checked(() => build_u_i()) |> ignore
    @host.checked(() => build_moonclaw()) |> ignore
    @host.checked(() => {
      call(fs.val, "copyFileSync", [
        v("./package.dist.json"),
        v("./dist/package.json"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(fs.val, "rmSync", [
        v("./out"),
        obj([("recursive", v(true)), ("force", v(true))]),
      ])
    })
    |> ignore
    wait(() => {
      invoke(packager.val, [
        obj([
          ("asar", v(false)),
          ("dir", v("./dist")),
          ("platform", v("darwin")),
          ("arch", v("arm64")),
          ("out", v("./out")),
          ("overwrite", v(true)),
          ("quiet", v(false)),
          ("osxSign", v(true)),
          (
            "osxNotarize",
            obj([
              (
                "appleId",
                prop(prop(global_value("process"), "env"), "APPLE_ID"),
              ),
              (
                "appleIdPassword",
                prop(prop(global_value("process"), "env"), "APPLE_ID_PASSWORD"),
              ),
              ("teamId", prop(prop(global_value("process"), "env"), "TEAM_ID")),
            ]),
          ),
        ]),
      ])
    })
    |> ignore
    @host.checked(() => {
      sh(
        v("zip -r -X -y ../moonclaw.zip moonclaw.app"),
        obj([("cwd", v("./out/moonclaw-darwin-arm64"))]),
      )
    })
    |> ignore
    @host.checked(() => {
      sh(
        v(
          "rsync -azvhP --rsync-path='mkdir -p /home/ci0/Services/static-server/public/moonclaw-electron/latest/darwin-arm64 && rsync' ./out/moonclaw.zip ci0@192.168.86.2:/home/ci0/Services/static-server/public/moonclaw-electron/latest/darwin-arm64/moonclaw.zip",
        ),
        undef(),
      )
    })
    |> ignore
    @host.checked(() => {
      sh(
        v(
          "rsync -azvhP --rsync-path='mkdir -p /home/ci0/Services/static-server/public/moonclaw-electron/" +
          string(today.val) +
          "/darwin-arm64 && rsync' ./out/moonclaw.zip ci0@192.168.86.2:/home/ci0/Services/static-server/public/moonclaw-electron/" +
          string(today.val) +
          "/darwin-arm64/moonclaw.zip",
        ),
        undef(),
      )
    })
    |> ignore
    @host.checked(() => {
      call(global_value("console"), "log", [v("Build and upload completed.")])
    })
    |> ignore
    @host.checked(() => {
      call(global_value("console"), "log", [
        v(
          "Download url: http://192.168.86.2:10009/moonclaw-electron/" +
          string(today.val) +
          "/darwin-arm64/moonclaw.zip",
        ),
      ])
    })
    |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  cp.val = invoke(prop(api_bindings, "require"), [v("child_process")])
  fs.val = invoke(prop(api_bindings, "require"), [v("fs")])
  path.val = invoke(prop(api_bindings, "require"), [v("path")])
  let source_101 = invoke(prop(api_bindings, "require"), [
    v("@electron/packager"),
  ])
  packager.val = prop(source_101, "packager")
  today.val = date_string()
  main_value() |> ignore
  obj([])
}
