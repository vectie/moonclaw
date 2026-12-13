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
  make,
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  fallback,
  then_value,
  default_value,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let need : Ref[V] = Ref(undef())

///|
let unsigned : Ref[V] = Ref(undef())

///|
fn shift_exponent(text : V, shift : V) -> V {
  let negative : V = call(text, "startsWith", [v("-")])
  let digits : V = invoke(unsigned.val, [
    call(text, "replace", [
      make(global_value("RegExp"), [v("^[+-]"), v("u")]),
      v(""),
    ]),
  ])
  if truthy(v(!truthy(shift))) {
    return combine(
      if truthy(then_value(negative, () => v(!same(digits, v("0"))))) {
        v("-")
      } else {
        v("")
      },
      digits,
    )
  }
  let adjustment : V = invoke(global_value("String"), [
    call(global_value("Math"), "abs", [shift]),
  ])
  let same_value : V = v(same(negative, v(number(shift) < 0.0)))
  let mut a : V = digits
  let mut b : V = adjustment
  let mut sign : V = negative
  if truthy(
      then_value(v(!truthy(same_value)), () => {
        fallback(v(scalar(a, "length") < scalar(b, "length")), () => {
          then_value(v(same(prop(a, "length"), prop(b, "length"))), () => {
            v(number(a) < number(b))
          })
        })
      }),
    ) {
    ({
      let assigned = sequence([b, a])
      ({
        a = prop(assigned, "0")
        a
      })
      |> ignore
      ({
        b = prop(assigned, "1")
        b
      })
      |> ignore
      assigned
    })
    |> ignore
    ({
      sign = v(number(shift) < 0.0)
      sign
    })
    |> ignore
  }
  let result_value : V = sequence([])
  let mut carry : V = v(0)
  {
    let mut i : V = v(scalar(a, "length") - 1.0)
    let mut j : V = v(scalar(b, "length") - 1.0)
    while truthy(fallback(v(number(i) >= 0.0), () => v(number(j) >= 0.0))) {
      let x : V = if truthy(v(number(i) >= 0.0)) {
        v(number(call(a, "charCodeAt", [i])) - 48.0)
      } else {
        v(0)
      }
      let y : V = if truthy(v(number(j) >= 0.0)) {
        v(number(call(b, "charCodeAt", [j])) - 48.0)
      } else {
        v(0)
      }
      let value : V = if truthy(same_value) {
        combine(combine(x, y), carry)
      } else {
        v(number(x) - number(y) - number(carry))
      }
      call(result_value, "push", [
        invoke(global_value("String"), [
          v(number(combine(value, v(10))).mod(10.0)),
        ]),
      ])
      |> ignore
      ({
        carry = if truthy(same_value) {
          call(global_value("Math"), "floor", [v(number(value) / 10.0)])
        } else if truthy(v(number(value) < 0.0)) {
          v(1)
        } else {
          v(0)
        }
        carry
      })
      |> ignore
      ({
        ({
          let prior = i
          ({
            i = v(number(i) - number(v(1)))
            i
          })
          |> ignore
          prior
        })
        |> ignore
        let prior = j
        ({
          j = v(number(j) - number(v(1)))
          j
        })
        |> ignore
        prior
      })
      |> ignore
    }
  }
  if truthy(then_value(same_value, () => carry)) {
    call(result_value, "push", [v("1")]) |> ignore
  }
  let value : V = invoke(unsigned.val, [
    call(call(result_value, "reverse", []), "join", [v("")]),
  ])
  return combine(
    if truthy(then_value(sign, () => v(!same(value, v("0"))))) {
      v("-")
    } else {
      v("")
    },
    value,
  )
}

