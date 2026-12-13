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
  without,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  type_name,
  wait,
  promise,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let need : Ref[V] = Ref(undef())

///|
let bytes : Ref[V] = Ref(undef())

///|
let source_key : Ref[V] = Ref(undef())

///|
let same_source : Ref[V] = Ref(undef())

///|
fn validate_provenance(item : V) -> V {
  let value : V = prop(item, "provenance")
  if truthy(v(!truthy(value))) {
    invoke(need.val, [
      fallback(v(same(prop(item, "origin"), undef())), () => {
        v(same(prop(item, "origin"), v("local_file_snapshot")))
      }),
      v("Invalid source origin"),
    ])
    |> ignore
    return undef()
  }
  invoke(need.val, [
    v(same(prop(item, "origin"), v("retained_run_output"))),
    v("Invalid retained source origin"),
  ])
  |> ignore
  for
    key in entries(
      sequence([
        v("run_id"),
        v("job_id"),
        v("artifact_id"),
        v("content_type"),
        v("logical_key"),
      ]),
    ) {
    invoke(need.val, [
      then_value(
        then_value(v(same(v(type_name(lookup(value, key))), v("string"))), () => {
          call(lookup(value, key), "trim", [])
        }),
        () => {
          v(
            number(invoke(bytes.val, [lookup(value, key)])) <=
            number(
              if truthy(v(same(key, v("logical_key")))) {
                v(4000)
              } else {
                v(1024)
              },
            ),
          )
        },
      ),
      v("Invalid retained source identity"),
    ])
    |> ignore
  }
  invoke(need.val, [
    then_value(
      v(
        !truthy(
          call(prop(value, "artifact_id"), "startsWith", [v("synthetic:")]),
        ),
      ),
      () => {
        call(
          make(global_value("RegExp"), [
            v("^(text\\/|application\\/json(?:;|$))"),
            v(""),
          ]),
          "test",
          [prop(value, "content_type")],
        )
      },
    ),
    v("Choose a retained textual output"),
  ])
  |> ignore
  invoke(need.val, [
    then_value(
      then_value(
        call(global_value("Number"), "isSafeInteger", [prop(value, "version")]),
        () => v(number(prop(value, "version")) > 0.0),
      ),
      () => {
        call(
          sequence([v("Succeeded"), v("Failed"), v("Cancelled")]),
          "includes",
          [prop(value, "original_run_status")],
        )
      },
    ),
    v("Invalid retained source revision or run state"),
  ])
  |> ignore
  invoke(need.val, [
    then_value(
      then_value(
        then_value(
          v(same(prop(value, "sha256"), prop(item, "source_sha256"))),
          () => {
            call(
              make(global_value("RegExp"), [v("^sha256:[a-f0-9]{64}$"), v("")]),
              "test",
              [prop(value, "sha256")],
            )
          },
        ),
        () => {
          v(
            number(prop(item, "source_bytes")) <=
            number(prop(prop(api_bindings, "dependency_0"), "LIMIT")),
          )
        },
      ),
      () => v(same(prop(item, "name"), prop(value, "artifact_id"))),
    ),
    v("Invalid retained source fingerprint"),
  ])
  |> ignore
  undef()
}

///|
fn retained_snapshot(payload : V, detail : V, id : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "readRun"), [
        detail,
        obj([
          ("session_key", v("source-inspection")),
          ("run_id", opt(opt(detail, "run"), "id")),
        ]),
      ])
    })
    |> ignore
    let exact : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "readSource"), [
        payload, detail, id,
      ])
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          v(
            !truthy(
              call(prop(exact, "content_utf8"), "includes", [v("\u0000")]),
            ),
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
                      prop(exact, "content_utf8"),
                    ]),
                  ],
                ),
                prop(exact, "content_utf8"),
              ),
            )
          },
        ),
        v("Choose valid UTF-8 text without binary NUL bytes"),
      ])
    })
    |> ignore
    let group_2203 : V = exact
    let content_utf8 : V = prop(group_2203, "content_utf8")
    let identity : V = without(group_2203, ["content_utf8"])
    let provenance : V = @host.checked(() => {
      call(global_value("Object"), "freeze", [
        merge([
          obj([]),
          identity,
          obj([("original_run_status", prop(prop(detail, "run"), "status"))]),
        ]),
      ])
    })
    let snapshot : V = @host.checked(() => {
      obj([
        ("name", prop(exact, "artifact_id")),
        ("content", content_utf8),
        ("bytes", invoke(bytes.val, [content_utf8])),
        ("sha256", prop(exact, "sha256")),
        ("origin", v("retained_run_output")),
        ("provenance", provenance),
      ])
    })
    @host.checked(() => {
      validate_provenance(
        merge([
          obj([]),
          snapshot,
          obj([
            ("source_sha256", prop(snapshot, "sha256")),
            ("source_bytes", prop(snapshot, "bytes")),
          ]),
        ]),
      )
    })
    |> ignore
    return @host.checked(() => {
      call(global_value("Object"), "freeze", [snapshot])
    })
  })
}

