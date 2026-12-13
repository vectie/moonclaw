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
  fallback,
  then_value,
  default_value,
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
let k_project_limit : Ref[V] = Ref(undef())

///|
let k_version : Ref[V] = Ref(undef())

///|
let k_provenance_keys : Ref[V] = Ref(undef())

///|
let need : Ref[V] = Ref(undef())

///|
let keys : Ref[V] = Ref(undef())

///|
let utf8 : Ref[V] = Ref(undef())

///|
fn open_source_project(raw_value : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(invoke(utf8.val, [raw_value]), () => {
          v(
            number(
              invoke(prop(prop(api_bindings, "dependency_0"), "byteLength"), [
                raw_value,
              ]),
            ) <=
            number(k_project_limit.val),
          )
        }),
        v("Source project must be valid UTF-8 and at most 8 MiB"),
      ])
    })
    |> ignore
    let project : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [raw_value])
    })
    @host.checked(() => {
      invoke(keys.val, [
        project,
        sequence([
          v("contract_version"),
          v("authority_granted"),
          v("accepted_knowledge"),
          v("disk_freshness_verified"),
          v("excerpt_budget_bytes"),
          v("sources"),
          v("excerpts"),
        ]),
        v("source project"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(
              v(same(prop(project, "contract_version"), k_version.val)),
              () => v(same(prop(project, "authority_granted"), v(false))),
            ),
            () => v(same(prop(project, "accepted_knowledge"), v(false))),
          ),
          () => v(same(prop(project, "disk_freshness_verified"), v(false))),
        ),
        v("Unsupported source project or authority/freshness claims"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            call(global_value("Array"), "isArray", [prop(project, "sources")]),
            () => v(scalar(prop(project, "sources"), "length") > 0.0),
          ),
          () => v(scalar(prop(project, "sources"), "length") <= 8.0),
        ),
        v("A source project needs one to eight sources"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          call(global_value("Array"), "isArray", [prop(project, "excerpts")]),
          () => v(scalar(prop(project, "excerpts"), "length") <= 8.0),
        ),
        v("A source project allows at most eight excerpts"),
      ])
    })
    |> ignore
    let session : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_0"), "SourceBrief"), [])
    })
    let seen : V = @host.checked(() => make(global_value("Set"), []))
    let mut total : V = v(0)
    @host.checked(() => {
      call(session, "setBudget", [prop(project, "excerpt_budget_bytes")])
    })
    |> ignore
    for stored in entries(prop(project, "sources")) {
      @host.checked(() => {
        invoke(keys.val, [
          stored,
          sequence([
            v("name"),
            v("content_utf8"),
            v("bytes"),
            v("sha256"),
            v("origin"),
            v("provenance"),
          ]),
          v("source"),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(need.val, [
          then_value(
            then_value(invoke(utf8.val, [prop(stored, "name")]), () => {
              call(prop(stored, "name"), "trim", [])
            }),
            () => {
              v(
                number(
                  invoke(
                    prop(prop(api_bindings, "dependency_0"), "byteLength"),
                    [prop(stored, "name")],
                  ),
                ) <=
                1024.0,
              )
            },
          ),
          v("Invalid source name"),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(need.val, [
          then_value(invoke(utf8.val, [prop(stored, "content_utf8")]), () => {
            v(
              !truthy(
                call(prop(stored, "content_utf8"), "includes", [v("\u0000")]),
              ),
            )
          }),
          v("Source content must be valid UTF-8 without binary NUL bytes"),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(need.val, [
          then_value(
            then_value(
              call(global_value("Number"), "isSafeInteger", [
                prop(stored, "bytes"),
              ]),
              () => {
                v(
                  same(
                    prop(stored, "bytes"),
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "byteLength"),
                      [prop(stored, "content_utf8")],
                    ),
                  ),
                )
              },
            ),
            () => {
              v(
                number(prop(stored, "bytes")) <=
                number(prop(prop(api_bindings, "dependency_0"), "FILE_LIMIT")),
              )
            },
          ),
          v("Source byte count changed or exceeds 256 KiB"),
        ])
      })
      |> ignore
      @host.checked(() => {
        total = combine(total, prop(stored, "bytes"))
        total
      })
      |> ignore
      @host.checked(() => {
        invoke(need.val, [
          v(
            number(total) <=
            number(prop(prop(api_bindings, "dependency_0"), "SOURCE_LIMIT")),
          ),
          v("Source project exceeds 1 MiB of source content"),
        ])
      })
      |> ignore
      ({
        let arguments : FixedArray[V] = [
          {
            let condition = call(
              make(global_value("RegExp"), [v("^sha256:[a-f0-9]{64}$"), v("")]),
              "test",
              [prop(stored, "sha256")],
            )
            if truthy(condition) {
              v(
                same(
                  prop(stored, "sha256"),
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_1"), "sha256"), [
                      prop(stored, "content_utf8"),
                    ])
                  }),
                ),
              )
            } else {
              condition
            }
          },
          v("Source fingerprint does not match its saved bytes"),
        ]
        @host.checked(() => invoke(need.val, arguments))
      })
      |> ignore
      if truthy(v(!same(prop(stored, "provenance"), undef()))) {
        @host.checked(() => {
          invoke(keys.val, [
            prop(stored, "provenance"),
            k_provenance_keys.val,
            v("retained provenance"),
          ])
        })
        |> ignore
      }
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "validateProvenance"), [
          merge([
            obj([]),
            stored,
            obj([
              ("source_sha256", prop(stored, "sha256")),
              ("source_bytes", prop(stored, "bytes")),
            ]),
          ]),
        ])
      })
      |> ignore
      let source : V = @host.checked(() => {
        call(global_value("Object"), "freeze", [
          merge([
            obj([
              ("name", prop(stored, "name")),
              ("content", prop(stored, "content_utf8")),
              ("bytes", prop(stored, "bytes")),
              ("sha256", prop(stored, "sha256")),
            ]),
            if truthy(prop(stored, "origin")) {
              obj([("origin", prop(stored, "origin"))])
            } else {
              obj([])
            },
            obj([]),
            if truthy(prop(stored, "provenance")) {
              obj([
                (
                  "provenance",
                  call(global_value("Object"), "freeze", [
                    call(global_value("Object"), "fromEntries", [
                      call(k_provenance_keys.val, "map", [
                        v(fn(key : V) -> V {
                          return sequence([
                            key,
                            lookup(prop(stored, "provenance"), key),
                          ])
                        }),
                      ]),
                    ]),
                  ]),
                ),
              ])
            } else {
              obj([])
            },
            obj([("restored_from_project", v(true))]),
          ]),
        ])
      })
      let key : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "sourceKey"), [source])
      })
      @host.checked(() => {
        invoke(need.val, [
          v(!truthy(call(seen, "has", [key]))),
          v("Duplicate source identity in saved project"),
        ])
      })
      |> ignore
      @host.checked(() => call(seen, "add", [key])) |> ignore
      @host.checked(() => call(session, "import", [sequence([source])]))
      |> ignore
    }
    for item in entries(prop(project, "excerpts")) {
      @host.checked(() => {
        invoke(keys.val, [
          item,
          sequence([
            v("source_key"),
            v("start_line"),
            v("end_line"),
            v("purpose"),
          ]),
          v("excerpt"),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(need.val, [
          then_value(
            v(same(v(type_name(prop(item, "source_key"))), v("string"))),
            () => call(seen, "has", [prop(item, "source_key")]),
          ),
          v("Excerpt references a missing source"),
        ])
      })
      |> ignore
      @host.checked(() => {
        invoke(need.val, [
          then_value(invoke(utf8.val, [prop(item, "purpose")]), () => {
            v(
              same(
                call(prop(item, "purpose"), "trim", []),
                prop(item, "purpose"),
              ),
            )
          }),
          v("Invalid saved relevance note"),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(session, "put", [
          prop(item, "source_key"),
          prop(item, "start_line"),
          prop(item, "end_line"),
          prop(item, "purpose"),
        ])
      })
      |> ignore
    }
    return session
  })
}

///|
fn export_source_project(session : V) -> V {
  promise(() => {
    let snapshot : V = @host.checked(() => {
      invoke(global_value("structuredClone"), [
        obj([
          ("sources", prop(session, "sources")),
          ("excerpts", prop(session, "excerpts")),
          ("budget", prop(session, "budget")),
        ]),
      ])
    })
    let project : V = @host.checked(() => {
      obj([
        ("contract_version", k_version.val),
        ("authority_granted", v(false)),
        ("accepted_knowledge", v(false)),
        ("disk_freshness_verified", v(false)),
        ("excerpt_budget_bytes", prop(snapshot, "budget")),
        (
          "sources",
          call(prop(snapshot, "sources"), "map", [
            v(fn(source : V) -> V {
              return merge([
                obj([
                  ("name", prop(source, "name")),
                  ("content_utf8", prop(source, "content")),
                  ("bytes", prop(source, "bytes")),
                  ("sha256", prop(source, "sha256")),
                ]),
                if truthy(prop(source, "origin")) {
                  obj([("origin", prop(source, "origin"))])
                } else {
                  obj([])
                },
                obj([]),
                if truthy(prop(source, "provenance")) {
                  obj([("provenance", prop(source, "provenance"))])
                } else {
                  obj([])
                },
                obj([]),
              ])
            }),
          ]),
        ),
        (
          "excerpts",
          call(prop(snapshot, "excerpts"), "map", [
            v(fn(item : V) -> V {
              return obj([
                (
                  "source_key",
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "sourceKey"),
                    [item],
                  ),
                ),
                ("start_line", prop(item, "start_line")),
                ("end_line", prop(item, "end_line")),
                ("purpose", prop(item, "purpose")),
              ])
            }),
          ]),
        ),
      ])
    })
    let raw_value : V = @host.checked(() => {
      call(global_value("JSON"), "stringify", [project, absent, v(2)])
    })
    let rebuilt : V = wait(() => open_source_project(raw_value))
    @host.checked(() => {
      invoke(need.val, [
        v(
          same(
            call(global_value("JSON"), "stringify", [prop(rebuilt, "excerpts")]),
            call(global_value("JSON"), "stringify", [prop(snapshot, "excerpts")]),
          ),
        ),
        v("An excerpt no longer matches its source; inspect and select again"),
      ])
    })
    |> ignore
    return raw_value
  })
}

