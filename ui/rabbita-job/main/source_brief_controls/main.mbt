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
  accessor,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  optional_method,
  optional_lookup,
  type_name,
  wait,
  promise,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let need : Ref[V] = Ref(undef())

///|
fn mount_source_brief(document : V, anchor : V) -> V {
  let root : V = call(document, "createElement", [v("details")])
  put(root, "id", v("claw-sources-panel")) |> ignore
  put(root, "className", v("procedure-panel")) |> ignore
  let add : V = v(fn(tag : V, key : V, value : V) -> V {
    let node : V = call(document, "createElement", [tag])
    if truthy(key) {
      put(node, "id", combine(v("claw-sources-"), key)) |> ignore
    }
    put(node, "textContent", value) |> ignore
    call(root, "appendChild", [node]) |> ignore
    return node
  })
  let field : V = v(fn(tag : V, key : V, title : V) -> V {
    let label : V = invoke(add, [v("label"), v(""), title])
    put(label, "htmlFor", combine(v("claw-sources-"), key)) |> ignore
    return invoke(add, [tag, key, v("")])
  })
  let button : V = v(fn(key : V, label : V) -> V {
    let node : V = invoke(add, [v("button"), key, label])
    put(node, "type", v("button")) |> ignore
    return node
  })
  invoke(add, [v("summary"), v(""), v("Choose focused source excerpts")])
  |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Bring local UTF-8 text and passages from this thread’s retained outputs into the next task. Inspect numbered lines, keep the relevant ranges, and preview exactly what you will add. Unsent work stays in this tab unless you explicitly download a source project.",
    ),
  ])
  |> ignore
  let files : V = invoke(field, [
    v("input"),
    v("files"),
    v("Import local text files (up to eight, 256 KiB each)"),
  ])
  put(files, "type", v("file")) |> ignore
  put(files, "multiple", v(true)) |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "mountSavedDiff"), [
    document, root,
  ])
  |> ignore
  invoke(button, [v("load-retained"), v("Load linked run outputs")]) |> ignore
  invoke(field, [
    v("select"),
    v("retained"),
    v("Retained text output (up to 32 KiB)"),
  ])
  |> ignore
  invoke(button, [v("inspect-retained"), v("Inspect and add retained source")])
  |> ignore
  invoke(add, [
    v("p"),
    v("retained-info"),
    v(
      "Load the linked terminal run to choose exact retained text. Local files do not require a gateway.",
    ),
  ])
  |> ignore
  invoke(add, [
    v("h4"),
    v(""),
    v("Find changed passages before planning the next task"),
  ])
  |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Compare two distinct imported snapshots. Before and after are your chosen ordering, not a claim of chronology or correctness. Local files stay frozen; retained sources are reread for comparison and range selection.",
    ),
  ])
  |> ignore
  invoke(field, [v("select"), v("compare-before"), v("Before snapshot")])
  |> ignore
  invoke(field, [v("select"), v("compare-after"), v("After snapshot")])
  |> ignore
  invoke(button, [v("compare"), v("Compare imported snapshots")]) |> ignore
  invoke(add, [
    v("p"),
    v("compare-info"),
    v("Import two snapshots to find changed passages."),
  ])
  |> ignore
  invoke(field, [v("select"), v("change"), v("Changed passage")]) |> ignore
  invoke(add, [v("pre"), v("change-text"), v("")]) |> ignore
  put(
    invoke(button, [
      v("choose-before"),
      v("Inspect before lines in excerpt editor"),
    ]),
    "disabled",
    v(true),
  )
  |> ignore
  put(
    invoke(button, [
      v("choose-after"),
      v("Inspect after lines in excerpt editor"),
    ]),
    "disabled",
    v(true),
  )
  |> ignore
  invoke(field, [v("select"), v("source"), v("Imported source")]) |> ignore
  invoke(button, [v("remove-source"), v("Remove selected source")]) |> ignore
  invoke(field, [v("input"), v("query"), v("Find literal text in this source")])
  |> ignore
  invoke(add, [v("p"), v("source-info"), v("No source imported.")]) |> ignore
  invoke(add, [v("pre"), v("lines"), v("")]) |> ignore
  for
    element_3165 in entries(
      sequence([
        sequence([v("start"), v("First line (inclusive)")]),
        sequence([v("end"), v("Last line (inclusive)")]),
      ]),
    ) {
    let group_3165 : V = element_3165
    let key : V = opt(group_3165, "0")
    let title : V = opt(group_3165, "1")
    let node : V = invoke(field, [v("input"), key, title])
    put(node, "type", v("number")) |> ignore
    put(node, "min", v("1")) |> ignore
    put(node, "step", v("1")) |> ignore
    put(node, "value", v("1")) |> ignore
  }
  invoke(field, [
    v("textarea"),
    v("purpose"),
    v("Why is this excerpt relevant to the task?"),
  ])
  |> ignore
  let budget : V = invoke(field, [
    v("input"),
    v("budget"),
    v("Excerpt content budget in UTF-8 bytes (not tokens)"),
  ])
  put(budget, "type", v("number")) |> ignore
  put(budget, "min", v("1024")) |> ignore
  put(budget, "max", v("16384")) |> ignore
  put(budget, "step", v("1")) |> ignore
  put(budget, "value", v("8192")) |> ignore
  invoke(button, [v("add"), v("Add excerpt")]) |> ignore
  invoke(field, [
    v("select"),
    v("excerpt"),
    v("Selected excerpts, in task order"),
  ])
  |> ignore
  invoke(button, [v("update"), v("Update selected excerpt")]) |> ignore
  invoke(button, [v("up"), v("Move excerpt up")]) |> ignore
  invoke(button, [v("down"), v("Move excerpt down")]) |> ignore
  invoke(button, [v("remove"), v("Remove excerpt")]) |> ignore
  invoke(add, [v("pre"), v("selection"), v("")]) |> ignore
  invoke(add, [v("p"), v("budget-info"), v("0 / 8192 selected bytes")])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "mountSourceRefresh"), [
    document, root,
  ])
  |> ignore
  let project_panel : V = invoke(add, [v("details"), v("project-panel"), v("")])
  let project_summary : V = call(document, "createElement", [v("summary")])
  put(project_summary, "textContent", v("Save or reopen source preparation"))
  |> ignore
  call(project_panel, "appendChild", [project_summary]) |> ignore
  let project_node : V = v(fn(tag : V, key : V, text : V) -> V {
    let element : V = call(document, "createElement", [tag])
    put(element, "id", combine(v("claw-sources-"), key)) |> ignore
    put(element, "textContent", text) |> ignore
    call(project_panel, "appendChild", [element]) |> ignore
    return element
  })
  let project_button : V = v(fn(key : V, text : V) -> V {
    let element : V = invoke(project_node, [v("button"), key, text])
    put(element, "type", v("button")) |> ignore
    return element
  })
  invoke(project_node, [
    v("p"),
    v("project-help"),
    v(
      "Save all imported text snapshots, excerpt ranges, notes, order and byte budget to a local JSON file. This includes full sources, even text omitted from the task. Review private text before saving or sharing. Reopening first previews the file, then explicitly replaces only the unsent source working set. It never restores a task draft, approval or live-file connection.",
    ),
  ])
  |> ignore
  invoke(project_button, [
    v("project-preview-save"),
    v("Preview source project for saving"),
  ])
  |> ignore
  put(
    invoke(project_button, [
      v("project-download"),
      v("Download previewed source project"),
    ]),
    "disabled",
    v(true),
  )
  |> ignore
  let project_label : V = invoke(project_node, [
    v("label"),
    v("project-file-label"),
    v("Open a saved source project (UTF-8 JSON, at most 8 MiB)"),
  ])
  put(project_label, "htmlFor", v("claw-sources-project-file")) |> ignore
  let project_file : V = invoke(project_node, [
    v("input"),
    v("project-file"),
    v(""),
  ])
  put(project_file, "type", v("file")) |> ignore
  put(project_file, "accept", v(".json,application/json")) |> ignore
  invoke(project_node, [
    v("p"),
    v("project-info"),
    v(
      "A saved project contains frozen snapshots. File authenticity and disk freshness are unverified.",
    ),
  ])
  |> ignore
  let project_contents : V = invoke(project_node, [
    v("details"),
    v("project-contents"),
    v(""),
  ])
  let project_contents_summary : V = call(document, "createElement", [
    v("summary"),
  ])
  let project_text : V = call(document, "createElement", [v("pre")])
  put(
    project_contents_summary,
    "textContent",
    v("Inspect complete project JSON, including every source byte"),
  )
  |> ignore
  call(project_contents, "appendChild", [project_contents_summary]) |> ignore
  put(project_text, "id", v("claw-sources-project-text")) |> ignore
  call(project_contents, "appendChild", [project_text]) |> ignore
  put(
    invoke(project_button, [
      v("project-restore"),
      v("Replace working set with opened project"),
    ]),
    "disabled",
    v(true),
  )
  |> ignore
  invoke(button, [v("preview"), v("Preview source brief")]) |> ignore
  invoke(add, [v("pre"), v("preview-text"), v("")]) |> ignore
  put(
    invoke(button, [v("apply"), v("Put previewed sources in draft")]),
    "disabled",
    v(true),
  )
  |> ignore
  invoke(button, [v("detach"), v("Remove source block from draft")]) |> ignore
  invoke(button, [v("cancel"), v("Interrupt pending preparation")]) |> ignore
  let status : V = invoke(add, [
    v("p"),
    v("status"),
    v(
      "Unsent sources and excerpts are lost on reload or leaving this Work thread unless you save a source project.",
    ),
  ])
  call(status, "setAttribute", [v("role"), v("status")]) |> ignore
  call(status, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  invoke(add, [
    v("p"),
    v(""),
    v(
      "Local snapshots are not live disk reads. Retained revisions are reread before preview and apply; their correctness and acceptance are not established. Omitted lines may contain relevant context. The byte budget covers selected text only; metadata and other runtime context are additional. Use ordinary Plan, Preview, Promote and Confirm to review work and authority.",
    ),
  ])
  |> ignore
  call(anchor, "insertAdjacentElement", [v("afterend"), root]) |> ignore
  return root
}

