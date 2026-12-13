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
  fallback,
  coalesce,
  then_value,
  optional_lookup,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let encoder : Ref[V] = Ref(undef())

///|
let need : Ref[V] = Ref(undef())

///|
let clone : Ref[V] = Ref(undef())

///|
let option : Ref[V] = Ref(undef())

///|
let k_begin : Ref[V] = Ref(undef())

///|
let k_end : Ref[V] = Ref(undef())

///|
let framing : Ref[V] = Ref(undef())

///|
fn read_procedures(value : V, context : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              then_value(
                v(
                  same(
                    opt(value, "contract_version"),
                    v("moonclaw.cowork-procedures.v1"),
                  ),
                ),
                () => {
                  v(
                    same(
                      prop(value, "session_key"),
                      prop(context, "session_key"),
                    ),
                  )
                },
              ),
              () => v(same(prop(value, "cwd"), prop(context, "cwd"))),
            ),
            () => {
              v(
                same(
                  prop(value, "source_scope"),
                  v("selected_work_thread_folder"),
                ),
              )
            },
          ),
          () => v(same(prop(value, "authority_granted"), v(false))),
        ),
        v("Procedure response belongs to another work thread or folder"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              call(
                sequence([
                  v("ready"),
                  v("empty"),
                  v("unavailable"),
                  v("over_budget"),
                  v("not_applicable"),
                ]),
                "includes",
                [prop(value, "status")],
              ),
              () => {
                call(global_value("Array"), "isArray", [prop(value, "records")])
              },
            ),
            () => v(scalar(prop(value, "records"), "length") <= 32.0),
          ),
          () => {
            v(
              scalar(
                call(encoder.val, "encode", [
                  call(global_value("JSON"), "stringify", [value]),
                ]),
                "length",
              ) <=
              524288.0,
            )
          },
        ),
        v("Invalid or oversized procedure inventory"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        fallback(v(same(prop(value, "status"), v("ready"))), () => {
          v(!truthy(prop(prop(value, "records"), "length")))
        }),
        v("Unavailable procedures cannot be selected"),
      ])
    })
    |> ignore
    let seen : V = @host.checked(() => make(global_value("Set"), []))
    let mut bytes : V = v(0)
    for record in entries(prop(value, "records")) {
      wait(() => check_record(record)) |> ignore
      @host.checked(() => {
        invoke(need.val, [
          v(!truthy(call(seen, "has", [prop(record, "path")]))),
          v("Duplicate procedure identity"),
        ])
      })
      |> ignore
      @host.checked(() => call(seen, "add", [prop(record, "path")])) |> ignore
      @host.checked(() => {
        bytes = combine(bytes, prop(record, "size_bytes"))
        bytes
      })
      |> ignore
    }
    @host.checked(() => {
      invoke(need.val, [
        v(number(bytes) <= 65536.0),
        v("Procedure inventory exceeds the accepted-memory budget"),
      ])
    })
    |> ignore
    return @host.checked(() => invoke(clone.val, [value]))
  })
}

///|
fn check_record(record : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              then_value(v(same(opt(record, "category"), v("procedure"))), () => {
                v(same(v(type_name(prop(record, "path"))), v("string")))
              }),
              () => {
                call(prop(record, "path"), "startsWith", [
                  v("memory/procedures/"),
                ])
              },
            ),
            () => v(!truthy(call(prop(record, "path"), "includes", [v("\\")]))),
          ),
          () => {
            call(call(prop(record, "path"), "split", [v("/")]), "every", [
              v(fn(part : V) -> V {
                return then_value(
                  then_value(part, () => v(!same(part, v(".")))),
                  () => v(!same(part, v(".."))),
                )
              }),
            ])
          },
        ),
        v("Choose a captured procedure, not a belief or arbitrary file"),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        {
          let condition = then_value(
            then_value(
              v(same(v(type_name(prop(record, "content_utf8"))), v("string"))),
              () => {
                v(
                  same(
                    prop(record, "size_bytes"),
                    prop(
                      call(encoder.val, "encode", [prop(record, "content_utf8")]),
                      "length",
                    ),
                  ),
                )
              },
            ),
            () => v(number(prop(record, "size_bytes")) <= 32768.0),
          )
          if truthy(condition) {
            v(
              same(
                prop(record, "sha256"),
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_0"), "sha256"), [
                    prop(record, "content_utf8"),
                  ])
                }),
              ),
            )
          } else {
            condition
          }
        },
        v("Procedure bytes or digest changed"),
      ]
      @host.checked(() => invoke(need.val, arguments))
    })
    |> ignore
    undef()
  })
}

