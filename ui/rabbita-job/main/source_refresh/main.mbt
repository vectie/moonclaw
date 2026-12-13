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
  wait,
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_refresh_line_limit : Ref[V] = Ref(undef())

///|
let need : Ref[V] = Ref(undef())

///|
let lines : Ref[V] = Ref(undef())

///|
fn exact_ranges(haystack : V, content : V) -> V {
  let pattern : V = invoke(lines.val, [content])
  let prefix : V = make(global_value("Uint32Array"), [prop(pattern, "length")])
  let found : V = sequence([])
  {
    let mut i : V = v(1)
    let mut j : V = v(0)
    while truthy(v(number(i) < scalar(pattern, "length"))) {
      while truthy(
              then_value(j, () => {
                v(!same(lookup(pattern, i), lookup(pattern, j)))
              }),
            ) {
        ({
          j = lookup(prefix, v(number(j) - 1.0))
          j
        })
        |> ignore
      }
      if truthy(v(same(lookup(pattern, i), lookup(pattern, j)))) {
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
      put(prefix, string(i), j) |> ignore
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
    }
  }
  {
    let mut i : V = v(0)
    let mut j : V = v(0)
    while truthy(v(number(i) < scalar(haystack, "length"))) {
      while truthy(
              then_value(j, () => {
                v(!same(lookup(haystack, i), lookup(pattern, j)))
              }),
            ) {
        ({
          j = lookup(prefix, v(number(j) - 1.0))
          j
        })
        |> ignore
      }
      if truthy(v(same(lookup(haystack, i), lookup(pattern, j)))) {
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
      if truthy(v(same(j, prop(pattern, "length")))) {
        call(found, "push", [
          obj([
            ("start_line", combine(v(number(i) - number(j)), v(2))),
            ("end_line", combine(i, v(1))),
          ]),
        ])
        |> ignore
        ({
          j = lookup(prefix, v(number(j) - 1.0))
          j
        })
        |> ignore
      }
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
    }
  }
  return found
}

///|
fn prepare_source_refresh(session : V, key : V, replacement : V) -> V {
  promise(() => {
    let original_sources : V = @host.checked(() => {
      invoke(global_value("structuredClone"), [prop(session, "sources")])
    })
    let baseline : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "exportSourceProject"), [
        session,
      ])
    })
    let old : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [baseline])
    })
    let before : V = @host.checked(() => {
      call(prop(old, "sources"), "find", [
        v(fn(source : V) -> V {
          return v(
            same(
              invoke(prop(prop(api_bindings, "dependency_1"), "sourceKey"), [
                source,
              ]),
              key,
            ),
          )
        }),
      ])
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(before, () => v(!truthy(prop(before, "provenance")))),
        v(
          "Select a local source to refresh; retained outputs use their exact gateway inspector",
        ),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(replacement, () => {
            v(!truthy(prop(replacement, "provenance")))
          }),
          () => v(same(prop(replacement, "name"), prop(before, "name"))),
        ),
        v(
          "Choose a revised local file with the same name as the selected source",
        ),
      ])
    })
    |> ignore
    let stored : V = obj([
      ("name", prop(replacement, "name")),
      ("content_utf8", prop(replacement, "content")),
      ("bytes", prop(replacement, "bytes")),
      ("sha256", prop(replacement, "sha256")),
    ])
    let check : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_0"), "SourceBrief"), [])
    })
    @host.checked(() => call(check, "import", [sequence([replacement])]))
    |> ignore
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "exportSourceProject"), [
        check,
      ])
    })
    |> ignore
    let old_lines : V = @host.checked(() => {
      invoke(lines.val, [prop(before, "content_utf8")])
    })
    let new_lines : V = @host.checked(() => {
      invoke(lines.val, [prop(stored, "content_utf8")])
    })
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          v(scalar(old_lines, "length") <= number(k_refresh_line_limit.val)),
          () => {
            v(scalar(new_lines, "length") <= number(k_refresh_line_limit.val))
          },
        ),
        v(
          "Refresh supports at most 2000 lines per snapshot; use ordinary import and manual excerpts for larger files. Nothing was truncated",
        ),
      ])
    })
    |> ignore
    let rows : V = @host.checked(() => {
      call(prop(old, "excerpts"), "flatMap", [
        v(fn(item : V, index : V) -> V {
          return if truthy(v(!same(prop(item, "source_key"), key))) {
            sequence([])
          } else {
            sequence([
              merge([
                obj([("index", index)]),
                item,
                obj([
                  (
                    "content_utf8",
                    call(
                      call(old_lines, "slice", [
                        v(number(prop(item, "start_line")) - 1.0),
                        prop(item, "end_line"),
                      ]),
                      "join",
                      [v("")],
                    ),
                  ),
                ]),
              ]),
            ])
          }
        }),
      ])
    })
    for row in entries(rows) {
      @host.checked(() => {
        put(
          row,
          "candidates",
          exact_ranges(new_lines, prop(row, "content_utf8")),
        )
      })
      |> ignore
    }
    return obj([
      ("baseline", baseline),
      ("key", key),
      ("before", before),
      ("replacement", stored),
      ("originalSources", original_sources),
      ("rows", rows),
    ])
  })
}

