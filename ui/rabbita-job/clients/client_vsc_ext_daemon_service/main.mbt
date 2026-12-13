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
  put,
  truthy,
  string,
  same,
  combine,
  obj,
  merge,
  entries,
  wait,
  promise,
  wrap_async,
}

///|
let api_bindings : V = obj([])

///|
#export_name("static__DaemonService__instance__0")
pub fn daemon_service_instance(receiver : V) -> V {
  promise(() => {
    if truthy(v(!truthy(prop(receiver, "_instance")))) {
      let context : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "get"), [v("context")])
      })
      let cwd : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "get"), [v("cwd")])
      })
      let moonclaw_path : V = @host.checked(() => {
        call(context, "asAbsolutePath", [
          v(
            "bin/" +
            string(prop(global_value("process"), "platform")) +
            "/moonclaw",
          ),
        ])
      })
      let group_475 : V = wait(() => {
        invoke(
          prop(prop(api_bindings, "dependency_0"), "setupMoonclawProcess"),
          [moonclaw_path, cwd],
        )
      })
      let __value : V = opt(group_475, "0")
      let error_value : V = opt(group_475, "1")
      if truthy(error_value) {
        return @host.reject(
          make(global_value("Error"), [
            combine(
              v("Failed to setup moonclaw process: "),
              prop(error_value, "message"),
            ),
          ]),
        )
      }
      let group_653 : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "getApi"), [cwd])
      })
      let api : V = opt(group_653, "0")
      let api_error : V = opt(group_653, "1")
      if truthy(api_error) {
        return @host.reject(
          make(global_value("Error"), [
            combine(
              v("Failed to get moonclaw API: "),
              prop(api_error, "message"),
            ),
          ]),
        )
      }
      @host.checked(() => {
        put(
          receiver,
          "_instance",
          make(prop(api_bindings, "DaemonService"), [api]),
        )
      })
      |> ignore
    }
    return prop(receiver, "_instance")
  })
}

///|
#export_name("base__DaemonService__Object__1")
pub fn daemon_service_init(receiver : V, api : V) -> V {
  ignore(put(receiver, "_api", undef()))
  put(receiver, "_api", api) |> ignore
  undef()
}

///|
#export_name("method__DaemonService___getTasks__0")
pub fn daemon_service__get_tasks(receiver : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let res : V = wait(() => {
        invoke(global_value("fetch"), [
          v(string(prop(receiver, "_api")) + "/tasks"),
          obj([("method", v("GET"))]),
        ])
      })
      let data : V = wait(() => call(res, "json", []))
      return prop(data, "tasks")
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        ignore(thrown)
        return @host.reject(
          make(global_value("Error"), [
            v(
              "Could not connect to daemon. Please ensure that the daemon is running.",
            ),
          ]),
        )
      }
    }
  })
}

///|
#export_name("method__DaemonService__getTaskIdOfDir__1")
pub fn daemon_service_get_task_id_of_dir(receiver : V, dir : V) -> V {
  promise(() => {
    let tasks : V = wait(() => call(receiver, "_getTasks", []))
    let mut task_id : V = {
      v(0) |> ignore
      undef()
    }
    for task in entries(tasks) {
      if truthy(v(same(prop(task, "cwd"), dir))) {
        @host.checked(() => {
          task_id = prop(task, "id")
          task_id
        })
        |> ignore
      }
    }
    return task_id
  })
}

///|
#export_name("get__DaemonService__api__0")
pub fn daemon_service_get_api(receiver : V) -> V {
  return prop(receiver, "_api")
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  ignore(put(prop(api_bindings, "DaemonService"), "_instance", undef()))
  obj([("DaemonService", prop(api_bindings, "DaemonService"))])
}