///|
fn describe_procedure(record : V) -> V {
  let mut fields : V = obj([])
  let attempted = wrap_exception(() => {
    let parsed : V = call(global_value("JSON"), "parse", [
      prop(record, "content_utf8"),
    ])
    if truthy(
        then_value(
          then_value(parsed, () => v(same(v(type_name(parsed)), v("object")))),
          () => v(!truthy(call(global_value("Array"), "isArray", [parsed]))),
        ),
      ) {
      ({
        fields = parsed
        fields
      })
      |> ignore
    }
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => {
      let __value = thrown
    }
  }
  let display : V = v(fn(value : V) -> V {
    return if truthy(
        fallback(
          fallback(v(same(value, undef())), () => v(same(value, absent))),
          () => v(same(value, v(""))),
        ),
      ) {
      v("Not recorded in structured fields; inspect the original")
    } else if truthy(v(same(v(type_name(value)), v("string")))) {
      value
    } else {
      call(global_value("JSON"), "stringify", [value, absent, v(2)])
    }
  })
  let title : V = if truthy(
      v(same(v(type_name(prop(fields, "title"))), v("string"))),
    ) {
    prop(fields, "title")
  } else {
    fallback(
      optional_lookup(
        call(make(global_value("RegExp"), [v("^#\\s+(.+)$"), v("m")]), "exec", [
          prop(record, "content_utf8"),
        ]),
        v(1),
      ),
      () => call(call(prop(record, "path"), "split", [v("/")]), "at", [v(-1.0)]),
    )
  }
  return obj([
    ("title", title),
    ("applicability", invoke(display, [prop(fields, "applicability")])),
    (
      "outcome",
      invoke(display, [
        coalesce(
          coalesce(prop(fields, "outcome_summary"), () => {
            prop(fields, "outcome")
          }),
          () => prop(fields, "outcomes"),
        ),
      ]),
    ),
    ("effort", invoke(display, [prop(fields, "effort")])),
    ("verification", invoke(display, [prop(fields, "verification")])),
  ])
}

///|
fn matching_procedures(records : V, query : V) -> V {
  let words : V = call(
    call(call(query, "toLowerCase", []), "split", [
      make(global_value("RegExp"), [v("\\s+"), v("")]),
    ]),
    "filter",
    [global_value("Boolean")],
  )
  return call(records, "filter", [
    v(fn(record : V) -> V {
      return call(words, "every", [
        v(fn(word : V) -> V {
          return call(
            call(
              combine(
                combine(prop(record, "path"), v("\n")),
                prop(record, "content_utf8"),
              ),
              "toLowerCase",
              [],
            ),
            "includes",
            [word],
          )
        }),
      ])
    }),
  ])
}

///|
fn choose_procedure(
  inventory : V,
  path : V,
  why : V,
  expected : V,
  current_value : V,
) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(v(same(v(type_name(why)), v("string"))), () => {
            call(why, "trim", [])
          }),
          () => v(scalar(why, "length") <= 4000.0),
        ),
        v("Explain why this procedure applies and which limits still apply"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(v(same(v(type_name(expected)), v("string"))), () => {
            call(expected, "trim", [])
          }),
          () => v(scalar(expected, "length") <= 4000.0),
        ),
        v("Describe the expected result and how you will check it"),
      ])
    })
    |> ignore
    let selected : V = @host.checked(() => {
      call(prop(inventory, "records"), "find", [
        v(fn(record : V) -> V { return v(same(prop(record, "path"), path)) }),
      ])
    })
    @host.checked(() => {
      invoke(need.val, [selected, v("Select an accepted procedure")])
    })
    |> ignore
    let fresh : V = wait(() => read_procedures(current_value, inventory))
    @host.checked(() => {
      invoke(need.val, [
        call(prop(fresh, "records"), "some", [
          v(fn(record : V) -> V {
            return then_value(
              v(same(prop(record, "path"), prop(selected, "path"))),
              () => v(same(prop(record, "sha256"), prop(selected, "sha256"))),
            )
          }),
        ]),
        v(
          "Selected procedure changed or is no longer accepted. Reload and choose again; the work draft was kept",
        ),
      ])
    })
    |> ignore
    return @host.checked(() => {
      obj([
        ("contract_version", v("moonclaw.procedure-choice.v1")),
        ("session_key", prop(inventory, "session_key")),
        ("cwd", prop(inventory, "cwd")),
        ("record", invoke(clone.val, [selected])),
        ("applicability_reason", call(why, "trim", [])),
        ("expected_result", call(expected, "trim", [])),
        ("captured_content_digest", prop(fresh, "content_digest")),
        ("authority_granted", v(false)),
      ])
    })
  })
}

