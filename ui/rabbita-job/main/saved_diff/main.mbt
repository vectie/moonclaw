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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  spread,
  coalesce,
  then_value,
  wait,
  promise,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let need : Ref[V] = Ref(undef())

///|
fn parse_saved_diff(content : V) -> V {
  let lines : V = invoke(prop(prop(api_bindings, "dependency_0"), "linesOf"), [
    content,
  ])
  let files : V = sequence([])
  invoke(need.val, [
    v(
      !truthy(
        call(lines, "some", [
          v(fn(line : V) -> V {
            return call(
              make(global_value("RegExp"), [
                v("^diff --(?:cc|combined) "),
                v(""),
              ]),
              "test",
              [line],
            )
          }),
        ]),
      ),
    ),
    v("Combined Git diffs are unsupported; save a normal Git unified diff"),
  ])
  |> ignore
  let mut i : V = v(0)
  while truthy(v(number(i) < scalar(lines, "length"))) {
    if truthy(
        v(!truthy(call(lookup(lines, i), "startsWith", [v("diff --git ")]))),
      ) {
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
      continue
    }
    let start : V = {
      let prior = i
      ({
        i = combine(i, v(1))
        i
      })
      |> ignore
      prior
    }
    let file : V = obj([
      ("id", invoke(global_value("String"), [prop(files, "length")])),
      (
        "label",
        call(
          call(lookup(lines, start), "replace", [
            make(global_value("RegExp"), [v("\\r?\\n$"), v("")]),
            v(""),
          ]),
          "slice",
          [v(11)],
        ),
      ),
      ("header", v("")),
      ("hunks", sequence([])),
      ("note", v("")),
    ])
    while truthy(
            then_value(
              then_value(v(number(i) < scalar(lines, "length")), () => {
                v(
                  !truthy(
                    call(lookup(lines, i), "startsWith", [v("diff --git ")]),
                  ),
                )
              }),
              () => v(!truthy(call(lookup(lines, i), "startsWith", [v("@@")]))),
            ),
          ) {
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
    put(file, "header", call(call(lines, "slice", [start, i]), "join", [v("")]))
    |> ignore
    while truthy(
            then_value(v(number(i) < scalar(lines, "length")), () => {
              call(lookup(lines, i), "startsWith", [v("@@")])
            }),
          ) {
      let hstart : V = i
      let match_value : V = call(
        make(global_value("RegExp"), [
          v("^@@ -(\\d+)(?:,(\\d+))? \\+(\\d+)(?:,(\\d+))? @@"),
          v(""),
        ]),
        "exec",
        [
          lookup(
            lines,
            {
              let prior = i
              ({
                i = combine(i, v(1))
                i
              })
              |> ignore
              prior
            },
          ),
        ],
      )
      invoke(need.val, [
        match_value,
        v(
          "Combined or malformed diff hunks are unsupported; save a normal Git unified diff",
        ),
      ])
      |> ignore
      invoke(need.val, [
        then_value(
          call(make(global_value("RegExp"), [v("^--- "), v("m")]), "test", [
            prop(file, "header"),
          ]),
          () => {
            call(
              make(global_value("RegExp"), [v("^\\+\\+\\+ "), v("m")]),
              "test",
              [prop(file, "header")],
            )
          },
        ),
        v("A text hunk is missing its file headers"),
      ])
      |> ignore
      let old_count : V = invoke(global_value("Number"), [
        coalesce(lookup(match_value, v(2)), () => v(1)),
      ])
      let new_count : V = invoke(global_value("Number"), [
        coalesce(lookup(match_value, v(4)), () => v(1)),
      ])
      let mut old : V = v(0)
      let mut next : V = v(0)
      while truthy(v(number(i) < scalar(lines, "length"))) {
        let line : V = lookup(lines, i)
        if truthy(call(line, "startsWith", [v("\\ No newline at end of file")])) {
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
          continue
        }
        if truthy(
            then_value(v(same(old, old_count)), () => v(same(next, new_count))),
          ) {
          break
        }
        if truthy(call(line, "startsWith", [v(" ")])) {
          ({
            let prior = old
            ({
              old = combine(old, v(1))
              old
            })
            |> ignore
            prior
          })
          |> ignore
          ({
            let prior = next
            ({
              next = combine(next, v(1))
              next
            })
            |> ignore
            prior
          })
          |> ignore
        } else if truthy(call(line, "startsWith", [v("-")])) {
          ({
            let prior = old
            ({
              old = combine(old, v(1))
              old
            })
            |> ignore
            prior
          })
          |> ignore
        } else if truthy(call(line, "startsWith", [v("+")])) {
          ({
            let prior = next
            ({
              next = combine(next, v(1))
              next
            })
            |> ignore
            prior
          })
          |> ignore
        } else {
          return throw_value(
            make(global_value("Error"), [
              v("Incomplete diff hunk; save the full unified diff with context"),
            ]),
          )
        }
        invoke(need.val, [
          then_value(v(number(old) <= number(old_count)), () => {
            v(number(next) <= number(new_count))
          }),
          v("Diff hunk line counts do not match its header"),
        ])
        |> ignore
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
      invoke(need.val, [
        then_value(v(same(old, old_count)), () => v(same(next, new_count))),
        v("Incomplete diff hunk; save the full unified diff with context"),
      ])
      |> ignore
      call(prop(file, "hunks"), "push", [
        obj([
          (
            "id",
            combine(
              combine(prop(file, "id"), v(":")),
              prop(prop(file, "hunks"), "length"),
            ),
          ),
          (
            "label",
            call(lookup(lines, hstart), "replace", [
              make(global_value("RegExp"), [v("\\r?\\n$"), v("")]),
              v(""),
            ]),
          ),
          ("content", call(call(lines, "slice", [hstart, i]), "join", [v("")])),
          ("start_line", combine(hstart, v(1))),
          ("end_line", i),
        ]),
      ])
      |> ignore
    }
    if truthy(v(!truthy(prop(prop(file, "hunks"), "length")))) {
      put(
        file,
        "note",
        if truthy(
            call(
              make(global_value("RegExp"), [
                v("GIT binary patch|Binary files "),
                v(""),
              ]),
              "test",
              [prop(file, "header")],
            ),
          ) {
          v("Binary change: no selectable text hunks")
        } else {
          v("Metadata-only change: no selectable text hunks")
        },
      )
      |> ignore
    }
    call(files, "push", [file]) |> ignore
  }
  invoke(need.val, [
    prop(files, "length"),
    v(
      "No Git unified diff found. Save git diff output as a .patch or .diff file",
    ),
  ])
  |> ignore
  return obj([
    ("files", files),
    (
      "hunkCount",
      call(files, "reduce", [
        v(fn(n : V, file : V) -> V {
          return combine(n, prop(prop(file, "hunks"), "length"))
        }),
        v(0),
      ]),
    ),
  ])
}

///|
fn selected_diff_text(parsed : V, selected : V) -> V {
  let ids : V = make(global_value("Set"), [selected])
  let available : V = call(prop(parsed, "files"), "flatMap", [
    v(fn(file : V) -> V {
      return call(prop(file, "hunks"), "map", [
        v(fn(hunk : V) -> V { return prop(hunk, "id") }),
      ])
    }),
  ])
  invoke(need.val, [
    then_value(prop(ids, "size"), () => {
      call(
        sequence(spread([v(call(global_value("Array"), "from", [ids]))]).cast()),
        "every",
        [v(fn(id : V) -> V { return call(available, "includes", [id]) })],
      )
    }),
    v("Choose at least one text hunk"),
  ])
  |> ignore
  return call(
    call(prop(parsed, "files"), "map", [
      v(fn(file : V) -> V {
        let hunks : V = call(prop(file, "hunks"), "filter", [
          v(fn(hunk : V) -> V { return call(ids, "has", [prop(hunk, "id")]) }),
        ])
        return if truthy(prop(hunks, "length")) {
          combine(
            prop(file, "header"),
            call(
              call(hunks, "map", [
                v(fn(hunk : V) -> V { return prop(hunk, "content") }),
              ]),
              "join",
              [v("")],
            ),
          )
        } else {
          v("")
        }
      }),
    ]),
    "join",
    [v("")],
  )
}

///|
fn selected_diff_source(original : V, parsed : V, selected : V) -> V {
  promise(() => {
    let content : V = @host.checked(() => selected_diff_text(parsed, selected))
    return call(global_value("Object"), "freeze", [
      obj([
        ("name", combine(prop(original, "name"), v(" (selected Git hunks)"))),
        ("content", content),
        (
          "bytes",
          @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "byteLength"), [
              content,
            ])
          }),
        ),
        (
          "sha256",
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "sha256"), [content])
          }),
        ),
      ]),
    ])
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
    ("parseSavedDiff", v(parse_saved_diff)),
    ("selectedDiffText", v(selected_diff_text)),
    ("selectedDiffSource", v(selected_diff_source)),
  ])
}