///|
fn preview_source_refresh(plan : V, decisions : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(need.val, [
        then_value(
          then_value(call(global_value("Array"), "isArray", [decisions]), () => {
            v(
              same(
                prop(decisions, "length"),
                prop(prop(plan, "rows"), "length"),
              ),
            )
          }),
          () => call(decisions, "every", [global_value("Boolean")]),
        ),
        v(
          "Review every old excerpt: choose an exact match, a replacement range, or explicitly drop it",
        ),
      ])
    })
    |> ignore
    let project : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [prop(plan, "baseline")])
    })
    let choices : V = @host.checked(() => make(global_value("Map"), []))
    @host.checked(() => {
      call(prop(plan, "rows"), "forEach", [
        v(fn(row : V, i : V) -> V {
          let decision : V = lookup(decisions, i)
          if truthy(v(same(prop(decision, "mode"), v("drop")))) {
            call(choices, "set", [prop(row, "index"), absent]) |> ignore
          } else if truthy(v(same(prop(decision, "mode"), v("exact")))) {
            invoke(need.val, [
              then_value(
                call(global_value("Number"), "isInteger", [
                  prop(decision, "candidate"),
                ]),
                () => {
                  lookup(prop(row, "candidates"), prop(decision, "candidate"))
                },
              ),
              v("Choose an exact candidate range for this excerpt"),
            ])
            |> ignore
            call(choices, "set", [
              prop(row, "index"),
              merge([
                obj([("source_key", prop(plan, "key"))]),
                lookup(prop(row, "candidates"), prop(decision, "candidate")),
                obj([("purpose", prop(row, "purpose"))]),
              ]),
            ])
            |> ignore
          } else {
            invoke(need.val, [
              v(same(prop(decision, "mode"), v("range"))),
              v("Unknown refresh decision"),
            ])
            |> ignore
            call(choices, "set", [
              prop(row, "index"),
              obj([
                ("source_key", prop(plan, "key")),
                ("start_line", prop(decision, "start_line")),
                ("end_line", prop(decision, "end_line")),
                ("purpose", prop(decision, "purpose")),
              ]),
            ])
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      put(
        project,
        "sources",
        call(prop(project, "sources"), "map", [
          v(fn(source : V) -> V {
            return if truthy(
                v(
                  same(
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "sourceKey"),
                      [source],
                    ),
                    prop(plan, "key"),
                  ),
                ),
              ) {
              prop(plan, "replacement")
            } else {
              source
            }
          }),
        ]),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        project,
        "excerpts",
        call(prop(project, "excerpts"), "flatMap", [
          v(fn(item : V, index : V) -> V {
            return if truthy(call(choices, "has", [index])) {
              if truthy(call(choices, "get", [index])) {
                sequence([call(choices, "get", [index])])
              } else {
                sequence([])
              }
            } else {
              sequence([item])
            }
          }),
        ]),
      )
    })
    |> ignore
    let next : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "openSourceProject"), [
        call(global_value("JSON"), "stringify", [project]),
      ])
    })
    @host.checked(() => {
      put(
        next,
        "sources",
        call(prop(next, "sources"), "map", [
          v(fn(source : V) -> V {
            return call(global_value("Object"), "freeze", [
              if truthy(
                  v(
                    same(
                      invoke(
                        prop(prop(api_bindings, "dependency_1"), "sourceKey"),
                        [source],
                      ),
                      prop(plan, "key"),
                    ),
                  ),
                ) {
                obj([
                  ("name", prop(source, "name")),
                  ("content", prop(source, "content")),
                  ("bytes", prop(source, "bytes")),
                  ("sha256", prop(source, "sha256")),
                ])
              } else {
                invoke(global_value("structuredClone"), [
                  call(prop(plan, "originalSources"), "find", [
                    v(fn(old : V) -> V {
                      return v(
                        same(
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_1"),
                              "sourceKey",
                            ),
                            [old],
                          ),
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_1"),
                              "sourceKey",
                            ),
                            [source],
                          ),
                        ),
                      )
                    }),
                  ]),
                ])
              },
            ])
          }),
        ]),
      )
    })
    |> ignore
    let raw_value : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "exportSourceProject"), [
        next,
      ])
    })
    return obj([
      ("next", next),
      ("raw", raw_value),
      ("baseline", prop(plan, "baseline")),
    ])
  })
}