///|
fn compose_procedure_draft(draft : V, choice : V) -> V {
  promise(() => {
    let prior : V = wait(() => read_choice(draft))
    wait(() => check_record(prop(choice, "record"))) |> ignore
    if truthy(prior) {
      let start : V = @host.checked(() => call(draft, "indexOf", [k_begin.val]))
      let end : V = @host.checked(() => {
        combine(
          call(draft, "indexOf", [k_end.val, start]),
          prop(k_end.val, "length"),
        )
      })
      let prefix : V = @host.checked(() => call(draft, "slice", [v(0), start]))
      let suffix : V = @host.checked(() => call(draft, "slice", [end]))
      let ordinary_prefix : V = @host.checked(() => {
        if truthy(call(prefix, "endsWith", [framing.val])) {
          call(prefix, "slice", [v(0), v(-scalar(framing.val, "length"))])
        } else {
          prefix
        }
      })
      @host.checked(() => {
        invoke(need.val, [
          call(combine(ordinary_prefix, suffix), "trim", []),
          v("Describe your work request in the main draft first"),
        ])
      })
      |> ignore
      return @host.checked(() => {
        combine(
          combine(
            combine(
              combine(prefix, k_begin.val),
              call(global_value("JSON"), "stringify", [choice]),
            ),
            k_end.val,
          ),
          suffix,
        )
      })
    }
    @host.checked(() => {
      invoke(need.val, [
        call(draft, "trim", []),
        v("Describe your work request in the main draft first"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(v(!truthy(call(draft, "includes", [k_begin.val]))), () => {
          v(!truthy(call(draft, "includes", [k_end.val])))
        }),
        v(
          "Remove the incomplete previous procedure block before choosing another method",
        ),
      ])
    })
    |> ignore
    return @host.checked(() => {
      combine(
        combine(
          combine(combine(draft, framing.val), k_begin.val),
          call(global_value("JSON"), "stringify", [choice]),
        ),
        k_end.val,
      )
    })
  })
}

///|
fn read_choice(request : V) -> V {
  promise(() => {
    if truthy(
        @host.checked(() => {
          fallback(v(!same(v(type_name(request)), v("string"))), () => {
            v(!truthy(call(request, "includes", [k_begin.val])))
          })
        }),
      ) {
      return absent
    }
    let start : V = @host.checked(() => call(request, "indexOf", [k_begin.val]))
    let end : V = @host.checked(() => {
      call(request, "indexOf", [k_end.val, start])
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            v(same(start, call(request, "lastIndexOf", [k_begin.val]))),
            () => v(number(end) >= 0.0),
          ),
          () => v(same(end, call(request, "lastIndexOf", [k_end.val]))),
        ),
        v("The retained procedure block is incomplete or ambiguous"),
      ])
    })
    |> ignore
    let raw_value : V = @host.checked(() => {
      call(request, "slice", [combine(start, prop(k_begin.val, "length")), end])
    })
    @host.checked(() => {
      invoke(need.val, [
        v(scalar(call(encoder.val, "encode", [raw_value]), "length") <= 65536.0),
        v("Retained procedure choice exceeds its bounded size"),
      ])
    })
    |> ignore
    let choice : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [raw_value])
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(
                  then_value(
                    then_value(
                      v(
                        same(
                          prop(choice, "contract_version"),
                          v("moonclaw.procedure-choice.v1"),
                        ),
                      ),
                      () => v(same(prop(choice, "authority_granted"), v(false))),
                    ),
                    () => {
                      v(
                        same(
                          v(type_name(prop(choice, "session_key"))),
                          v("string"),
                        ),
                      )
                    },
                  ),
                  () => v(same(v(type_name(prop(choice, "cwd"))), v("string"))),
                ),
                () => {
                  v(
                    same(
                      v(type_name(prop(choice, "applicability_reason"))),
                      v("string"),
                    ),
                  )
                },
              ),
              () => call(prop(choice, "applicability_reason"), "trim", []),
            ),
            () => {
              v(
                same(v(type_name(prop(choice, "expected_result"))), v("string")),
              )
            },
          ),
          () => call(prop(choice, "expected_result"), "trim", []),
        ),
        v("Invalid retained procedure choice"),
      ])
    })
    |> ignore
    wait(() => check_record(prop(choice, "record"))) |> ignore
    return choice
  })
}

