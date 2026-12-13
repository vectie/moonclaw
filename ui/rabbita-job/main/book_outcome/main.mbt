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
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  optional_lookup,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_package_limit : Ref[V] = Ref(undef())

///|
let k_file_limit : Ref[V] = Ref(undef())

///|
let encoder : Ref[V] = Ref(undef())

///|
let need : Ref[V] = Ref(undef())

///|
let json : Ref[V] = Ref(undef())

///|
let clone : Ref[V] = Ref(undef())

///|
let stable : Ref[V] = Ref(undef())

///|
let same_value : Ref[V] = Ref(undef())

///|
let string_value : Ref[V] = Ref(undef())

///|
let option : Ref[V] = Ref(undef())

///|
let text_type : Ref[V] = Ref(undef())

///|
fn sha256(text : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        v(same(v(type_name(text)), v("string"))),
        v("Expected retained UTF-8 text"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        v(
          same(
            call(
              make(global_value("TextDecoder"), [
                v("utf-8"),
                obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
              ]),
              "decode",
              [call(encoder.val, "encode", [text])],
            ),
            text,
          ),
        ),
        v("Retained text cannot round-trip to UTF-8 without loss"),
      ])
    })
    |> ignore
    let bytes : V = make(global_value("Uint8Array"), [
      wait(() => {
        call(prop(global_value("crypto"), "subtle"), "digest", [
          v("SHA-256"),
          call(encoder.val, "encode", [text]),
        ])
      }),
    ])
    return @host.checked(() => {
      combine(
        v("sha256:"),
        call(
          call(
            sequence(
              spread([v(call(global_value("Array"), "from", [bytes]))]).cast(),
            ),
            "map",
            [
              v(fn(value : V) -> V {
                return call(call(value, "toString", [v(16)]), "padStart", [
                  v(2),
                  v("0"),
                ])
              }),
            ],
          ),
          "join",
          [v("")],
        ),
      )
    })
  })
}

///|
fn read_source(value : V) -> V {
  promise(() => {
    let source : V = @host.checked(() => {
      if truthy(v(same(v(type_name(value)), v("string")))) {
        call(global_value("JSON"), "parse", [value])
      } else {
        invoke(clone.val, [value])
      }
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          v(
            same(
              opt(source, "contract_version"),
              v("moonclaw.book-outcome-source.v1"),
            ),
          ),
          () => v(same(v(type_name(prop(source, "source_json"))), v("string"))),
        ),
        v("Choose a frozen completed Claw source"),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        {
          let condition = v(
            scalar(
              call(encoder.val, "encode", [
                call(global_value("JSON"), "stringify", [source]),
              ]),
              "length",
            ) <=
            number(k_package_limit.val),
          )
          if truthy(condition) {
            v(
              same(
                wait(() => sha256(prop(source, "source_json"))),
                prop(source, "source_digest"),
              ),
            )
          } else {
            condition
          }
        },
        v("Frozen source changed or exceeds the Book 8 MiB limit"),
      ]
      @host.checked(() => invoke(need.val, arguments))
    })
    |> ignore
    let context : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [prop(source, "source_json")])
    })
    let run : V = prop(context, "run")
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              then_value(
                v(
                  same(
                    prop(context, "contract_version"),
                    v("moonclaw.completed-text-source.v1"),
                  ),
                ),
                () => v(same(v(type_name(opt(run, "id"))), v("string"))),
              ),
              () => v(same(v(type_name(prop(run, "job_id"))), v("string"))),
            ),
            () => {
              call(
                sequence([v("Succeeded"), v("Failed"), v("Cancelled")]),
                "includes",
                [prop(run, "status")],
              )
            },
          ),
          () => {
            call(global_value("Number"), "isSafeInteger", [
              invoke(option.val, [prop(run, "finished_at")]),
            ])
          },
        ),
        v("Source needs an exact completed run and recorded finish time"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              then_value(
                call(global_value("Array"), "isArray", [
                  prop(context, "artifacts"),
                ]),
                () => v(scalar(prop(context, "artifacts"), "length") > 0.0),
              ),
              () => v(scalar(prop(context, "artifacts"), "length") <= 32.0),
            ),
            () => {
              call(global_value("Array"), "isArray", [prop(source, "artifacts")])
            },
          ),
          () => {
            v(
              same(
                prop(prop(source, "artifacts"), "length"),
                prop(prop(context, "artifacts"), "length"),
              ),
            )
          },
        ),
        v("Retain every selected source exactly once"),
      ])
    })
    |> ignore
    let seen : V = @host.checked(() => make(global_value("Set"), []))
    for index = v(0)
        truthy(v(number(index) < scalar(prop(context, "artifacts"), "length")))
        index = v(number(index) + 1.0) {
      let item : V = lookup(prop(context, "artifacts"), index)
      let record : V = prop(item, "record")
      let retained : V = lookup(prop(source, "artifacts"), index)
      @host.checked(() => {
        invoke(need.val, [
          then_value(
            then_value(
              then_value(
                then_value(
                  then_value(
                    then_value(
                      then_value(
                        then_value(
                          then_value(
                            v(
                              same(v(type_name(opt(record, "id"))), v("string")),
                            ),
                            () => {
                              v(
                                !truthy(
                                  call(prop(record, "id"), "startsWith", [
                                    v("synthetic:"),
                                  ]),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(!truthy(call(seen, "has", [prop(record, "id")])))
                          },
                        ),
                        () => v(same(prop(record, "run_id"), prop(run, "id"))),
                      ),
                      () => v(same(prop(record, "job_id"), prop(run, "job_id"))),
                    ),
                    () => {
                      call(global_value("Number"), "isSafeInteger", [
                        prop(record, "version"),
                      ])
                    },
                  ),
                  () => v(number(prop(record, "version")) > 0.0),
                ),
                () => invoke(text_type.val, [prop(record, "content_type")]),
              ),
              () => v(same(opt(retained, "id"), prop(record, "id"))),
            ),
            () => v(same(v(type_name(prop(retained, "text"))), v("string"))),
          ),
          v(
            "Retained artifact identity, version, owner or text type does not match",
          ),
        ])
      })
      |> ignore
      @host.checked(() => call(seen, "add", [prop(record, "id")])) |> ignore
      ({
        let arguments : FixedArray[V] = [
          {
            let condition = v(
              same(
                prop(
                  call(encoder.val, "encode", [prop(retained, "text")]),
                  "length",
                ),
                prop(item, "byte_length"),
              ),
            )
            if truthy(condition) {
              v(
                same(
                  wait(() => sha256(prop(retained, "text"))),
                  prop(item, "digest"),
                ),
              )
            } else {
              condition
            }
          },
          v(
            "Retained artifact bytes changed; no truncation or conversion is allowed",
          ),
        ]
        @host.checked(() => invoke(need.val, arguments))
      })
      |> ignore
    }
    return obj([("source", source), ("context", context)])
  })
}