///|
fn read_source_project_file(file : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(
            then_value(file, () => {
              call(global_value("Number"), "isSafeInteger", [prop(file, "size")])
            }),
            () => v(number(prop(file, "size")) > 0.0),
          ),
          () => v(number(prop(file, "size")) <= number(k_project_limit.val)),
        ),
        v("Choose one source-project JSON file of at most 8 MiB"),
      ])
    })
    |> ignore
    let bytes : V = wait(() => call(file, "arrayBuffer", []))
    @host.checked(() => {
      invoke(need.val, [
        then_value(v(same(prop(bytes, "byteLength"), prop(file, "size"))), () => {
          v(number(prop(bytes, "byteLength")) <= number(k_project_limit.val))
        }),
        v("Project bytes changed while reading; choose the file again"),
      ])
    })
    |> ignore
    let mut raw_value : V = undef()
    let attempted = wrap_async(() => {
      @host.checked(() => {
        raw_value = call(
          make(global_value("TextDecoder"), [
            v("utf-8"),
            obj([("fatal", v(true))]),
          ]),
          "decode",
          [bytes],
        )
        raw_value
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        return @host.reject(
          make(global_value("Error"), [
            v("Source project file must be UTF-8 JSON"),
          ]),
        )
      }
    }
    return obj([
      ("session", wait(() => open_source_project(raw_value))),
      ("raw", raw_value),
    ])
  })
}