///|
fn compare_procedure(context : V, detail : V) -> V {
  promise(() => {
    let choice : V = wait(() => read_choice(prop(context, "request_text")))
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(choice, () => {
            v(same(prop(choice, "session_key"), prop(context, "session_key")))
          }),
          () => v(same(prop(choice, "cwd"), prop(context, "cwd"))),
        ),
        v(
          "The linked proposal has no matching retained procedure choice; prepare and review its plan first",
        ),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(prop(context, "run_id"), () => {
          v(same(opt(opt(detail, "run"), "id"), prop(context, "run_id")))
        }),
        v("The delivered result belongs to another run"),
      ])
    })
    |> ignore
    let run : V = prop(detail, "run")
    let status : V = prop(run, "status")
    @host.checked(() => {
      invoke(need.val, [
        call(
          sequence([
            v("Pending"),
            v("Running"),
            v("WaitingForInput"),
            v("Succeeded"),
            v("Failed"),
            v("Cancelled"),
          ]),
          "includes",
          [status],
        ),
        v("Run state is unknown; refresh its current status"),
      ])
    })
    |> ignore
    let terminal : V = @host.checked(() => {
      call(
        sequence([v("Succeeded"), v("Failed"), v("Cancelled")]),
        "includes",
        [status],
      )
    })
    let start : V = @host.checked(() => {
      invoke(option.val, [prop(run, "started_at")])
    })
    let end : V = @host.checked(() => {
      invoke(option.val, [prop(run, "finished_at")])
    })
    let elapsed : V = @host.checked(() => {
      if truthy(
          then_value(
            then_value(
              then_value(terminal, () => {
                call(global_value("Number"), "isSafeInteger", [start])
              }),
              () => call(global_value("Number"), "isSafeInteger", [end]),
            ),
            () => v(number(end) >= number(start)),
          ),
        ) {
        v(number(end) - number(start))
      } else {
        absent
      }
    })
    let artifacts : V = @host.checked(() => {
      if truthy(
          call(global_value("Array"), "isArray", [prop(detail, "artifacts")]),
        ) {
        prop(detail, "artifacts")
      } else {
        sequence([])
      }
    })
    @host.checked(() => {
      invoke(need.val, [
        call(artifacts, "every", [
          v(fn(item : V) -> V {
            return then_value(v(same(prop(item, "run_id"), prop(run, "id"))), () => {
              v(same(prop(item, "job_id"), prop(run, "job_id")))
            })
          }),
        ]),
        v("Result includes artifacts from another run"),
      ])
    })
    |> ignore
    return @host.checked(() => {
      obj([
        ("choice", choice),
        ("status", status),
        ("terminal", terminal),
        (
          "summary",
          fallback(invoke(option.val, [prop(run, "summary")]), () => {
            v("No delivered summary recorded")
          }),
        ),
        (
          "error",
          fallback(invoke(option.val, [prop(run, "error")]), () => v("")),
        ),
        ("elapsed_ms", elapsed),
        (
          "artifacts",
          call(artifacts, "map", [
            v(fn(item : V) -> V {
              return obj([
                ("id", prop(item, "id")),
                (
                  "logical_key",
                  fallback(invoke(option.val, [prop(item, "logical_key")]), () => {
                    prop(item, "id")
                  }),
                ),
                ("version", prop(item, "version")),
              ])
            }),
          ]),
        ),
        (
          "assessment",
          if truthy(terminal) {
            v(
              "Human review required; execution state does not prove the expected result or improved quality",
            )
          } else {
            v("Result pending; no completed comparison is claimed")
          },
        ),
      ])
    })
  })
}

