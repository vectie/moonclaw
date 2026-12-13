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
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_exception,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let case_header : Ref[V] = Ref(undef())

///|
let need : Ref[V] = Ref(undef())

///|
let encoder : Ref[V] = Ref(undef())

///|
let valid_text : Ref[V] = Ref(undef())

///|
fn source_lines(source : V) -> V {
  return fallback(
    call(prop(source, "content_utf8"), "match", [
      make(global_value("RegExp"), [v("[^\\n]*\\n|[^\\n]+$"), v("g")]),
    ]),
    () => sequence([v("")]),
  )
}

///|
fn source_excerpt(source : V, start : V, end : V) -> V {
  let lines : V = source_lines(source)
  invoke(need.val, [
    then_value(
      then_value(
        then_value(
          then_value(call(global_value("Number"), "isSafeInteger", [start]), () => {
            call(global_value("Number"), "isSafeInteger", [end])
          }),
          () => v(number(start) >= 1.0),
        ),
        () => v(number(end) >= number(start)),
      ),
      () => v(number(end) <= scalar(lines, "length")),
    ),
    v("Choose an exact line range from 1 to " + string(prop(lines, "length"))),
  ])
  |> ignore
  return invoke(valid_text.val, [
    call(call(lines, "slice", [v(number(start) - 1.0), end]), "join", [v("")]),
    v(8192),
    v("Original output excerpt"),
  ])
}

///|
fn create_observed_case(context : V, detail : V, source : V, fields : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "readRun"), [
        detail, context,
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(source, () => {
          call(prop(detail, "artifacts"), "some", [
            v(fn(item : V) -> V {
              return then_value(
                then_value(
                  then_value(
                    v(same(prop(item, "id"), prop(source, "artifact_id"))),
                    () => {
                      v(same(prop(item, "version"), prop(source, "version")))
                    },
                  ),
                  () => v(same(prop(item, "run_id"), prop(source, "run_id"))),
                ),
                () => v(same(prop(item, "job_id"), prop(source, "job_id"))),
              )
            }),
          ])
        }),
        v("Selected source does not belong to the retained run revision"),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          same(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "sha256"), [
                prop(source, "content_utf8"),
              ])
            }),
            prop(source, "sha256"),
          ),
        ),
        v("Retained source bytes changed"),
      ]
      @host.checked(() => invoke(need.val, arguments))
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        call(sequence([v("useful"), v("adverse")]), "includes", [
          prop(fields, "kind"),
        ]),
        v(
          "Explicitly label the observed case useful or adverse; run success is not an outcome judgment",
        ),
      ])
    })
    |> ignore
    let original : V = @host.checked(() => {
      source_excerpt(source, prop(fields, "start"), prop(fields, "end"))
    })
    let name : V = @host.checked(() => {
      combine(
        invoke(valid_text.val, [prop(fields, "name"), v(80), v("Case name")]),
        v(
          " [" +
          string(prop(prop(detail, "run"), "status")) +
          " run=" +
          string(prop(source, "run_id")) +
          " artifact=" +
          string(prop(source, "artifact_id")) +
          " v" +
          string(prop(source, "version")) +
          " L" +
          string(prop(fields, "start")) +
          "-" +
          string(prop(fields, "end")) +
          " " +
          string(prop(source, "sha256")) +
          "]",
        ),
      )
    })
    @host.checked(() => {
      invoke(valid_text.val, [
        name,
        v(256),
        v("Case name with exact source identity"),
      ])
    })
    |> ignore
    let row : V = @host.checked(() => {
      obj([
        ("kind", prop(fields, "kind")),
        ("name", name),
        (
          "input",
          invoke(valid_text.val, [
            prop(fields, "input"),
            v(8192),
            v("Observed task input"),
          ]),
        ),
        ("original", original),
        (
          "revised",
          invoke(valid_text.val, [
            prop(fields, "revised"),
            v(8192),
            v("Revised output"),
            v(true),
          ]),
        ),
        (
          "required",
          invoke(valid_text.val, [
            prop(fields, "required"),
            v(5140),
            v("Required fragments"),
            v(true),
          ]),
        ),
        (
          "forbidden",
          invoke(valid_text.val, [
            prop(fields, "forbidden"),
            v(5140),
            v("Forbidden fragments"),
            v(true),
          ]),
        ),
      ])
    })
    let parts : V = v(fn(key : V) -> V {
      return if truthy(v(same(lookup(row, key), v("")))) {
        sequence([])
      } else {
        call(lookup(row, key), "split", [
          make(global_value("RegExp"), [v("\\r?\\n"), v("")]),
        ])
      }
    })
    let required : V = @host.checked(() => invoke(parts, [v("required")]))
    let forbidden : V = @host.checked(() => invoke(parts, [v("forbidden")]))
    let all : V = @host.checked(() => {
      sequence(
        spread([
          v(call(global_value("Array"), "from", [required])),
          v(call(global_value("Array"), "from", [forbidden])),
        ]).cast(),
      )
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(v(scalar(all, "length") >= 1.0), () => {
          v(scalar(all, "length") <= 20.0)
        }),
        v("Supply 1–20 literal checks in total"),
      ])
    })
    |> ignore
    for values in entries(sequence([required, forbidden])) {
      @host.checked(() => {
        invoke(need.val, [
          then_value(
            call(values, "every", [
              v(fn(item : V) -> V {
                return then_value(
                  then_value(prop(item, "length"), () => {
                    v(scalar(item, "length") <= 256.0)
                  }),
                  () => v(same(call(item, "trim", []), item)),
                )
              }),
            ]),
            () => {
              v(
                same(
                  prop(make(global_value("Set"), [values]), "size"),
                  prop(values, "length"),
                ),
              )
            },
          ),
          v(
            "Checks need distinct nonblank lines within 256 characters, without surrounding whitespace",
          ),
        ])
      })
      |> ignore
    }
    @host.checked(() => {
      invoke(need.val, [
        v(
          !truthy(
            call(required, "some", [
              v(fn(value : V) -> V {
                return call(forbidden, "some", [
                  v(fn(no : V) -> V { return call(value, "includes", [no]) }),
                ])
              }),
            ]),
          ),
        ),
        v("A required fragment contains a forbidden fragment"),
      ])
    })
    |> ignore
    return @host.checked(() => {
      invoke(global_value("structuredClone"), [
        obj([
          ("context", context),
          ("detail", detail),
          ("source", source),
          ("fields", fields),
          ("row", row),
        ]),
      ])
    })
  })
}

