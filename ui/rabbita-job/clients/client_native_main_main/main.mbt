///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  lookup,
  truthy,
  same,
  obj,
  merge,
  sequence,
  coalesce,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let main_window : Ref[V] = Ref(undef())

///|
fn moonclaw_workspace_root() -> V {
  return coalesce(
    coalesce(
      lookup(prop(global_value("process"), "env"), v("MOONSUITE_ROOT")),
      () => {
        lookup(
          prop(global_value("process"), "env"),
          v("MOONCLAW_WORKSPACE_ROOT"),
        )
      },
    ),
    () => call(global_value("process"), "cwd", []),
  )
}

///|
fn create_window() -> V {
  ({
    main_window.val = make(
      prop(prop(api_bindings, "dependency_2"), "BrowserWindow"),
      [
        obj([
          ("width", v(800)),
          ("height", v(600)),
          (
            "webPreferences",
            obj([
              (
                "preload",
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [prop(api_bindings, "__dirname"), v("../preload/preload.js")],
                ),
              ),
            ]),
          ),
        ]),
      ],
    )
    main_window.val
  })
  |> ignore
  if truthy(prop(prop(global_value("process"), "env"), "moonclaw_DEV")) {
    call(main_window.val, "loadURL", [v("http://localhost:5173")]) |> ignore
    call(prop(main_window.val, "webContents"), "openDevTools", []) |> ignore
  } else {
    call(main_window.val, "loadFile", [
      call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
        prop(api_bindings, "__dirname"),
        v("../renderer/index.html"),
      ]),
    ])
    |> ignore
  }
  undef()
}

///|
fn setupmoonclaw() -> V {
  promise(() => {
    let shell_env : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "getResolvedShellEnv"), [])
    })
    let moonclaw_path : V = @host.checked(() => {
      if truthy(prop(prop(global_value("process"), "env"), "moonclaw_DEV")) {
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          prop(api_bindings, "__dirname"),
          v("../../../../target/native/release/build/cmd/main/main.exe"),
        ])
      } else {
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          prop(api_bindings, "__dirname"),
          v("../bin/moonclaw"),
        ])
      }
    })
    return wait(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "setupMoonclawProcess"), [
        moonclaw_path,
        moonclaw_workspace_root(),
        shell_env,
      ])
    })
  })
}

///|
fn shutdownmoonclaw_daemon() -> V {
  promise(() => {
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "shutdown"), [
        moonclaw_workspace_root(),
      ])
    })
    |> ignore
    undef()
  })
}

///|
let on_ready : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  if truthy(prop(prop(api_bindings, "dependency_3"), "default")) {
    call(prop(prop(api_bindings, "dependency_2"), "app"), "quit", []) |> ignore
  }
  on_ready.val = v(fn() -> V {
    promise(() => {
      let group_1449 : V = wait(() => setupmoonclaw())
      let __value : V = opt(group_1449, "0")
      let error_value : V = opt(group_1449, "1")
      if truthy(error_value) {
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_2"), "dialog"),
            "showErrorBox",
            [v("Error"), prop(error_value, "message")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_2"), "app"), "exit", [v(1)])
        })
        |> ignore
        return undef()
      }
      @host.checked(() => create_window()) |> ignore
      undef()
    })
  })
  call(prop(prop(api_bindings, "dependency_2"), "app"), "on", [
    v("ready"),
    on_ready.val,
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_2"), "app"), "on", [
    v("window-all-closed"),
    v(fn() -> V {
      if truthy(
          v(!same(prop(global_value("process"), "platform"), v("darwin"))),
        ) {
        call(prop(prop(api_bindings, "dependency_2"), "app"), "quit", [])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_2"), "app"), "on", [
    v("activate"),
    v(fn() -> V {
      if truthy(
          v(
            same(
              prop(
                call(
                  prop(prop(api_bindings, "dependency_2"), "BrowserWindow"),
                  "getAllWindows",
                  [],
                ),
                "length",
              ),
              v(0),
            ),
          ),
        ) {
        create_window() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_2"), "ipcMain"), "handle", [
    v("select-directory"),
    v(fn() -> V {
      promise(() => {
        if truthy(v(!truthy(main_window.val))) {
          return obj([("canceled", v(true)), ("filePaths", sequence([]))])
        }
        return wait(() => {
          call(
            prop(prop(api_bindings, "dependency_2"), "dialog"),
            "showOpenDialog",
            [
              main_window.val,
              obj([
                (
                  "properties",
                  sequence([
                    v("openDirectory"),
                    v("createDirectory"),
                    v("promptToCreate"),
                  ]),
                ),
              ]),
            ],
          )
        })
      })
    }),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_2"), "ipcMain"), "handle", [
    v("get-url"),
    v(fn() -> V {
      promise(() => {
        let group_2125 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "getApi"), [
            moonclaw_workspace_root(),
          ])
        })
        let url : V = opt(group_2125, "0")
        let error_value : V = opt(group_2125, "1")
        if truthy(error_value) {
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "dialog"),
              "showErrorBox",
              [v("Error"), prop(error_value, "message")],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "app"), "exit", [v(1)])
          })
          |> ignore
          return undef()
        }
        return url
      })
    }),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_2"), "ipcMain"), "handle", [
    v("moonclaw-ready"),
    v(fn() -> V {
      promise(() => {
        wait(() => setupmoonclaw()) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_2"), "ipcMain"), "handle", [
    v("reload-app"),
    v(fn() -> V {
      promise(() => {
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_2"), "app"), "relaunch", [])
        })
        |> ignore
        wait(() => shutdownmoonclaw_daemon()) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_2"), "app"), "exit", [])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_2"), "ipcMain"), "handle", [
    v("open-path-in-file-explorer"),
    v(fn(_event : V, file_path : V) -> V {
      promise(() => {
        if truthy(v(!truthy(main_window.val))) {
          return undef()
        }
        wait(() => {
          call(prop(prop(api_bindings, "dependency_2"), "shell"), "openPath", [
            file_path,
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