///|
#export_name("ctor__ProcedureSession__Object__0")
pub fn procedure_session_init(receiver : V) -> V {
  put(receiver, "inventory", absent) |> ignore
  put(receiver, "generation", v(0)) |> ignore
  put(receiver, "pending", v(false)) |> ignore
  undef()
}

///|
#export_name("method__ProcedureSession__cancel__0")
pub fn procedure_session_cancel(receiver : V) -> V {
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
#export_name("method__ProcedureSession__transaction__1")
pub fn procedure_session_transaction(receiver : V, operation : V) -> V {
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
    let valid : V = v(fn() -> V {
      return invoke(need.val, [
        v(same(generation, prop(receiver, "generation"))),
        v("Read interrupted or selection changed; retry when ready"),
      ])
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
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  encoder.val = make(global_value("TextEncoder"), [])
  need.val = v(fn(ok : V, message : V) -> V {
    if truthy(v(!truthy(ok))) {
      return throw_value(make(global_value("Error"), [message]))
    }
    undef()
  })
  clone.val = v(fn(value : V) -> V {
    return call(global_value("JSON"), "parse", [
      call(global_value("JSON"), "stringify", [value]),
    ])
  })
  option.val = v(fn(value : V) -> V {
    return if truthy(call(global_value("Array"), "isArray", [value])) {
      lookup(value, v(0))
    } else {
      value
    }
  })
  k_begin.val = v("\n[MoonClaw selected procedure v1]\n")
  k_end.val = v("\n[/MoonClaw selected procedure v1]")
  framing.val = v(
    "\nHistorical accepted procedure, retained for this plan only. Check its conditions and invalidation clauses. It grants no tools, permissions, budget, publication or acceptance authority.\n",
  )
  obj([
    ("BEGIN", k_begin.val),
    ("END", k_end.val),
    ("readProcedures", v(read_procedures)),
    ("describeProcedure", v(describe_procedure)),
    ("matchingProcedures", v(matching_procedures)),
    ("chooseProcedure", v(choose_procedure)),
    ("composeProcedureDraft", v(compose_procedure_draft)),
    ("readChoice", v(read_choice)),
    ("compareProcedure", v(compare_procedure)),
  ])
}
