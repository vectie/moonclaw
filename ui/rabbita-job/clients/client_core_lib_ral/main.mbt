///|
using @host {
  type V,
  v,
  global_value,
  undef,
  make,
  truthy,
  same,
  obj,
  throw_value,
}

///|
let _ral : Ref[V] = Ref(undef())

///|
fn k_ral() -> V {
  if truthy(
      v(
        same(
          _ral.val,
          {
            v(0) |> ignore
            undef()
          },
        ),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("No runtime abstraction layer installed")]),
    )
  }
  return _ral.val
}

///|
fn install(ral : V) -> V {
  ({
    _ral.val = ral
    _ral.val
  })
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("RAL", v(k_ral)), ("install", v(install))])
}