///|
fn accept_source_refresh(session : V, preview : V) -> V {
  promise(() => {
    ({
      let arguments : FixedArray[V] = [
        {
          let condition = preview
          if truthy(condition) {
            v(
              same(
                wait(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_2"),
                      "exportSourceProject",
                    ),
                    [session],
                  )
                }),
                prop(preview, "baseline"),
              ),
            )
          } else {
            condition
          }
        },
        v(
          "Source working set changed; choose the revised file and review its excerpts again",
        ),
      ]
      @host.checked(() => invoke(need.val, arguments))
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          same(
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_2"), "exportSourceProject"),
                [prop(preview, "next")],
              )
            }),
            prop(preview, "raw"),
          ),
        ),
        v("Refresh preview changed; preview again before replacing the source"),
      ]
      @host.checked(() => invoke(need.val, arguments))
    })
    |> ignore
    return prop(preview, "next")
  })
}

///|
fn describe_source_refresh(plan : V) -> V {
  return v(
    string(prop(prop(plan, "before"), "name")) +
    "\nBefore: " +
    string(prop(prop(plan, "before"), "bytes")) +
    " bytes · " +
    string(prop(prop(plan, "before"), "sha256")) +
    "\nRevised: " +
    string(prop(prop(plan, "replacement"), "bytes")) +
    " bytes · " +
    string(prop(prop(plan, "replacement"), "sha256")) +
    "\n" +
    string(prop(prop(plan, "rows"), "length")) +
    " old excerpts need an explicit decision. Exact matches preserve selected bytes, not their meaning or surrounding context. Review the complete revised snapshot below. File freshness and authenticity remain unverified.",
  )
}

///|
fn quote_source_lines(content : V) -> V {
  return fallback(
    call(
      call(invoke(lines.val, [content]), "map", [
        v(fn(line : V, index : V) -> V {
          return v(
            string(combine(index, v(1))) +
            ": " +
            string(call(global_value("JSON"), "stringify", [line])),
          )
        }),
      ]),
      "join",
      [v("\n")],
    ),
    () => v("(empty source)"),
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_refresh_line_limit.val = v(2000)
  need.val = v(fn(ok : V, message : V) -> V {
    if truthy(v(!truthy(ok))) {
      return throw_value(make(global_value("Error"), [message]))
    }
    undef()
  })
  lines.val = v(fn(text : V) -> V {
    return if truthy(v(same(text, v("")))) {
      sequence([])
    } else {
      invoke(prop(prop(api_bindings, "dependency_0"), "linesOf"), [text])
    }
  })
  obj([
    ("REFRESH_LINE_LIMIT", k_refresh_line_limit.val),
    ("prepareSourceRefresh", v(prepare_source_refresh)),
    ("previewSourceRefresh", v(preview_source_refresh)),
    ("acceptSourceRefresh", v(accept_source_refresh)),
    ("describeSourceRefresh", v(describe_source_refresh)),
    ("quoteSourceLines", v(quote_source_lines)),
  ])
}
