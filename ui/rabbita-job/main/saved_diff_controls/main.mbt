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
  fallback,
  then_value,
  optional_method,
  optional_lookup,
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
fn mount_saved_diff(document : V, root : V) -> V {
  let add : V = v(fn(tag : V, key : V, text : V) -> V {
    let n : V = call(document, "createElement", [tag])
    put(n, "id", combine(v("claw-diff-"), key)) |> ignore
    put(n, "textContent", text) |> ignore
    call(root, "appendChild", [n]) |> ignore
    return n
  })
  let field : V = v(fn(tag : V, key : V, title : V) -> V {
    put(
      invoke(add, [v("label"), combine(key, v("-label")), title]),
      "htmlFor",
      combine(v("claw-diff-"), key),
    )
    |> ignore
    return invoke(add, [tag, key, v("")])
  })
  let button : V = v(fn(key : V, text : V) -> V {
    let n : V = invoke(add, [v("button"), key, text])
    put(n, "type", v("button")) |> ignore
    return n
  })
  invoke(add, [v("h4"), v("title"), v("Plan from a saved Git diff")]) |> ignore
  invoke(add, [
    v("p"),
    v("help"),
    v(
      "Open a UTF-8 .patch or .diff (up to 256 KiB), inspect files and exact hunks, and keep only relevant changes. This reads a frozen file; it never applies patches. Binary and metadata-only changes are listed but cannot be selected.",
    ),
  ])
  |> ignore
  let input : V = invoke(field, [
    v("input"),
    v("file"),
    v("Open saved Git diff"),
  ])
  put(input, "type", v("file")) |> ignore
  put(input, "accept", v(".patch,.diff,text/plain")) |> ignore
  invoke(field, [v("select"), v("path"), v("Changed file")]) |> ignore
  invoke(field, [v("select"), v("hunk"), v("Hunk in this file")]) |> ignore
  invoke(add, [v("pre"), v("text"), v("")]) |> ignore
  invoke(button, [v("keep"), v("Keep this hunk")]) |> ignore
  invoke(button, [v("drop"), v("Remove this hunk from selection")]) |> ignore
  invoke(add, [v("p"), v("info"), v("No diff opened.")]) |> ignore
  invoke(add, [v("pre"), v("selected"), v("")]) |> ignore
  invoke(field, [
    v("textarea"),
    v("request"),
    v(
      "Request for the selected changes (keep the overall objective in the main task draft)",
    ),
  ])
  |> ignore
  invoke(field, [v("textarea"), v("checks"), v("Expected result and checks")])
  |> ignore
  invoke(button, [v("stage"), v("Add selected diff to source brief")]) |> ignore
  undef()
}

