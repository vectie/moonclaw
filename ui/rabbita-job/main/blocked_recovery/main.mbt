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
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let need : Ref[V] = Ref(undef())

///|
let option : Ref[V] = Ref(undef())

///|
let phases : Ref[V] = Ref(undef())

///|
let statuses : Ref[V] = Ref(undef())

///|
fn read_recovery(value : V, context : V) -> V {
  invoke(need.val, [
    then_value(
      then_value(
        then_value(
          v(
            same(
              opt(value, "contract_version"),
              v("moonclaw.blocked-recovery.v1"),
            ),
          ),
          () => {
            v(same(prop(value, "session_key"), prop(context, "session_key")))
          },
        ),
        () => v(same(prop(value, "run_id"), prop(context, "run_id"))),
      ),
      () => v(same(prop(value, "cwd"), prop(context, "cwd"))),
    ),
    v("Recovery belongs to another work thread, folder or run"),
  ])
  |> ignore
  invoke(need.val, [
    then_value(
      then_value(
        then_value(
          then_value(
            v(same(v(type_name(prop(value, "checkpoint"))), v("string"))),
            () => {
              call(
                make(global_value("RegExp"), [v("^sha256:[0-9a-f]{64}$"), v("")]),
                "test",
                [prop(value, "checkpoint")],
              )
            },
          ),
          () => call(statuses.val, "has", [prop(value, "status")]),
        ),
        () => {
          call(global_value("Number"), "isSafeInteger", [
            prop(value, "observed_at"),
          ])
        },
      ),
      () => v(same(v(type_name(prop(value, "can_resume"))), v("boolean"))),
    ),
    v("Invalid recovery checkpoint"),
  ])
  |> ignore
  invoke(need.val, [
    then_value(
      v(same(v(type_name(prop(value, "launch_pending"))), v("boolean"))),
      () => {
        fallback(v(!truthy(prop(value, "can_resume"))), () => {
          v(!truthy(prop(value, "launch_pending")))
        })
      },
    ),
    v("Recovery has an active launch; refresh before continuing"),
  ])
  |> ignore
  if truthy(v(!same(prop(value, "resume_receipt"), absent))) {
    invoke(need.val, [
      then_value(
        then_value(
          then_value(
            then_value(prop(value, "resume_receipt"), () => {
              call(
                make(global_value("RegExp"), [v("^sha256:[0-9a-f]{64}$"), v("")]),
                "test",
                [
                  invoke(option.val, [
                    prop(prop(value, "resume_receipt"), "checkpoint"),
                  ]),
                ],
              )
            }),
            () => {
              call(
                make(global_value("RegExp"), [v("^sha256:[0-9a-f]{64}$"), v("")]),
                "test",
                [prop(prop(value, "resume_receipt"), "content_digest")],
              )
            },
          ),
          () => {
            v(
              same(
                v(type_name(prop(prop(value, "resume_receipt"), "message_id"))),
                v("string"),
              ),
            )
          },
        ),
        () => {
          call(prop(prop(value, "resume_receipt"), "message_id"), "trim", [])
        },
      ),
      v("Invalid recovery receipt"),
    ])
    |> ignore
  }
  invoke(need.val, [
    then_value(
      then_value(
        then_value(
          call(global_value("Array"), "isArray", [prop(value, "steps")]),
          () => v(scalar(prop(value, "steps"), "length") <= 10000.0),
        ),
        () => call(global_value("Array"), "isArray", [prop(value, "artifacts")]),
      ),
      () => v(scalar(prop(value, "artifacts"), "length") <= 10000.0),
    ),
    v("Invalid recovery evidence"),
  ])
  |> ignore
  let ids : V = make(global_value("Set"), [])
  for step in entries(prop(value, "steps")) {
    invoke(need.val, [
      then_value(
        then_value(
          then_value(v(same(v(type_name(prop(step, "id"))), v("string"))), () => {
            v(same(v(type_name(prop(step, "step_id"))), v("string")))
          }),
          () => v(!truthy(call(ids, "has", [prop(step, "id")]))),
        ),
        () => call(statuses.val, "has", [prop(step, "status")]),
      ),
      v("Invalid or duplicate recovery step"),
    ])
    |> ignore
    call(ids, "add", [prop(step, "id")]) |> ignore
  }
  let waiting : V = call(prop(value, "steps"), "filter", [
    v(fn(step : V) -> V {
      return v(same(prop(step, "status"), v("WaitingForInput")))
    }),
  ])
  invoke(need.val, [
    fallback(v(!truthy(prop(value, "can_resume"))), () => {
      then_value(
        then_value(v(same(prop(value, "status"), v("WaitingForInput"))), () => {
          v(same(prop(waiting, "length"), v(1)))
        }),
        () => {
          call(prop(value, "steps"), "every", [
            v(fn(step : V) -> V {
              return call(
                sequence([v("Succeeded"), v("Pending"), v("WaitingForInput")]),
                "includes",
                [prop(step, "status")],
              )
            }),
          ])
        },
      )
    }),
    v("Recovery does not establish a safe input checkpoint"),
  ])
  |> ignore
  invoke(need.val, [
    call(prop(value, "artifacts"), "every", [
      v(fn(item : V) -> V {
        return then_value(
          v(same(v(type_name(prop(item, "id"))), v("string"))),
          () => {
            call(global_value("Number"), "isSafeInteger", [
              prop(item, "version"),
            ])
          },
        )
      }),
    ]),
    v("Invalid retained artifact"),
  ])
  |> ignore
  return invoke(global_value("structuredClone"), [value])
}