///|
fn export_outcome(source_value : V, fields : V) -> V {
  promise(() => {
    let group_3632 : V = wait(() => read_source(source_value))
    let source : V = prop(group_3632, "source")
    let context : V = prop(group_3632, "context")
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            call(global_value("Number"), "isSafeInteger", [
              prop(fields, "observed_at"),
            ]),
            () => v(number(prop(fields, "observed_at")) >= 0.0),
          ),
          () => v(number(prop(fields, "observed_at")) <= 2147483647.0),
        ),
        v("Enter observation time as whole UTC epoch seconds"),
      ])
    })
    |> ignore
    let statement : V = @host.checked(() => {
      obj([
        ("contract_version", v("moonclaw.completed-output-interpretation.v1")),
        ("source_digest", prop(source, "source_digest")),
        (
          "outcome_summary",
          invoke(string_value.val, [
            prop(fields, "outcome_summary"),
            v("your output interpretation and limits"),
          ]),
        ),
        ("observed_at", prop(fields, "observed_at")),
        ("gaps", obj([])),
      ])
    })
    for
      key in entries(
        sequence([v("information"), v("recognition"), v("decisiveness")]),
      ) {
      let gap : V = optional_lookup(prop(fields, "gaps"), key)
      @host.checked(() => {
        invoke(need.val, [
          then_value(
            then_value(
              call(global_value("Number"), "isSafeInteger", [
                opt(gap, "severity"),
              ]),
              () => v(number(prop(gap, "severity")) >= 0.0),
            ),
            () => v(number(prop(gap, "severity")) <= 5.0),
          ),
          v("Choose " + string(key) + " gap severity 0–5 explicitly"),
        ])
      })
      |> ignore
      @host.checked(() => {
        put(
          prop(statement, "gaps"),
          string(key),
          obj([
            ("present", v(number(prop(gap, "severity")) > 0.0)),
            ("severity", prop(gap, "severity")),
            (
              "summary",
              invoke(string_value.val, [
                prop(gap, "summary"),
                v(
                  string(key) +
                  " gap explanation, including why absent when zero",
                ),
              ]),
            ),
          ]),
        )
      })
      |> ignore
    }
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(
                call(
                  call(global_value("Object"), "values", [
                    prop(statement, "gaps"),
                  ]),
                  "some",
                  [v(fn(gap : V) -> V { return prop(gap, "present") })],
                ),
                () => opt(prop(fields, "capability"), "id"),
              ),
              () => opt(prop(fields, "capability"), "version"),
            ),
            () => opt(prop(fields, "capability"), "summary"),
          )
        }),
      ) {
      @host.checked(() => {
        put(
          statement,
          "capability",
          obj([
            (
              "id",
              invoke(string_value.val, [
                opt(prop(fields, "capability"), "id"),
                v("proposed capability ID"),
              ]),
            ),
            (
              "version",
              invoke(string_value.val, [
                opt(prop(fields, "capability"), "version"),
                v("proposed capability version"),
              ]),
            ),
            (
              "summary",
              invoke(string_value.val, [
                opt(prop(fields, "capability"), "summary"),
                v("proposed capability change"),
              ]),
            ),
          ]),
        )
      })
      |> ignore
    }
    let statement_text : V = @host.checked(() => invoke(json.val, [statement]))
    let identity : V = wait(() => sha256(statement_text))
    let prefix : V = @host.checked(() => {
      combine(
        v("moonclaw-"),
        call(prop(source, "source_digest"), "slice", [v(7)]),
      )
    })
    let route : V = @host.checked(() => {
      combine(
        v("moonclaw://runs/"),
        invoke(global_value("encodeURIComponent"), [
          prop(prop(context, "run"), "id"),
        ]),
      )
    })
    let evidence : V = v(fn(
      id : V,
      text : V,
      media_type : V,
      provenance_ref : V,
    ) -> V {
      promise(() => {
        return obj([
          (
            "reference",
            obj([
              ("reference_id", id),
              ("reference_version", v("1")),
              ("digest", wait(() => sha256(text))),
              ("provenance_ref", provenance_ref),
            ]),
          ),
          ("text", text),
          ("media_type", media_type),
        ])
      })
    })
    let artifacts : V = sequence([
      wait(() => {
        invoke(evidence, [
          combine(prefix, v("-context")),
          prop(source, "source_json"),
          v("application/json"),
          route,
        ])
      }),
    ])
    for index = v(0)
        truthy(v(number(index) < scalar(prop(source, "artifacts"), "length")))
        index = v(number(index) + 1.0) {
      let retained : V = lookup(prop(source, "artifacts"), index)
      let record : V = prop(lookup(prop(context, "artifacts"), index), "record")
      call(artifacts, "push", [
        wait(() => {
          invoke(evidence, [
            combine(combine(prefix, v("-output-")), index),
            prop(retained, "text"),
            prop(record, "content_type"),
            combine(
              combine(
                combine(
                  combine(route, v("/artifacts/")),
                  invoke(global_value("encodeURIComponent"), [
                    prop(record, "id"),
                  ]),
                ),
                v("/versions/"),
              ),
              prop(record, "version"),
            ),
          ])
        }),
      ])
      |> ignore
    }
    call(artifacts, "push", [
      wait(() => {
        invoke(evidence, [
          combine(
            combine(prefix, v("-interpretation-")),
            call(identity, "slice", [v(7)]),
          ),
          statement_text,
          v("application/json"),
          combine(route, v("/operator-interpretation")),
        ])
      }),
    ])
    |> ignore
    let submission : V = @host.checked(() => {
      obj([
        (
          "contract_version",
          v("moonbook.bookkeeper.product_outcome_submission.v1"),
        ),
        (
          "submission",
          obj([
            (
              "record_id",
              combine(
                combine(prefix, v("-outcome-")),
                call(identity, "slice", [v(7)]),
              ),
            ),
            ("record_version", v("1")),
            ("record_digest", identity),
          ]),
        ),
        ("source_product", v("moonclaw")),
        (
          "deliverable_title",
          v(
            "Completed Claw output · " +
            string(prop(prop(context, "run"), "id")),
          ),
        ),
        (
          "deliverable_summary",
          v(
            "Recorded run status: " +
            string(prop(prop(context, "run"), "status")) +
            ". " +
            string(prop(prop(source, "artifacts"), "length")) +
            " selected UTF-8 artifact(s), retained with exact source identity. Run completion does not establish correctness, customer acceptance, cash or capability activation.",
          ),
        ),
        ("outcome_summary", prop(statement, "outcome_summary")),
        ("owner_route", route),
        (
          "evidence_refs",
          call(artifacts, "map", [
            v(fn(item : V) -> V { return prop(item, "reference") }),
          ]),
        ),
        (
          "decision_evidence_id",
          prop(
            prop(call(artifacts, "at", [v(-1.0)]), "reference"),
            "reference_id",
          ),
        ),
        ("observed_at", prop(fields, "observed_at")),
        ("recorded_at", prop(fields, "observed_at")),
      ])
    })
    for
      key in entries(
        sequence([v("information"), v("recognition"), v("decisiveness")]),
      ) {
      @host.checked(() => {
        put(
          submission,
          string(combine(key, v("_gap"))),
          merge([
            obj([]),
            lookup(prop(statement, "gaps"), key),
            obj([
              (
                "evidence_refs",
                call(artifacts, "map", [
                  v(fn(item : V) -> V {
                    return prop(prop(item, "reference"), "reference_id")
                  }),
                ]),
              ),
            ]),
          ]),
        )
      })
      |> ignore
    }
    if truthy(prop(statement, "capability")) {
      call(global_value("Object"), "assign", [
        submission,
        obj([
          ("capability_id", prop(prop(statement, "capability"), "id")),
          ("capability_version", prop(prop(statement, "capability"), "version")),
          (
            "capability_change_digest",
            wait(() => {
              sha256(
                call(global_value("JSON"), "stringify", [
                  prop(statement, "capability"),
                ]),
              )
            }),
          ),
          ("capability_summary", prop(prop(statement, "capability"), "summary")),
        ]),
      ])
      |> ignore
    }
    let payload_json : V = @host.checked(() => {
      invoke(json.val, [
        obj([("submission", submission), ("artifacts", artifacts)]),
      ])
    })
    @host.checked(() => {
      invoke(need.val, [
        v(
          scalar(call(encoder.val, "encode", [payload_json]), "length") <=
          number(k_package_limit.val),
        ),
        v(
          "Retained output, interpretation and context exceed the Book 8 MiB package limit; no bytes were omitted",
        ),
      ])
    })
    |> ignore
    return {
      let arguments : FixedArray[V] = [
        obj([
          ("contract_version", v("moonbook.product-outcome-package.v1")),
          ("package_digest", wait(() => sha256(payload_json))),
          ("payload_json", payload_json),
        ]),
      ]
      @host.checked(() => invoke(json.val, arguments))
    }
  })
}

