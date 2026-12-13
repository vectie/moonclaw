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
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  fallback,
  then_value,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_comparison_line_limit : Ref[V] = Ref(undef())

///|
let k_comparison_cell_limit : Ref[V] = Ref(undef())

///|
let need : Ref[V] = Ref(undef())

///|
let lines : Ref[V] = Ref(undef())

///|
let identity : Ref[V] = Ref(undef())

///|
fn validate(source : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(source, () => {
              v(same(v(type_name(prop(source, "name"))), v("string")))
            }),
            () => call(prop(source, "name"), "trim", []),
          ),
          () => v(same(v(type_name(prop(source, "content"))), v("string"))),
        ),
        v("Choose two imported text snapshots"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              v(
                !truthy(
                  call(prop(source, "content"), "includes", [v("\u0000")]),
                ),
              ),
              () => {
                v(
                  same(
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "byteLength"),
                      [prop(source, "content")],
                    ),
                    prop(source, "bytes"),
                  ),
                )
              },
            ),
            () => {
              v(
                number(prop(source, "bytes")) <=
                number(prop(prop(api_bindings, "dependency_0"), "FILE_LIMIT")),
              )
            },
          ),
          () => {
            v(
              same(
                call(
                  make(global_value("TextDecoder"), [
                    v("utf-8"),
                    obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
                  ]),
                  "decode",
                  [
                    call(make(global_value("TextEncoder"), []), "encode", [
                      prop(source, "content"),
                    ]),
                  ],
                ),
                prop(source, "content"),
              ),
            )
          },
        ),
        v("Source bytes are invalid; import the snapshot again"),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          same(
            prop(source, "sha256"),
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "sha256"), [
                prop(source, "content"),
              ])
            }),
          ),
        ),
        v("Source fingerprint changed; import the snapshot again"),
      ]
      @host.checked(() => invoke(need.val, arguments))
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "validateProvenance"), [
        merge([
          obj([]),
          source,
          obj([
            ("source_sha256", prop(source, "sha256")),
            ("source_bytes", prop(source, "bytes")),
          ]),
        ]),
      ])
    })
    |> ignore
    let result_value : V = @host.checked(() => {
      invoke(lines.val, [prop(source, "content")])
    })
    @host.checked(() => {
      invoke(need.val, [
        v(scalar(result_value, "length") <= number(k_comparison_line_limit.val)),
        v(
          "Comparison supports at most 2000 lines per snapshot; select smaller source files or inspect excerpts manually. Nothing was truncated",
        ),
      ])
    })
    |> ignore
    return result_value
  })
}

///|
let span : Ref[V] = Ref(undef())