///|
fn check_source_project_context(session : V, context : V) -> V {
  invoke(need.val, [
    call(prop(session, "sources"), "every", [
      v(fn(source : V) -> V {
        return fallback(v(!truthy(prop(source, "provenance"))), () => {
          v(
            same(
              prop(prop(source, "provenance"), "run_id"),
              prop(context, "run_id"),
            ),
          )
        })
      }),
    ]),
    v(
      "This project contains retained snapshots from another linked run. Open its original Work thread; no sources or draft were replaced",
    ),
  ])
  |> ignore
  undef()
}

///|
fn describe_source_project(session : V) -> V {
  let retained : V = prop(
    call(prop(session, "sources"), "filter", [
      v(fn(source : V) -> V { return prop(source, "provenance") }),
    ]),
    "length",
  )
  return v(
    string(prop(prop(session, "sources"), "length")) +
    " saved snapshots (" +
    string(retained) +
    " retained), " +
    string(prop(prop(session, "excerpts"), "length")) +
    " ordered excerpts, " +
    string(prop(session, "bytes")) +
    " / " +
    string(prop(session, "budget")) +
    " selected UTF-8 bytes. All " +
    string(
      call(prop(session, "sources"), "reduce", [
        v(fn(sum : V, item : V) -> V {
          return combine(sum, prop(item, "bytes"))
        }),
        v(0),
      ]),
    ) +
    " source bytes are included, even omitted lines and unselected sources. File authenticity and disk freshness are unverified. Retained provenance is a stored claim until the existing gateway rereads succeed. The task draft and approvals are not saved.",
  )
}