///|
fn read_handoff(raw_value : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(v(same(v(type_name(raw_value)), v("string"))), () => {
          v(
            scalar(call(encoder.val, "encode", [raw_value]), "length") <=
            number(k_file_limit.val),
          )
        }),
        v("Choose a saved handoff up to 16 MiB"),
      ])
    })
    |> ignore
    let pack : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [raw_value])
    })
    ({
      let arguments : FixedArray[V] = [
        {
          let condition = then_value(
            then_value(
              v(
                same(
                  prop(pack, "contract_version"),
                  v("moonbook.product-outcome-package.v1"),
                ),
              ),
              () => {
                v(same(v(type_name(prop(pack, "payload_json"))), v("string")))
              },
            ),
            () => {
              v(
                scalar(
                  call(encoder.val, "encode", [prop(pack, "payload_json")]),
                  "length",
                ) <=
                number(k_package_limit.val),
              )
            },
          )
          if truthy(condition) {
            v(
              same(
                wait(() => sha256(prop(pack, "payload_json"))),
                prop(pack, "package_digest"),
              ),
            )
          } else {
            condition
          }
        },
        v("Handoff bytes changed or its contract is unsupported"),
      ]
      @host.checked(() => invoke(need.val, arguments))
    })
    |> ignore
    let payload : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [prop(pack, "payload_json")])
    })
    let submission : V = prop(payload, "submission")
    let artifacts : V = prop(payload, "artifacts")
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              v(same(opt(submission, "source_product"), v("moonclaw"))),
              () => call(global_value("Array"), "isArray", [artifacts]),
            ),
            () => v(scalar(artifacts, "length") >= 3.0),
          ),
          () => v(scalar(artifacts, "length") <= 34.0),
        ),
        v("Handoff is missing original Claw sources"),
      ])
    })
    |> ignore
    let context_artifact : V = lookup(artifacts, v(0))
    let statement_artifact : V = @host.checked(() => {
      call(artifacts, "at", [v(-1.0)])
    })
    let context : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [prop(context_artifact, "text")])
    })
    let statement : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [prop(statement_artifact, "text")])
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            v(
              same(
                prop(statement, "contract_version"),
                v("moonclaw.completed-output-interpretation.v1"),
              ),
            ),
            () => {
              call(global_value("Array"), "isArray", [
                prop(context, "artifacts"),
              ])
            },
          ),
          () => {
            v(
              same(
                prop(prop(context, "artifacts"), "length"),
                v(scalar(artifacts, "length") - 2.0),
              ),
            )
          },
        ),
        v("Source context and interpretation do not match"),
      ])
    })
    |> ignore
    let source : V = @host.checked(() => {
      obj([
        ("contract_version", v("moonclaw.book-outcome-source.v1")),
        ("source_digest", prop(statement, "source_digest")),
        ("source_json", prop(context_artifact, "text")),
        (
          "artifacts",
          call(prop(context, "artifacts"), "map", [
            v(fn(item : V, index : V) -> V {
              return obj([
                ("id", prop(prop(item, "record"), "id")),
                ("text", prop(lookup(artifacts, combine(index, v(1))), "text")),
              ])
            }),
          ]),
        ),
      ])
    })
    let fields : V = obj([
      ("outcome_summary", prop(statement, "outcome_summary")),
      ("observed_at", prop(statement, "observed_at")),
      ("gaps", prop(statement, "gaps")),
      ("capability", prop(statement, "capability")),
    ])
    let reconstructed : V = call(global_value("JSON"), "parse", [
      wait(() => export_outcome(source, fields)),
    ])
    @host.checked(() => {
      invoke(need.val, [
        invoke(same_value.val, [reconstructed, pack]),
        v(
          "Handoff source, evidence references or authored interpretation changed",
        ),
      ])
    })
    |> ignore
    return obj([
      ("raw", raw_value),
      ("pack", pack),
      ("source", source),
      ("context", context),
      ("statement", statement),
      ("fields", fields),
    ])
  })
}

