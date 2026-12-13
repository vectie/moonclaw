///|
using @host {
  type V,
  v,
  prop,
  undef,
  call,
  put,
  lookup,
  truthy,
  number,
  same,
  obj,
  sequence,
  scalar,
}

///|
fn get_value(obj_value : V) -> V {
  return prop(obj_value, "dynamicVariables")
}

///|
fn add(obj_value : V, variable : V) -> V {
  call(prop(obj_value, "dynamicVariables"), "push", [variable]) |> ignore
  undef()
}

///|
fn update_ranges(obj_value : V, new_ranges : V) -> V {
  let current_variables : V = prop(obj_value, "dynamicVariables")
  if truthy(
      v(!same(prop(new_ranges, "length"), prop(current_variables, "length"))),
    ) {
    return undef()
  }
  let new_variables : V = sequence([])
  for i = v(0)
      truthy(v(number(i) < scalar(new_ranges, "length")))
      i = v(number(i) + 1.0) {
    let range : V = lookup(new_ranges, i)
    let variable : V = lookup(current_variables, i)
    put(variable, "start", prop(range, "start")) |> ignore
    put(variable, "end", prop(range, "end")) |> ignore
    if truthy(v(same(prop(range, "start"), prop(range, "end")))) {
      continue
    }
    call(new_variables, "push", [variable]) |> ignore
  }
  put(obj_value, "dynamicVariables", new_variables) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([
    ("add", v(add)),
    ("get", v(get_value)),
    ("updateRanges", v(update_ranges)),
  ])
}