///|
fn retained_reader(get_value : V) -> V {
  return obj([
    (
      "run",
      v(fn(context : V, base : V, signal : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              then_value(base, () => prop(context, "run_id")),
              v(
                "Choose a Work thread with a linked run and connect the gateway",
              ),
            ])
          })
          |> ignore
          return {
            let arguments : FixedArray[V] = [
              wait(() => {
                invoke(get_value, [
                  combine(
                    combine(base, v("/v1/jobs/runs/")),
                    invoke(global_value("encodeURIComponent"), [
                      prop(context, "run_id"),
                    ]),
                  ),
                  signal,
                ])
              }),
              context,
            ]
            @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_0"), "readRun"),
                arguments,
              )
            })
          }
        })
      }),
    ),
    (
      "source",
      v(fn(base : V, detail : V, id : V, signal : V) -> V {
        promise(() => {
          return retained_snapshot(
            wait(() => {
              invoke(get_value, [
                combine(
                  combine(base, v("/v1/artifacts/")),
                  invoke(global_value("encodeURIComponent"), [id]),
                ),
                signal,
              ])
            }),
            detail,
            id,
          )
        })
      }),
    ),
    (
      "verify",
      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
        promise(() => {
          let sources : V = @host.prop(args_list, "0")
          let context : V = @host.prop(args_list, "1")
          let base : V = @host.prop(args_list, "2")
          let signal : V = @host.prop(args_list, "3")
          let valid : V = @host.prop(args_list, "4")
          let selected : V = @host.checked(() => {
            call(sources, "filter", [
              v(fn(source : V) -> V { return prop(source, "provenance") }),
            ])
          })
          if truthy(v(!truthy(prop(selected, "length")))) {
            return undef()
          }
          @host.checked(() => {
            invoke(need.val, [
              call(selected, "every", [
                v(fn(source : V) -> V {
                  return v(
                    same(
                      prop(prop(source, "provenance"), "run_id"),
                      prop(context, "run_id"),
                    ),
                  )
                }),
              ]),
              v("Retained source belongs to another linked run"),
            ])
          })
          |> ignore
          let detail : V = wait(() => {
            call(receiver, "run", [context, base, signal])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          for selected_source in entries(selected) {
            let fresh : V = wait(() => {
              call(receiver, "source", [
                base,
                detail,
                prop(prop(selected_source, "provenance"), "artifact_id"),
                signal,
              ])
            })
            @host.checked(() => invoke(valid, [])) |> ignore
            @host.checked(() => {
              invoke(need.val, [
                invoke(same_source.val, [fresh, selected_source]),
                v(
                  "Retained source changed; reload and inspect the revision again. Draft kept",
                ),
              ])
            })
            |> ignore
          }
          undef()
        })
      }),
    ),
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
  bytes.val = v(fn(value : V) -> V {
    return prop(
      call(make(global_value("TextEncoder"), []), "encode", [value]),
      "length",
    )
  })
  source_key.val = v(fn(source : V) -> V {
    return call(global_value("JSON"), "stringify", [
      if truthy(prop(source, "provenance")) {
        sequence([
          v("retained"),
          prop(prop(source, "provenance"), "run_id"),
          prop(prop(source, "provenance"), "job_id"),
          prop(prop(source, "provenance"), "artifact_id"),
        ])
      } else {
        sequence([v("local"), prop(source, "name")])
      },
    ])
  })
  same_source.val = v(fn(left : V, right : V) -> V {
    return then_value(
      then_value(
        then_value(
          v(
            same(
              invoke(source_key.val, [left]),
              invoke(source_key.val, [right]),
            ),
          ),
          () => v(same(prop(left, "sha256"), prop(right, "sha256"))),
        ),
        () => v(same(prop(left, "bytes"), prop(right, "bytes"))),
      ),
      () => {
        v(
          same(
            call(global_value("JSON"), "stringify", [
              fallback(prop(left, "provenance"), () => absent),
            ]),
            call(global_value("JSON"), "stringify", [
              fallback(prop(right, "provenance"), () => absent),
            ]),
          ),
        )
      },
    )
  })
  obj([
    ("sourceKey", source_key.val),
    ("sameSource", same_source.val),
    ("validateProvenance", v(validate_provenance)),
    ("retainedSnapshot", v(retained_snapshot)),
    ("retainedReader", v(retained_reader)),
  ])
}
