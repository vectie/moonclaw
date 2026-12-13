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
  entries,
  spread,
  absent,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "ordered record fields retain exact identity, null and missing cells, and append record-major",
    ),
    v(fn() -> V {
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          v(
            "{\"rows\":[{\"id\":9007199254740993123,\"a/b~\":null},{\"id\":-0},{\"id\":1.2300e+400,\"a/b~\":\"\\u0061\"}]}",
          ),
        ],
      )
      let fields : V = sequence([v("/a~1b~0"), v("/id")])
      let projection : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecordFields"),
        [
          snapshot,
          v("array"),
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v("/rows"),
          ]),
          fields,
        ],
      )
      call(fields, "reverse", []) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(projection, "fields"),
        sequence([v("/a~1b~0"), v("/id")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(projection, "rows"), "map", [
          v(fn(row : V) -> V {
            return call(prop(row, "cells"), "map", [
              v(fn(cell : V) -> V { return prop(cell, "state") }),
            ])
          }),
        ]),
        sequence([
          sequence([v("null"), v("present")]),
          sequence([v("missing"), v("present")]),
          sequence([v("present"), v("present")]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(projection, "values"), "map", [
          v(fn(value : V) -> V { return prop(value, "json_text") }),
        ]),
        sequence([
          v("null"),
          v("9007199254740993123"),
          v("-0"),
          v("\"\\u0061\""),
          v("1.2300e+400"),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(projection, "missing"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          lookup(prop(lookup(prop(projection, "rows"), v(1)), "cells"), v(0)),
          "pointer",
        ),
        v("/rows/1/a~1b~0"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          lookup(prop(lookup(prop(projection, "rows"), v(1)), "cells"), v(0)),
          "value",
        ),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(
            lookup(prop(lookup(prop(projection, "rows"), v(0)), "cells"), v(0)),
            "value",
          ),
          "type",
        ),
        v("null"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(global_value("Object"), "isFrozen", [
          prop(lookup(prop(projection, "rows"), v(0)), "cells"),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(global_value("Object"), "isFrozen", [
          lookup(prop(lookup(prop(projection, "rows"), v(0)), "cells"), v(0)),
        ]),
      ])
      |> ignore
      let selection : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [snapshot],
      )
      call(selection, "add", [
        invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
          v(1),
          v("/rows/2/id"),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_3"), "addJSONProjection"), [
          selection, projection,
        ]),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(call(selection, "selected", []), "map", [
          v(fn(value : V) -> V { return prop(value, "json_text") }),
        ]),
        sequence([
          v("1.2300e+400"),
          v("null"),
          v("9007199254740993123"),
          v("-0"),
          v("\"\\u0061\""),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_3"), "addJSONProjection"), [
          selection, projection,
        ]),
        v(0),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "multi-field JSONL projection shares typed cohort semantics without leaking predicate or excluded data",
    ),
    v(fn() -> V {
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          v(
            "{\"keep\":1e0,\"id\":9007199254740993,\"n\":null}\n{\"keep\":\"1\",\"id\":2,\"n\":false}\n{\"keep\":1.0,\"id\":3}\n{\"id\":4,\"n\":true}",
          ),
          v("jsonl"),
        ],
      )
      let projection : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecordFields"),
        [
          snapshot,
          v("jsonl"),
          v(""),
          sequence([v("/id"), v("/n")]),
          obj([
            ("pointer", v("/keep")),
            ("type", v("number")),
            ("json_text", v("1")),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(projection, "total"),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(projection, "excluded"),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(projection, "predicateMissing"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(projection, "rows"), "map", [
          v(fn(row : V) -> V {
            return sequence([prop(row, "document"), prop(row, "record_pointer")])
          }),
        ]),
        sequence([sequence([v(1), v("")]), sequence([v(3), v("")])]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(projection, "values"), "map", [
          v(fn(value : V) -> V {
            return sequence([
              prop(value, "document"),
              prop(value, "pointer"),
              prop(value, "json_text"),
            ])
          }),
        ]),
        sequence([
          sequence([v(1), v("/id"), v("9007199254740993")]),
          sequence([v(1), v("/n"), v("null")]),
          sequence([v(3), v("/id"), v("3")]),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "ordered field syntax supports exact escaped keys and rejects duplicate, overlap and malformed choices before lookup",
    ),
    v(fn() -> V {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(
          prop(prop(api_bindings, "dependency_3"), "parseJSONProjectionFields"),
          [v("/id")],
        ),
        sequence([v("/id")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(
          prop(prop(api_bindings, "dependency_3"), "parseJSONProjectionFields"),
          [v("")],
        ),
        sequence([v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(
          prop(prop(api_bindings, "dependency_3"), "parseJSONProjectionFields"),
          [v("[\"/id\",\"/line\\nbreak\",\"/a~1b~0\",\"/quote\\\"key\"]")],
        ),
        sequence([v("/id"), v("/line\nbreak"), v("/a~1b~0"), v("/quote\"key")]),
      ])
      |> ignore
      let empty : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [v("[]")],
      )
      let project : V = v(fn(fields : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_3"), "projectJSONRecordFields"),
          [
            empty,
            v("array"),
            invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
              v(1),
              v(""),
            ]),
            fields,
          ],
        )
      })
      for
        fields in entries(
          sequence([
            sequence([]),
            sequence([v("/x"), v("/x")]),
            sequence([v("/x"), v("/x/y")]),
            sequence([v("/x/y"), v("/x")]),
            sequence([v(""), v("/x")]),
            sequence([v("/missing"), v("/missing")]),
            sequence([v(1)]),
            sequence([v("/bad~2")]),
            call(global_value("Array"), "from", [
              obj([("length", v(33))]),
              v(fn(__value : V, i : V) -> V { return combine(v("/"), i) }),
            ]),
            sequence([
              @host.combine(
                @host.v("/"),
                @host.call(@host.global_value("String"), "fromCharCode", [
                  @host.v(55296),
                ]),
              ),
            ]),
            sequence([combine(v("/"), call(v("x"), "repeat", [v(4096)]))]),
            call(global_value("Array"), "from", [
              obj([("length", v(8))]),
              v(fn(__value : V, i : V) -> V {
                return combine(
                  combine(v("/"), i),
                  call(v("x"), "repeat", [v(2100)]),
                )
              }),
            ]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V { return invoke(project, [fields]) }),
        ])
        |> ignore
      }
      for
        input in entries(
          sequence([
            v("[\"/x\",]"),
            v("[1]"),
            v("[\"/x\",\"/x\"]"),
            v("[\"/a\",\"/a/b\"]"),
            v("x"),
            call(v(" "), "repeat", [v(16385)]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(
                prop(api_bindings, "dependency_3"),
                "parseJSONProjectionFields",
              ),
              [input],
            )
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(invoke(project, [sequence([v("/a"), v("/ab")])]), "rows"),
          "length",
        ),
        v(0),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "multi-field additions reject count, UTF8 byte, and overlap limits without partial mutation",
    ),
    v(fn() -> V {
      let many : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          combine(
            combine(
              v("["),
              call(
                call(global_value("Array"), "from", [
                  obj([("length", v(17))]),
                  v(fn(__value : V, i : V) -> V {
                    return combine(combine(v("{\"id\":"), i), v(",\"n\":null}"))
                  }),
                ]),
                "join",
                [v(",")],
              ),
            ),
            v("]"),
          ),
        ],
      )
      let selected : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [many],
      )
      call(selected, "add", [
        invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
          v(1),
          v("/16/id"),
        ]),
      ])
      |> ignore
      let prior : V = sequence(
        spread([v(call(global_value("Array"), "from", [prop(selected, "ids")]))]).cast(),
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [
              selected,
              invoke(
                prop(
                  prop(api_bindings, "dependency_3"),
                  "projectJSONRecordFields",
                ),
                [
                  many,
                  v("array"),
                  invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                    v(1),
                    v(""),
                  ]),
                  sequence([v("/id"), v("/n")]),
                ],
              ),
            ],
          )
        }),
        make(global_value("RegExp"), [v("32 selected"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(selected, "ids"),
        prior,
      ])
      |> ignore
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          combine(
            combine(v("[{\"id\":1,\"s\":\""), call(v("é"), "repeat", [v(510)])),
            v("\"},{\"id\":2,\"s\":null}]"),
          ),
        ],
      )
      let projection : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecordFields"),
        [
          snapshot,
          v("array"),
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v(""),
          ]),
          sequence([v("/id"), v("/s")]),
        ],
      )
      let selection : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [snapshot],
      )
      call(selection, "add", [
        invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
          v(1),
          v("/1/id"),
        ]),
      ])
      |> ignore
      let before : V = sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(selection, "ids")])),
        ]).cast(),
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [selection, projection, v(1024)],
          )
        }),
        make(global_value("RegExp"), [v("byte budget"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(selection, "ids"),
        before,
      ])
      |> ignore
      for
        budget in entries(
          sequence([v(0), v(1023), v(16385), v(1024.5), global_value("NaN")]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
              [selection, projection, budget],
            )
          }),
          make(global_value("RegExp"), [v("budget"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(selection, "ids"),
          before,
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_3"), "addJSONProjection"), [
          selection,
          projection,
          v(1028),
        ]),
        v(3),
      ])
      |> ignore
      let blocked : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [snapshot],
      )
      call(blocked, "add", [
        invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
          v(1),
          v("/1"),
        ]),
      ])
      |> ignore
      let parents : V = sequence(
        spread([v(call(global_value("Array"), "from", [prop(blocked, "ids")]))]).cast(),
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [blocked, projection],
          )
        }),
        make(global_value("RegExp"), [v("overlaps"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(blocked, "ids"),
        parents,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "record-field preview remains bounded and 32 selected values at the exact byte ceiling are permitted",
    ),
    v(fn() -> V {
      let sparse : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          combine(
            combine(
              v("["),
              call(
                call(invoke(global_value("Array"), [v(2050)]), "fill", [
                  v("null"),
                ]),
                "join",
                [v(",")],
              ),
            ),
            v("]"),
          ),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "projectJSONRecordFields"),
            [
              sparse,
              v("array"),
              invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                v(1),
                v(""),
              ]),
              sequence([v("/a"), v("/b")]),
            ],
          )
        }),
        make(global_value("RegExp"), [v("4096 cells"), v("")]),
      ])
      |> ignore
      let bounded : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          combine(
            combine(
              v("["),
              call(
                call(invoke(global_value("Array"), [v(16)]), "fill", [
                  combine(
                    combine(
                      combine(
                        combine(
                          v("{\"a\":\""),
                          call(v("x"), "repeat", [v(510)]),
                        ),
                        v("\",\"b\":\""),
                      ),
                      call(v("y"), "repeat", [v(510)]),
                    ),
                    v("\"}"),
                  ),
                ]),
                "join",
                [v(",")],
              ),
            ),
            v("]"),
          ),
        ],
      )
      let selected : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [bounded],
      )
      let projection : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecordFields"),
        [
          bounded,
          v("array"),
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v(""),
          ]),
          sequence([v("/a"), v("/b")]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [selected, projection, v(16383)],
          )
        }),
        make(global_value("RegExp"), [v("byte budget"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(selected, "ids"),
        sequence([]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_3"), "addJSONProjection"), [
          selected,
          projection,
          v(16384),
        ]),
        v(32),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(selected, "ids"), "length"),
        v(32),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "typed cohorts use exact decimal equality without rounding and preserve original tokens",
    ),
    v(fn() -> V {
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          v(
            "[1,1.0,1e0,10e-1,0.01e2,\"1\",true,9007199254740993,9007199254740992,0,-0,0e999999999999999999999999]",
          ),
        ],
      )
      let select_value : V = v(fn(json_text : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
          [
            snapshot,
            v("array"),
            invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
              v(1),
              v(""),
            ]),
            v(""),
            obj([
              ("pointer", v("")),
              ("type", v("number")),
              ("json_text", json_text),
            ]),
          ],
        )
      })
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(invoke(select_value, [v("1")]), "values"), "map", [
          v(fn(value : V) -> V { return prop(value, "json_text") }),
        ]),
        sequence([v("1"), v("1.0"), v("1e0"), v("10e-1"), v("0.01e2")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(invoke(select_value, [v("9007199254740993.0")]), "values"),
          "map",
          [v(fn(value : V) -> V { return prop(value, "json_text") })],
        ),
        sequence([v("9007199254740993")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(invoke(select_value, [v("-0")]), "values"), "map", [
          v(fn(value : V) -> V { return prop(value, "json_text") }),
        ]),
        sequence([v("0"), v("-0"), v("0e999999999999999999999999")]),
      ])
      |> ignore
      let key : V = v(fn(text : V) -> V {
        return invoke(prop(prop(api_bindings, "dependency_4"), "scalarKey"), [
          lookup(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
                [text],
              ),
              "nodes",
            ),
            v(0),
          ),
        ])
      })
      for
        element_6581 in entries(
          sequence([
            sequence([
              v("100e999999999999999999999999"),
              v("1e1000000000000000000000001"),
            ]),
            sequence([
              v("0.01e-999999999999999999999999"),
              v("1e-1000000000000000000000001"),
            ]),
            sequence([v("1e+00002"), v("100")]),
            sequence([v("100e-1"), v("10")]),
            sequence([v("0.01e1"), v("0.1")]),
            sequence([v("10e-2"), v("0.1")]),
            sequence([v("1.00e-0"), v("1")]),
          ]),
        ) {
        let group_6581 : V = element_6581
        let a : V = opt(group_6581, "0")
        let b : V = opt(group_6581, "1")
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(key, [a]),
          invoke(key, [b]),
          a,
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "notEqual", [
        invoke(key, [v("1e400")]),
        invoke(key, [v("2e400")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "notEqual", [
        invoke(key, [v("1e-400")]),
        invoke(key, [v("2e-400")]),
      ])
      |> ignore
      let huge : V = call(v("9"), "repeat", [v(20000)])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(key, [combine(v("10e"), huge)]),
        invoke(key, [combine(v("1e1"), call(v("0"), "repeat", [v(20000)]))]),
      ])
      |> ignore
      for coefficient = v(-40.0)
          truthy(v(number(coefficient) <= 40.0))
          coefficient = v(number(coefficient) + 1.0) {
        for exponent = v(-8.0)
            truthy(v(number(exponent) <= 8.0))
            exponent = v(number(exponent) + 1.0) {
          let base : V = combine(
            combine(invoke(global_value("String"), [coefficient]), v("e")),
            exponent,
          )
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(key, [base]),
            invoke(key, [
              combine(
                combine(
                  invoke(global_value("String"), [v(number(coefficient) * 10.0)]),
                  v("e"),
                ),
                v(number(exponent) - 1.0),
              ),
            ]),
            base,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(key, [base]),
            invoke(key, [
              combine(
                combine(
                  invoke(global_value("String"), [coefficient]),
                  v(".000e"),
                ),
                exponent,
              ),
            ]),
            base,
          ])
          |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "decoded string, boolean and null equality stay separate from missing and container fields",
    ),
    v(fn() -> V {
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          v(
            "{\"a/b~\":\"a\",\"id\":1}\n{\"a/b~\":\"\\u0061\",\"id\":2}\n{\"a/b~\":null,\"id\":3}\n{\"id\":4}\n{\"a/b~\":false,\"id\":5}\n{\"a/b~\":\"false\",\"id\":6}\n{\"a/b~\":{},\"id\":7}",
          ),
          v("jsonl"),
        ],
      )
      let select_value : V = v(fn(type_value : V, json_text : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
          [
            snapshot,
            v("jsonl"),
            v(""),
            v("/id"),
            obj([
              ("pointer", v("/a~1b~0")),
              ("type", type_value),
              ("json_text", json_text),
            ]),
          ],
        )
      })
      let strings : V = invoke(select_value, [v("string"), v("\"a\"")])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(strings, "values"), "map", [
          v(fn(value : V) -> V { return prop(value, "document") }),
        ]),
        sequence([v(1), v(2)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(strings, "total"),
        v(7),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(strings, "excluded"),
        v(5),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(strings, "predicateMissing"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(invoke(select_value, [v("null"), v("null")]), "values"),
          "map",
          [v(fn(value : V) -> V { return prop(value, "document") })],
        ),
        sequence([v(3)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(invoke(select_value, [v("boolean"), v("false")]), "values"),
          "map",
          [v(fn(value : V) -> V { return prop(value, "document") })],
        ),
        sequence([v(5)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(invoke(select_value, [v("string"), v("\"absent\"")]), "rows"),
          "length",
        ),
        v(0),
      ])
      |> ignore
      for
        predicate in entries(
          sequence([
            obj([
              ("pointer", v("id")),
              ("type", v("number")),
              ("json_text", v("1")),
            ]),
            obj([
              ("pointer", v("")),
              ("type", v("array")),
              ("json_text", v("[]")),
            ]),
            obj([
              ("pointer", v("")),
              ("type", v("number")),
              ("json_text", v("\"1\"")),
            ]),
            obj([
              ("pointer", v("")),
              ("type", v("number")),
              ("json_text", v("1+1")),
            ]),
            obj([
              ("pointer", v("")),
              ("type", v("string")),
              ("json_text", v("\"\\uD800\"")),
            ]),
            obj([
              ("pointer", v("")),
              ("type", v("string")),
              (
                "json_text",
                combine(
                  combine(v("\""), call(v("a"), "repeat", [v(4096)])),
                  v("\""),
                ),
              ),
            ]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
              [snapshot, v("jsonl"), v(""), v("/id"), predicate],
            )
          }),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "cohort projection narrows over-limit records and retains atomic overlap/missing behavior",
    ),
    v(fn() -> V {
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          combine(
            combine(
              v("["),
              call(
                call(global_value("Array"), "from", [
                  obj([("length", v(40))]),
                  v(fn(__value : V, i : V) -> V {
                    return call(global_value("JSON"), "stringify", [
                      obj([
                        ("id", i),
                        ("keep", v(same(v(number(i).mod(10.0)), v(0)))),
                      ]),
                    ])
                  }),
                ]),
                "join",
                [v(",")],
              ),
            ),
            v("]"),
          ),
        ],
      )
      let selection : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [snapshot],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [
              selection,
              invoke(
                prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
                [
                  snapshot,
                  v("array"),
                  invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                    v(1),
                    v(""),
                  ]),
                  v("/id"),
                ],
              ),
            ],
          )
        }),
        make(global_value("RegExp"), [v("32 selected"), v("")]),
      ])
      |> ignore
      let plan : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
        [
          snapshot,
          v("array"),
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v(""),
          ]),
          v("/id"),
          obj([
            ("pointer", v("/keep")),
            ("type", v("boolean")),
            ("json_text", v("true")),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_3"), "addJSONProjection"), [
          selection, plan,
        ]),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(call(selection, "selected", []), "map", [
          v(fn(value : V) -> V { return prop(value, "json_text") }),
        ]),
        sequence([v("0"), v("10"), v("20"), v("30")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_3"), "addJSONProjection"), [
          selection, plan,
        ]),
        v(0),
      ])
      |> ignore
      let absent_value : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
        [
          snapshot,
          v("array"),
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v(""),
          ]),
          v("/absent"),
          prop(plan, "cohort"),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(absent_value, "missing"),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [selection, absent_value],
          )
        }),
        make(global_value("RegExp"), [v("No values"), v("")]),
      ])
      |> ignore
      let blocked : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [snapshot],
      )
      call(blocked, "add", [
        invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
          v(1),
          v("/10"),
        ]),
      ])
      |> ignore
      let prior : V = sequence(
        spread([v(call(global_value("Array"), "from", [prop(blocked, "ids")]))]).cast(),
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [blocked, plan],
          )
        }),
        make(global_value("RegExp"), [v("overlaps"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(blocked, "ids"),
        prior,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "array field projection preserves exact values and distinguishes absent from null",
    ),
    v(fn() -> V {
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          v(
            "{\"rows\":[{\"a/b~\":{\"id\":9007199254740993123}},{\"a/b~\":{\"id\":null}},{\"a/b~\":{}},false,{\"a/b~\":{\"id\":-0}}]}",
          ),
        ],
      )
      let projection : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
        [
          snapshot,
          v("array"),
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v("/rows"),
          ]),
          v("/a~1b~0/id"),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(projection, "rows"), "length"),
        v(5),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(projection, "missing"),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(projection, "values"), "map", [
          v(fn(value : V) -> V { return prop(value, "json_text") }),
        ]),
        sequence([v("9007199254740993123"), v("null"), v("-0")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(projection, "values"), "map", [
          v(fn(value : V) -> V { return prop(value, "pointer") }),
        ]),
        sequence([
          v("/rows/0/a~1b~0/id"),
          v("/rows/1/a~1b~0/id"),
          v("/rows/4/a~1b~0/id"),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "JSON Lines documents have distinct identities and scalar roots can be projected whole",
    ),
    v(fn() -> V {
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          v("{\"id\":1e+03}\n{\"id\":\"\\u0061\"}\nnull\n{\"id\":false}"),
          v("jsonl"),
        ],
      )
      let fields : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
        [snapshot, v("jsonl"), v(""), v("/id")],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(fields, "missing"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(fields, "values"), "map", [
          v(fn(value : V) -> V {
            return sequence([prop(value, "document"), prop(value, "json_text")])
          }),
        ]),
        sequence([
          sequence([v(1), v("1e+03")]),
          sequence([v(2), v("\"\\u0061\"")]),
          sequence([v(4), v("false")]),
        ]),
      ])
      |> ignore
      let roots : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
        [snapshot, v("jsonl"), v(""), v("")],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(roots, "values"), "length"),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(roots, "values"), v(2)), "type"),
        v("null"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "only immediate array items are records; empty and missing collections are explicit",
    ),
    v(fn() -> V {
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [v("[[{\"x\":1}],{\"x\":2},[],{\"x\":3}]")],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
              [
                snapshot,
                v("array"),
                invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                  v(1),
                  v(""),
                ]),
                v(""),
              ],
            ),
            "rows",
          ),
          "length",
        ),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
              [
                snapshot,
                v("array"),
                invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                  v(1),
                  v("/2"),
                ]),
                v(""),
              ],
            ),
            "values",
          ),
          "length",
        ),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(
            prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
            [
              snapshot,
              v("array"),
              invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                v(1),
                v(""),
              ]),
              v("/x"),
            ],
          ),
          "missing",
        ),
        v(2),
      ])
      |> ignore
      for
        element_11574 in entries(
          sequence([
            sequence([
              v("array"),
              invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                v(1),
                v("/1"),
              ]),
              v(""),
            ]),
            sequence([v("array"), v(""), v("")]),
            sequence([v("jsonl"), v(""), v("")]),
            sequence([v("invalid"), v(""), v("")]),
            sequence([
              v("array"),
              invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                v(1),
                v(""),
              ]),
              v("x"),
            ]),
            sequence([
              v("array"),
              invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                v(1),
                v(""),
              ]),
              v("/bad~2"),
            ]),
          ]),
        ) {
        let group_11574 : V = element_11574
        let mode : V = opt(group_11574, "0")
        let id : V = opt(group_11574, "1")
        let pointer : V = opt(group_11574, "2")
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
              [snapshot, mode, id, pointer],
            )
          }),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "bulk addition is ordered, idempotent and all-or-nothing for overlaps and limits",
    ),
    v(fn() -> V {
      let snapshot : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [v("[{\"id\":1},{\"id\":2},{\"id\":3}]")],
      )
      let selection : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [snapshot],
      )
      call(selection, "add", [
        invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
          v(1),
          v("/2/id"),
        ]),
      ])
      |> ignore
      let plan : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
        [
          snapshot,
          v("array"),
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v(""),
          ]),
          v("/id"),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_3"), "addJSONProjection"), [
          selection, plan,
        ]),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(selection, "ids"),
        sequence([
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v("/2/id"),
          ]),
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v("/0/id"),
          ]),
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v("/1/id"),
          ]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_3"), "addJSONProjection"), [
          selection, plan,
        ]),
        v(0),
      ])
      |> ignore
      let overlap : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [snapshot],
      )
      call(overlap, "add", [
        invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
          v(1),
          v("/1"),
        ]),
      ])
      |> ignore
      let prior : V = sequence(
        spread([v(call(global_value("Array"), "from", [prop(overlap, "ids")]))]).cast(),
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [overlap, plan],
          )
        }),
        make(global_value("RegExp"), [v("overlaps"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(overlap, "ids"),
        prior,
      ])
      |> ignore
      let many : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseJSONSource"),
        [
          combine(
            combine(
              v("["),
              call(
                call(invoke(global_value("Array"), [v(33)]), "fill", [v("0")]),
                "join",
                [v(",")],
              ),
            ),
            v("]"),
          ),
        ],
      )
      let bounded : V = make(
        prop(prop(api_bindings, "dependency_2"), "JSONSelection"),
        [many],
      )
      call(bounded, "add", [
        invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
          v(1),
          v("/32"),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [
              bounded,
              invoke(
                prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
                [
                  many,
                  v("array"),
                  invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                    v(1),
                    v(""),
                  ]),
                  v(""),
                ],
              ),
            ],
          )
        }),
        make(global_value("RegExp"), [v("32 selected"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(bounded, "ids"),
        sequence([
          invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
            v(1),
            v("/32"),
          ]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [
              selection,
              invoke(
                prop(prop(api_bindings, "dependency_3"), "projectJSONRecords"),
                [
                  snapshot,
                  v("array"),
                  invoke(prop(prop(api_bindings, "dependency_2"), "nodeId"), [
                    v(1),
                    v(""),
                  ]),
                  v("/absent"),
                ],
              ),
            ],
          )
        }),
        make(global_value("RegExp"), [v("No values"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "addJSONProjection"),
            [
              selection,
              merge([
                obj([]),
                plan,
                obj([
                  (
                    "snapshot",
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_2"),
                        "parseJSONSource",
                      ),
                      [v("[]")],
                    ),
                  ),
                ]),
              ]),
            ],
          )
        }),
        make(global_value("RegExp"), [v("current JSON"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
