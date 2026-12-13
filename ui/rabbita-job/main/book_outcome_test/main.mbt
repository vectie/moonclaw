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
  fallback,
  default_value,
  optional_method,
  optional_invoke,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let source : Ref[V] = Ref(undef())

///|
let parsed : Ref[V] = Ref(undef())

///|
let fields : Ref[V] = Ref(undef())

///|
let pack_raw : Ref[V] = Ref(undef())

///|
let pack : Ref[V] = Ref(undef())

///|
let payload : Ref[V] = Ref(undef())

///|
let receipt : Ref[V] = Ref(undef())

///|
let changed_source : Ref[V] = Ref(undef())

///|
#export_name("base__Node__Object__0")
pub fn node_init(receiver : V) -> V {
  put(receiver, "value", v("")) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "files", sequence([])) |> ignore
  put(receiver, "checked", v(false)) |> ignore
  put(receiver, "isConnected", v(true)) |> ignore
  put(receiver, "events", make(global_value("Map"), [])) |> ignore
  undef()
}

///|
#export_name("method__Node__addEventListener__3")
pub fn node_add_event_listener(
  receiver : V,
  event : V,
  fn_value : V,
  input_2 : V,
) -> V {
  let options : V = default_value(input_2, () => obj([]))
  call(prop(receiver, "events"), "set", [event, fn_value]) |> ignore
  optional_method(prop(options, "signal"), "addEventListener", [
    v("abort"),
    v(fn() -> V { return call(prop(receiver, "events"), "delete", [event]) }),
    obj([("once", v(true))]),
  ])
  |> ignore
  undef()
}

///|
#export_name("method__Node__fire__1")
pub fn node_fire(receiver : V, event : V) -> V {
  promise(() => {
    return @host.checked(() => {
      optional_invoke(call(prop(receiver, "events"), "get", [event]), [])
    })
  })
}

