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
  string,
  number,
  same,
  obj,
  merge,
  sequence,
  entries,
  wrap_exception,
}

///|
let api_bindings : V = obj([])

///|
fn cn(inputs : V) -> V {
  return invoke(prop(prop(api_bindings, "dependency_1"), "twMerge"), [
    invoke(prop(prop(api_bindings, "dependency_0"), "clsx"), [inputs]),
  ])
}

///|
fn base(path : V) -> V {
  return call(
    call(path, "split", [make(global_value("RegExp"), [v("\\/|\\\\"), v("")])]),
    "at",
    [v(-1.0)],
  )
}

///|
fn json_parse_safe(str : V) -> V {
  let attempted = wrap_exception(() => {
    return sequence([
      call(global_value("JSON"), "parse", [str]),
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
}

///|
fn compose_message(input : V, dynamic_variables : V) -> V {
  let chars : V = call(input, "split", [v("")])
  for v_value in entries(dynamic_variables) {
    let variant_code = prop(prop(v_value, "info"), "kind")
    if same(variant_code, v("command")) {
      continue
    } else if same(variant_code, v("symbol")) || same(variant_code, v("file")) {
      let group_576 : V = prop(v_value, "info")
      let name : V = prop(group_576, "name")
      let uri : V = prop(group_576, "uri")
      let file_link : V = v("[#" + string(name) + "](" + string(uri) + ")")
      call(chars, "splice", [
        prop(v_value, "start"),
        v(number(prop(v_value, "end")) - number(prop(v_value, "start"))),
        file_link,
      ])
      |> ignore
      continue
    }
  }
  return call(chars, "join", [v("")])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    ("base", v(base)),
    ("cn", @host.wrap_method((_receiver, inputs) => cn(inputs))),
    ("composeMessage", v(compose_message)),
    ("jsonParseSafe", v(json_parse_safe)),
  ])
}