///|
fn compare_sources(before : V, after : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(then_value(before, () => after), () => {
          v(
            !same(
              invoke(prop(prop(api_bindings, "dependency_1"), "sourceKey"), [
                before,
              ]),
              invoke(prop(prop(api_bindings, "dependency_1"), "sourceKey"), [
                after,
              ]),
            ),
          )
        }),
        v("Choose two distinct imported source identities"),
      ])
    })
    |> ignore
    let group_1966 : V = wait(() => {
      call(global_value("Promise"), "all", [
        sequence([validate(before), validate(after)]),
      ])
    })
    let left : V = opt(group_1966, "0")
    let right : V = opt(group_1966, "1")
    let mut prefix : V = v(0)
    let mut tail : V = v(0)
    while truthy(
            then_value(
              then_value(v(number(prefix) < scalar(left, "length")), () => {
                v(number(prefix) < scalar(right, "length"))
              }),
              () => v(same(lookup(left, prefix), lookup(right, prefix))),
            ),
          ) {
      ({
        let prior = prefix
        ({
          prefix = combine(prefix, v(1))
          prefix
        })
        |> ignore
        prior
      })
      |> ignore
    }
    while truthy(
            then_value(
              then_value(
                v(number(tail) < scalar(left, "length") - number(prefix)),
                () => v(number(tail) < scalar(right, "length") - number(prefix)),
              ),
              () => {
                v(
                  same(
                    lookup(left, v(scalar(left, "length") - number(tail) - 1.0)),
                    lookup(
                      right,
                      v(scalar(right, "length") - number(tail) - 1.0),
                    ),
                  ),
                )
              },
            ),
          ) {
      ({
        let prior = tail
        ({
          tail = combine(tail, v(1))
          tail
        })
        |> ignore
        prior
      })
      |> ignore
    }
    let a : V = @host.checked(() => {
      call(left, "slice", [prefix, v(scalar(left, "length") - number(tail))])
    })
    let b : V = @host.checked(() => {
      call(right, "slice", [prefix, v(scalar(right, "length") - number(tail))])
    })
    @host.checked(() => {
      invoke(need.val, [
        v(
          number(combine(prop(a, "length"), v(1))) *
          number(combine(prop(b, "length"), v(1))) <=
          number(k_comparison_cell_limit.val),
        ),
        v(
          "The changed region exceeds the bounded comparison limit (1000000 cells). Inspect smaller snapshots or select passages manually. Nothing was truncated",
        ),
      ])
    })
    |> ignore
    let width : V = combine(prop(b, "length"), v(1))
    let grid : V = @host.checked(() => {
      make(global_value("Uint16Array"), [
        v(number(combine(prop(a, "length"), v(1))) * number(width)),
      ])
    })
    for i = v(scalar(a, "length") - 1.0)
        truthy(v(number(i) >= 0.0))
        i = v(number(i) - 1.0) {
      for j = v(scalar(b, "length") - 1.0)
          truthy(v(number(j) >= 0.0))
          j = v(number(j) - 1.0) {
        @host.checked(() => {
          put(
            grid,
            string(combine(v(number(i) * number(width)), j)),
            if truthy(v(same(lookup(a, i), lookup(b, j)))) {
              combine(
                v(1),
                lookup(
                  grid,
                  combine(
                    combine(v(number(combine(i, v(1))) * number(width)), j),
                    v(1),
                  ),
                ),
              )
            } else {
              call(global_value("Math"), "max", [
                lookup(
                  grid,
                  combine(v(number(combine(i, v(1))) * number(width)), j),
                ),
                lookup(
                  grid,
                  combine(combine(v(number(i) * number(width)), j), v(1)),
                ),
              ])
            },
          )
        })
        |> ignore
      }
    }
    let changes : V = sequence([])
    let mut i : V = v(0)
    let mut j : V = v(0)
    let mut start_i : V = v(0)
    let mut start_j : V = v(0)
    let flush : V = v(fn() -> V {
      if truthy(then_value(v(same(i, start_i)), () => v(same(j, start_j)))) {
        return undef()
      }
      let old : V = invoke(span.val, [
        left,
        combine(prefix, start_i),
        combine(prefix, i),
      ])
      let next : V = invoke(span.val, [
        right,
        combine(prefix, start_j),
        combine(prefix, j),
      ])
      call(changes, "push", [
        obj([
          (
            "kind",
            if truthy(old) {
              if truthy(next) {
                v("replaced")
              } else {
                v("removed")
              }
            } else {
              v("added")
            },
          ),
          ("before", old),
          ("after", next),
          (
            "before_context",
            obj([
              (
                "preceding",
                invoke(span.val, [
                  left,
                  call(global_value("Math"), "max", [
                    v(0),
                    v(number(combine(prefix, start_i)) - 2.0),
                  ]),
                  combine(prefix, start_i),
                ]),
              ),
              (
                "following",
                invoke(span.val, [
                  left,
                  combine(prefix, i),
                  call(global_value("Math"), "min", [
                    prop(left, "length"),
                    combine(combine(prefix, i), v(2)),
                  ]),
                ]),
              ),
            ]),
          ),
          (
            "after_context",
            obj([
              (
                "preceding",
                invoke(span.val, [
                  right,
                  call(global_value("Math"), "max", [
                    v(0),
                    v(number(combine(prefix, start_j)) - 2.0),
                  ]),
                  combine(prefix, start_j),
                ]),
              ),
              (
                "following",
                invoke(span.val, [
                  right,
                  combine(prefix, j),
                  call(global_value("Math"), "min", [
                    prop(right, "length"),
                    combine(combine(prefix, j), v(2)),
                  ]),
                ]),
              ),
            ]),
          ),
        ]),
      ])
      |> ignore
      undef()
    })
    while truthy(
            fallback(v(number(i) < scalar(a, "length")), () => {
              v(number(j) < scalar(b, "length"))
            }),
          ) {
      if truthy(
          then_value(
            then_value(v(number(i) < scalar(a, "length")), () => {
              v(number(j) < scalar(b, "length"))
            }),
            () => v(same(lookup(a, i), lookup(b, j))),
          ),
        ) {
        @host.checked(() => invoke(flush, [])) |> ignore
        ({
          let prior = i
          ({
            i = combine(i, v(1))
            i
          })
          |> ignore
          prior
        })
        |> ignore
        ({
          let prior = j
          ({
            j = combine(j, v(1))
            j
          })
          |> ignore
          prior
        })
        |> ignore
        @host.checked(() => {
          start_i = i
          start_i
        })
        |> ignore
        @host.checked(() => {
          start_j = j
          start_j
        })
        |> ignore
      } else if truthy(
          then_value(v(number(i) < scalar(a, "length")), () => {
            fallback(v(same(j, prop(b, "length"))), () => {
              v(
                number(
                  lookup(
                    grid,
                    combine(v(number(combine(i, v(1))) * number(width)), j),
                  ),
                ) >=
                number(
                  lookup(
                    grid,
                    combine(combine(v(number(i) * number(width)), j), v(1)),
                  ),
                ),
              )
            })
          }),
        ) {
        ({
          let prior = i
          ({
            i = combine(i, v(1))
            i
          })
          |> ignore
          prior
        })
        |> ignore
      } else {
        ({
          let prior = j
          ({
            j = combine(j, v(1))
            j
          })
          |> ignore
          prior
        })
        |> ignore
      }
    }
    @host.checked(() => invoke(flush, [])) |> ignore
    return @host.checked(() => {
      obj([
        ("before", invoke(identity.val, [before])),
        ("after", invoke(identity.val, [after])),
        ("changes", changes),
        ("before_lines", prop(left, "length")),
        ("after_lines", prop(right, "length")),
        ("algorithm", v("bounded_exact_line_lcs")),
        ("cells", prop(grid, "length")),
      ])
    })
  })
}