///|
fn read_outcome_receipt(raw_value : V, arg_1 : V) -> V {
  promise(() => {
    let expected_digest : V = default_value(arg_1, () => absent)
    @host.checked(() => {
      invoke(need.val, [
        then_value(v(same(v(type_name(raw_value)), v("string"))), () => {
          v(
            scalar(call(encoder.val, "encode", [raw_value]), "length") <=
            number(k_file_limit.val),
          )
        }),
        v("Choose a Book disposition receipt up to 16 MiB"),
      ])
    })
    |> ignore
    let receipt : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [raw_value])
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              v(
                same(
                  prop(receipt, "contract_version"),
                  v("moonbook.product-outcome-readback.v1"),
                ),
              ),
              () => v(same(prop(receipt, "activation_authorized"), v(false))),
            ),
            () => {
              v(same(prop(receipt, "external_side_effects_applied"), v(false)))
            },
          ),
          () => {
            v(
              same(
                prop(receipt, "package_digest"),
                opt(prop(receipt, "package"), "package_digest"),
              ),
            )
          },
        ),
        v("Unsupported Book receipt or authority claim"),
      ])
    })
    |> ignore
    let handoff : V = wait(() => {
      read_handoff(invoke(json.val, [prop(receipt, "package")]))
    })
    @host.checked(() => {
      invoke(need.val, [
        fallback(v(!truthy(expected_digest)), () => {
          v(same(prop(receipt, "package_digest"), expected_digest))
        }),
        v(
          "Receipt belongs to another handoff; open its saved handoff separately to inspect the older source",
        ),
      ])
    })
    |> ignore
    let submission : V = @host.checked(() => {
      prop(
        call(global_value("JSON"), "parse", [
          prop(prop(handoff, "pack"), "payload_json"),
        ]),
        "submission",
      )
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            invoke(same_value.val, [
              opt(prop(receipt, "progress"), "submission"),
              prop(submission, "submission"),
            ]),
            () => {
              call(
                sequence([
                  v("deliverable_review_required"),
                  v("deliverable_rejected"),
                  v("continue_required"),
                  v("assessment_review_required"),
                  v("assessment_rejected"),
                  v("reviewed_source_available"),
                ]),
                "includes",
                [prop(prop(receipt, "progress"), "state")],
              )
            },
          ),
          () => {
            call(global_value("Array"), "isArray", [prop(receipt, "reviews")])
          },
        ),
        v("Receipt progress is not bound to this exact submission"),
      ])
    })
    |> ignore
    return merge([
      obj([]),
      handoff,
      obj([("receipt", receipt), ("rawReceipt", raw_value)]),
    ])
  })
}

