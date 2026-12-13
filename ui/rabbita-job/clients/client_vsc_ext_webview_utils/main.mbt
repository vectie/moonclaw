///|
using @host {
  type V,
  v,
  global_value,
  undef,
  call,
  truthy,
  string,
  obj,
  then_value,
  scalar,
}

///|
fn root_data(key : V) -> V {
  let root : V = call(global_value("document"), "getElementById", [v("root")])
  let data_value : V = call(root, "getAttribute", [v("data-" + string(key))])
  if truthy(then_value(data_value, () => v(scalar(data_value, "length") > 0.0))) {
    return data_value
  }
  return {
    v(0) |> ignore
    undef()
  }
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("rootData", v(root_data))])
}