///|
fn comparison_current(result_value : V, before : V, after : V) -> V {
  return then_value(
    then_value(
      then_value(
        then_value(v(!truthy(v(!truthy(result_value)))), () => {
          v(!truthy(v(!truthy(before))))
        }),
        () => v(!truthy(v(!truthy(after)))),
      ),
      () => {
        invoke(prop(prop(api_bindings, "dependency_1"), "sameSource"), [
          prop(result_value, "before"),
          before,
        ])
      },
    ),
    () => {
      invoke(prop(prop(api_bindings, "dependency_1"), "sameSource"), [
        prop(result_value, "after"),
        after,
      ])
    },
  )
}

///|
fn change_range(
  result_value : V,
  before : V,
  after : V,
  index : V,
  side : V,
) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        comparison_current(result_value, before, after),
        v("Compared snapshots changed; compare again before choosing a range"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(call(global_value("Number"), "isInteger", [index]), () => {
              v(number(index) >= 0.0)
            }),
            () => {
              v(number(index) < scalar(prop(result_value, "changes"), "length"))
            },
          ),
          () => call(sequence([v("before"), v("after")]), "includes", [side]),
        ),
        v("Choose a comparison change and side"),
      ])
    })
    |> ignore
    let source : V = if truthy(v(same(side, v("before")))) {
      before
    } else {
      after
    }
    let source_lines : V = wait(() => validate(source))
    let selected : V = lookup(
      lookup(prop(result_value, "changes"), index),
      side,
    )
    @host.checked(() => {
      invoke(need.val, [
        selected,
        v("This side has no changed lines; choose the other side"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        v(
          same(
            call(
              call(source_lines, "slice", [
                v(number(prop(selected, "start_line")) - 1.0),
                prop(selected, "end_line"),
              ]),
              "join",
              [v("")],
            ),
            prop(selected, "content_utf8"),
          ),
        ),
        v("Compared range changed; compare again"),
      ])
    })
    |> ignore
    return @host.checked(() => {
      merge([
        obj([
          (
            "source_key",
            invoke(prop(prop(api_bindings, "dependency_1"), "sourceKey"), [
              source,
            ]),
          ),
        ]),
        selected,
        obj([]),
      ])
    })
  })
}

