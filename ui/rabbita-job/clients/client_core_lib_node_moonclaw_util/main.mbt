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
  truthy,
  string,
  same,
  obj,
  merge,
  sequence,
  wait,
  promise,
  wrap_async,
}

///|
let api_bindings : V = obj([])

///|
fn suite_root_for_workspace_root(workspace_root : V) -> V {
  let normalized : V = call(
    prop(prop(api_bindings, "dependency_1"), "default"),
    "resolve",
    [workspace_root],
  )
  let parent : V = call(
    prop(prop(api_bindings, "dependency_1"), "default"),
    "dirname",
    [normalized],
  )
  if truthy(
      v(
        same(
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "basename",
            [parent],
          ),
          v("books"),
        ),
      ),
    ) {
    return call(
      prop(prop(api_bindings, "dependency_1"), "default"),
      "dirname",
      [parent],
    )
  }
  return normalized
}

///|
fn daemon_json_path(workspace_root : V) -> V {
  return call(prop(prop(api_bindings, "dependency_1"), "default"), "join", [
    suite_root_for_workspace_root(workspace_root),
    v(".moonsuite"),
    v("products"),
    v("moonclaw"),
    v("daemon.json"),
  ])
}

///|
fn get_daemon_json(workspace_root : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let daemon_json : V = call(global_value("JSON"), "parse", [
        wait(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "readFile",
            [daemon_json_path(workspace_root), v("utf-8")],
          )
        }),
      ])
      return sequence([
        daemon_json,
        {
          v(0) |> ignore
          undef()
        },
      ])
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        return sequence([
          {
            v(0) |> ignore
            undef()
          },
          error_value,
        ])
      }
    }
  })
}

///|
fn get_api(workspace_root : V) -> V {
  promise(() => {
    let group_781 : V = wait(() => get_daemon_json(workspace_root))
    let json : V = opt(group_781, "0")
    let error_value : V = opt(group_781, "1")
    if truthy(error_value) {
      return sequence([
        {
          v(0) |> ignore
          undef()
        },
        error_value,
      ])
    } else {
      return sequence([
        v("http://localhost:" + string(prop(json, "port")) + "/v1"),
        {
          v(0) |> ignore
          undef()
        },
      ])
    }
  })
}

///|
fn shutdown(workspace_root : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let group_1009 : V = wait(() => get_api(workspace_root))
      let api : V = opt(group_1009, "0")
      let error_value : V = opt(group_1009, "1")
      if truthy(error_value) {
        return sequence([
          {
            v(0) |> ignore
            undef()
          },
          error_value,
        ])
      }
      let res : V = wait(() => {
        invoke(global_value("fetch"), [
          v(string(api) + "/shutdown"),
          obj([("method", v("POST"))]),
        ])
      })
      if truthy(v(!truthy(prop(res, "ok")))) {
        return @host.checked(() => {
          sequence([
            {
              v(0) |> ignore
              undef()
            },
            make(global_value("Error"), [
              v(
                "Shutdown request failed with status " +
                string(prop(res, "status")) +
                ": " +
                string(prop(res, "statusText")),
              ),
            ]),
          ])
        })
      }
      return sequence([
        {
          v(0) |> ignore
          undef()
        },
        {
          v(0) |> ignore
          undef()
        },
      ])
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        return sequence([
          {
            v(0) |> ignore
            undef()
          },
          error_value,
        ])
      }
    }
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("getApi", v(get_api)), ("shutdown", v(shutdown))])
}
