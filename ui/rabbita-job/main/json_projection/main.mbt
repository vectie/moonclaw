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
  put,
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  type_name,
  scalar,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let need : Ref[V] = Ref(undef())

///|
let valid_pointer : Ref[V] = Ref(undef())

///|
let overlap : Ref[V] = Ref(undef())

///|
let validate_fields : Ref[V] = Ref(undef())

///|
fn parse_j_s_o_n_projection_fields(input : V) -> V {
  invoke(need.val, [
    then_value(
      then_value(v(same(v(type_name(input)), v("string"))), () => {
        call(input, "isWellFormed", [])
      }),
      () => {
        v(
          number(
            invoke(prop(prop(api_bindings, "dependency_2"), "byteLength"), [
              input,
            ]),
          ) <=
          16384.0,
        )
      },
    ),
    v("Use at most 16384 UTF-8 bytes for ordered field pointers"),
  ])
  |> ignore
  let mut fields : V = sequence([input])
  if truthy(call(call(input, "trimStart", []), "startsWith", [v("[")])) {
    let attempted = wrap_exception(() => {
      ({
        fields = call(global_value("JSON"), "parse", [input])
        fields
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        return throw_value(
          make(global_value("Error"), [
            v(
              "Enter an exact pointer or a JSON array of pointer strings, for example [\"/id\",\"/amount\"]",
            ),
          ]),
        )
      }
    }
  }
  return invoke(validate_fields.val, [fields])
}

///|
fn project_j_s_o_n_record_fields(
  snapshot : V,
  mode : V,
  collection_id : V,
  relatives : V,
  arg_4 : V,
) -> V {
  let predicate : V = default_value(arg_4, () => absent)
  let fields : V = invoke(validate_fields.val, [relatives])
  invoke(need.val, [
    call(sequence([v("array"), v("jsonl")]), "includes", [mode]),
    v("Choose array items or JSON Lines documents"),
  ])
  |> ignore
  let mut records : V = undef()
  if truthy(v(same(mode, v("jsonl")))) {
    invoke(need.val, [
      v(same(prop(snapshot, "format"), v("jsonl"))),
      v("Import JSON Lines before projecting its documents"),
    ])
    |> ignore
    ({
      records = call(prop(snapshot, "nodes"), "filter", [
        v(fn(node : V) -> V { return v(same(prop(node, "pointer"), v(""))) }),
      ])
      records
    })
    |> ignore
  } else {
    let collection : V = call(prop(snapshot, "nodes"), "find", [
      v(fn(node : V) -> V { return v(same(prop(node, "id"), collection_id)) }),
    ])
    invoke(need.val, [
      v(same(opt(collection, "type"), v("array"))),
      v("Inspect an array to use its immediate items as records"),
    ])
    |> ignore
    let prefix : V = combine(prop(collection, "pointer"), v("/"))
    ({
      records = call(prop(snapshot, "nodes"), "filter", [
        v(fn(node : V) -> V {
          return then_value(
            then_value(
              v(same(prop(node, "document"), prop(collection, "document"))),
              () => call(prop(node, "pointer"), "startsWith", [prefix]),
            ),
            () => {
              v(
                !truthy(
                  call(
                    call(prop(node, "pointer"), "slice", [
                      prop(prefix, "length"),
                    ]),
                    "includes",
                    [v("/")],
                  ),
                ),
              )
            },
          )
        }),
      ])
      records
    })
    |> ignore
  }
  let by_id : V = make(global_value("Map"), [
    call(prop(snapshot, "nodes"), "map", [
      v(fn(node : V) -> V { return sequence([prop(node, "id"), node]) }),
    ]),
  ])
  let cohort : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "prepareJSONCohort"),
    [predicate],
  )
  let total : V = prop(records, "length")
  let mut predicate_missing : V = v(0)
  if truthy(cohort) {
    ({
      records = call(records, "filter", [
        v(fn(record : V) -> V {
          let value : V = call(by_id, "get", [
            invoke(prop(prop(api_bindings, "dependency_0"), "nodeId"), [
              prop(record, "document"),
              combine(prop(record, "pointer"), prop(cohort, "pointer")),
            ]),
          ])
          if truthy(v(!truthy(value))) {
            ({
              let prior = predicate_missing
              ({
                predicate_missing = combine(predicate_missing, v(1))
                predicate_missing
              })
              |> ignore
              prior
            })
            |> ignore
          }
          return then_value(v(same(opt(value, "type"), prop(cohort, "type"))), () => {
            v(
              same(
                invoke(prop(prop(api_bindings, "dependency_1"), "scalarKey"), [
                  value,
                ]),
                prop(cohort, "key"),
              ),
            )
          })
        }),
      ])
      records
    })
    |> ignore
  }
  invoke(need.val, [
    v(
      scalar(records, "length") * scalar(fields, "length") <=
      number(prop(prop(prop(api_bindings, "dependency_0"), "LIMITS"), "nodes")),
    ),
    v(
      "Record-field preview exceeds 4096 cells; narrow the typed cohort or choose fewer fields. Nothing was added",
    ),
  ])
  |> ignore
  let rows : V = call(records, "map", [
    v(fn(record : V) -> V {
      let cells : V = call(fields, "map", [
        v(fn(relative : V) -> V {
          let pointer : V = combine(prop(record, "pointer"), relative)
          let value : V = fallback(
            call(by_id, "get", [
              invoke(prop(prop(api_bindings, "dependency_0"), "nodeId"), [
                prop(record, "document"),
                pointer,
              ]),
            ]),
            () => absent,
          )
          return call(global_value("Object"), "freeze", [
            obj([
              ("relative", relative),
              ("pointer", pointer),
              (
                "state",
                if truthy(value) {
                  if truthy(v(same(prop(value, "type"), v("null")))) {
                    v("null")
                  } else {
                    v("present")
                  }
                } else {
                  v("missing")
                },
              ),
              ("value", value),
            ]),
          ])
        }),
      ])
      return call(global_value("Object"), "freeze", [
        obj([
          ("document", prop(record, "document")),
          ("record_pointer", prop(record, "pointer")),
          ("cells", call(global_value("Object"), "freeze", [cells])),
        ]),
      ])
    }),
  ])
  let cells : V = call(rows, "flatMap", [
    v(fn(row : V) -> V { return prop(row, "cells") }),
  ])
  let values : V = call(
    call(cells, "filter", [v(fn(cell : V) -> V { return prop(cell, "value") })]),
    "map",
    [v(fn(cell : V) -> V { return prop(cell, "value") })],
  )
  return call(global_value("Object"), "freeze", [
    obj([
      ("snapshot", snapshot),
      ("mode", mode),
      ("collectionId", collection_id),
      ("fields", fields),
      ("cohort", cohort),
      ("total", total),
      ("excluded", v(number(total) - scalar(records, "length"))),
      ("predicateMissing", predicate_missing),
      ("rows", call(global_value("Object"), "freeze", [rows])),
      ("values", call(global_value("Object"), "freeze", [values])),
      ("missing", v(scalar(cells, "length") - scalar(values, "length"))),
    ]),
  ])
}

