///|
using @host {
  type V,
  v,
  global_value,
  undef,
  call,
  invoke,
  put,
  lookup,
  truthy,
  string,
  obj,
}

///|
let commands : Ref[V] = Ref(undef())

///|
fn register_command(id : V, callback : V) -> V {
  put(commands.val, string(id), callback) |> ignore
  obj([
    (
      "dispose",
      v(() => {
        call(global_value("Reflect"), "deleteProperty", [commands.val, id])
        |> ignore
        undef()
      }),
    ),
  ])
}

///|
fn execute_command(_receiver : V, arguments : V) -> V {
  let id = @host.prop(arguments, "0")
  let handler = lookup(commands.val, id)
  if !truthy(handler) {
    call(global_value("console"), "error", [
      v("Command " + string(id) + " not found"),
    ])
    |> ignore
    return undef()
  }
  invoke(handler, call(arguments, "slice", [v(1)]).cast())
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  commands.val = obj([])
  obj([
    ("executeCommand", @host.wrap_method(execute_command)),
    ("registerCommand", v(register_command)),
  ])
}
