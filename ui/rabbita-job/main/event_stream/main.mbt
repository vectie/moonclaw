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
  put,
  lookup,
  truthy,
  string,
  same,
  obj,
  sequence,
  fallback,
  then_value,
  absent,
}

///|
pub fn start_job_ui_event_stream(environment : V, url : V, notify : V) -> V {
  let key : V = v("__moonclawJobUiStream")
  let current_value : V = lookup(prop(environment, "window"), key)
  if truthy(then_value(current_value, () => prop(current_value, "es"))) {
    call(prop(current_value, "es"), "close", []) |> ignore
  }
  if truthy(
      then_value(current_value, () => {
        v(@host.exists(prop(current_value, "drainTimer")))
      }),
    ) {
    call(environment, "clearTimeout", [prop(current_value, "drainTimer")])
    |> ignore
  }
  let state : V = obj([
    ("queue", sequence([])),
    ("closed", v(false)),
    ("error", absent),
    ("es", absent),
    ("drainTimer", absent),
  ])
  let schedule_drain : V = v(fn() -> V {
    if truthy(
        fallback(v(!same(lookup(prop(environment, "window"), key), state)), () => {
          v(@host.exists(prop(state, "drainTimer")))
        }),
      ) {
      return undef()
    }
    put(
      state,
      "drainTimer",
      call(environment, "setTimeout", [
        v(fn() -> V {
          put(state, "drainTimer", absent) |> ignore
          if truthy(v(same(lookup(prop(environment, "window"), key), state))) {
            invoke(notify, []) |> ignore
          }
          undef()
        }),
        v(16),
      ]),
    )
    |> ignore
    undef()
  })
  let es : V = make(prop(environment, "EventSource"), [url])
  put(state, "es", es) |> ignore
  call(es, "addEventListener", [
    v("job_ui_event"),
    v(fn(event : V) -> V {
      if truthy(
          fallback(v(!same(lookup(prop(environment, "window"), key), state)), () => {
            prop(state, "closed")
          }),
        ) {
        return undef()
      }
      call(prop(state, "queue"), "push", [prop(event, "data")]) |> ignore
      invoke(schedule_drain, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(es, "addEventListener", [
    v("job_ui_complete"),
    v(fn() -> V {
      if truthy(
          fallback(v(!same(lookup(prop(environment, "window"), key), state)), () => {
            prop(state, "closed")
          }),
        ) {
        return undef()
      }
      put(state, "closed", v(true)) |> ignore
      call(es, "close", []) |> ignore
      invoke(schedule_drain, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  put(
    es,
    "onerror",
    v(fn() -> V {
      if truthy(
          fallback(v(!same(lookup(prop(environment, "window"), key), state)), () => {
            prop(state, "closed")
          }),
        ) {
        return undef()
      }
      put(state, "error", v("stream_error")) |> ignore
      put(state, "closed", v(true)) |> ignore
      call(es, "close", []) |> ignore
      invoke(schedule_drain, []) |> ignore
      undef()
    }),
  )
  |> ignore
  put(prop(environment, "window"), string(key), state) |> ignore
  undef()
}

///|
pub fn stop_job_ui_event_stream(environment : V) -> V {
  let key : V = v("__moonclawJobUiStream")
  let state : V = lookup(prop(environment, "window"), key)
  if truthy(then_value(state, () => prop(state, "es"))) {
    call(prop(state, "es"), "close", []) |> ignore
  }
  if truthy(then_value(state, () => v(@host.exists(prop(state, "drainTimer"))))) {
    call(environment, "clearTimeout", [prop(state, "drainTimer")]) |> ignore
  }
  put(prop(environment, "window"), string(key), absent) |> ignore
  undef()
}

///|
pub fn drain_job_ui_event_stream(environment : V) -> V {
  let key : V = v("__moonclawJobUiStream")
  let state : V = lookup(prop(environment, "window"), key)
  if truthy(v(!truthy(state))) {
    return call(global_value("JSON"), "stringify", [
      obj([("entries", sequence([])), ("closed", v(true)), ("error", absent)]),
    ])
  }
  let payload : V = obj([
    (
      "entries",
      call(prop(state, "queue"), "splice", [
        v(0),
        prop(prop(state, "queue"), "length"),
      ]),
    ),
    ("closed", v(!truthy(v(!truthy(prop(state, "closed")))))),
    ("error", prop(state, "error")),
  ])
  if truthy(
      then_value(prop(state, "closed"), () => v(!truthy(prop(state, "error")))),
    ) {
    put(prop(environment, "window"), string(key), absent) |> ignore
  }
  return call(global_value("JSON"), "stringify", [payload])
}

///|
pub fn start_acp_ui_event_stream(environment : V, url : V, notify : V) -> V {
  let key : V = v("__moonclawAcpUiStream")
  let current_value : V = lookup(prop(environment, "window"), key)
  if truthy(then_value(current_value, () => prop(current_value, "es"))) {
    call(prop(current_value, "es"), "close", []) |> ignore
  }
  if truthy(
      then_value(current_value, () => {
        v(@host.exists(prop(current_value, "drainTimer")))
      }),
    ) {
    call(environment, "clearTimeout", [prop(current_value, "drainTimer")])
    |> ignore
  }
  let state : V = obj([
    ("queue", sequence([])),
    ("closed", v(false)),
    ("error", absent),
    ("es", absent),
    ("drainTimer", absent),
  ])
  let schedule_drain : V = v(fn() -> V {
    if truthy(
        fallback(v(!same(lookup(prop(environment, "window"), key), state)), () => {
          v(@host.exists(prop(state, "drainTimer")))
        }),
      ) {
      return undef()
    }
    put(
      state,
      "drainTimer",
      call(environment, "setTimeout", [
        v(fn() -> V {
          put(state, "drainTimer", absent) |> ignore
          if truthy(v(same(lookup(prop(environment, "window"), key), state))) {
            invoke(notify, []) |> ignore
          }
          undef()
        }),
        v(16),
      ]),
    )
    |> ignore
    undef()
  })
  let es : V = make(prop(environment, "EventSource"), [url])
  put(state, "es", es) |> ignore
  call(es, "addEventListener", [
    v("acp_ui_event"),
    v(fn(event : V) -> V {
      if truthy(
          fallback(v(!same(lookup(prop(environment, "window"), key), state)), () => {
            prop(state, "closed")
          }),
        ) {
        return undef()
      }
      call(prop(state, "queue"), "push", [prop(event, "data")]) |> ignore
      invoke(schedule_drain, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(es, "addEventListener", [
    v("acp_ui_complete"),
    v(fn() -> V {
      if truthy(
          fallback(v(!same(lookup(prop(environment, "window"), key), state)), () => {
            prop(state, "closed")
          }),
        ) {
        return undef()
      }
      put(state, "closed", v(true)) |> ignore
      call(es, "close", []) |> ignore
      invoke(schedule_drain, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  put(
    es,
    "onerror",
    v(fn() -> V {
      if truthy(
          fallback(v(!same(lookup(prop(environment, "window"), key), state)), () => {
            prop(state, "closed")
          }),
        ) {
        return undef()
      }
      put(state, "error", v("stream_error")) |> ignore
      put(state, "closed", v(true)) |> ignore
      call(es, "close", []) |> ignore
      invoke(schedule_drain, []) |> ignore
      undef()
    }),
  )
  |> ignore
  put(prop(environment, "window"), string(key), state) |> ignore
  undef()
}

///|
pub fn stop_acp_ui_event_stream(environment : V) -> V {
  let key : V = v("__moonclawAcpUiStream")
  let state : V = lookup(prop(environment, "window"), key)
  if truthy(then_value(state, () => prop(state, "es"))) {
    call(prop(state, "es"), "close", []) |> ignore
  }
  if truthy(then_value(state, () => v(@host.exists(prop(state, "drainTimer"))))) {
    call(environment, "clearTimeout", [prop(state, "drainTimer")]) |> ignore
  }
  put(prop(environment, "window"), string(key), absent) |> ignore
  undef()
}

///|
pub fn drain_acp_ui_event_stream(environment : V) -> V {
  let key : V = v("__moonclawAcpUiStream")
  let state : V = lookup(prop(environment, "window"), key)
  if truthy(v(!truthy(state))) {
    return call(global_value("JSON"), "stringify", [
      obj([("entries", sequence([])), ("closed", v(true)), ("error", absent)]),
    ])
  }
  let payload : V = obj([
    (
      "entries",
      call(prop(state, "queue"), "splice", [
        v(0),
        prop(prop(state, "queue"), "length"),
      ]),
    ),
    ("closed", v(!truthy(v(!truthy(prop(state, "closed")))))),
    ("error", prop(state, "error")),
  ])
  if truthy(
      then_value(prop(state, "closed"), () => v(!truthy(prop(state, "error")))),
    ) {
    put(prop(environment, "window"), string(key), absent) |> ignore
  }
  return call(global_value("JSON"), "stringify", [payload])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([
    ("start_job_ui_event_stream", v(start_job_ui_event_stream)),
    ("stop_job_ui_event_stream", v(stop_job_ui_event_stream)),
    ("drain_job_ui_event_stream", v(drain_job_ui_event_stream)),
    ("start_acp_ui_event_stream", v(start_acp_ui_event_stream)),
    ("stop_acp_ui_event_stream", v(stop_acp_ui_event_stream)),
    ("drain_acp_ui_event_stream", v(drain_acp_ui_event_stream)),
  ])
}