///|
fn project_j_s_o_n_records(
  snapshot : V,
  mode : V,
  collection_id : V,
  relative : V,
  arg_4 : V,
) -> V {
  let predicate : V = default_value(arg_4, () => absent)
  let projection : V = project_j_s_o_n_record_fields(
    snapshot,
    mode,
    collection_id,
    sequence([relative]),
    predicate,
  )
  return call(global_value("Object"), "freeze", [
    merge([
      obj([]),
      projection,
      obj([
        ("relative", relative),
        (
          "rows",
          call(global_value("Object"), "freeze", [
            call(prop(projection, "rows"), "map", [
              v(fn(row : V) -> V {
                return call(global_value("Object"), "freeze", [
                  merge([
                    obj([]),
                    row,
                    obj([
                      (
                        "pointer",
                        prop(lookup(prop(row, "cells"), v(0)), "pointer"),
                      ),
                      ("value", prop(lookup(prop(row, "cells"), v(0)), "value")),
                    ]),
                  ]),
                ])
              }),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn add_j_s_o_n_projection(selection : V, projection : V, arg_2 : V) -> V {
  let budget : V = default_value(arg_2, () => v(16384))
  invoke(need.val, [
    then_value(projection, () => {
      v(same(prop(projection, "snapshot"), prop(selection, "snapshot")))
    }),
    v("Preview a projection from the current JSON snapshot first"),
  ])
  |> ignore
  let current_value : V = project_j_s_o_n_record_fields(
    prop(selection, "snapshot"),
    prop(projection, "mode"),
    prop(projection, "collectionId"),
    prop(projection, "fields"),
    prop(projection, "cohort"),
  )
  invoke(need.val, [
    v(scalar(prop(current_value, "values"), "length") > 0.0),
    v(
      "No values matched. Inspect the missing paths or change the relative pointer",
    ),
  ])
  |> ignore
  let selected : V = call(selection, "selected", [])
  let additions : V = call(prop(current_value, "values"), "filter", [
    v(fn(value : V) -> V {
      return v(
        !truthy(call(prop(selection, "ids"), "includes", [prop(value, "id")])),
      )
    }),
  ])
  invoke(need.val, [
    v(
      number(combine(prop(selected, "length"), prop(additions, "length"))) <=
      number(
        prop(prop(prop(api_bindings, "dependency_0"), "LIMITS"), "selected"),
      ),
    ),
    v(
      "Projection exceeds 32 selected values; narrow the typed cohort or select individual values. Nothing was added",
    ),
  ])
  |> ignore
  let next : V = sequence(
    spread([v(call(global_value("Array"), "from", [selected]))]).cast(),
  )
  for value in entries(additions) {
    invoke(need.val, [
      v(
        !truthy(
          call(next, "some", [
            v(fn(old : V) -> V { return invoke(overlap.val, [old, value]) }),
          ]),
        ),
      ),
      v(
        "Projection overlaps a selected parent or child; remove that selection first. Nothing was added",
      ),
    ])
    |> ignore
    call(next, "push", [value]) |> ignore
  }
  invoke(need.val, [
    then_value(
      then_value(call(global_value("Number"), "isSafeInteger", [budget]), () => {
        v(number(budget) >= 1024.0)
      }),
      () => v(number(budget) <= 16384.0),
    ),
    v(
      "Choose a selected JSON byte budget from 1024 to 16384. Nothing was added",
    ),
  ])
  |> ignore
  invoke(need.val, [
    v(
      number(
        call(next, "reduce", [
          v(fn(sum : V, value : V) -> V {
            return combine(
              sum,
              invoke(prop(prop(api_bindings, "dependency_2"), "byteLength"), [
                prop(value, "json_text"),
              ]),
            )
          }),
          v(0),
        ]),
      ) <=
      number(budget),
    ),
    v(
      "Projection exceeds the selected JSON byte budget; narrow the fields or cohort, remove values, or raise the bounded budget. Nothing was added",
    ),
  ])
  |> ignore
  put(
    selection,
    "ids",
    call(next, "map", [v(fn(value : V) -> V { return prop(value, "id") })]),
  )
  |> ignore
  return prop(additions, "length")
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
  valid_pointer.val = v(fn(pointer : V) -> V {
    return then_value(
      then_value(v(same(v(type_name(pointer)), v("string"))), () => {
        call(pointer, "isWellFormed", [])
      }),
      () => {
        call(
          make(global_value("RegExp"), [v("^(?:\\/(?:[^~]|~[01])*)?$"), v("u")]),
          "test",
          [pointer],
        )
      },
    )
  })
  overlap.val = v(fn(a : V, b : V) -> V {
    return then_value(v(same(prop(a, "document"), prop(b, "document"))), () => {
      fallback(
        fallback(
          fallback(
            fallback(v(same(prop(a, "pointer"), prop(b, "pointer"))), () => {
              v(same(prop(a, "pointer"), v("")))
            }),
            () => v(same(prop(b, "pointer"), v(""))),
          ),
          () => {
            call(prop(a, "pointer"), "startsWith", [
              combine(prop(b, "pointer"), v("/")),
            ])
          },
        ),
        () => {
          call(prop(b, "pointer"), "startsWith", [
            combine(prop(a, "pointer"), v("/")),
          ])
        },
      )
    })
  })
  validate_fields.val = v(fn(relatives : V) -> V {
    invoke(need.val, [
      then_value(
        then_value(call(global_value("Array"), "isArray", [relatives]), () => {
          v(scalar(relatives, "length") > 0.0)
        }),
        () => {
          v(
            scalar(relatives, "length") <=
            number(
              prop(
                prop(prop(api_bindings, "dependency_0"), "LIMITS"),
                "selected",
              ),
            ),
          )
        },
      ),
      v("Choose one to 32 ordered relative JSON Pointers"),
    ])
    |> ignore
    for i = v(0)
        truthy(v(number(i) < scalar(relatives, "length")))
        i = v(number(i) + 1.0) {
      let pointer : V = lookup(relatives, i)
      invoke(need.val, [
        then_value(invoke(valid_pointer.val, [pointer]), () => {
          v(
            number(
              invoke(prop(prop(api_bindings, "dependency_2"), "byteLength"), [
                pointer,
              ]),
            ) <=
            4096.0,
          )
        }),
        v(
          "Use an exact relative JSON Pointer: empty for each record, /field for a member, ~0 for ~ and ~1 for /.",
        ),
      ])
      |> ignore
      invoke(need.val, [
        v(
          !truthy(
            call(call(relatives, "slice", [v(0), i]), "some", [
              v(fn(old : V) -> V {
                return invoke(overlap.val, [
                  obj([("document", v(1)), ("pointer", old)]),
                  obj([("document", v(1)), ("pointer", pointer)]),
                ])
              }),
            ]),
          ),
        ),
        v(
          "Duplicate or overlapping field pointers; choose separate fields. Nothing was added",
        ),
      ])
      |> ignore
    }
    invoke(need.val, [
      v(
        number(
          invoke(prop(prop(api_bindings, "dependency_2"), "byteLength"), [
            call(global_value("JSON"), "stringify", [relatives]),
          ]),
        ) <=
        16384.0,
      ),
      v("Ordered field pointers exceed 16384 UTF-8 bytes"),
    ])
    |> ignore
    return call(global_value("Object"), "freeze", [
      sequence(
        spread([v(call(global_value("Array"), "from", [relatives]))]).cast(),
      ),
    ])
  })
  obj([
    ("parseJSONProjectionFields", v(parse_j_s_o_n_projection_fields)),
    ("projectJSONRecordFields", v(project_j_s_o_n_record_fields)),
    ("projectJSONRecords", v(project_j_s_o_n_records)),
    ("addJSONProjection", v(add_j_s_o_n_projection)),
  ])
}
