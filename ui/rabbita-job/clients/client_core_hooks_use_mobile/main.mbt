///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  truthy,
  string,
  number,
  obj,
  merge,
  sequence,
}

///|
let api_bindings : V = obj([])

///|
let k_mobile_breakpoint : Ref[V] = Ref(undef())

///|
fn use_is_mobile() -> V {
  let group_96 : V = call(prop(api_bindings, "dependency_0"), "useState", [
    {
      v(0) |> ignore
      undef()
    },
  ])
  let is_mobile : V = opt(group_96, "0")
  let set_is_mobile : V = opt(group_96, "1")
  call(prop(api_bindings, "dependency_0"), "useEffect", [
    v(fn() -> V {
      let mql : V = call(global_value("window"), "matchMedia", [
        v(
          "(max-width: " +
          string(v(number(k_mobile_breakpoint.val) - 1.0)) +
          "px)",
        ),
      ])
      let on_change : V = v(fn() -> V {
        invoke(set_is_mobile, [
          v(
            number(prop(global_value("window"), "innerWidth")) <
            number(k_mobile_breakpoint.val),
          ),
        ])
        |> ignore
        undef()
      })
      call(mql, "addEventListener", [v("change"), on_change]) |> ignore
      invoke(set_is_mobile, [
        v(
          number(prop(global_value("window"), "innerWidth")) <
          number(k_mobile_breakpoint.val),
        ),
      ])
      |> ignore
      return v(fn() -> V {
        return call(mql, "removeEventListener", [v("change"), on_change])
      })
    }),
    sequence([]),
  ])
  |> ignore
  return v(!truthy(v(!truthy(is_mobile))))
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_mobile_breakpoint.val = v(768)
  obj([("useIsMobile", v(use_is_mobile))])
}