///|
fn surface() -> V {
  let nodes : V = make(global_value("Map"), [])
  let saved : V = make(global_value("Map"), [])
  let downloads : V = sequence([])
  let document : V = obj([
    (
      "getElementById",
      v(fn(id : V) -> V {
        if truthy(v(!truthy(call(nodes, "has", [id])))) {
          call(nodes, "set", [id, make(prop(api_bindings, "Node"), [])])
          |> ignore
        }
        return call(nodes, "get", [id])
      }),
    ),
  ])
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-book-"), key)])
  })
  put(
    invoke(get_value, [v("context")]),
    "textContent",
    call(global_value("JSON"), "stringify", [
      obj([
        ("run_id", prop(prop(prop(parsed.val, "context"), "run"), "id")),
        ("status", prop(prop(prop(parsed.val, "context"), "run"), "status")),
        (
          "artifacts",
          call(prop(prop(parsed.val, "context"), "artifacts"), "map", [
            v(fn(item : V) -> V {
              return obj([("id", prop(prop(item, "record"), "id"))])
            }),
          ]),
        ),
      ]),
    ]),
  )
  |> ignore
  let storage : V = obj([
    ("getItem", v(fn(key : V) -> V { return call(saved, "get", [key]) })),
    (
      "setItem",
      v(fn(key : V, value : V) -> V { return call(saved, "set", [key, value]) }),
    ),
  ])
  let mut version : V = v(0)
  let transport : V = v(fn() -> V {
    return obj([
      ("base", v(fn() -> V { return v("http://fixture") })),
      ("epoch", v(fn() -> V { return version })),
    ])
  })
  return obj([
    ("document", document),
    ("get", get_value),
    ("storage", storage),
    ("downloads", downloads),
    ("transport", transport),
    (
      "invalidate",
      v(fn() -> V {
        ({
          let prior = version
          ({
            version = combine(version, v(1))
            version
          })
          |> ignore
          prior
        })
        |> ignore
        undef()
      }),
    ),
    (
      "download",
      v(fn(raw_value : V, name : V) -> V {
        return call(downloads, "push", [
          obj([("raw", raw_value), ("name", name)]),
        ])
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    if truthy(v(!truthy(prop(global_value("globalThis"), "crypto")))) {
      @host.checked(() => {
        put(
          global_value("globalThis"),
          "crypto",
          prop(prop(api_bindings, "dependency_3"), "webcrypto"),
        )
      })
      |> ignore
    }
    source.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          fallback(
            prop(prop(global_value("process"), "env"), "MOONCLAW_BOOK_SOURCE"),
            () => {
              make(global_value("URL"), [
                v("./fixtures/book-native-source.json"),
                prop(prop(api_bindings, "meta"), "url"),
              ])
            },
          ),
          v("utf8"),
        ])
      }),
    ])
    parsed.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "readSource"), [
        source.val,
      ])
    })
    fields.val = v(fn() -> V {
      return obj([
        ("observed_at", v(1791334800.0)),
        (
          "outcome_summary",
          v(
            "Synthetic local fixture interpretation: exact native-produced text was retained. No real provider, customer acceptance, cash or production reviewer was exercised.",
          ),
        ),
        (
          "gaps",
          call(global_value("Object"), "fromEntries", [
            call(
              sequence([v("information"), v("recognition"), v("decisiveness")]),
              "map",
              [
                v(fn(key : V) -> V {
                  return sequence([
                    key,
                    obj([
                      ("severity", v(0)),
                      (
                        "summary",
                        v(
                          "Explicit fixture statement: no additional " +
                          string(key) +
                          " gap is asserted within this bounded local text-retention check.",
                        ),
                      ),
                    ]),
                  ])
                }),
              ],
            ),
          ]),
        ),
      ])
    })
    pack_raw.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "exportOutcome"), [
        source.val,
        invoke(fields.val, []),
      ])
    })
    pack.val = @host.checked(() => {
      call(global_value("JSON"), "parse", [pack_raw.val])
    })
    payload.val = @host.checked(() => {
      call(global_value("JSON"), "parse", [prop(pack.val, "payload_json")])
    })
    receipt.val = v(fn(state : V, arg_1 : V) -> V {
      let reviews : V = default_value(arg_1, () => sequence([]))
      return call(global_value("JSON"), "stringify", [
        obj([
          ("contract_version", v("moonbook.product-outcome-readback.v1")),
          ("package_digest", prop(pack.val, "package_digest")),
          ("package", pack.val),
          (
            "progress",
            obj([
              (
                "submission",
                prop(prop(payload.val, "submission"), "submission"),
              ),
              (
                "title",
                prop(prop(payload.val, "submission"), "deliverable_title"),
              ),
              ("state", state),
            ]),
          ),
          ("reviews", reviews),
          ("activation_authorized", v(false)),
          ("external_side_effects_applied", v(false)),
        ]),
      ])
    })
    changed_source.val = v(fn(text : V) -> V {
      promise(() => {
        let changed : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [source.val])
        })
        let context : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [prop(changed, "source_json")])
        })
        @host.checked(() => {
          put(lookup(prop(changed, "artifacts"), v(0)), "text", text)
        })
        |> ignore
        put(
          lookup(prop(context, "artifacts"), v(0)),
          "digest",
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [text])
          }),
        )
        |> ignore
        @host.checked(() => {
          put(
            lookup(prop(context, "artifacts"), v(0)),
            "byte_length",
            prop(
              call(make(global_value("TextEncoder"), []), "encode", [text]),
              "length",
            ),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            changed,
            "source_json",
            call(global_value("JSON"), "stringify", [context]),
          )
        })
        |> ignore
        put(
          changed,
          "source_digest",
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
              prop(changed, "source_json"),
            ])
          }),
        )
        |> ignore
        return changed
      })
    })
    ({
      let arguments : FixedArray[V] = [
        v(
          "production native completed run bytes become deterministic compatible retained outcome package",
        ),
        v(fn() -> V {
          promise(() => {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(prop(parsed.val, "context"), "run"), "status"),
                  v("Succeeded"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      prop(
                        lookup(
                          prop(prop(parsed.val, "context"), "artifacts"),
                          v(0),
                        ),
                        "record",
                      ),
                      "metadata",
                    ),
                    "origin",
                  ),
                  v("deterministic-local-fixture"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      prop(
                        lookup(
                          prop(prop(parsed.val, "context"), "artifacts"),
                          v(0),
                        ),
                        "record",
                      ),
                      "metadata",
                    ),
                    "provider_executed",
                  ),
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(lookup(prop(source.val, "artifacts"), v(0)), "text"),
                  make(global_value("RegExp"), [v("报告 <&>\\u0000"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(
                  prop(lookup(prop(source.val, "artifacts"), v(0)), "text"),
                  "startsWith",
                  [v("﻿")],
                ),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(prop(payload.val, "artifacts"), v(1)), "text"),
                  prop(lookup(prop(source.val, "artifacts"), v(0)), "text"),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "exportOutcome"),
                  [source.val, invoke(fields.val, [])],
                )
              }),
              pack_raw.val,
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_4"), "readHandoff"),
                      [pack_raw.val],
                    )
                  }),
                  "source",
                ),
                "source_json",
              ),
              prop(source.val, "source_json"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(payload.val, "submission"), "source_product"),
                  v("moonclaw"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(payload.val, "submission"), "capability_id"),
                  undef(),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(prop(payload.val, "submission"), "deliverable_summary"),
                  make(global_value("RegExp"), [
                    v("does not establish correctness"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            if truthy(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONCLAW_BOOK_PACKAGE_OUTPUT",
                ),
              ) {
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONCLAW_BOOK_PACKAGE_OUTPUT",
                  ),
                  pack_raw.val,
                ])
              })
              |> ignore
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "changed source and interpretation get distinct identities; malformed and binary sources are refused",
        ),
        v(fn() -> V {
          promise(() => {
            let changed : V = wait(() => {
              invoke(changed_source.val, [
                combine(
                  prop(lookup(prop(source.val, "artifacts"), v(0)), "text"),
                  v(" new revision"),
                ),
              ])
            })
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "notEqual",
              [
                prop(
                  prop(
                    prop(
                      call(global_value("JSON"), "parse", [
                        prop(
                          call(global_value("JSON"), "parse", [
                            wait(() => {
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_4"),
                                  "exportOutcome",
                                ),
                                [changed, invoke(fields.val, [])],
                              )
                            }),
                          ]),
                          "payload_json",
                        ),
                      ]),
                      "submission",
                    ),
                    "submission",
                  ),
                  "record_id",
                ),
                prop(
                  prop(prop(payload.val, "submission"), "submission"),
                  "record_id",
                ),
              ],
            )
            |> ignore
            let edited : V = @host.checked(() => invoke(fields.val, []))
            @host.checked(() => {
              put(
                edited,
                "outcome_summary",
                combine(
                  prop(edited, "outcome_summary"),
                  v(" Revised interpretation"),
                ),
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "notEqual",
              [
                prop(
                  call(global_value("JSON"), "parse", [
                    wait(() => {
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_4"),
                          "exportOutcome",
                        ),
                        [source.val, edited],
                      )
                    }),
                  ]),
                  "package_digest",
                ),
                prop(pack.val, "package_digest"),
              ],
            )
            |> ignore
            let invalid : V = @host.checked(() => {
              invoke(global_value("structuredClone"), [source.val])
            })
            @host.checked(() => {
              put(
                lookup(prop(invalid, "artifacts"), v(0)),
                "text",
                combine(
                  prop(lookup(prop(invalid, "artifacts"), v(0)), "text"),
                  v("tamper"),
                ),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "readSource"),
                    [invalid],
                  ),
                  make(global_value("RegExp"), [v("bytes changed"), v("")]),
                ],
              )
            })
            |> ignore
            let binary : V = @host.checked(() => {
              invoke(global_value("structuredClone"), [source.val])
            })
            let context : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [prop(binary, "source_json")])
            })
            @host.checked(() => {
              put(
                prop(lookup(prop(context, "artifacts"), v(0)), "record"),
                "content_type",
                v("application/pdf"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                binary,
                "source_json",
                call(global_value("JSON"), "stringify", [context]),
              )
            })
            |> ignore
            put(
              binary,
              "source_digest",
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
                  prop(binary, "source_json"),
                ])
              }),
            )
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "readSource"),
                    [binary],
                  ),
                  make(global_value("RegExp"), [v("text type"), v("")]),
                ],
              )
            })
            |> ignore
            let running : V = @host.checked(() => {
              invoke(global_value("structuredClone"), [source.val])
            })
            let run_context : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [prop(running, "source_json")])
            })
            @host.checked(() => {
              put(prop(run_context, "run"), "status", v("Running"))
            })
            |> ignore
            @host.checked(() => {
              put(
                running,
                "source_json",
                call(global_value("JSON"), "stringify", [run_context]),
              )
            })
            |> ignore
            put(
              running,
              "source_digest",
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
                  prop(running, "source_json"),
                ])
              }),
            )
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "readSource"),
                    [running],
                  ),
                  make(global_value("RegExp"), [v("completed run"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(prop(prop(api_bindings, "dependency_4"), "sha256"), [
                    @host.combine(
                      @host.v(""),
                      @host.call(@host.global_value("String"), "fromCharCode", [
                        @host.v(55296),
                      ]),
                    ),
                  ]),
                  make(global_value("RegExp"), [v("without loss"), v("")]),
                ],
              )
            })
            |> ignore
            let huge : V = wait(() => {
              invoke(changed_source.val, [call(v("x"), "repeat", [v(8388608)])])
            })
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "exportOutcome"),
                    [huge, invoke(fields.val, [])],
                  ),
                  make(global_value("RegExp"), [v("8 MiB"), v("")]),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "interpretation and all Three-Gap decisions are explicitly authored, with proposal only when required",
        ),
        v(fn() -> V {
          promise(() => {
            let empty : V = @host.checked(() => invoke(fields.val, []))
            @host.checked(() => put(empty, "outcome_summary", v(""))) |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "exportOutcome"),
                    [source.val, empty],
                  ),
                  make(global_value("RegExp"), [v("interpretation"), v("")]),
                ],
              )
            })
            |> ignore
            let missing : V = @host.checked(() => invoke(fields.val, []))
            @host.checked(() => {
              call(global_value("Reflect"), "deleteProperty", [
                prop(prop(missing, "gaps"), "information"),
                v("severity"),
              ])
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "exportOutcome"),
                    [source.val, missing],
                  ),
                  make(global_value("RegExp"), [v("severity"), v("")]),
                ],
              )
            })
            |> ignore
            let present : V = @host.checked(() => invoke(fields.val, []))
            @host.checked(() => {
              put(prop(prop(present, "gaps"), "information"), "severity", v(2))
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "exportOutcome"),
                    [source.val, present],
                  ),
                  make(global_value("RegExp"), [v("capability ID"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                present,
                "capability",
                obj([
                  ("id", v("fixture.retention")),
                  ("version", v("1")),
                  (
                    "summary",
                    v(
                      "Synthetic proposal only; independent Book assessment remains required",
                    ),
                  ),
                ]),
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  call(global_value("JSON"), "parse", [
                    prop(
                      call(global_value("JSON"), "parse", [
                        wait(() => {
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_4"),
                              "exportOutcome",
                            ),
                            [source.val, present],
                          )
                        }),
                      ]),
                      "payload_json",
                    ),
                  ]),
                  "submission",
                ),
                "capability_id",
              ),
              v("fixture.retention"),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "receipt return binds exact source and retains rejection, revision and escalation without authority",
        ),
        v(fn() -> V {
          promise(() => {
            for
              element_5373 in entries(
                sequence([
                  sequence([v("deliverable_review_required"), v("Revise")]),
                  sequence([v("deliverable_rejected"), v("Reject")]),
                  sequence([v("deliverable_review_required"), v("Escalate")]),
                  sequence([v("continue_required"), v("Accept")]),
                  sequence([v("assessment_review_required"), v("Revise")]),
                  sequence([v("assessment_rejected"), v("Reject")]),
                  sequence([v("reviewed_source_available"), v("Accept")]),
                ]),
              ) {
              let group_5373 : V = element_5373
              let state : V = opt(group_5373, "0")
              let disposition : V = opt(group_5373, "1")
              let raw_value : V = @host.checked(() => {
                invoke(receipt.val, [
                  state,
                  sequence([
                    obj([
                      ("disposition", disposition),
                      ("summary", v("Synthetic fixture decision only")),
                    ]),
                  ]),
                ])
              })
              let loaded : V = wait(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "readOutcomeReceipt"),
                  [raw_value, prop(pack.val, "package_digest")],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(prop(prop(loaded, "source"), "artifacts"), v(0)),
                      "text",
                    ),
                    prop(lookup(prop(source.val, "artifacts"), v(0)), "text"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(prop(prop(loaded, "receipt"), "reviews"), v(0)),
                      "disposition",
                    ),
                    disposition,
                  ],
                )
              })
              |> ignore
            }
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_4"),
                      "readOutcomeReceipt",
                    ),
                    [
                      invoke(receipt.val, [v("continue_required")]),
                      combine(v("sha256:"), call(v("0"), "repeat", [v(64)])),
                    ],
                  ),
                  make(global_value("RegExp"), [v("another handoff"), v("")]),
                ],
              )
            })
            |> ignore
            let wrong : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                invoke(receipt.val, [v("continue_required")]),
              ])
            })
            @host.checked(() => {
              put(
                prop(prop(wrong, "progress"), "submission"),
                "record_version",
                v("999"),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_4"),
                      "readOutcomeReceipt",
                    ),
                    [call(global_value("JSON"), "stringify", [wrong])],
                  ),
                  make(global_value("RegExp"), [v("exact submission"), v("")]),
                ],
              )
            })
            |> ignore
            let forged : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                invoke(receipt.val, [v("continue_required")]),
              ])
            })
            @host.checked(() => put(forged, "activation_authorized", v(true)))
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_4"),
                      "readOutcomeReceipt",
                    ),
                    [call(global_value("JSON"), "stringify", [forged])],
                  ),
                  make(global_value("RegExp"), [v("authority"), v("")]),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "session preserves prior handoff across read failure, source change, editing interruption, old receipt and reload",
        ),
        v(fn() -> V {
          promise(() => {
            let session : V = @host.checked(() => {
              make(prop(prop(api_bindings, "dependency_4"), "OutcomeSession"), [])
            })
            @host.checked(() => {
              call(session, "edit", [
                invoke(fields.val, []),
                call(prop(source.val, "artifacts"), "map", [
                  v(fn(item : V) -> V { return prop(item, "id") }),
                ]),
              ])
            })
            |> ignore
            wait(() => {
              call(session, "transaction", [
                v(fn(valid : V) -> V {
                  return call(session, "freeze", [source.val, valid])
                }),
              ])
            })
            |> ignore
            wait(() => {
              call(session, "transaction", [
                v(fn(valid : V) -> V {
                  return call(session, "export", [
                    v(fn() -> V { promise(() => { return source.val }) }),
                    valid,
                  ])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(session, "state"), "handoff"), pack_raw.val],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  call(session, "transaction", [
                    v(fn(valid : V) -> V {
                      return call(session, "export", [
                        v(fn() -> V {
                          promise(() => {
                            return @host.reject(
                              make(global_value("Error"), [v("read failed")]),
                            )
                          })
                        }),
                        valid,
                      ])
                    }),
                  ]),
                  make(global_value("RegExp"), [v("read failed"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(session, "state"), "handoff"), pack_raw.val],
              )
            })
            |> ignore
            let changed : V = wait(() => {
              invoke(changed_source.val, [v("changed output")])
            })
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  call(session, "transaction", [
                    v(fn(valid : V) -> V {
                      return call(session, "export", [
                        v(fn() -> V { promise(() => { return changed }) }),
                        valid,
                      ])
                    }),
                  ]),
                  make(global_value("RegExp"), [
                    v("changed since selection"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(session, "state"), "handoff"), pack_raw.val],
              )
            })
            |> ignore
            let mut release : V = undef()
            let pending : V = @host.checked(() => {
              call(session, "transaction", [
                v(fn(valid : V) -> V {
                  return call(session, "export", [
                    v(fn() -> V {
                      return make(global_value("Promise"), [
                        v(fn(resolve : V) -> V {
                          ({
                            release = resolve
                            release
                          })
                          |> ignore
                          undef()
                        }),
                      ])
                    }),
                    valid,
                  ])
                }),
              ])
            })
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                call(session, "transaction", [
                  v(fn() -> V {
                    return call(
                      prop(prop(api_bindings, "dependency_0"), "default"),
                      "fail",
                      [v("duplicate action")],
                    )
                  }),
                ])
              }),
              v(false),
            ])
            |> ignore
            @host.checked(() => {
              call(session, "edit", [
                merge([
                  obj([]),
                  invoke(fields.val, []),
                  obj([
                    (
                      "outcome_summary",
                      v("Draft changed while read was pending"),
                    ),
                  ]),
                ]),
                prop(prop(session, "state"), "selected"),
              ])
            })
            |> ignore
            @host.checked(() => invoke(release, [source.val])) |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  pending,
                  make(global_value("RegExp"), [
                    v("interpretation or connection changed"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(session, "state"), "handoff"), pack_raw.val],
              )
            })
            |> ignore
            wait(() => {
              call(session, "transaction", [
                v(fn(valid : V) -> V {
                  return call(session, "freeze", [changed, valid])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(prop(session, "state"), "history"), v(0)),
                    "handoff",
                  ),
                  pack_raw.val,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(session, "edit", [
                invoke(fields.val, []),
                call(prop(changed, "artifacts"), "map", [
                  v(fn(item : V) -> V { return prop(item, "id") }),
                ]),
              ])
            })
            |> ignore
            wait(() => {
              call(session, "transaction", [
                v(fn(valid : V) -> V {
                  return call(session, "export", [
                    v(fn() -> V { promise(() => { return changed }) }),
                    valid,
                  ])
                }),
              ])
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  call(session, "transaction", [
                    v(fn(valid : V) -> V {
                      return call(session, "receive", [
                        invoke(receipt.val, [v("reviewed_source_available")]),
                        valid,
                      ])
                    }),
                  ]),
                  make(global_value("RegExp"), [v("another handoff"), v("")]),
                ],
              )
            })
            |> ignore
            let restored : V = @host.checked(() => {
              make(prop(prop(api_bindings, "dependency_4"), "OutcomeSession"), [])
            })
            wait(() => {
              call(restored, "transaction", [
                v(fn(valid : V) -> V {
                  return call(restored, "restore", [
                    call(global_value("JSON"), "stringify", [
                      obj([
                        (
                          "contract_version",
                          v("moonclaw.book-draft-recovery.v1"),
                        ),
                        ("state", prop(session, "state")),
                      ]),
                    ]),
                    valid,
                  ])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(restored, "state"), "handoff"),
                  prop(prop(session, "state"), "handoff"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(prop(restored, "state"), "history"), v(0)),
                    "handoff",
                  ),
                  pack_raw.val,
                ],
              )
            })
            |> ignore
            wait(() => {
              call(restored, "transaction", [
                v(fn(valid : V) -> V {
                  return call(restored, "open", [pack_raw.val, valid])
                }),
              ])
            })
            |> ignore
            wait(() => {
              call(restored, "transaction", [
                v(fn(valid : V) -> V {
                  return call(restored, "receive", [
                    invoke(receipt.val, [v("continue_required")]),
                    valid,
                  ])
                }),
              ])
            })
            |> ignore
            wait(() => {
              call(restored, "transaction", [
                v(fn(valid : V) -> V {
                  return call(restored, "receive", [
                    invoke(receipt.val, [v("deliverable_review_required")]),
                    valid,
                  ])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(prop(restored, "state"), "receipts"), "length"),
                  v(2),
                  v(
                    "Older observation is retained separately, never promoted to current status",
                  ),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(restored, "edit", [
                merge([
                  obj([]),
                  invoke(fields.val, []),
                  obj([
                    (
                      "outcome_summary",
                      v("A new explicitly authored interpretation"),
                    ),
                  ]),
                ]),
                call(prop(source.val, "artifacts"), "map", [
                  v(fn(item : V) -> V { return prop(item, "id") }),
                ]),
              ])
            })
            |> ignore
            wait(() => {
              call(restored, "transaction", [
                v(fn(valid : V) -> V {
                  return call(restored, "export", [
                    v(fn() -> V { promise(() => { return source.val }) }),
                    valid,
                  ])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(prop(restored, "state"), "receipts"), "length"),
                  v(0),
                  v("Book decisions never carry onto a changed interpretation"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      call(prop(prop(restored, "state"), "history"), "at", [
                        v(-1.0),
                      ]),
                      "receipts",
                    ),
                    "length",
                  ),
                  v(2),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "shipped controls preserve draft on duplicate clicks, connection change, read failure and file reopens",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => surface())
            let replies : V = sequence([])
            let mut calls : V = v(0)
            let fetch : V = v(fn() -> V {
              promise(() => {
                ({
                  let prior = calls
                  ({
                    calls = combine(calls, v(1))
                    calls
                  })
                  |> ignore
                  prior
                })
                |> ignore
                if truthy(prop(replies, "length")) {
                  wait(() => call(replies, "shift", [])) |> ignore
                }
                return obj([
                  ("ok", v(true)),
                  (
                    "json",
                    v(fn() -> V { promise(() => { return source.val }) }),
                  ),
                ])
              })
            })
            let binding : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_5"), "bindBookOutcome"),
                [
                  prop(ui, "document"),
                  merge([obj([]), ui, obj([("fetch", fetch)])]),
                ],
              )
            })
            let value : V = @host.checked(() => invoke(fields.val, []))
            @host.checked(() => {
              put(
                call(ui, "get", [v("summary")]),
                "value",
                prop(value, "outcome_summary"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("observed")]),
                "value",
                call(
                  call(
                    make(global_value("Date"), [
                      v(number(prop(value, "observed_at")) * 1000.0),
                    ]),
                    "toISOString",
                    [],
                  ),
                  "replace",
                  [v(".000Z"), v("Z")],
                ),
              )
            })
            |> ignore
            for
              key in entries(
                call(global_value("Object"), "keys", [prop(value, "gaps")]),
              ) {
              @host.checked(() => {
                put(
                  call(ui, "get", [combine(key, v("-severity"))]),
                  "value",
                  v("0"),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  call(ui, "get", [combine(key, v("-summary"))]),
                  "value",
                  prop(lookup(prop(value, "gaps"), key), "summary"),
                )
              })
              |> ignore
            }
            @host.checked(() => {
              put(call(ui, "get", [v("choose-0")]), "checked", v(true))
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("choose-0")]), "fire", [v("change")])
            })
            |> ignore
            let mut release : V = undef()
            @host.checked(() => {
              call(replies, "push", [
                make(global_value("Promise"), [
                  v(fn(resolve : V) -> V {
                    ({
                      release = resolve
                      release
                    })
                    |> ignore
                    undef()
                  }),
                ]),
              ])
            })
            |> ignore
            let first : V = @host.checked(() => {
              call(call(ui, "get", [v("freeze")]), "fire", [v("click")])
            })
            wait(() => {
              call(call(ui, "get", [v("freeze")]), "fire", [v("click")])
            })
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => first) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [calls, v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                prop(prop(prop(binding, "session"), "state"), "source"),
              ])
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("export")]), "fire", [v("click")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "downloads"), "length"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(lookup(prop(ui, "downloads"), v(0)), "raw"), pack_raw.val],
              )
            })
            |> ignore
            @host.checked(() => {
              call(replies, "push", [
                make(global_value("Promise"), [
                  v(fn(resolve : V) -> V {
                    ({
                      release = resolve
                      release
                    })
                    |> ignore
                    undef()
                  }),
                ]),
              ])
            })
            |> ignore
            let interrupted : V = @host.checked(() => {
              call(call(ui, "get", [v("export")]), "fire", [v("click")])
            })
            @host.checked(() => call(ui, "invalidate", [])) |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => interrupted) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "downloads"), "length"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("gateway access changed"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("receipt")]),
                "files",
                sequence([
                  obj([
                    ("size", v(100)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            invoke(receipt.val, [v("deliverable_rejected")])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("receipt")]), "fire", [v("change")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("readback")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("deliverable_rejected"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("receipt")]),
                "files",
                sequence([
                  obj([
                    ("size", v(10)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.reject(
                            make(global_value("Error"), [v("file read failure")]),
                          )
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("receipt")]), "fire", [v("change")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "get", [v("readback")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("deliverable_rejected"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(prop(binding, "session"), "state"), "handoff"),
                  pack_raw.val,
                ],
              )
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("download")]), "fire", [v("click")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(prop(ui, "downloads"), "at", [v(-1.0)]), "raw"),
                  pack_raw.val,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "storage"), "getItem", [
                  combine(
                    v("moonclaw-book-draft-v1:http://fixture:"),
                    prop(prop(prop(parsed.val, "context"), "run"), "id"),
                  ),
                ]),
              ])
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual Book production CLI and fixture-governed receipts reopen exact native Claw bytes",
        ),
        obj([
          (
            "skip",
            v(
              !truthy(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONCLAW_BOOK_RECEIPT_DIR",
                ),
              ),
            ),
          ),
        ]),
        v(fn() -> V {
          promise(() => {
            for
              name in entries(
                sequence([
                  v("cli-import"),
                  v("cli-read"),
                  v("accepted"),
                  v("rejected"),
                  v("revision"),
                  v("escalation"),
                ]),
              ) {
              let raw_value : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  combine(
                    combine(
                      combine(
                        prop(
                          prop(global_value("process"), "env"),
                          "MOONCLAW_BOOK_RECEIPT_DIR",
                        ),
                        v("/"),
                      ),
                      name,
                    ),
                    v(".json"),
                  ),
                  v("utf8"),
                ])
              })
              let wrapper : V = @host.checked(() => {
                call(global_value("JSON"), "parse", [raw_value])
              })
              let receipt_raw : V = @host.checked(() => {
                if truthy(prop(wrapper, "result")) {
                  call(global_value("JSON"), "stringify", [
                    prop(wrapper, "result"),
                  ])
                } else {
                  raw_value
                }
              })
              let returned : V = wait(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "readOutcomeReceipt"),
                  [receipt_raw, prop(pack.val, "package_digest")],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(prop(prop(returned, "source"), "artifacts"), v(0)),
                      "text",
                    ),
                    prop(lookup(prop(source.val, "artifacts"), v(0)), "text"),
                  ],
                )
              })
              |> ignore
              if truthy(v(same(name, v("accepted")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(prop(prop(returned, "receipt"), "progress"), "state"),
                      v("reviewed_source_available"),
                    ],
                  )
                })
                |> ignore
              }
              if truthy(v(same(name, v("rejected")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(prop(prop(returned, "receipt"), "progress"), "state"),
                      v("deliverable_rejected"),
                    ],
                  )
                })
                |> ignore
              }
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