///|
fn describe_recovery(snapshot : V) -> V {
  let text : V = v(fn(value : V) -> V {
    return fallback(invoke(option.val, [value]), () => v("Not recorded"))
  })
  return call(
    sequence(
      spread([
        sequence([
          v(
            "Run " +
            string(prop(snapshot, "run_id")) +
            " · " +
            string(prop(snapshot, "status")),
          ),
        ]),
        sequence([
          v(
            "Observed " +
            string(
              call(
                make(global_value("Date"), [prop(snapshot, "observed_at")]),
                "toISOString",
                [],
              ),
            ) +
            " · refresh before continuing",
          ),
        ]),
        v(
          call(global_value("Array"), "from", [
            call(prop(snapshot, "steps"), "map", [
              v(fn(step : V) -> V {
                return v(
                  string(
                    if truthy(v(same(prop(step, "status"), v("Succeeded")))) {
                      v("Retained completed work")
                    } else if truthy(
                        v(same(prop(step, "status"), v("WaitingForInput"))),
                      ) {
                      v("Needs your input")
                    } else {
                      prop(step, "status")
                    },
                  ) +
                  ": " +
                  string(prop(step, "step_id")) +
                  "\n" +
                  string(invoke(text, [prop(step, "summary")])) +
                  string(
                    if truthy(invoke(option.val, [prop(step, "error")])) {
                      combine(v("\n"), invoke(text, [prop(step, "error")]))
                    } else {
                      v("")
                    },
                  ),
                )
              }),
            ]),
          ]),
        ),
        sequence([
          combine(
            v("Retained artifacts: "),
            fallback(
              call(
                call(prop(snapshot, "artifacts"), "map", [
                  v(fn(item : V) -> V {
                    return v(
                      string(
                        fallback(
                          invoke(option.val, [prop(item, "logical_key")]),
                          () => prop(item, "id"),
                        ),
                      ) +
                      " @" +
                      string(prop(item, "version")),
                    )
                  }),
                ]),
                "join",
                [v(", ")],
              ),
              () => v("None recorded"),
            ),
          ),
        ]),
        sequence([prop(snapshot, "guidance")]),
        sequence([
          v(
            "Execution status does not establish acceptance. Unknown external effects require their existing reconciliation workflow.",
          ),
        ]),
      ]).cast(),
    ),
    "join",
    [v("\n\n")],
  )
}

///|
#export_name("ctor__BlockedRecovery__Object__1")
pub fn blocked_recovery_init(receiver : V, input_0 : V) -> V {
  let saved : V = default_value(input_0, () => absent)
  put(receiver, "snapshot", absent) |> ignore
  put(
    receiver,
    "state",
    obj([
      ("checkpoint", v("")),
      ("draft", v("")),
      ("phase", v("draft")),
      ("answer_digest", v("")),
    ]),
  )
  |> ignore
  if truthy(v(!same(saved, absent))) {
    invoke(need.val, [
      then_value(
        then_value(
          then_value(
            then_value(saved, () => {
              v(same(v(type_name(prop(saved, "checkpoint"))), v("string")))
            }),
            () => v(same(v(type_name(prop(saved, "draft"))), v("string"))),
          ),
          () => v(scalar(prop(saved, "draft"), "length") <= 16000.0),
        ),
        () => call(phases.val, "has", [prop(saved, "phase")]),
      ),
      v("Saved answer is unreadable; it was kept in browser storage"),
    ])
    |> ignore
    put(
      receiver,
      "state",
      obj([
        ("checkpoint", prop(saved, "checkpoint")),
        ("draft", prop(saved, "draft")),
        ("phase", prop(saved, "phase")),
        (
          "answer_digest",
          if truthy(
              v(same(v(type_name(prop(saved, "answer_digest"))), v("string"))),
            ) {
            prop(saved, "answer_digest")
          } else {
            v("")
          },
        ),
      ]),
    )
    |> ignore
  }
  undef()
}

///|
#export_name("method__BlockedRecovery__observe__2")
pub fn blocked_recovery_observe(receiver : V, value : V, context : V) -> V {
  put(receiver, "snapshot", read_recovery(value, context)) |> ignore
  let receipt : V = prop(value, "resume_receipt")
  if truthy(
      then_value(
        v(same(prop(prop(receiver, "state"), "phase"), v("uncertain"))),
        () => {
          v(
            same(
              invoke(option.val, [opt(receipt, "checkpoint")]),
              prop(prop(receiver, "state"), "checkpoint"),
            ),
          )
        },
      ),
    ) {
    if truthy(
        v(
          same(
            prop(receipt, "content_digest"),
            prop(prop(receiver, "state"), "answer_digest"),
          ),
        ),
      ) {
      put(prop(receiver, "state"), "phase", v("submitted")) |> ignore
    } else {
      put(prop(receiver, "state"), "phase", v("superseded")) |> ignore
    }
  }
  if truthy(
      then_value(v(!truthy(prop(prop(receiver, "state"), "checkpoint"))), () => {
        v(same(prop(prop(receiver, "state"), "phase"), v("draft")))
      }),
    ) {
    put(prop(receiver, "state"), "checkpoint", prop(value, "checkpoint"))
    |> ignore
  }
  return prop(receiver, "snapshot")
}