///|
#export_name("ctor__OutcomeSession__Object__1")
pub fn outcome_session_init(receiver : V, input_0 : V) -> V {
  let saved : V = default_value(input_0, () => absent)
  put(
    receiver,
    "state",
    fallback(saved, () => {
      obj([
        ("fields", obj([])),
        ("selected", sequence([])),
        ("source", absent),
        ("handoff", absent),
        ("receipts", sequence([])),
        ("history", sequence([])),
      ])
    }),
  )
  |> ignore
  put(receiver, "version", v(0)) |> ignore
  put(receiver, "pending", v(false)) |> ignore
  put(receiver, "generation", v(0)) |> ignore
  undef()
}

///|
#export_name("method__OutcomeSession__edit__2")
pub fn outcome_session_edit(receiver : V, fields : V, selected : V) -> V {
  put(prop(receiver, "state"), "fields", invoke(clone.val, [fields])) |> ignore
  put(
    prop(receiver, "state"),
    "selected",
    sequence(
      spread([v(call(global_value("Array"), "from", [selected]))]).cast(),
    ),
  )
  |> ignore
  ({
    let prior = prop(receiver, "version")
    put(receiver, "version", combine(prop(receiver, "version"), v(1))) |> ignore
    prior
  })
  |> ignore
  undef()
}