///|
fn bind_saved_diff(document : V, api : V) -> V {
  let node : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-diff-"), key)])
  })
  let mut original : V = absent
  let mut parsed : V = absent
  let mut selected : V = make(global_value("Set"), [])
  let options : V = v(fn(target : V, entries_value : V) -> V {
    call(target, "replaceChildren", []) |> ignore
    for element_1829 in entries(entries_value) {
      let group_1829 : V = element_1829
      let value : V = opt(group_1829, "0")
      let text : V = opt(group_1829, "1")
      let n : V = call(document, "createElement", [v("option")])
      put(n, "value", value) |> ignore
      put(n, "textContent", text) |> ignore
      call(target, "appendChild", [n]) |> ignore
    }
    put(
      target,
      "value",
      fallback(optional_lookup(lookup(entries_value, v(0)), v(0)), () => v("")),
    )
    |> ignore
    undef()
  })
  let file : V = v(fn() -> V {
    return optional_method(opt(parsed, "files"), "find", [
      v(fn(item : V) -> V {
        return v(
          same(prop(item, "id"), prop(invoke(node, [v("path")]), "value")),
        )
      }),
    ])
  })
  let hunk : V = v(fn() -> V {
    return optional_method(opt(invoke(file, []), "hunks"), "find", [
      v(fn(item : V) -> V {
        return v(
          same(prop(item, "id"), prop(invoke(node, [v("hunk")]), "value")),
        )
      }),
    ])
  })
  let render : V = v(fn() -> V {
    put(
      invoke(node, [v("text")]),
      "textContent",
      if truthy(invoke(file, [])) {
        combine(
          prop(invoke(file, []), "header"),
          fallback(opt(invoke(hunk, []), "content"), () => {
            prop(invoke(file, []), "note")
          }),
        )
      } else {
        v("")
      },
    )
    |> ignore
    put(
      invoke(node, [v("selected")]),
      "textContent",
      if truthy(prop(selected, "size")) {
        invoke(prop(prop(api_bindings, "dependency_1"), "selectedDiffText"), [
          parsed, selected,
        ])
      } else {
        v("")
      },
    )
    |> ignore
    put(
      invoke(node, [v("info")]),
      "textContent",
      if truthy(parsed) {
        v(
          string(prop(prop(parsed, "files"), "length")) +
          " files · " +
          string(prop(parsed, "hunkCount")) +
          " text hunks · " +
          string(prop(selected, "size")) +
          " selected. Selection preview includes complete file headers and hunk context, in original patch order.",
        )
      } else {
        v("No diff opened.")
      },
    )
    |> ignore
    undef()
  })
  let paths : V = v(fn() -> V {
    invoke(options, [
      invoke(node, [v("hunk")]),
      call(
        fallback(opt(invoke(file, []), "hunks"), () => sequence([])),
        "map",
        [
          v(fn(item : V) -> V {
            return sequence([prop(item, "id"), prop(item, "label")])
          }),
        ],
      ),
    ])
    |> ignore
    invoke(render, []) |> ignore
    undef()
  })
  call(api, "listen", [
    invoke(node, [v("file")]),
    v("change"),
    v(fn() -> V {
      promise(() => {
        let files : V = @host.checked(() => {
          call(global_value("Array"), "from", [
            fallback(prop(invoke(node, [v("file")]), "files"), () => {
              sequence([])
            }),
          ])
        })
        if truthy(v(!truthy(prop(files, "length")))) {
          return undef()
        }
        ({
          let pending_item = invoke(
            call(api, "perform", [
              v(fn(__value : V, valid : V) -> V {
                promise(() => {
                  @host.checked(() => {
                    invoke(need.val, [
                      v(same(prop(files, "length"), v(1))),
                      v("Choose one saved Git diff"),
                    ])
                  })
                  |> ignore
                  let group_2991 : V = wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "readLocalFiles"),
                      [files],
                    )
                  })
                  let source : V = opt(group_2991, "0")
                  let next : V = @host.checked(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "parseSavedDiff"),
                      [prop(source, "content")],
                    )
                  })
                  @host.checked(() => invoke(valid, [])) |> ignore
                  @host.checked(() => {
                    original = source
                    original
                  })
                  |> ignore
                  @host.checked(() => {
                    parsed = next
                    parsed
                  })
                  |> ignore
                  @host.checked(() => {
                    selected = make(global_value("Set"), [])
                    selected
                  })
                  |> ignore
                  @host.checked(() => {
                    put(invoke(node, [v("file")]), "value", v(""))
                  })
                  |> ignore
                  @host.checked(() => {
                    invoke(options, [
                      invoke(node, [v("path")]),
                      call(prop(parsed, "files"), "map", [
                        v(fn(item : V) -> V {
                          return sequence([
                            prop(item, "id"),
                            combine(
                              combine(
                                combine(prop(item, "label"), v(" · ")),
                                prop(prop(item, "hunks"), "length"),
                              ),
                              v(" hunks"),
                            ),
                          ])
                        }),
                      ]),
                    ])
                  })
                  |> ignore
                  @host.checked(() => invoke(paths, [])) |> ignore
                  @host.checked(() => {
                    call(api, "status", [
                      v(
                        "Diff opened. Inspect and keep exact hunks; the draft and source brief are unchanged.",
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
  call(api, "listen", [
    invoke(node, [v("path")]),
    v("change"),
    call(api, "action", [paths]),
  ])
  |> ignore
  call(api, "listen", [
    invoke(node, [v("hunk")]),
    v("change"),
    call(api, "action", [render]),
  ])
  |> ignore
  for
    element_3534 in entries(
      sequence([sequence([v("keep"), v(true)]), sequence([v("drop"), v(false)])]),
    ) {
    let group_3534 : V = element_3534
    let key : V = opt(group_3534, "0")
    let keep : V = opt(group_3534, "1")
    call(api, "listen", [
      invoke(node, [key]),
      v("click"),
      call(api, "action", [
        v(fn() -> V {
          invoke(need.val, [invoke(hunk, []), v("Choose a text hunk")])
          |> ignore
          (if truthy(keep) {
            call(selected, "add", [prop(invoke(hunk, []), "id")])
          } else {
            call(selected, "delete", [prop(invoke(hunk, []), "id")])
          })
          |> ignore
          invoke(render, []) |> ignore
          undef()
        }),
      ]),
    ])
    |> ignore
  }
  for key in entries(sequence([v("request"), v("checks")])) {
    call(api, "listen", [
      invoke(node, [key]),
      v("input"),
      call(api, "action", [v(fn() -> V { undef() })]),
    ])
    |> ignore
  }
  call(api, "listen", [
    invoke(node, [v("stage")]),
    v("click"),
    call(api, "perform", [
      v(fn(__value : V, valid : V) -> V {
        promise(() => {
          @host.checked(() => {
            invoke(need.val, [
              then_value(original, () => parsed),
              v("Open a saved Git diff first"),
            ])
          })
          |> ignore
          let request : V = @host.checked(() => {
            call(prop(invoke(node, [v("request")]), "value"), "trim", [])
          })
          let checks : V = @host.checked(() => {
            call(prop(invoke(node, [v("checks")]), "value"), "trim", [])
          })
          @host.checked(() => {
            invoke(need.val, [
              then_value(request, () => checks),
              v("Describe the request and expected checks for these hunks"),
            ])
          })
          |> ignore
          let source : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_1"), "selectedDiffSource"),
              [original, parsed, selected],
            )
          })
          @host.checked(() => invoke(valid, [])) |> ignore
          let purpose : V = v(
            "Saved diff " +
            string(prop(original, "name")) +
            "; original SHA-256 " +
            string(prop(original, "sha256")) +
            ". Only selected hunks; omitted changes may matter. Request: " +
            string(request) +
            "\nChecks: " +
            string(checks),
          )
          @host.checked(() => {
            call(api, "stage", [
              source,
              prop(
                invoke(prop(prop(api_bindings, "dependency_0"), "linesOf"), [
                  prop(source, "content"),
                ]),
                "length",
              ),
              purpose,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(api, "status", [
              v(
                "Selected hunks added as a source excerpt. Review the source brief preview, put it in the draft, then use ordinary Plan. No patch was applied.",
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
  return obj([
    (
      "reset",
      v(fn() -> V {
        ({
          original = absent
          original
        })
        |> ignore
        ({
          parsed = absent
          parsed
        })
        |> ignore
        ({
          selected = make(global_value("Set"), [])
          selected
        })
        |> ignore
        for key in entries(sequence([v("file"), v("request"), v("checks")])) {
          put(invoke(node, [key]), "value", v("")) |> ignore
        }
        invoke(options, [invoke(node, [v("path")]), sequence([])]) |> ignore
        invoke(options, [invoke(node, [v("hunk")]), sequence([])]) |> ignore
        invoke(render, []) |> ignore
        undef()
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
  obj([
    ("mountSavedDiff", v(mount_saved_diff)),
    ("bindSavedDiff", v(bind_saved_diff)),
  ])
}
