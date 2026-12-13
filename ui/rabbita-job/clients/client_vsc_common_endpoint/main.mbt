///|
using @host {
  type V,
  v,
  prop,
  undef,
  call,
  invoke,
  truthy,
  same,
  obj,
  sequence,
  entries,
}

///|
fn new_endpoint(provider : V, post_message : V, tag : V) -> V {
  let listeners : V = sequence([])
  call(provider, "addEventListener", [
    v("message"),
    v(fn(event : V) -> V {
      let wrap_message : V = prop(event, "data")
      if truthy(v(same(prop(wrap_message, "__tag"), tag))) {
        for listener in entries(listeners) {
          invoke(listener, [obj([("data", prop(wrap_message, "message"))])])
          |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  return obj([
    (
      "addEventListener",
      v(fn(_type : V, listener : V) -> V {
        call(listeners, "push", [listener]) |> ignore
        undef()
      }),
    ),
    (
      "removeEventListener",
      v(fn(_type : V, listener : V) -> V {
        let index : V = call(listeners, "indexOf", [listener])
        if truthy(v(!same(index, v(-1.0)))) {
          call(listeners, "splice", [index, v(1)]) |> ignore
        }
        undef()
      }),
    ),
    (
      "postMessage",
      v(fn(message : V) -> V {
        invoke(post_message, [obj([("__tag", tag), ("message", message)])])
        |> ignore
        undef()
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("newEndpoint", v(new_endpoint))])
}