///|
fn decimal_key(token : V) -> V {
  let group_1312 : V = call(call(token, "toLowerCase", []), "split", [v("e")])
  let mantissa : V = opt(group_1312, "0")
  let exponent : V = default_value(opt(group_1312, "1"), () => v("0"))
  let negative : V = call(mantissa, "startsWith", [v("-")])
  let body : V = if truthy(negative) {
    call(mantissa, "slice", [v(1)])
  } else {
    mantissa
  }
  let dot : V = call(body, "indexOf", [v(".")])
  let fraction : V = if truthy(v(number(dot) < 0.0)) {
    v(0)
  } else {
    v(scalar(body, "length") - number(dot) - 1.0)
  }
  let coefficient : V = invoke(unsigned.val, [
    call(body, "replace", [v("."), v("")]),
  ])
  if truthy(v(same(coefficient, v("0")))) {
    return v("0")
  }
  let significant : V = call(coefficient, "replace", [
    make(global_value("RegExp"), [v("0+$"), v("u")]),
    v(""),
  ])
  return combine(
    combine(
      combine(if truthy(negative) { v("-") } else { v("") }, significant),
      v("e"),
    ),
    shift_exponent(
      exponent,
      v(
        scalar(coefficient, "length") -
        scalar(significant, "length") -
        number(fraction),
      ),
    ),
  )
}

///|
fn scalar_key(node : V) -> V {
  if truthy(v(same(prop(node, "type"), v("number")))) {
    return decimal_key(prop(node, "json_text"))
  }
  if truthy(v(same(prop(node, "type"), v("string")))) {
    return call(global_value("JSON"), "parse", [prop(node, "json_text")])
  }
  return prop(node, "json_text")
}

///|
fn prepare_j_s_o_n_cohort(predicate : V) -> V {
  if truthy(v(!@host.exists(predicate))) {
    return absent
  }
  invoke(need.val, [
    then_value(
      then_value(
        then_value(
          v(same(v(type_name(prop(predicate, "pointer"))), v("string"))),
          () => call(prop(predicate, "pointer"), "isWellFormed", []),
        ),
        () => {
          call(
            make(global_value("RegExp"), [
              v("^(?:\\/(?:[^~]|~[01])*)?$"),
              v("u"),
            ]),
            "test",
            [prop(predicate, "pointer")],
          )
        },
      ),
      () => {
        v(
          scalar(
            call(make(global_value("TextEncoder"), []), "encode", [
              prop(predicate, "pointer"),
            ]),
            "length",
          ) <=
          4096.0,
        )
      },
    ),
    v("Use an exact relative JSON Pointer for the cohort field"),
  ])
  |> ignore
  invoke(need.val, [
    call(
      sequence([v("string"), v("number"), v("boolean"), v("null")]),
      "includes",
      [prop(predicate, "type")],
    ),
    v("Choose a scalar cohort type"),
  ])
  |> ignore
  invoke(need.val, [
    then_value(
      v(same(v(type_name(prop(predicate, "json_text"))), v("string"))),
      () => {
        v(
          scalar(
            call(make(global_value("TextEncoder"), []), "encode", [
              prop(predicate, "json_text"),
            ]),
            "length",
          ) <=
          4096.0,
        )
      },
    ),
    v("Cohort equality value must be at most 4096 UTF-8 bytes"),
  ])
  |> ignore
  let value : V = lookup(
    prop(
      invoke(prop(prop(api_bindings, "dependency_0"), "parseJSONSource"), [
        prop(predicate, "json_text"),
      ]),
      "nodes",
    ),
    v(0),
  )
  invoke(need.val, [
    v(same(prop(value, "type"), prop(predicate, "type"))),
    v("Enter one JSON scalar matching the chosen type (strings need quotes)"),
  ])
  |> ignore
  return call(global_value("Object"), "freeze", [
    obj([
      ("pointer", prop(predicate, "pointer")),
      ("type", prop(predicate, "type")),
      ("json_text", prop(predicate, "json_text")),
      ("key", scalar_key(value)),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  need.val = v(fn(ok : V, message : V) -> V {
    if truthy(v(!truthy(ok))) {
      return throw_value(make(global_value("Error"), [message]))
    }
    undef()
  })
  unsigned.val = v(fn(text : V) -> V {
    return fallback(
      call(text, "replace", [
        make(global_value("RegExp"), [v("^0+"), v("u")]),
        v(""),
      ]),
      () => v("0"),
    )
  })
  obj([
    ("scalarKey", v(scalar_key)),
    ("prepareJSONCohort", v(prepare_j_s_o_n_cohort)),
  ])
}