///|
#export_name("method__OutcomeSession__cancel__0")
pub fn outcome_session_cancel(receiver : V) -> V {
  ({
    let prior = prop(receiver, "generation")
    put(receiver, "generation", combine(prop(receiver, "generation"), v(1)))
    |> ignore
    prior
  })
  |> ignore
  put(receiver, "pending", v(false)) |> ignore
  undef()
}

///|
#export_name("method__OutcomeSession__transaction__1")
pub fn outcome_session_transaction(receiver : V, operation : V) -> V {
  promise(() => {
    if truthy(prop(receiver, "pending")) {
      return v(false)
    }
    @host.checked(() => put(receiver, "pending", v(true))) |> ignore
    let generation : V = put(
      receiver,
      "generation",
      combine(prop(receiver, "generation"), v(1)),
    )
    let version : V = prop(receiver, "version")
    let valid : V = v(fn() -> V {
      invoke(need.val, [
        then_value(v(same(generation, prop(receiver, "generation"))), () => {
          v(same(version, prop(receiver, "version")))
        }),
        v("Selection, interpretation or connection changed; retry when ready"),
      ])
      |> ignore
      undef()
    })
    let attempted = wrap_async(() => {
      wait(() => invoke(operation, [valid])) |> ignore
      @host.checked(() => invoke(valid, [])) |> ignore
      return v(true)
    })
    if truthy(v(same(generation, prop(receiver, "generation")))) {
      @host.checked(() => put(receiver, "pending", v(false))) |> ignore
    }
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
#export_name("method__OutcomeSession__keepPrevious__0")
pub fn outcome_session_keep_previous(receiver : V) -> V {
  if truthy(
      fallback(prop(prop(receiver, "state"), "source"), () => {
        prop(prop(receiver, "state"), "handoff")
      }),
    ) {
    call(prop(prop(receiver, "state"), "history"), "push", [
      invoke(clone.val, [
        obj([
          ("source", prop(prop(receiver, "state"), "source")),
          ("handoff", prop(prop(receiver, "state"), "handoff")),
          ("fields", prop(prop(receiver, "state"), "fields")),
          ("receipts", prop(prop(receiver, "state"), "receipts")),
        ]),
      ]),
    ])
    |> ignore
  }
  undef()
}

///|
#export_name("method__OutcomeSession__freeze__2")
pub fn outcome_session_freeze(receiver : V, value : V, valid : V) -> V {
  promise(() => {
    let parsed : V = wait(() => read_source(value))
    @host.checked(() => invoke(valid, [])) |> ignore
    if truthy(
        v(
          !same(
            opt(prop(prop(receiver, "state"), "source"), "source_digest"),
            prop(prop(parsed, "source"), "source_digest"),
          ),
        ),
      ) {
      @host.checked(() => call(receiver, "keepPrevious", [])) |> ignore
      @host.checked(() => {
        put(prop(receiver, "state"), "source", prop(parsed, "source"))
      })
      |> ignore
      @host.checked(() => put(prop(receiver, "state"), "handoff", absent))
      |> ignore
      @host.checked(() => put(prop(receiver, "state"), "receipts", sequence([])))
      |> ignore
    }
    undef()
  })
}

///|
#export_name("method__OutcomeSession__export__2")
pub fn outcome_session_export_value(
  receiver : V,
  read_current : V,
  valid : V,
) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        prop(prop(receiver, "state"), "source"),
        v("Freeze selected completed text outputs first"),
      ])
    })
    |> ignore
    let original : V = @host.checked(() => {
      invoke(clone.val, [prop(prop(receiver, "state"), "source")])
    })
    let fields : V = @host.checked(() => {
      invoke(clone.val, [prop(prop(receiver, "state"), "fields")])
    })
    let current_value : V = {
      let pending_item = read_source(
        wait(() => invoke(read_current, [original])),
      )
      wait(() => pending_item)
    }
    @host.checked(() => invoke(valid, [])) |> ignore
    @host.checked(() => {
      invoke(need.val, [
        invoke(same_value.val, [prop(current_value, "source"), original]),
        v(
          "Run or artifact changed since selection; old saved handoff is preserved. Freeze the new version explicitly",
        ),
      ])
    })
    |> ignore
    let raw_value : V = wait(() => export_outcome(original, fields))
    @host.checked(() => invoke(valid, [])) |> ignore
    if truthy(
        then_value(prop(prop(receiver, "state"), "handoff"), () => {
          v(!same(prop(prop(receiver, "state"), "handoff"), raw_value))
        }),
      ) {
      @host.checked(() => call(receiver, "keepPrevious", [])) |> ignore
      @host.checked(() => put(prop(receiver, "state"), "receipts", sequence([])))
      |> ignore
    }
    @host.checked(() => put(prop(receiver, "state"), "handoff", raw_value))
    |> ignore
    return raw_value
  })
}

