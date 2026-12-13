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
  combine,
  obj,
  merge,
  sequence,
  entries,
  optional_invoke,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
#export_name("base__Node__Object__0")
pub fn node_init(receiver : V) -> V {
  put(receiver, "value", v("")) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "files", sequence([])) |> ignore
  put(receiver, "checked", v(false)) |> ignore
  put(receiver, "isConnected", v(true)) |> ignore
  put(receiver, "events", make(global_value("Map"), [])) |> ignore
  undef()
}

///|
#export_name("method__Node__addEventListener__2")
pub fn node_add_event_listener(receiver : V, key : V, fn_value : V) -> V {
  call(prop(receiver, "events"), "set", [key, fn_value]) |> ignore
  undef()
}

///|
#export_name("method__Node__fire__1")
pub fn node_fire(receiver : V, key : V) -> V {
  promise(() => {
    return @host.checked(() => {
      optional_invoke(call(prop(receiver, "events"), "get", [key]), [])
    })
  })
}

///|
fn verify_gateway_book_handoff(base : V) -> V {
  promise(() => {
    let nodes : V = @host.checked(() => make(global_value("Map"), []))
    let downloads : V = sequence([])
    let saved : V = @host.checked(() => make(global_value("Map"), []))
    let document : V = @host.checked(() => {
      obj([
        (
          "getElementById",
          v(fn(id : V) -> V {
            if truthy(v(!truthy(call(nodes, "has", [id])))) {
              call(nodes, "set", [id, make(prop(api_bindings, "Node"), [])])
              |> ignore
            }
            return call(nodes, "get", [id])
          }),
        ),
      ])
    })
    let node : V = v(fn(id : V) -> V {
      return call(document, "getElementById", [combine(v("claw-book-"), id)])
    })
    @host.checked(() => {
      put(
        invoke(node, [v("context")]),
        "textContent",
        call(global_value("JSON"), "stringify", [
          obj([
            ("run_id", v("run-book-http")),
            ("status", v("Succeeded")),
            ("artifacts", sequence([obj([("id", v("book-text"))])])),
          ]),
        ]),
      )
    })
    |> ignore
    let binding : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "bindBookOutcome"), [
        document,
        obj([
          (
            "storage",
            obj([
              (
                "getItem",
                v(fn(key : V) -> V { return call(saved, "get", [key]) }),
              ),
              (
                "setItem",
                v(fn(key : V, value : V) -> V {
                  return call(saved, "set", [key, value])
                }),
              ),
            ]),
          ),
          (
            "download",
            v(fn(raw_value : V) -> V {
              return call(downloads, "push", [raw_value])
            }),
          ),
        ]),
      ])
    })
    @host.checked(() => put(invoke(node, [v("choose-0")]), "checked", v(true)))
    |> ignore
    @host.checked(() => {
      put(
        invoke(node, [v("summary")]),
        "value",
        v(
          "Native HTTP fixture retained exact text; synthetic completed record, no external provider, customer or real reviewer exercised.",
        ),
      )
    })
    |> ignore
    @host.checked(() => {
      put(invoke(node, [v("observed")]), "value", v("2026-10-07T01:00:00Z"))
    })
    |> ignore
    for
      gap in entries(
        sequence([v("information"), v("recognition"), v("decisiveness")]),
      ) {
      @host.checked(() => {
        put(invoke(node, [combine(gap, v("-severity"))]), "value", v("0"))
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(node, [combine(gap, v("-summary"))]),
          "value",
          v(
            "Explicitly absent within this bounded retention fixture; no broader finding asserted.",
          ),
        )
      })
      |> ignore
    }
    wait(() => call(invoke(node, [v("choose-0")]), "fire", [v("change")]))
    |> ignore
    wait(() => call(invoke(node, [v("freeze")]), "fire", [v("click")]))
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(prop(binding, "session"), "state"), "source"),
        absent,
        v("Unauthenticated source must not freeze"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(
        prop(global_value("globalThis"), "__moonclawTransport"),
        "setToken",
        [base, v("fixture-only-token")],
      )
    })
    |> ignore
    wait(() => call(invoke(node, [v("freeze")]), "fire", [v("click")]))
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        prop(prop(prop(binding, "session"), "state"), "source"),
        prop(invoke(node, [v("status")]), "textContent"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          lookup(
            prop(
              prop(prop(prop(binding, "session"), "state"), "source"),
              "artifacts",
            ),
            v(0),
          ),
          "text",
        ),
        v("﻿Native gateway text 报告\u0000<&>\n"),
      ])
    })
    |> ignore
    wait(() => call(invoke(node, [v("export")]), "fire", [v("click")]))
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(downloads, "length"),
        v(1),
        prop(invoke(node, [v("status")]), "textContent"),
      ])
    })
    |> ignore
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      prop(
        lookup(
          prop(
            prop(
              wait(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "readHandoff"),
                  [lookup(downloads, v(0))],
                )
              }),
              "source",
            ),
            "artifacts",
          ),
          v(0),
        ),
        "text",
      ),
      v("﻿Native gateway text 报告\u0000<&>\n"),
    ])
    |> ignore
    let same_value : V = prop(
      prop(prop(binding, "session"), "state"),
      "handoff",
    )
    @host.checked(() => {
      call(prop(global_value("globalThis"), "__moonclawTransport"), "clear", [])
    })
    |> ignore
    wait(() => call(invoke(node, [v("export")]), "fire", [v("click")]))
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(downloads, "length"),
        v(1),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(prop(binding, "session"), "state"), "handoff"),
        same_value,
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
  if truthy(v(!truthy(prop(global_value("globalThis"), "crypto")))) {
    put(
      global_value("globalThis"),
      "crypto",
      prop(prop(api_bindings, "dependency_1"), "webcrypto"),
    )
    |> ignore
  }
  obj([("verifyGatewayBookHandoff", v(verify_gateway_book_handoff))])
}
