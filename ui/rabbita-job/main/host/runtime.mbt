///|
/// Preserve method receivers and variadic argument lists for event handlers.
pub fn wrap_method(handler : (V, V) -> V) -> V {
  create("Proxy", [
    v(() => ()),
    obj([
      ("apply", v((_ : V, receiver : V, args : V) => handler(receiver, args))),
    ]),
  ])
}

///|

///|
/// Model host constructors in deterministic DOM tests.
pub fn wrap_constructor(handler : (V) -> V) -> V {
  create("Proxy", [
    global_value("Object"),
    obj([("construct", v((_ : V, args : V) => handler(args)))]),
  ])
}

///|
pub fn async_iterator(stream : V) -> V {
  let key = prop(global_value("Symbol"), "asyncIterator")
  let iterator = call(global_value("Reflect"), "get", [stream, key])
  call(iterator, "call", [stream])
}