///|
#export_name("method__OutcomeSession__open__2")
pub fn outcome_session_open_value(receiver : V, raw_value : V, valid : V) -> V {
  promise(() => {
    let loaded : V = wait(() => read_handoff(raw_value))
    @host.checked(() => invoke(valid, [])) |> ignore
    @host.checked(() => call(receiver, "keepPrevious", [])) |> ignore
    @host.checked(() => {
      put(prop(receiver, "state"), "source", prop(loaded, "source"))
    })
    |> ignore
    @host.checked(() => put(prop(receiver, "state"), "handoff", raw_value))
    |> ignore
    @host.checked(() => {
      put(prop(receiver, "state"), "fields", prop(loaded, "fields"))
    })
    |> ignore
    @host.checked(() => {
      put(
        prop(receiver, "state"),
        "selected",
        call(prop(prop(loaded, "source"), "artifacts"), "map", [
          v(fn(item : V) -> V { return prop(item, "id") }),
        ]),
      )
    })
    |> ignore
    @host.checked(() => put(prop(receiver, "state"), "receipts", sequence([])))
    |> ignore
    return loaded
  })
}

///|
#export_name("method__OutcomeSession__receive__2")
pub fn outcome_session_receive(receiver : V, raw_value : V, valid : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        prop(prop(receiver, "state"), "handoff"),
        v("Open the matching saved handoff before importing its Book receipt"),
      ])
    })
    |> ignore
    let digest : V = @host.checked(() => {
      prop(
        call(global_value("JSON"), "parse", [
          prop(prop(receiver, "state"), "handoff"),
        ]),
        "package_digest",
      )
    })
    let loaded : V = wait(() => read_outcome_receipt(raw_value, digest))
    @host.checked(() => invoke(valid, [])) |> ignore
    if truthy(
        @host.checked(() => {
          v(
            !truthy(
              call(prop(prop(receiver, "state"), "receipts"), "includes", [
                raw_value,
              ]),
            ),
          )
        }),
      ) {
      @host.checked(() => {
        call(prop(prop(receiver, "state"), "receipts"), "push", [raw_value])
      })
      |> ignore
    }
    return loaded
  })
}