///|
fn format_change(change : V) -> V {
  let show : V = v(fn(title : V, value : V, marker : V) -> V {
    return combine(
      combine(title, v("\n")),
      if truthy(value) {
        call(
          call(invoke(lines.val, [prop(value, "content_utf8")]), "map", [
            v(fn(line : V, i : V) -> V {
              return combine(
                combine(
                  combine(
                    combine(marker, v(" ")),
                    combine(prop(value, "start_line"), i),
                  ),
                  v(": "),
                ),
                call(global_value("JSON"), "stringify", [line]),
              )
            }),
          ]),
          "join",
          [v("\n")],
        )
      } else {
        v("(no lines)")
      },
    )
  })
  return call(
    sequence([
      v(
        "Exact changed lines are quoted so whitespace and line endings remain visible. Nearby context is only for inspection and is not selected.",
      ),
      invoke(show, [
        v("BEFORE context"),
        prop(prop(change, "before_context"), "preceding"),
        v(" "),
      ]),
      invoke(show, [v("BEFORE changed"), prop(change, "before"), v("-")]),
      invoke(show, [
        v("BEFORE following"),
        prop(prop(change, "before_context"), "following"),
        v(" "),
      ]),
      invoke(show, [
        v("AFTER context"),
        prop(prop(change, "after_context"), "preceding"),
        v(" "),
      ]),
      invoke(show, [v("AFTER changed"), prop(change, "after"), v("+")]),
      invoke(show, [
        v("AFTER following"),
        prop(prop(change, "after_context"), "following"),
        v(" "),
      ]),
    ]),
    "join",
    [v("\n\n")],
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_comparison_line_limit.val = v(2000)
  k_comparison_cell_limit.val = v(1000000)
  need.val = v(fn(ok : V, message : V) -> V {
    if truthy(v(!truthy(ok))) {
      return throw_value(make(global_value("Error"), [message]))
    }
    undef()
  })
  lines.val = v(fn(value : V) -> V {
    return if truthy(v(same(value, v("")))) {
      sequence([])
    } else {
      invoke(prop(prop(api_bindings, "dependency_0"), "linesOf"), [value])
    }
  })
  identity.val = v(fn(source : V) -> V {
    return merge([
      obj([
        ("name", prop(source, "name")),
        ("sha256", prop(source, "sha256")),
        ("bytes", prop(source, "bytes")),
      ]),
      if truthy(prop(source, "provenance")) {
        obj([
          ("origin", prop(source, "origin")),
          (
            "provenance",
            invoke(global_value("structuredClone"), [prop(source, "provenance")]),
          ),
        ])
      } else {
        obj([])
      },
      obj([]),
    ])
  })
  span.val = v(fn(source_lines : V, start : V, end : V) -> V {
    return if truthy(v(same(end, start))) {
      absent
    } else {
      obj([
        ("start_line", combine(start, v(1))),
        ("end_line", end),
        (
          "content_utf8",
          call(call(source_lines, "slice", [start, end]), "join", [v("")]),
        ),
      ])
    }
  })
  obj([
    ("COMPARISON_LINE_LIMIT", k_comparison_line_limit.val),
    ("COMPARISON_CELL_LIMIT", k_comparison_cell_limit.val),
    ("compareSources", v(compare_sources)),
    ("comparisonCurrent", v(comparison_current)),
    ("changeRange", v(change_range)),
    ("formatChange", v(format_change)),
  ])
}