///|
fn export_observed_cases(cases : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(call(global_value("Array"), "isArray", [cases]), () => {
            v(scalar(cases, "length") >= 1.0)
          }),
          () => v(scalar(cases, "length") <= 6.0),
        ),
        v("Choose 1–6 observed cases"),
      ])
    })
    |> ignore
    let rows : V = sequence([])
    let seen : V = @host.checked(() => make(global_value("Set"), []))
    for item in entries(cases) {
      let verified : V = wait(() => {
        create_observed_case(
          prop(item, "context"),
          prop(item, "detail"),
          prop(item, "source"),
          prop(item, "fields"),
        )
      })
      @host.checked(() => {
        invoke(need.val, [
          v(
            same(
              call(global_value("JSON"), "stringify", [prop(verified, "row")]),
              call(global_value("JSON"), "stringify", [prop(item, "row")]),
            ),
          ),
          v(
            "A queued case changed; remove it and add the inspected source again",
          ),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(need.val, [
          v(
            !truthy(
              call(seen, "has", [
                call(prop(prop(item, "row"), "input"), "trim", []),
              ]),
            ),
          ),
          v(
            "Case task inputs must be distinct; remove the repeated input before exporting",
          ),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(seen, "add", [call(prop(prop(item, "row"), "input"), "trim", [])])
      })
      |> ignore
      @host.checked(() => call(rows, "push", [prop(item, "row")])) |> ignore
    }
    let cell : V = v(fn(value : V) -> V {
      return combine(
        combine(v("\""), call(value, "replaceAll", [v("\""), v("\"\"")])),
        v("\""),
      )
    })
    let csv : V = @host.checked(() => {
      combine(
        combine(
          combine(call(case_header.val, "join", [v(",")]), v("\r\n")),
          call(
            call(rows, "map", [
              v(fn(row : V) -> V {
                return call(
                  call(case_header.val, "map", [
                    v(fn(key : V) -> V {
                      return invoke(cell, [lookup(row, key)])
                    }),
                  ]),
                  "join",
                  [v(",")],
                )
              }),
            ]),
            "join",
            [v("\r\n")],
          ),
        ),
        v("\r\n"),
      )
    })
    @host.checked(() => {
      invoke(need.val, [
        v(scalar(call(encoder.val, "encode", [csv]), "length") <= 131072.0),
        v(
          "Case CSV exceeds the MoonBook 128 KiB import limit; no text was truncated",
        ),
      ])
    })
    |> ignore
    return csv
  })
}

///|
fn download_observed_cases(csv : V, arg_1 : V, arg_2 : V) -> V {
  let document : V = default_value(arg_1, () => {
    prop(global_value("globalThis"), "document")
  })
  let url : V = default_value(arg_2, () => {
    prop(global_value("globalThis"), "URL")
  })
  let href : V = call(url, "createObjectURL", [
    make(global_value("Blob"), [
      sequence([csv]),
      obj([("type", v("text/csv;charset=utf-8"))]),
    ]),
  ])
  let link : V = call(document, "createElement", [v("a")])
  let attempted = wrap_exception(() => {
    put(link, "href", href) |> ignore
    put(link, "download", v("moonclaw-observed-cases.csv")) |> ignore
    call(prop(document, "body"), "appendChild", [link]) |> ignore
    call(link, "click", []) |> ignore
    fallthrough
  })
  call(link, "remove", []) |> ignore
  invoke(global_value("setTimeout"), [
    v(fn() -> V { return call(url, "revokeObjectURL", [href]) }),
    v(1000),
  ])
  |> ignore
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => return throw_value(thrown)
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  case_header.val = sequence([
    v("kind"),
    v("name"),
    v("input"),
    v("original"),
    v("revised"),
    v("required"),
    v("forbidden"),
  ])
  need.val = v(fn(ok : V, message : V) -> V {
    if truthy(v(!truthy(ok))) {
      return throw_value(make(global_value("Error"), [message]))
    }
    undef()
  })
  encoder.val = make(global_value("TextEncoder"), [])
  valid_text.val = v(fn(value : V, limit : V, label : V, arg_3 : V) -> V {
    let blank : V = default_value(arg_3, () => v(false))
    invoke(need.val, [
      then_value(
        then_value(v(same(v(type_name(value)), v("string"))), () => {
          v(scalar(value, "length") <= number(limit))
        }),
        () => {
          if truthy(blank) {
            fallback(v(same(value, v(""))), () => call(value, "trim", []))
          } else {
            call(value, "trim", [])
          }
        },
      ),
      v(
        string(label) +
        " needs " +
        string(
          if truthy(blank) {
            v("empty or nonblank")
          } else {
            v("nonblank")
          },
        ) +
        " text within " +
        string(limit) +
        " characters",
      ),
    ])
    |> ignore
    invoke(need.val, [
      v(
        !truthy(
          call(
            make(global_value("RegExp"), [
              v("[\\x00-\\x08\\x0b\\x0c\\x0e-\\x1f\\x7f]|\\r(?!\\n)"),
              v(""),
            ]),
            "test",
            [value],
          ),
        ),
      ),
      v(
        string(label) +
        " contains unsupported controls or bare CR; use LF or CRLF",
      ),
    ])
    |> ignore
    invoke(need.val, [
      v(
        same(
          call(
            make(global_value("TextDecoder"), [
              v("utf-8"),
              obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
            ]),
            "decode",
            [call(encoder.val, "encode", [value])],
          ),
          value,
        ),
      ),
      v(string(label) + " contains invalid Unicode"),
    ])
    |> ignore
    return value
  })
  obj([
    ("caseHeader", case_header.val),
    ("sourceLines", v(source_lines)),
    ("sourceExcerpt", v(source_excerpt)),
    ("createObservedCase", v(create_observed_case)),
    ("exportObservedCases", v(export_observed_cases)),
    ("downloadObservedCases", v(download_observed_cases)),
  ])
}