///|
fn download_source_project(raw_value : V, arg_1 : V, arg_2 : V) -> V {
  let document : V = default_value(arg_1, () => {
    prop(global_value("globalThis"), "document")
  })
  let url : V = default_value(arg_2, () => {
    prop(global_value("globalThis"), "URL")
  })
  let href : V = call(url, "createObjectURL", [
    make(global_value("Blob"), [
      sequence([raw_value]),
      obj([("type", v("application/json;charset=utf-8"))]),
    ]),
  ])
  let link : V = call(document, "createElement", [v("a")])
  let attempted = wrap_exception(() => {
    put(link, "href", href) |> ignore
    put(link, "download", v("moonclaw-source-project.json")) |> ignore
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
  k_project_limit.val = v(8.0 * 1024.0 * 1024.0)
  k_version.val = v("moonclaw.source-project.v1")
  k_provenance_keys.val = sequence([
    v("run_id"),
    v("job_id"),
    v("artifact_id"),
    v("version"),
    v("content_type"),
    v("logical_key"),
    v("sha256"),
    v("original_run_status"),
  ])
  need.val = v(fn(ok : V, message : V) -> V {
    if truthy(v(!truthy(ok))) {
      return throw_value(make(global_value("Error"), [message]))
    }
    undef()
  })
  keys.val = v(fn(value : V, allowed : V, label : V) -> V {
    return invoke(need.val, [
      then_value(
        then_value(
          then_value(value, () => v(same(v(type_name(value)), v("object")))),
          () => v(!truthy(call(global_value("Array"), "isArray", [value]))),
        ),
        () => {
          call(call(global_value("Object"), "keys", [value]), "every", [
            v(fn(key : V) -> V { return call(allowed, "includes", [key]) }),
          ])
        },
      ),
      combine(combine(v("Invalid "), label), v(" fields")),
    ])
  })
  utf8.val = v(fn(value : V) -> V {
    return then_value(v(same(v(type_name(value)), v("string"))), () => {
      v(
        same(
          call(
            make(global_value("TextDecoder"), [
              v("utf-8"),
              obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
            ]),
            "decode",
            [call(make(global_value("TextEncoder"), []), "encode", [value])],
          ),
          value,
        ),
      )
    })
  })
  obj([
    ("PROJECT_LIMIT", k_project_limit.val),
    ("openSourceProject", v(open_source_project)),
    ("exportSourceProject", v(export_source_project)),
    ("readSourceProjectFile", v(read_source_project_file)),
    ("checkSourceProjectContext", v(check_source_project_context)),
    ("describeSourceProject", v(describe_source_project)),
    ("downloadSourceProject", v(download_source_project)),
  ])
}