///|
fn bind_source_brief(document : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-sources-"), key)])
  })
  let root : V = invoke(node, [v("panel")])
  if truthy(
      fallback(v(!truthy(root)), () => prop(prop(root, "dataset"), "bound")),
    ) {
    return absent
  }
  put(prop(root, "dataset"), "bound", v("true")) |> ignore
  let composer : V = v(fn() -> V {
    return call(document, "getElementById", [v("claw-procedure-composer")])
  })
  let context_text : V = v(fn() -> V {
    return fallback(
      opt(
        call(document, "getElementById", [v("claw-procedure-context")]),
        "textContent",
      ),
      () => v(""),
    )
  })
  let transport : V = fallback(prop(options, "transport"), () => {
    v(fn() -> V {
      return prop(global_value("globalThis"), "__moonclawTransport")
    })
  })
  let ownership : V = v(fn() -> V {
    return call(global_value("JSON"), "stringify", [
      sequence([
        invoke(context_text, []),
        fallback(optional_method(invoke(transport, []), "base", []), () => v("")),
        fallback(optional_method(invoke(transport, []), "epoch", []), () => v(0)),
      ]),
    ])
  })
  let events : V = make(global_value("AbortController"), [])
  let listen : V = v(fn(target : V, type_value : V, handler : V) -> V {
    return call(target, "addEventListener", [
      type_value,
      handler,
      obj([("signal", prop(events, "signal"))]),
    ])
  })
  let mut session : V = make(
    prop(prop(api_bindings, "dependency_0"), "SourceBrief"),
    [],
  )
  let mut scope : V = invoke(ownership, [])
  let mut generation : V = v(0)
  let mut pending : V = v(false)
  let mut preview : V = absent
  let mut detail : V = absent
  let mut controller : V = absent
  let mut comparison : V = absent
  let mut project_preview : V = absent
  let mut refresh : V = absent
  let mut diff : V = absent
  let status : V = v(fn(message : V) -> V {
    if truthy(
        v(!same(prop(invoke(node, [v("status")]), "textContent"), message)),
      ) {
      put(invoke(node, [v("status")]), "textContent", message) |> ignore
    }
    undef()
  })
  let mut invalidate : V = undef()
  invalidate = v(fn(arg_0 : V) -> V {
    let keep_refresh : V = default_value(arg_0, () => v(false))
    optional_method(controller, "abort", []) |> ignore
    ({
      controller = absent
      controller
    })
    |> ignore
    ({
      let prior = generation
      ({
        generation = combine(generation, v(1))
        generation
      })
      |> ignore
      prior
    })
    |> ignore
    ({
      pending = v(false)
      pending
    })
    |> ignore
    ({
      preview = absent
      preview
    })
    |> ignore
    put(invoke(node, [v("preview-text")]), "textContent", v("")) |> ignore
    put(invoke(node, [v("apply")]), "disabled", v(true)) |> ignore
    ({
      project_preview = absent
      project_preview
    })
    |> ignore
    put(invoke(node, [v("project-text")]), "textContent", v("")) |> ignore
    put(
      invoke(node, [v("project-info")]),
      "textContent",
      v(
        "Preview a source project to save or reopen it. Saved snapshots have unverified freshness.",
      ),
    )
    |> ignore
    put(invoke(node, [v("project-download")]), "disabled", v(true)) |> ignore
    put(invoke(node, [v("project-restore")]), "disabled", v(true)) |> ignore
    optional_method(refresh, "invalidate", [keep_refresh]) |> ignore
    undef()
  })
  let select_options : V = v(fn(
    target : V,
    entries_value : V,
    selected : V,
  ) -> V {
    call(target, "replaceChildren", []) |> ignore
    for
      element_8722 in entries(
        sequence(
          spread([
            sequence([sequence([v(""), v("Choose…")])]),
            v(call(global_value("Array"), "from", [entries_value])),
          ]).cast(),
        ),
      ) {
      let group_8722 : V = element_8722
      let value : V = opt(group_8722, "0")
      let label : V = opt(group_8722, "1")
      let option : V = call(document, "createElement", [v("option")])
      put(option, "value", value) |> ignore
      put(option, "textContent", label) |> ignore
      call(target, "appendChild", [option]) |> ignore
    }
    put(
      target,
      "value",
      if truthy(
          call(entries_value, "some", [
            v(fn(arg_0 : V) -> V {
              let group_8934 : V = arg_0
              let value : V = opt(group_8934, "0")
              return v(same(value, selected))
            }),
          ]),
        ) {
        selected
      } else {
        v("")
      },
    )
    |> ignore
    undef()
  })
  let clear_comparison : V = v(fn() -> V {
    ({
      comparison = absent
      comparison
    })
    |> ignore
    call(invoke(node, [v("change")]), "replaceChildren", []) |> ignore
    put(invoke(node, [v("change-text")]), "textContent", v("")) |> ignore
    put(invoke(node, [v("choose-before")]), "disabled", v(true)) |> ignore
    put(invoke(node, [v("choose-after")]), "disabled", v(true)) |> ignore
    put(
      invoke(node, [v("compare-info")]),
      "textContent",
      v("Choose two snapshots and compare their exact changed lines."),
    )
    |> ignore
    undef()
  })
  let compared_sources : V = v(fn() -> V {
    return sequence([
      call(session, "source", [
        prop(invoke(node, [v("compare-before")]), "value"),
      ]),
      call(session, "source", [
        prop(invoke(node, [v("compare-after")]), "value"),
      ]),
    ])
  })
  let change_view : V = v(fn() -> V {
    let chosen : V = if truthy(
        v(same(prop(invoke(node, [v("change")]), "value"), v(""))),
      ) {
      absent
    } else {
      optional_lookup(
        opt(comparison, "changes"),
        invoke(global_value("Number"), [
          prop(invoke(node, [v("change")]), "value"),
        ]),
      )
    }
    put(
      invoke(node, [v("change-text")]),
      "textContent",
      if truthy(chosen) {
        invoke(prop(prop(api_bindings, "dependency_1"), "formatChange"), [
          chosen,
        ])
      } else {
        v("")
      },
    )
    |> ignore
    for side in entries(sequence([v("before"), v("after")])) {
      put(
        invoke(node, [combine(v("choose-"), side)]),
        "disabled",
        v(!truthy(optional_lookup(chosen, side))),
      )
      |> ignore
    }
    undef()
  })
  let source_view : V = v(fn() -> V {
    let source : V = call(session, "source", [
      prop(invoke(node, [v("source")]), "value"),
    ])
    if truthy(v(!truthy(source))) {
      put(
        invoke(node, [v("source-info")]),
        "textContent",
        v("No source selected."),
      )
      |> ignore
      put(invoke(node, [v("lines")]), "textContent", v("")) |> ignore
      return undef()
    }
    let found : V = invoke(
      prop(prop(api_bindings, "dependency_0"), "findLines"),
      [source, prop(invoke(node, [v("query")]), "value")],
    )
    put(
      invoke(node, [v("source-info")]),
      "textContent",
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(
                              prop(source, "name"),
                              if truthy(prop(source, "provenance")) {
                                combine(
                                  combine(
                                    combine(
                                      combine(
                                        combine(
                                          combine(
                                            combine(
                                              combine(
                                                v(" · retained output @"),
                                                prop(
                                                  prop(source, "provenance"),
                                                  "version",
                                                ),
                                              ),
                                              v(" · run "),
                                            ),
                                            prop(
                                              prop(source, "provenance"),
                                              "run_id",
                                            ),
                                          ),
                                          v(" ("),
                                        ),
                                        prop(
                                          prop(source, "provenance"),
                                          "original_run_status",
                                        ),
                                      ),
                                      v(") · job "),
                                    ),
                                    prop(prop(source, "provenance"), "job_id"),
                                  ),
                                  v(" · "),
                                )
                              } else {
                                v(" · frozen local snapshot · ")
                              },
                            ),
                            if truthy(prop(source, "restored_from_project")) {
                              v(
                                "reopened saved snapshot; freshness unverified · ",
                              )
                            } else {
                              v("")
                            },
                          ),
                          prop(source, "bytes"),
                        ),
                        v(" bytes · "),
                      ),
                      prop(found, "total"),
                    ),
                    v(" lines\n"),
                  ),
                  prop(source, "sha256"),
                ),
                v("\nShowing "),
              ),
              prop(prop(found, "shown"), "length"),
            ),
            v(" of "),
          ),
          prop(found, "matches"),
        ),
        v(
          " matching lines (first 100). Narrow the search to inspect later lines.",
        ),
      ),
    )
    |> ignore
    put(
      invoke(node, [v("lines")]),
      "textContent",
      call(
        call(prop(found, "shown"), "map", [
          v(fn(line : V) -> V {
            return combine(
              combine(prop(line, "number"), v(": ")),
              call(prop(line, "text"), "replace", [
                make(global_value("RegExp"), [v("\\r?\\n$"), v("")]),
                v(""),
              ]),
            )
          }),
        ]),
        "join",
        [v("\n")],
      ),
    )
    |> ignore
    undef()
  })
  let render : V = v(fn() -> V {
    let sources : V = call(prop(session, "sources"), "map", [
      v(fn(file : V) -> V {
        return sequence([
          invoke(prop(prop(api_bindings, "dependency_3"), "sourceKey"), [file]),
          combine(
            prop(file, "name"),
            if truthy(prop(file, "provenance")) {
              combine(
                combine(
                  combine(
                    v(" · retained @"),
                    prop(prop(file, "provenance"), "version"),
                  ),
                  v(" · run "),
                ),
                prop(prop(file, "provenance"), "run_id"),
              )
            } else {
              v(" · local")
            },
          ),
        ])
      }),
    ])
    for side in entries(sequence([v("before"), v("after")])) {
      invoke(select_options, [
        invoke(node, [combine(v("compare-"), side)]),
        sources,
        prop(invoke(node, [combine(v("compare-"), side)]), "value"),
      ])
      |> ignore
    }
    if truthy(
        then_value(comparison, () => {
          v(
            !truthy(
              invoke(
                prop(prop(api_bindings, "dependency_1"), "comparisonCurrent"),
                spread([
                  sequence([comparison]),
                  v(
                    call(global_value("Array"), "from", [
                      invoke(compared_sources, []),
                    ]),
                  ),
                ]).cast(),
              ),
            ),
          )
        }),
      ) {
      invoke(clear_comparison, []) |> ignore
    }
    invoke(select_options, [
      invoke(node, [v("source")]),
      call(prop(session, "sources"), "map", [
        v(fn(file : V) -> V {
          return sequence([
            invoke(prop(prop(api_bindings, "dependency_3"), "sourceKey"), [file]),
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      prop(file, "name"),
                      if truthy(prop(file, "provenance")) {
                        combine(
                          v(" · retained @"),
                          prop(prop(file, "provenance"), "version"),
                        )
                      } else {
                        v(" · local")
                      },
                    ),
                    if truthy(prop(file, "restored_from_project")) {
                      v(" · reopened")
                    } else {
                      v("")
                    },
                  ),
                  v(" · "),
                ),
                prop(file, "bytes"),
              ),
              v(" bytes"),
            ),
          ])
        }),
      ]),
      prop(invoke(node, [v("source")]), "value"),
    ])
    |> ignore
    invoke(select_options, [
      invoke(node, [v("excerpt")]),
      call(prop(session, "excerpts"), "map", [
        v(fn(item : V, index : V) -> V {
          return sequence([
            invoke(global_value("String"), [index]),
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(combine(index, v(1)), v(". ")),
                        prop(item, "name"),
                      ),
                      if truthy(prop(item, "provenance")) {
                        combine(
                          v(" @"),
                          prop(prop(item, "provenance"), "version"),
                        )
                      } else {
                        v(" (local)")
                      },
                    ),
                    v(":"),
                  ),
                  prop(item, "start_line"),
                ),
                v("–"),
              ),
              prop(item, "end_line"),
            ),
          ])
        }),
      ]),
      prop(invoke(node, [v("excerpt")]), "value"),
    ])
    |> ignore
    put(
      invoke(node, [v("selection")]),
      "textContent",
      call(
        call(prop(session, "excerpts"), "map", [
          v(fn(item : V, index : V) -> V {
            return combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(
                              combine(
                                combine(combine(index, v(1)), v(". ")),
                                prop(item, "name"),
                              ),
                              if truthy(prop(item, "provenance")) {
                                combine(
                                  combine(
                                    combine(
                                      combine(
                                        combine(
                                          combine(
                                            combine(
                                              combine(
                                                combine(
                                                  v(" @"),
                                                  prop(
                                                    prop(item, "provenance"),
                                                    "version",
                                                  ),
                                                ),
                                                v(" · run "),
                                              ),
                                              prop(
                                                prop(item, "provenance"),
                                                "run_id",
                                              ),
                                            ),
                                            v(" · job "),
                                          ),
                                          prop(
                                            prop(item, "provenance"),
                                            "job_id",
                                          ),
                                        ),
                                        v(" · "),
                                      ),
                                      prop(
                                        prop(item, "provenance"),
                                        "original_run_status",
                                      ),
                                    ),
                                    v("\n"),
                                  ),
                                  prop(item, "source_sha256"),
                                )
                              } else {
                                v(" · local")
                              },
                            ),
                            v(" lines "),
                          ),
                          prop(item, "start_line"),
                        ),
                        v("–"),
                      ),
                      prop(item, "end_line"),
                    ),
                    v("\nRelevance: "),
                  ),
                  prop(item, "purpose"),
                ),
                v("\n"),
              ),
              prop(item, "content_utf8"),
            )
          }),
        ]),
        "join",
        [v("\n\n")],
      ),
    )
    |> ignore
    put(
      invoke(node, [v("budget-info")]),
      "textContent",
      combine(
        combine(
          combine(
            combine(prop(session, "bytes"), v(" / ")),
            prop(session, "budget"),
          ),
          v(" selected bytes"),
        ),
        if truthy(
            v(number(prop(session, "bytes")) > number(prop(session, "budget"))),
          ) {
          v(" · over budget; shorten or remove excerpts before previewing")
        } else {
          v("")
        },
      ),
    )
    |> ignore
    invoke(source_view, []) |> ignore
    undef()
  })
  let sync : V = v(fn() -> V {
    if truthy(v(!same(scope, invoke(ownership, [])))) {
      invoke(invalidate, []) |> ignore
      invoke(clear_comparison, []) |> ignore
      optional_method(diff, "reset", []) |> ignore
      ({
        session = make(
          prop(prop(api_bindings, "dependency_0"), "SourceBrief"),
          [],
        )
        session
      })
      |> ignore
      ({
        detail = absent
        detail
      })
      |> ignore
      call(invoke(node, [v("retained")]), "replaceChildren", []) |> ignore
      put(
        invoke(node, [v("retained-info")]),
        "textContent",
        v("Reload linked outputs for this Work thread."),
      )
      |> ignore
      ({
        scope = invoke(ownership, [])
        scope
      })
      |> ignore
      for
        key in entries(
          sequence([v("files"), v("project-file"), v("query"), v("purpose")]),
        ) {
        put(invoke(node, [key]), "value", v("")) |> ignore
      }
      put(invoke(node, [v("start")]), "value", v("1")) |> ignore
      put(invoke(node, [v("end")]), "value", v("1")) |> ignore
      put(invoke(node, [v("budget")]), "value", v("8192")) |> ignore
      invoke(render, []) |> ignore
      invoke(status, [
        v(
          "Work thread, folder or gateway access changed. Import sources for this task again; the main draft was kept.",
        ),
      ])
      |> ignore
    }
    undef()
  })
  let guard_value : V = v(fn() -> V {
    invoke(sync, []) |> ignore
    invoke(need.val, [
      v(!same(prop(root, "isConnected"), v(false))),
      v("This Work thread was closed"),
    ])
    |> ignore
    let ctx : V = call(global_value("JSON"), "parse", [invoke(context_text, [])])
    invoke(need.val, [
      then_value(prop(ctx, "session_key"), () => {
        v(same(v(type_name(prop(ctx, "cwd"))), v("string")))
      }),
      v("Choose a Work thread first"),
    ])
    |> ignore
    invoke(need.val, [
      fallback(v(!truthy(prop(ctx, "cwd_override"))), () => {
        v(same(prop(ctx, "cwd_override"), prop(ctx, "cwd")))
      }),
      v("Save the work folder change first"),
    ])
    |> ignore
    return ctx
  })
  let action : V = v(fn(operation : V, arg_1 : V) -> V {
    let keep_refresh : V = default_value(arg_1, () => v(false))
    return v(fn() -> V {
      let finalized = wrap_exception(() => {
        let attempted = wrap_exception(() => {
          invoke(guard_value, []) |> ignore
          invoke(invalidate, [keep_refresh]) |> ignore
          invoke(operation, []) |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => value
          Err(thrown) => {
            let error_value = thrown
            invoke(status, [
              fallback(prop(error_value, "message"), () => {
                v("Preparation failed; draft kept")
              }),
            ])
            |> ignore
            fallthrough
          }
        }
      })
      invoke(render, []) |> ignore
      match finalized {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => return throw_value(thrown)
      }
      undef()
    })
  })
  let get_value : V = v(fn(url : V, signal : V) -> V {
    promise(() => {
      let response : V = wait(() => {
        invoke(
          fallback(prop(options, "fetch"), () => {
            prop(global_value("globalThis"), "fetch")
          }),
          [
            url,
            obj([
              ("cache", v("no-store")),
              ("redirect", v("error")),
              ("signal", signal),
            ]),
          ],
        )
      })
      let value : V = wait(() => call(response, "json", []))
      @host.checked(() => {
        invoke(need.val, [
          prop(response, "ok"),
          fallback(opt(prop(value, "error"), "message"), () => {
            v("Could not read retained output; check gateway access")
          }),
        ])
      })
      |> ignore
      return value
    })
  })
  let reader : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "retainedReader"),
    [get_value],
  )
  let mut base : V = undef()
  base = v(fn() -> V {
    return fallback(optional_method(invoke(transport, []), "base", []), () => {
      v("")
    })
  })
  let selected_sources : V = v(fn() -> V {
    return call(prop(session, "sources"), "filter", [
      v(fn(source : V) -> V {
        return call(prop(session, "excerpts"), "some", [
          v(fn(item : V) -> V {
            return v(
              same(
                invoke(prop(prop(api_bindings, "dependency_3"), "sourceKey"), [
                  item,
                ]),
                invoke(prop(prop(api_bindings, "dependency_3"), "sourceKey"), [
                  source,
                ]),
              ),
            )
          }),
        ])
      }),
    ])
  })
  let perform : V = v(fn(operation : V, arg_1 : V) -> V {
    let keep_refresh : V = default_value(arg_1, () => v(false))
    return v(fn() -> V {
      promise(() => {
        let mut ticket : V = undef()
        let finalized = wrap_async(() => {
          let attempted = wrap_async(() => {
            let ctx : V = @host.checked(() => invoke(guard_value, []))
            if truthy(pending) {
              return undef()
            }
            let prepared : V = preview
            let prepared_project : V = project_preview
            @host.checked(() => invoke(invalidate, [keep_refresh])) |> ignore
            @host.checked(() => {
              pending = v(true)
              pending
            })
            |> ignore
            @host.checked(() => {
              ticket = generation
              ticket
            })
            |> ignore
            let owner : V = @host.checked(() => invoke(ownership, []))
            @host.checked(() => {
              controller = make(global_value("AbortController"), [])
              controller
            })
            |> ignore
            let signal : V = prop(controller, "signal")
            let valid : V = v(fn() -> V {
              return invoke(need.val, [
                then_value(
                  then_value(
                    then_value(v(same(ticket, generation)), () => {
                      v(same(owner, invoke(ownership, [])))
                    }),
                    () => v(!same(prop(root, "isConnected"), v(false))),
                  ),
                  () => v(!truthy(prop(signal, "aborted"))),
                ),
                v("Preparation changed or interrupted; draft kept"),
              ])
            })
            wait(() => {
              invoke(operation, [ctx, valid, signal, prepared, prepared_project])
            })
            |> ignore
            @host.checked(() => invoke(valid, [])) |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => value
            Err(thrown) => {
              let error_value = thrown
              if truthy(
                  then_value(
                    fallback(v(same(ticket, undef())), () => {
                      v(same(ticket, generation))
                    }),
                    () => v(!same(prop(root, "isConnected"), v(false))),
                  ),
                ) {
                @host.checked(() => {
                  invoke(status, [
                    fallback(prop(error_value, "message"), () => {
                      v("Preparation failed; draft kept")
                    }),
                  ])
                })
                |> ignore
              }
              fallthrough
            }
          }
        })
        if truthy(v(same(ticket, generation))) {
          @host.checked(() => {
            pending = v(false)
            pending
          })
          |> ignore
          @host.checked(() => {
            controller = absent
            controller
          })
          |> ignore
        }
        match finalized {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => return @host.reject(thrown)
        }
        undef()
      })
    })
  })
  ({
    refresh = invoke(
      prop(prop(api_bindings, "dependency_5"), "bindSourceRefresh"),
      [
        document,
        obj([
          ("listen", listen),
          ("status", status),
          ("invalidate", invalidate),
          (
            "action",
            v(fn(operation : V) -> V {
              return invoke(action, [operation, v(true)])
            }),
          ),
          (
            "perform",
            v(fn(operation : V) -> V {
              return invoke(perform, [operation, v(true)])
            }),
          ),
          (
            "selectedSource",
            v(fn() -> V { return prop(invoke(node, [v("source")]), "value") }),
          ),
          ("getSession", v(fn() -> V { return session })),
          (
            "replaceSession",
            v(fn(next : V) -> V {
              ({
                session = next
                session
              })
              |> ignore
              invoke(clear_comparison, []) |> ignore
              put(invoke(node, [v("excerpt")]), "value", v("")) |> ignore
              put(invoke(node, [v("query")]), "value", v("")) |> ignore
              put(invoke(node, [v("purpose")]), "value", v("")) |> ignore
              put(invoke(node, [v("start")]), "value", v("1")) |> ignore
              put(invoke(node, [v("end")]), "value", v("1")) |> ignore
              invoke(render, []) |> ignore
              undef()
            }),
          ),
        ]),
      ],
    )
    refresh
  })
  |> ignore
  for side in entries(sequence([v("before"), v("after")])) {
    invoke(listen, [
      invoke(node, [combine(v("compare-"), side)]),
      v("change"),
      invoke(action, [
        v(fn() -> V {
          invoke(clear_comparison, []) |> ignore
          invoke(status, [
            v(
              "Snapshot choice changed; compare again before selecting a passage.",
            ),
          ])
          |> ignore
          undef()
        }),
      ]),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(node, [v("compare")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, valid : V, signal : V) -> V {
        promise(() => {
          @host.checked(() => invoke(clear_comparison, [])) |> ignore
          let group_15670 : V = @host.checked(() => invoke(compared_sources, []))
          let before : V = opt(group_15670, "0")
          let after : V = opt(group_15670, "1")
          @host.checked(() => {
            invoke(need.val, [
              then_value(before, () => after),
              v("Import two sources and choose a before and after snapshot"),
            ])
          })
          |> ignore
          wait(() => {
            call(reader, "verify", [
              sequence([before, after]),
              ctx,
              invoke(base, []),
              signal,
              valid,
            ])
          })
          |> ignore
          @host.checked(() => invoke(valid, [])) |> ignore
          let result_value : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "compareSources"), [
              before, after,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              invoke(
                prop(prop(api_bindings, "dependency_1"), "comparisonCurrent"),
                spread([
                  sequence([result_value]),
                  v(
                    call(global_value("Array"), "from", [
                      invoke(compared_sources, []),
                    ]),
                  ),
                ]).cast(),
              ),
              v("Snapshot selection changed; compare again"),
            ])
          })
          |> ignore
          @host.checked(() => {
            comparison = result_value
            comparison
          })
          |> ignore
          @host.checked(() => {
            invoke(select_options, [
              invoke(node, [v("change")]),
              call(prop(result_value, "changes"), "map", [
                v(fn(change : V, index : V) -> V {
                  return sequence([
                    invoke(global_value("String"), [index]),
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(
                              combine(combine(index, v(1)), v(". ")),
                              prop(change, "kind"),
                            ),
                            v(" · before "),
                          ),
                          if truthy(prop(change, "before")) {
                            combine(
                              combine(
                                prop(prop(change, "before"), "start_line"),
                                v("–"),
                              ),
                              prop(prop(change, "before"), "end_line"),
                            )
                          } else {
                            v("none")
                          },
                        ),
                        v(" → after "),
                      ),
                      if truthy(prop(change, "after")) {
                        combine(
                          combine(
                            prop(prop(change, "after"), "start_line"),
                            v("–"),
                          ),
                          prop(prop(change, "after"), "end_line"),
                        )
                      } else {
                        v("none")
                      },
                    ),
                  ])
                }),
              ]),
              if truthy(prop(prop(result_value, "changes"), "length")) {
                v("0")
              } else {
                v("")
              },
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("compare-info")]),
              "textContent",
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(
                              combine(
                                combine(
                                  combine(
                                    combine(
                                      combine(
                                        prop(
                                          prop(result_value, "changes"),
                                          "length",
                                        ),
                                        v(" changed passages · "),
                                      ),
                                      prop(result_value, "before_lines"),
                                    ),
                                    v(" → "),
                                  ),
                                  prop(result_value, "after_lines"),
                                ),
                                v(" lines.\nBefore: "),
                              ),
                              prop(before, "name"),
                            ),
                            v("\n"),
                          ),
                          prop(before, "sha256"),
                        ),
                        v("\nAfter: "),
                      ),
                      prop(after, "name"),
                    ),
                    v("\n"),
                  ),
                  prop(after, "sha256"),
                ),
                v(
                  "\nRetained checks describe this read only; local snapshots have unverified disk freshness.",
                ),
              ),
            )
          })
          |> ignore
          @host.checked(() => invoke(change_view, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              if truthy(prop(prop(result_value, "changes"), "length")) {
                v(
                  "Inspect a change, then send one side to the excerpt editor. Add your relevance note and use Add excerpt; the task draft is unchanged.",
                )
              } else {
                v(
                  "These snapshots have identical text bytes. No changed range to select; the task draft is unchanged.",
                )
              },
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("change")]),
    v("change"),
    invoke(action, [v(fn() -> V { return invoke(change_view, []) })]),
  ])
  |> ignore
  for side in entries(sequence([v("before"), v("after")])) {
    invoke(listen, [
      invoke(node, [combine(v("choose-"), side)]),
      v("click"),
      invoke(perform, [
        v(fn(ctx : V, valid : V, signal : V) -> V {
          promise(() => {
            let compared : V = comparison
            let group_17270 : V = @host.checked(() => {
              invoke(compared_sources, [])
            })
            let before : V = opt(group_17270, "0")
            let after : V = opt(group_17270, "1")
            let index : V = @host.checked(() => {
              prop(invoke(node, [v("change")]), "value")
            })
            @host.checked(() => {
              invoke(need.val, [
                then_value(compared, () => v(!same(index, v("")))),
                v(
                  "Compare current snapshots and choose a changed passage first",
                ),
              ])
            })
            |> ignore
            wait(() => {
              call(reader, "verify", [
                sequence([before, after]),
                ctx,
                invoke(base, []),
                signal,
                valid,
              ])
            })
            |> ignore
            @host.checked(() => invoke(valid, [])) |> ignore
            let selected : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "changeRange"), [
                compared,
                before,
                after,
                invoke(global_value("Number"), [index]),
                side,
              ])
            })
            @host.checked(() => invoke(valid, [])) |> ignore
            @host.checked(() => {
              invoke(need.val, [
                then_value(
                  then_value(v(same(comparison, compared)), () => {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_1"),
                        "comparisonCurrent",
                      ),
                      spread([
                        sequence([compared]),
                        v(
                          call(global_value("Array"), "from", [
                            invoke(compared_sources, []),
                          ]),
                        ),
                      ]).cast(),
                    )
                  }),
                  () => {
                    v(same(index, prop(invoke(node, [v("change")]), "value")))
                  },
                ),
                v("Comparison changed; select again"),
              ])
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(node, [v("source")]),
                "value",
                prop(selected, "source_key"),
              )
            })
            |> ignore
            @host.checked(() => put(invoke(node, [v("query")]), "value", v("")))
            |> ignore
            @host.checked(() => {
              put(
                invoke(node, [v("start")]),
                "value",
                invoke(global_value("String"), [prop(selected, "start_line")]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(node, [v("end")]),
                "value",
                invoke(global_value("String"), [prop(selected, "end_line")]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(invoke(node, [v("purpose")]), "value", v(""))
            })
            |> ignore
            @host.checked(() => invoke(source_view, [])) |> ignore
            @host.checked(() => {
              invoke(status, [
                combine(
                  combine(v("Exact "), side),
                  v(
                    " changed lines are in the excerpt editor. Add your own relevance note, then Add excerpt. Nothing was added to the task or selected excerpts yet.",
                  ),
                ),
              ])
            })
            |> ignore
            undef()
          })
        }),
      ]),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(node, [v("load-retained")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, valid : V, signal : V) -> V {
        promise(() => {
          @host.checked(() => {
            detail = absent
            detail
          })
          |> ignore
          @host.checked(() => {
            call(invoke(node, [v("retained")]), "replaceChildren", [])
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("retained-info")]),
              "textContent",
              v("Reading linked run…"),
            )
          })
          |> ignore
          let fresh : V = wait(() => {
            call(reader, "run", [ctx, invoke(base, []), signal])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            detail = fresh
            detail
          })
          |> ignore
          let outputs : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "textArtifacts"), [
              detail,
            ])
          })
          @host.checked(() => {
            invoke(select_options, [
              invoke(node, [v("retained")]),
              call(outputs, "map", [
                v(fn(item : V) -> V {
                  return sequence([
                    prop(item, "id"),
                    combine(
                      combine(prop(item, "id"), v(" · revision ")),
                      prop(item, "version"),
                    ),
                  ])
                }),
              ]),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("retained-info")]),
              "textContent",
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(v("Run "), prop(prop(detail, "run"), "id")),
                            v(" · job "),
                          ),
                          prop(prop(detail, "run"), "job_id"),
                        ),
                        v(" · "),
                      ),
                      prop(prop(detail, "run"), "status"),
                    ),
                    v(" · "),
                  ),
                  prop(outputs, "length"),
                ),
                v(
                  " retained text outputs. Inspect one, then select exact passages.",
                ),
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              if truthy(prop(outputs, "length")) {
                v(
                  "Choose a retained output to inspect. Existing source selections were kept.",
                )
              } else {
                v(
                  "No retained textual outputs in this run. Local source selection is still available.",
                )
              },
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("retained")]),
    v("change"),
    invoke(action, [
      v(fn() -> V {
        return invoke(status, [
          v("Inspect this exact revision before selecting its passages."),
        ])
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("inspect-retained")]),
    v("click"),
    invoke(perform, [
      v(fn(__value : V, valid : V, signal : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              then_value(detail, () => {
                prop(invoke(node, [v("retained")]), "value")
              }),
              v("Load linked outputs and choose one first"),
            ])
          })
          |> ignore
          let source : V = wait(() => {
            call(reader, "source", [
              invoke(base, []),
              detail,
              prop(invoke(node, [v("retained")]), "value"),
              signal,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          let removed : V = @host.checked(() => {
            call(session, "import", [sequence([source])])
          })
          @host.checked(() => invoke(render, [])) |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("source")]),
              "value",
              invoke(prop(prop(api_bindings, "dependency_3"), "sourceKey"), [
                source,
              ]),
            )
          })
          |> ignore
          @host.checked(() => put(invoke(node, [v("query")]), "value", v("")))
          |> ignore
          @host.checked(() => invoke(source_view, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              combine(
                combine(v("Exact retained source loaded. "), removed),
                v(
                  " excerpts removed because their source changed. Inspect numbered lines and choose passages; no task was sent.",
                ),
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("files")]),
    v("change"),
    v(fn() -> V {
      promise(() => {
        let files : V = @host.checked(() => {
          call(global_value("Array"), "from", [
            fallback(prop(invoke(node, [v("files")]), "files"), () => {
              sequence([])
            }),
          ])
        })
        @host.checked(() => invoke(invalidate, [])) |> ignore
        if truthy(v(!truthy(prop(files, "length")))) {
          return undef()
        }
        ({
          let pending_item = invoke(
            invoke(perform, [
              v(fn(__value : V, valid : V) -> V {
                promise(() => {
                  let sources : V = wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "readLocalFiles"),
                      [files],
                    )
                  })
                  @host.checked(() => invoke(valid, [])) |> ignore
                  let invalidated : V = @host.checked(() => {
                    call(session, "import", [sources])
                  })
                  @host.checked(() => {
                    put(invoke(node, [v("files")]), "value", v(""))
                  })
                  |> ignore
                  @host.checked(() => invoke(render, [])) |> ignore
                  @host.checked(() => {
                    put(
                      invoke(node, [v("source")]),
                      "value",
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "sourceKey"),
                        [lookup(sources, v(0))],
                      ),
                    )
                  })
                  |> ignore
                  @host.checked(() => invoke(source_view, [])) |> ignore
                  @host.checked(() => {
                    invoke(status, [
                      combine(
                        combine(
                          combine(
                            combine(v("Imported "), prop(sources, "length")),
                            v(" local snapshots. "),
                          ),
                          invalidated,
                        ),
                        v(
                          " excerpts removed because their source changed. Inspect lines and select only what the task needs.",
                        ),
                      ),
                    ])
                  })
                  |> ignore
                  undef()
                })
              }),
            ]),
            [],
          )
          wait(() => pending_item)
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  for
    key in entries(
      sequence([v("start"), v("end"), v("purpose"), v("budget"), v("query")]),
    ) {
    invoke(listen, [
      invoke(node, [key]),
      v("input"),
      v(fn() -> V {
        invoke(sync, []) |> ignore
        invoke(invalidate, []) |> ignore
        if truthy(v(same(key, v("query")))) {
          invoke(source_view, []) |> ignore
        }
        undef()
      }),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(composer, []),
    v("input"),
    v(fn() -> V {
      invoke(sync, []) |> ignore
      invoke(invalidate, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("source")]),
    v("change"),
    invoke(action, [
      v(fn() -> V {
        put(invoke(node, [v("query")]), "value", v("")) |> ignore
        put(invoke(node, [v("start")]), "value", v("1")) |> ignore
        put(invoke(node, [v("end")]), "value", v("1")) |> ignore
        put(invoke(node, [v("purpose")]), "value", v("")) |> ignore
        invoke(status, [v("Inspect this source and choose a line range.")])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  let picked : V = v(fn() -> V {
    invoke(need.val, [
      v(!same(prop(invoke(node, [v("excerpt")]), "value"), v(""))),
      v("Select an excerpt"),
    ])
    |> ignore
    return invoke(global_value("Number"), [
      prop(invoke(node, [v("excerpt")]), "value"),
    ])
  })
  let budget : V = v(fn() -> V {
    return call(session, "setBudget", [
      invoke(global_value("Number"), [
        prop(invoke(node, [v("budget")]), "value"),
      ]),
    ])
  })
  ({
    diff = invoke(prop(prop(api_bindings, "dependency_6"), "bindSavedDiff"), [
      document,
      obj([
        ("listen", listen),
        ("status", status),
        ("action", action),
        ("perform", perform),
        (
          "stage",
          v(fn(source : V, end : V, purpose : V) -> V {
            let next : V = make(
              prop(prop(api_bindings, "dependency_0"), "SourceBrief"),
              [],
            )
            put(
              next,
              "sources",
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(session, "sources"),
                    ]),
                  ),
                ]).cast(),
              ),
            )
            |> ignore
            put(
              next,
              "excerpts",
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(session, "excerpts"),
                    ]),
                  ),
                ]).cast(),
              ),
            )
            |> ignore
            call(next, "setBudget", [
              invoke(global_value("Number"), [
                prop(invoke(node, [v("budget")]), "value"),
              ]),
            ])
            |> ignore
            call(next, "import", [sequence([source])]) |> ignore
            put(
              next,
              "excerpts",
              call(prop(next, "excerpts"), "filter", [
                v(fn(item : V) -> V {
                  return v(
                    !same(
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "sourceKey"),
                        [item],
                      ),
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "sourceKey"),
                        [source],
                      ),
                    ),
                  )
                }),
              ]),
            )
            |> ignore
            call(next, "put", [
              invoke(prop(prop(api_bindings, "dependency_3"), "sourceKey"), [
                source,
              ]),
              v(1),
              end,
              purpose,
            ])
            |> ignore
            ({
              session = next
              session
            })
            |> ignore
            invoke(render, []) |> ignore
            put(
              invoke(node, [v("source")]),
              "value",
              invoke(prop(prop(api_bindings, "dependency_3"), "sourceKey"), [
                source,
              ]),
            )
            |> ignore
            invoke(source_view, []) |> ignore
            undef()
          }),
        ),
      ]),
    ])
    diff
  })
  |> ignore
  invoke(listen, [
    invoke(node, [v("project-preview-save")]),
    v("click"),
    invoke(perform, [
      v(fn(__value : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => invoke(budget, [])) |> ignore
          let raw_value : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "exportSourceProject"),
              [session],
            )
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            project_preview = obj([("mode", v("save")), ("raw", raw_value)])
            project_preview
          })
          |> ignore
          @host.checked(() => {
            put(invoke(node, [v("project-text")]), "textContent", raw_value)
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("project-info")]),
              "textContent",
              invoke(
                prop(
                  prop(api_bindings, "dependency_4"),
                  "describeSourceProject",
                ),
                [session],
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            put(invoke(node, [v("project-download")]), "disabled", v(false))
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Source project ready to save. Inspect its complete JSON: it contains full imported sources, not only selected excerpts. The task draft is unchanged.",
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("project-download")]),
    v("click"),
    invoke(perform, [
      v(fn(
        __value : V,
        valid : V,
        _signal : V,
        _prepared : V,
        prepared_project : V,
      ) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              v(same(opt(prepared_project, "mode"), v("save"))),
              v("Preview the current source project before downloading"),
            ])
          })
          |> ignore
          let raw_value : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "exportSourceProject"),
              [session],
            )
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(same(raw_value, prop(prepared_project, "raw"))),
              v("Source working set changed; preview its project again"),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(
              fallback(prop(options, "downloadProject"), () => {
                v(fn(value : V) -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_4"),
                      "downloadSourceProject",
                    ),
                    [value, document],
                  )
                })
              }),
              [raw_value],
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Local source-project download requested. Check browser downloads before leaving. It contains full source snapshots; the task draft was not saved or changed.",
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("project-file")]),
    v("change"),
    v(fn() -> V {
      promise(() => {
        let files : V = @host.checked(() => {
          call(global_value("Array"), "from", [
            fallback(prop(invoke(node, [v("project-file")]), "files"), () => {
              sequence([])
            }),
          ])
        })
        @host.checked(() => invoke(invalidate, [])) |> ignore
        if truthy(v(!truthy(prop(files, "length")))) {
          return undef()
        }
        ({
          let pending_item = invoke(
            invoke(perform, [
              v(fn(__value : V, valid : V) -> V {
                promise(() => {
                  @host.checked(() => {
                    invoke(need.val, [
                      v(same(prop(files, "length"), v(1))),
                      v("Choose exactly one saved source project"),
                    ])
                  })
                  |> ignore
                  let opened : V = wait(() => {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_4"),
                        "readSourceProjectFile",
                      ),
                      [lookup(files, v(0))],
                    )
                  })
                  @host.checked(() => invoke(valid, [])) |> ignore
                  @host.checked(() => {
                    project_preview = merge([
                      obj([("mode", v("open"))]),
                      opened,
                      obj([]),
                    ])
                    project_preview
                  })
                  |> ignore
                  @host.checked(() => {
                    put(invoke(node, [v("project-file")]), "value", v(""))
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      invoke(node, [v("project-text")]),
                      "textContent",
                      prop(opened, "raw"),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      invoke(node, [v("project-info")]),
                      "textContent",
                      combine(
                        combine(
                          combine(
                            combine(
                              combine(
                                invoke(
                                  prop(
                                    prop(api_bindings, "dependency_4"),
                                    "describeSourceProject",
                                  ),
                                  [prop(opened, "session")],
                                ),
                                v(" Replacing will discard the current "),
                              ),
                              prop(prop(session, "sources"), "length"),
                            ),
                            v(" unsent sources and "),
                          ),
                          prop(prop(session, "excerpts"), "length"),
                        ),
                        v(" excerpts. Save them first if needed."),
                      ),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      invoke(node, [v("project-restore")]),
                      "disabled",
                      v(false),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    invoke(status, [
                      v(
                        "Saved project inspected; current working set and task draft are unchanged. Review its snapshots, then explicitly replace the unsent working set if wanted.",
                      ),
                    ])
                  })
                  |> ignore
                  undef()
                })
              }),
            ]),
            [],
          )
          wait(() => pending_item)
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("project-restore")]),
    v("click"),
    invoke(perform, [
      v(fn(
        ctx : V,
        valid : V,
        _signal : V,
        _prepared : V,
        prepared_project : V,
      ) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              v(same(opt(prepared_project, "mode"), v("open"))),
              v(
                "Open and inspect a saved source project before replacing the working set",
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_4"),
                "checkSourceProjectContext",
              ),
              [prop(prepared_project, "session"), ctx],
            )
          })
          |> ignore
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            session = prop(prepared_project, "session")
            session
          })
          |> ignore
          @host.checked(() => invoke(clear_comparison, [])) |> ignore
          @host.checked(() => {
            detail = absent
            detail
          })
          |> ignore
          @host.checked(() => {
            call(invoke(node, [v("retained")]), "replaceChildren", [])
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("retained-info")]),
              "textContent",
              v(
                "Saved retained provenance is unverified until gateway rereads. Load linked outputs to inspect current revisions.",
              ),
            )
          })
          |> ignore
          @host.checked(() => put(invoke(node, [v("query")]), "value", v("")))
          |> ignore
          @host.checked(() => put(invoke(node, [v("purpose")]), "value", v("")))
          |> ignore
          @host.checked(() => put(invoke(node, [v("start")]), "value", v("1")))
          |> ignore
          @host.checked(() => put(invoke(node, [v("end")]), "value", v("1")))
          |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("budget")]),
              "value",
              invoke(global_value("String"), [prop(session, "budget")]),
            )
          })
          |> ignore
          @host.checked(() => put(invoke(node, [v("excerpt")]), "value", v("")))
          |> ignore
          @host.checked(() => invoke(render, [])) |> ignore
          @host.checked(() => {
            put(
              invoke(node, [v("source")]),
              "value",
              invoke(prop(prop(api_bindings, "dependency_3"), "sourceKey"), [
                lookup(prop(session, "sources"), v(0)),
              ]),
            )
          })
          |> ignore
          @host.checked(() => invoke(source_view, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Saved source preparation reopened. Edit its ranges, relevance notes and order, then preview the source brief for this task. Snapshots have unverified freshness; retained sources still require gateway rereads. The task draft is unchanged.",
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  let mut put_value : V = undef()
  put_value = v(fn(index : V) -> V {
    invoke(budget, []) |> ignore
    call(session, "put", [
      prop(invoke(node, [v("source")]), "value"),
      invoke(global_value("Number"), [prop(invoke(node, [v("start")]), "value")]),
      invoke(global_value("Number"), [prop(invoke(node, [v("end")]), "value")]),
      prop(invoke(node, [v("purpose")]), "value"),
      index,
    ])
    |> ignore
    invoke(status, [
      v(
        "Excerpt selection updated. Preview before adding it to the task draft.",
      ),
    ])
    |> ignore
    undef()
  })
  invoke(listen, [
    invoke(node, [v("add")]),
    v("click"),
    invoke(action, [v(fn() -> V { return invoke(put_value, [v(-1.0)]) })]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("update")]),
    v("click"),
    invoke(action, [
      v(fn() -> V { return invoke(put_value, [invoke(picked, [])]) }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("excerpt")]),
    v("change"),
    invoke(action, [
      v(fn() -> V {
        let item : V = lookup(prop(session, "excerpts"), invoke(picked, []))
        invoke(need.val, [item, v("Select an excerpt")]) |> ignore
        put(
          invoke(node, [v("source")]),
          "value",
          invoke(prop(prop(api_bindings, "dependency_3"), "sourceKey"), [item]),
        )
        |> ignore
        put(
          invoke(node, [v("start")]),
          "value",
          invoke(global_value("String"), [prop(item, "start_line")]),
        )
        |> ignore
        put(
          invoke(node, [v("end")]),
          "value",
          invoke(global_value("String"), [prop(item, "end_line")]),
        )
        |> ignore
        put(invoke(node, [v("purpose")]), "value", prop(item, "purpose"))
        |> ignore
        put(invoke(node, [v("query")]), "value", v("")) |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("remove-source")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        invoke(need.val, [
          prop(invoke(node, [v("source")]), "value"),
          v("Select a source"),
        ])
        |> ignore
        call(session, "removeSource", [
          prop(invoke(node, [v("source")]), "value"),
        ])
        |> ignore
        invoke(status, [
          v(
            "Source and its excerpts removed from this unsent working set. Any already-applied task draft is unchanged.",
          ),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("remove")]),
    v("click"),
    invoke(action, [
      v(fn() -> V {
        call(session, "remove", [invoke(picked, [])]) |> ignore
        put(invoke(node, [v("excerpt")]), "value", v("")) |> ignore
        invoke(status, [
          v(
            "Excerpt removed from the unsent working set; preview and apply to update the task draft.",
          ),
        ])
        |> ignore
        undef()
      }),
    ]),
  ])
  |> ignore
  for
    element_25850 in entries(
      sequence([sequence([v("up"), v(-1.0)]), sequence([v("down"), v(1)])]),
    ) {
    let group_25850 : V = element_25850
    let key : V = opt(group_25850, "0")
    let offset : V = opt(group_25850, "1")
    invoke(listen, [
      invoke(node, [key]),
      v("click"),
      invoke(action, [
        v(fn() -> V {
          put(
            invoke(node, [v("excerpt")]),
            "value",
            invoke(global_value("String"), [
              call(session, "move", [invoke(picked, []), offset]),
            ]),
          )
          |> ignore
          undef()
        }),
      ]),
    ])
    |> ignore
  }
  invoke(listen, [
    invoke(node, [v("preview")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, valid : V, signal : V) -> V {
        promise(() => {
          @host.checked(() => invoke(budget, [])) |> ignore
          let draft : V = @host.checked(() => {
            prop(invoke(composer, []), "value")
          })
          wait(() => {
            call(reader, "verify", [
              invoke(selected_sources, []),
              ctx,
              invoke(base, []),
              signal,
              valid,
            ])
          })
          |> ignore
          @host.checked(() => invoke(valid, [])) |> ignore
          let packet : V = wait(() => call(session, "packet", [ctx]))
          @host.checked(() => invoke(valid, [])) |> ignore
          let next : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "composeBrief"), [
              draft, packet,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(same(prop(invoke(composer, []), "value"), draft)),
              v("Main draft changed; preview again"),
            ])
          })
          |> ignore
          @host.checked(() => {
            preview = obj([
              ("draft", draft),
              ("next", next),
              ("scope", invoke(ownership, [])),
            ])
            preview
          })
          |> ignore
          @host.checked(() => {
            put(invoke(node, [v("preview-text")]), "textContent", next)
          })
          |> ignore
          @host.checked(() => {
            put(invoke(node, [v("apply")]), "disabled", v(false))
          })
          |> ignore
          @host.checked(() => invoke(render, [])) |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Preview ready. Check every included excerpt and relevance note. Apply only adds this exact preview to the draft; it does not send or run it.",
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("apply")]),
    v("click"),
    invoke(perform, [
      v(fn(ctx : V, valid : V, signal : V, prepared : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              then_value(
                then_value(prepared, () => {
                  v(same(prop(prepared, "scope"), invoke(ownership, [])))
                }),
                () => {
                  v(
                    same(
                      prop(invoke(composer, []), "value"),
                      prop(prepared, "draft"),
                    ),
                  )
                },
              ),
              v("Preview the current sources and task draft first"),
            ])
          })
          |> ignore
          wait(() => {
            call(reader, "verify", [
              invoke(selected_sources, []),
              ctx,
              invoke(base, []),
              signal,
              valid,
            ])
          })
          |> ignore
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(
                same(
                  prop(invoke(composer, []), "value"),
                  prop(prepared, "draft"),
                ),
              ),
              v("Main draft changed; preview again"),
            ])
          })
          |> ignore
          let rechecked : V = @host.checked(() => {
            call(invoke(selected_sources, []), "some", [
              v(fn(source : V) -> V { return prop(source, "provenance") }),
            ])
          })
          @host.checked(() => {
            put(invoke(composer, []), "value", prop(prepared, "next"))
          })
          |> ignore
          @host.checked(() => {
            pending = v(false)
            pending
          })
          |> ignore
          @host.checked(() => {
            call(invoke(composer, []), "dispatchEvent", [
              fallback(optional_method(options, "inputEvent", []), () => {
                make(global_value("Event"), [
                  v("input"),
                  obj([("bubbles", v(true))]),
                ])
              }),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              combine(
                combine(
                  v("Previewed sources placed in the task draft. "),
                  if truthy(rechecked) {
                    v("Exact retained revisions rechecked. ")
                  } else {
                    v("")
                  },
                ),
                v(
                  "Use Plan and Preview, then Promote and Confirm only the work you approve.",
                ),
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("detach")]),
    v("click"),
    invoke(perform, [
      v(fn(__value : V, valid : V) -> V {
        promise(() => {
          let draft : V = @host.checked(() => {
            prop(invoke(composer, []), "value")
          })
          let next : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "removeBrief"), [
              draft,
            ])
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          @host.checked(() => {
            invoke(need.val, [
              v(same(prop(invoke(composer, []), "value"), draft)),
              v("Main draft changed; remove again when ready"),
            ])
          })
          |> ignore
          @host.checked(() => put(invoke(composer, []), "value", next))
          |> ignore
          @host.checked(() => {
            pending = v(false)
            pending
          })
          |> ignore
          @host.checked(() => {
            call(invoke(composer, []), "dispatchEvent", [
              fallback(optional_method(options, "inputEvent", []), () => {
                make(global_value("Event"), [
                  v("input"),
                  obj([("bubbles", v(true))]),
                ])
              }),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(status, [
              v(
                "Source block removed from this draft. Other task text and unsent source selections were kept.",
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ]),
  ])
  |> ignore
  invoke(listen, [
    invoke(node, [v("cancel")]),
    v("click"),
    v(fn() -> V {
      invoke(invalidate, []) |> ignore
      invoke(clear_comparison, []) |> ignore
      invoke(status, [
        v(
          "Pending preparation interrupted; sources and the main task draft were kept.",
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    root,
    v("toggle"),
    v(fn() -> V {
      if truthy(v(!truthy(prop(root, "open")))) {
        invoke(invalidate, []) |> ignore
        invoke(clear_comparison, []) |> ignore
        invoke(status, [
          v(
            "Source panel closed; pending preparation interrupted. Sources and the main draft were kept.",
          ),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(render, []) |> ignore
  return accessor(
    obj([
      ("sync", sync),
      (
        "dispose",
        v(fn() -> V {
          invoke(invalidate, []) |> ignore
          call(events, "abort", []) |> ignore
          call(global_value("Reflect"), "deleteProperty", [
            prop(root, "dataset"),
            v("bound"),
          ])
          |> ignore
          undef()
        }),
      ),
    ]),
    "session",
    v(fn() -> V { return session }),
  )
}

///|
fn install_source_brief(document : V) -> V {
  let mut anchor : V = absent
  let mut root : V = absent
  let mut binding : V = absent
  let mut sync : V = undef()
  sync = v(fn() -> V {
    let next : V = call(document, "getElementById", [v("claw-procedure-panel")])
    if truthy(
        fallback(v(!same(next, anchor)), () => {
          then_value(root, () => v(same(prop(root, "isConnected"), v(false))))
        }),
      ) {
      optional_method(binding, "dispose", []) |> ignore
      optional_method(root, "remove", []) |> ignore
      ({
        anchor = next
        anchor
      })
      |> ignore
      ({
        root = if truthy(next) {
          mount_source_brief(document, next)
        } else {
          absent
        }
        root
      })
      |> ignore
      ({
        binding = if truthy(root) {
          bind_source_brief(document, undef())
        } else {
          absent
        }
        binding
      })
      |> ignore
    }
    optional_method(binding, "sync", []) |> ignore
    undef()
  })
  invoke(sync, []) |> ignore
  let observer : V = make(global_value("MutationObserver"), [sync])
  call(observer, "observe", [
    prop(document, "body"),
    obj([
      ("childList", v(true)),
      ("subtree", v(true)),
      ("characterData", v(true)),
    ]),
  ])
  |> ignore
  return v(fn() -> V {
    call(observer, "disconnect", []) |> ignore
    optional_method(binding, "dispose", []) |> ignore
    optional_method(root, "remove", []) |> ignore
    undef()
  })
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
  obj([
    ("mountSourceBrief", v(mount_source_brief)),
    ("bindSourceBrief", v(bind_source_brief)),
    ("installSourceBrief", v(install_source_brief)),
  ])
}