///|
#export_name("method__OutcomeSession__restore__2")
pub fn outcome_session_restore(receiver : V, raw_value : V, valid : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(v(same(v(type_name(raw_value)), v("string"))), () => {
          v(
            scalar(call(encoder.val, "encode", [raw_value]), "length") <=
            64.0 * 1024.0 * 1024.0,
          )
        }),
        v("Choose draft recovery up to 64 MiB"),
      ])
    })
    |> ignore
    let recovery : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [raw_value])
    })
    let state : V = prop(recovery, "state")
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(
                  v(
                    same(
                      prop(recovery, "contract_version"),
                      v("moonclaw.book-draft-recovery.v1"),
                    ),
                  ),
                  () => state,
                ),
                () => {
                  call(global_value("Array"), "isArray", [
                    prop(state, "selected"),
                  ])
                },
              ),
              () => prop(state, "fields"),
            ),
            () => {
              call(global_value("Array"), "isArray", [prop(state, "history")])
            },
          ),
          () => {
            call(global_value("Array"), "isArray", [prop(state, "receipts")])
          },
        ),
        v("Unsupported draft recovery"),
      ])
    })
    |> ignore
    for
      entry in entries(
        sequence(
          spread([
            sequence([state]),
            v(call(global_value("Array"), "from", [prop(state, "history")])),
          ]).cast(),
        ),
      ) {
      if truthy(prop(entry, "source")) {
        wait(() => read_source(prop(entry, "source"))) |> ignore
      }
      if truthy(prop(entry, "handoff")) {
        let handoff : V = wait(() => read_handoff(prop(entry, "handoff")))
        @host.checked(() => {
          invoke(need.val, [
            invoke(same_value.val, [
              prop(handoff, "source"),
              prop(entry, "source"),
            ]),
            v("Recovery source does not match its saved handoff"),
          ])
        })
        |> ignore
        for
          receipt in entries(
            fallback(prop(entry, "receipts"), () => sequence([])),
          ) {
          wait(() => {
            read_outcome_receipt(
              receipt,
              prop(prop(handoff, "pack"), "package_digest"),
            )
          })
          |> ignore
        }
      } else {
        @host.checked(() => {
          invoke(need.val, [
            v(!truthy(opt(prop(entry, "receipts"), "length"))),
            v("Recovery receipt has no original handoff"),
          ])
        })
        |> ignore
      }
    }
    @host.checked(() => invoke(valid, [])) |> ignore
    @host.checked(() => call(receiver, "keepPrevious", [])) |> ignore
    let previous : V = prop(prop(receiver, "state"), "history")
    @host.checked(() => put(receiver, "state", invoke(clone.val, [state])))
    |> ignore
    @host.checked(() => {
      put(
        prop(receiver, "state"),
        "history",
        call(previous, "concat", [prop(prop(receiver, "state"), "history")]),
      )
    })
    |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_package_limit.val = v(8.0 * 1024.0 * 1024.0)
  k_file_limit.val = v(16.0 * 1024.0 * 1024.0)
  encoder.val = make(global_value("TextEncoder"), [])
  need.val = v(fn(ok : V, message : V) -> V {
    if truthy(v(!truthy(ok))) {
      return throw_value(make(global_value("Error"), [message]))
    }
    undef()
  })
  json.val = v(fn(value : V) -> V {
    return combine(
      call(global_value("JSON"), "stringify", [value, absent, v(2)]),
      v("\n"),
    )
  })
  clone.val = v(fn(value : V) -> V {
    return call(global_value("JSON"), "parse", [
      call(global_value("JSON"), "stringify", [value]),
    ])
  })
  stable.val = v(fn(value : V) -> V {
    return if truthy(call(global_value("Array"), "isArray", [value])) {
      call(value, "map", [stable.val])
    } else if truthy(
        then_value(value, () => v(same(v(type_name(value)), v("object")))),
      ) {
      call(global_value("Object"), "fromEntries", [
        call(
          call(call(global_value("Object"), "keys", [value]), "sort", []),
          "map",
          [
            v(fn(key : V) -> V {
              return sequence([key, invoke(stable.val, [lookup(value, key)])])
            }),
          ],
        ),
      ])
    } else {
      value
    }
  })
  same_value.val = v(fn(left : V, right : V) -> V {
    return v(
      same(
        call(global_value("JSON"), "stringify", [invoke(stable.val, [left])]),
        call(global_value("JSON"), "stringify", [invoke(stable.val, [right])]),
      ),
    )
  })
  string_value.val = v(fn(value : V, label : V) -> V {
    invoke(need.val, [
      then_value(
        then_value(v(same(v(type_name(value)), v("string"))), () => {
          call(value, "trim", [])
        }),
        () => v(scalar(value, "length") <= 4000.0),
      ),
      v("Enter " + string(label) + " (up to 4000 characters)"),
    ])
    |> ignore
    return call(value, "trim", [])
  })
  option.val = v(fn(value : V) -> V {
    return if truthy(call(global_value("Array"), "isArray", [value])) {
      lookup(value, v(0))
    } else {
      value
    }
  })
  text_type.val = v(fn(media : V) -> V {
    return then_value(v(same(v(type_name(media)), v("string"))), () => {
      fallback(call(media, "startsWith", [v("text/")]), () => {
        v(same(media, v("application/json")))
      })
    })
  })
  obj([
    ("PACKAGE_LIMIT", k_package_limit.val),
    ("FILE_LIMIT", k_file_limit.val),
    ("sha256", v(sha256)),
    ("readSource", v(read_source)),
    ("exportOutcome", v(export_outcome)),
    ("readHandoff", v(read_handoff)),
    ("readOutcomeReceipt", v(read_outcome_receipt)),
    (
      "installBookOutcome",
      prop(prop(api_bindings, "dependency_0"), "installBookOutcome"),
    ),
  ])
}
