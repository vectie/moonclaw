///|
using @host {type V, v, undef, put, lookup, string, obj}

///|
let state : Ref[V] = Ref(undef())

///|
fn get_value(key : V) -> V {
  let value : V = lookup(state.val, key)
  return value
}

///|
fn set(key : V, value : V) -> V {
  put(state.val, string(key), value) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  state.val = obj([])
  obj([("get", v(get_value)), ("set", v(set))])
}