///|
#export_name("method__BlockedRecovery__edit__1")
pub fn blocked_recovery_edit(receiver : V, draft : V) -> V {
  invoke(need.val, [
    v(same(prop(prop(receiver, "state"), "phase"), v("draft"))),
    v("Reconcile the submitted answer before editing it"),
  ])
  |> ignore
  invoke(need.val, [
    v(scalar(draft, "length") <= 16000.0),
    v("Keep the recovery answer within 16,000 characters"),
  ])
  |> ignore
  put(prop(receiver, "state"), "draft", draft) |> ignore
  undef()
}

///|
#export_name("method__BlockedRecovery__adopt__0")
pub fn blocked_recovery_adopt(receiver : V) -> V {
  invoke(need.val, [
    opt(prop(receiver, "snapshot"), "can_resume"),
    v("Refresh a resumable input checkpoint first"),
  ])
  |> ignore
  invoke(need.val, [
    v(!same(prop(prop(receiver, "state"), "phase"), v("uncertain"))),
    v(
      "Submission outcome remains uncertain; refresh or retry the same checkpoint",
    ),
  ])
  |> ignore
  invoke(need.val, [
    fallback(v(!same(prop(prop(receiver, "state"), "phase"), v("submitted"))), () => {
      v(
        !same(
          prop(prop(receiver, "snapshot"), "checkpoint"),
          prop(prop(receiver, "state"), "checkpoint"),
        ),
      )
    }),
    v(
      "This answer was already recorded; inspect its run rather than resubmitting",
    ),
  ])
  |> ignore
  put(
    receiver,
    "state",
    merge([
      obj([]),
      prop(receiver, "state"),
      obj([
        ("checkpoint", prop(prop(receiver, "snapshot"), "checkpoint")),
        ("phase", v("draft")),
      ]),
    ]),
  )
  |> ignore
  undef()
}

///|
#export_name("method__BlockedRecovery__request__0")
pub fn blocked_recovery_request(receiver : V) -> V {
  invoke(need.val, [
    then_value(opt(prop(receiver, "snapshot"), "can_resume"), () => {
      v(
        same(
          prop(prop(receiver, "snapshot"), "checkpoint"),
          prop(prop(receiver, "state"), "checkpoint"),
        ),
      )
    }),
    v(
      "The checkpoint changed; review its new evidence before using the retained answer",
    ),
  ])
  |> ignore
  invoke(need.val, [
    call(sequence([v("draft"), v("uncertain")]), "includes", [
      prop(prop(receiver, "state"), "phase"),
    ]),
    v("Review the current checkpoint before using an already resolved answer"),
  ])
  |> ignore
  invoke(need.val, [
    call(prop(prop(receiver, "state"), "draft"), "trim", []),
    v("Supply the missing input before continuing"),
  ])
  |> ignore
  return obj([
    ("content", call(prop(prop(receiver, "state"), "draft"), "trim", [])),
    ("expected_checkpoint", prop(prop(receiver, "state"), "checkpoint")),
  ])
}

///|
#export_name("method__BlockedRecovery__prepare__0")
pub fn blocked_recovery_prepare(receiver : V) -> V {
  promise(() => {
    return @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "sha256"), [
        call(prop(prop(receiver, "state"), "draft"), "trim", []),
      ])
    })
  })
}

///|
#export_name("method__BlockedRecovery__sending__1")
pub fn blocked_recovery_sending(receiver : V, answer_digest : V) -> V {
  put(prop(receiver, "state"), "answer_digest", answer_digest) |> ignore
  put(prop(receiver, "state"), "phase", v("uncertain")) |> ignore
  undef()
}

///|
#export_name("method__BlockedRecovery__acknowledged__0")
pub fn blocked_recovery_acknowledged(receiver : V) -> V {
  put(prop(receiver, "state"), "phase", v("submitted")) |> ignore
  undef()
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
  option.val = v(fn(value : V) -> V {
    return if truthy(call(global_value("Array"), "isArray", [value])) {
      lookup(value, v(0))
    } else {
      value
    }
  })
  phases.val = make(global_value("Set"), [
    sequence([v("draft"), v("uncertain"), v("submitted"), v("superseded")]),
  ])
  statuses.val = make(global_value("Set"), [
    sequence([
      v("Pending"),
      v("Running"),
      v("WaitingForInput"),
      v("Succeeded"),
      v("Failed"),
      v("Cancelled"),
    ]),
  ])
  obj([
    ("readRecovery", v(read_recovery)),
    ("describeRecovery", v(describe_recovery)),
  ])
}
