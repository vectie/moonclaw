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
  accessor,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let header : Ref[V] = Ref(undef())

///|
let first : Ref[V] = Ref(undef())

///|
let second : Ref[V] = Ref(undef())

///|
let added_header : Ref[V] = Ref(undef())

///|
let added : Ref[V] = Ref(undef())

///|
let binary : Ref[V] = Ref(undef())

///|
let patch : Ref[V] = Ref(undef())

///|
let file : Ref[V] = Ref(undef())

///|
#export_name("base__Node__Object__2")
pub fn node_init(receiver : V, document : V, tag : V) -> V {
  put(receiver, "document", document) |> ignore
  put(receiver, "tagName", tag) |> ignore
  put(receiver, "_value", v("")) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "isConnected", v(true)) |> ignore
  put(receiver, "events", make(global_value("Map"), [])) |> ignore
  put(receiver, "children", sequence([])) |> ignore
  put(receiver, "files", sequence([])) |> ignore
  undef()
}

///|
#export_name("set__Node__value__1")
pub fn node_set_value(receiver : V, value : V) -> V {
  put(
    receiver,
    "_value",
    if truthy(
        then_value(v(same(prop(receiver, "tagName"), v("select"))), () => {
          v(
            !truthy(
              call(prop(receiver, "children"), "some", [
                v(fn(node : V) -> V {
                  return v(same(prop(node, "value"), value))
                }),
              ]),
            ),
          )
        }),
      ) {
      v("")
    } else {
      value
    },
  )
  |> ignore
  undef()
}

///|
#export_name("get__Node__value__0")
pub fn node_get_value(receiver : V) -> V {
  return prop(receiver, "_value")
}

///|
#export_name("set__Node__id__1")
pub fn node_set_id(receiver : V, value : V) -> V {
  put(receiver, "_id", value) |> ignore
  call(prop(prop(receiver, "document"), "nodes"), "set", [value, receiver])
  |> ignore
  undef()
}

///|
#export_name("get__Node__id__0")
pub fn node_get_id(receiver : V) -> V {
  return prop(receiver, "_id")
}

///|
#export_name("method__Node__setAttribute__0")
pub fn node_set_attribute(_receiver : V) -> V {
  undef()
}

///|
#export_name("method__Node__appendChild__1")
pub fn node_append_child(receiver : V, node : V) -> V {
  call(prop(receiver, "children"), "push", [node]) |> ignore
  undef()
}

///|
#export_name("method__Node__replaceChildren__0")
pub fn node_replace_children(receiver : V) -> V {
  put(receiver, "children", sequence([])) |> ignore
  put(receiver, "value", v("")) |> ignore
  undef()
}

///|
#export_name("method__Node__insertAdjacentElement__2")
pub fn node_insert_adjacent_element(receiver : V, __value : V, node : V) -> V {
  put(receiver, "after", node) |> ignore
  undef()
}

///|
#export_name("method__Node__addEventListener__3")
pub fn node_add_event_listener(
  receiver : V,
  type_value : V,
  fn_value : V,
  input_2 : V,
) -> V {
  let options : V = default_value(input_2, () => obj([]))
  let handlers : V = fallback(
    call(prop(receiver, "events"), "get", [type_value]),
    () => sequence([]),
  )
  call(handlers, "push", [fn_value]) |> ignore
  call(prop(receiver, "events"), "set", [type_value, handlers]) |> ignore
  optional_method(prop(options, "signal"), "addEventListener", [
    v("abort"),
    v(fn() -> V {
      return call(prop(receiver, "events"), "set", [
        type_value,
        call(
          fallback(call(prop(receiver, "events"), "get", [type_value]), () => {
            sequence([])
          }),
          "filter",
          [v(fn(item : V) -> V { return v(!same(item, fn_value)) })],
        ),
      ])
    }),
    obj([("once", v(true))]),
  ])
  |> ignore
  undef()
}

///|
#export_name("method__Node__dispatchEvent__1")
pub fn node_dispatch_event(receiver : V, event : V) -> V {
  for
    fn_value in entries(
      fallback(call(prop(receiver, "events"), "get", [prop(event, "type")]), () => {
        sequence([])
      }),
    ) {
    invoke(fn_value, [event]) |> ignore
  }
  return v(true)
}

///|
#export_name("method__Node__fire__1")
pub fn node_fire(receiver : V, type_value : V) -> V {
  promise(() => {
    for
      fn_value in entries(
        fallback(call(prop(receiver, "events"), "get", [type_value]), () => {
          sequence([])
        }),
      ) {
      wait(() => invoke(fn_value, [])) |> ignore
    }
    undef()
  })
}

///|
fn surface() -> V {
  let document : V = obj([
    ("nodes", make(global_value("Map"), [])),
    (
      "getElementById",
      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
        let id : V = @host.prop(args_list, "0")
        return fallback(call(prop(receiver, "nodes"), "get", [id]), () => absent)
      }),
    ),
    (
      "createElement",
      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
        let tag : V = @host.prop(args_list, "0")
        return make(prop(api_bindings, "Node"), [receiver, tag])
      }),
    ),
  ])
  let add : V = v(fn(id : V) -> V {
    let n : V = call(document, "createElement", [v("div")])
    put(n, "id", id) |> ignore
    return n
  })
  let anchor : V = invoke(add, [v("claw-procedure-panel")])
  let context : V = invoke(add, [v("claw-procedure-context")])
  let composer : V = invoke(add, [v("claw-procedure-composer")])
  put(
    context,
    "textContent",
    call(global_value("JSON"), "stringify", [
      obj([
        ("session_key", v("work-review")),
        ("cwd", v("/fixture/repo")),
        ("cwd_override", v("")),
      ]),
    ]),
  )
  |> ignore
  put(composer, "value", v("Review the greeting change and propose a fix.\n"))
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "mountSourceBrief"), [
    document, anchor,
  ])
  |> ignore
  let mut inputs : V = v(0)
  call(composer, "addEventListener", [
    v("input"),
    v(fn() -> V {
      return {
        let prior = inputs
        ({
          inputs = combine(inputs, v(1))
          inputs
        })
        |> ignore
        prior
      }
    }),
  ])
  |> ignore
  let binding : V = invoke(
    prop(prop(api_bindings, "dependency_6"), "bindSourceBrief"),
    [
      document,
      obj([
        (
          "fetch",
          v(fn() -> V {
            return throw_value(
              make(global_value("Error"), [v("Unexpected network call")]),
            )
          }),
        ),
      ]),
    ],
  )
  return accessor(
    obj([
      ("document", document),
      ("context", context),
      ("composer", composer),
      ("binding", binding),
      (
        "diff",
        v(fn(key : V) -> V {
          return call(document, "getElementById", [
            combine(v("claw-diff-"), key),
          ])
        }),
      ),
      (
        "source",
        v(fn(key : V) -> V {
          return call(document, "getElementById", [
            combine(v("claw-sources-"), key),
          ])
        }),
      ),
    ]),
    "inputs",
    v(fn() -> V { return inputs }),
  )
}

///|
fn open_value(ui : V, arg_1 : V) -> V {
  promise(() => {
    let raw_value : V = default_value(arg_1, () => patch.val)
    @host.checked(() => {
      put(
        call(ui, "diff", [v("file")]),
        "files",
        sequence([invoke(file.val, [raw_value])]),
      )
    })
    |> ignore
    wait(() => call(call(ui, "diff", [v("file")]), "fire", [v("change")]))
    |> ignore
    undef()
  })
}

///|
fn stage(ui : V) -> V {
  promise(() => {
    @host.checked(() => {
      put(
        call(ui, "diff", [v("request")]),
        "value",
        v("Review only the chosen changes"),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        call(ui, "diff", [v("checks")]),
        "value",
        v("Check greeting output and Unicode text"),
      )
    })
    |> ignore
    wait(() => call(call(ui, "diff", [v("stage")]), "fire", [v("click")]))
    |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  if truthy(v(!truthy(prop(global_value("globalThis"), "crypto")))) {
    put(
      global_value("globalThis"),
      "crypto",
      prop(prop(api_bindings, "dependency_2"), "webcrypto"),
    )
    |> ignore
  }
  header.val = v(
    "diff --git a/hello.mbt b/hello.mbt\nindex 123..456 100644\n--- a/hello.mbt\n+++ b/hello.mbt\n",
  )
  first.val = v("@@ -1,2 +1,2 @@ greet\n context\n-old\n+new\n")
  second.val = v("@@ -20 +20 @@ later\n-unused\n+omitted\n")
  added_header.val = v(
    "diff --git a/new.txt b/new.txt\nnew file mode 100644\n--- /dev/null\n+++ b/new.txt\n",
  )
  added.val = v("@@ -0,0 +1 @@\n+東京\n\\ No newline at end of file\n")
  binary.val = v(
    "diff --git a/image.png b/image.png\nBinary files a/image.png and b/image.png differ\n",
  )
  patch.val = combine(
    combine(
      combine(
        combine(combine(header.val, first.val), second.val),
        added_header.val,
      ),
      added.val,
    ),
    binary.val,
  )
  file.val = v(fn(arg_0 : V) -> V {
    let text : V = default_value(arg_0, () => patch.val)
    let bytes : V = call(make(global_value("TextEncoder"), []), "encode", [text])
    return obj([
      ("name", v("review.patch")),
      ("size", prop(bytes, "length")),
      (
        "arrayBuffer",
        v(fn() -> V { promise(() => { return prop(bytes, "buffer") }) }),
      ),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "saved Git diff offers separate files/hunks and exact contextual selection in patch order",
    ),
    v(fn() -> V {
      promise(() => {
        let parsed : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"), [
            patch.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(parsed, "files"), "length"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(parsed, "hunkCount"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(prop(lookup(prop(parsed, "files"), v(0)), "hunks"), v(0)),
              "content",
            ),
            first.val,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(prop(lookup(prop(parsed, "files"), v(0)), "hunks"), v(1)),
              "content",
            ),
            second.val,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(lookup(prop(parsed, "files"), v(2)), "note"),
            make(global_value("RegExp"), [v("Binary change"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(
              prop(prop(api_bindings, "dependency_4"), "selectedDiffText"),
              [parsed, sequence([v("1:0"), v("0:0")])],
            ),
            combine(
              combine(combine(header.val, first.val), added_header.val),
              added.val,
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              invoke(
                prop(prop(api_bindings, "dependency_4"), "selectedDiffText"),
                [parsed, sequence([v("0:0")])],
              ),
              make(global_value("RegExp"), [
                v("omitted|image.png|東京"),
                v(""),
              ]),
            ],
          )
        })
        |> ignore
        let shipped : V = {
          let arguments : FixedArray[V] = [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                make(global_value("URL"), [
                  v("../../docs/examples/saved-diff-demo.patch"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            }),
          ]
          @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"),
              arguments,
            )
          })
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(shipped, "hunkCount"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(shipped, "files"), "length"),
            v(2),
          ])
        })
        |> ignore
        let chosen : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "selectedDiffText"), [
            shipped,
            sequence([v("0:0"), v("1:0")]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            chosen,
            make(global_value("RegExp"), [v("Hello, Moon"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [chosen, make(global_value("RegExp"), [v("Unrelated"), v("")])],
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "CRLF, deleted files, rename metadata, zero counts and missing final newline remain exact",
    ),
    v(fn() -> V {
      let raw_value : V = v(
        "diff --git \"a/old name\" \"b/new name\"\r\nsimilarity index 80%\r\nrename from old name\r\nrename to new name\r\n--- \"a/old name\"\r\n+++ \"b/new name\"\r\n@@ -1 +1 @@\r\n-old\r\n+new\r\n\\ No newline at end of file",
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_4"), "selectedDiffText"), [
          invoke(prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"), [
            raw_value,
          ]),
          sequence([v("0:0")]),
        ]),
        raw_value,
      ])
      |> ignore
      let deleted : V = v(
        "diff --git a/gone b/gone\n--- a/gone\n+++ /dev/null\n@@ -1 +0,0 @@\n-gone\n",
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_4"), "selectedDiffText"), [
          invoke(prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"), [
            deleted,
          ]),
          sequence([v("0:0")]),
        ]),
        deleted,
      ])
      |> ignore
      let metadata : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"),
        [
          v(
            "diff --git a/a b/b\nsimilarity index 100%\nrename from a\nrename to b\n",
          ),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(metadata, "hunkCount"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(lookup(prop(metadata, "files"), v(0)), "note"),
        make(global_value("RegExp"), [v("Metadata-only"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "incomplete and combined hunks explain unsupported input; no partial inferred hunk",
    ),
    v(fn() -> V {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"),
            [combine(header.val, v("@@ -1,2 +1,2 @@\n-old\n+new\n"))],
          )
        }),
        make(global_value("RegExp"), [v("Incomplete"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"),
            [combine(header.val, v("@@@ -1 -1 +1 @@@\n"))],
          )
        }),
        make(global_value("RegExp"), [v("Combined"), v("")]),
      ])
      |> ignore
      for kind in entries(sequence([v("cc"), v("combined")])) {
        let combined : V = v(
          "diff --" +
          string(kind) +
          " merged.mbt\nindex 123,456..789\n--- a/merged.mbt\n+++ b/merged.mbt\n@@@ -1,1 -1,1 +1,1 @@@\n++merged\n",
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"),
              [combined],
            )
          }),
          make(global_value("RegExp"), [
            v("Combined Git diffs are unsupported"),
            v(""),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"),
              [combine(combine(header.val, first.val), combined)],
            )
          }),
          make(global_value("RegExp"), [
            v("Combined Git diffs are unsupported"),
            v(""),
          ]),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"),
            [v("ordinary notes")],
          )
        }),
        make(global_value("RegExp"), [v("No Git unified diff"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "selectedDiffText"),
            [
              invoke(
                prop(prop(api_bindings, "dependency_4"), "parseSavedDiff"),
                [patch.val],
              ),
              sequence([]),
            ],
          )
        }),
        make(global_value("RegExp"), [v("Choose"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "mounted picker keeps/drops multiple hunks, stages exact selection, previews and applies to ordinary composer",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface())
        let initial : V = prop(prop(ui, "composer"), "value")
        wait(() => open_value(ui, undef())) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            initial,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "session"), "sources"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "diff", [v("keep")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          put(call(ui, "diff", [v("hunk")]), "value", v("0:1"))
        })
        |> ignore
        wait(() => call(call(ui, "diff", [v("hunk")]), "fire", [v("change")]))
        |> ignore
        wait(() => call(call(ui, "diff", [v("keep")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "diff", [v("drop")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => put(call(ui, "diff", [v("path")]), "value", v("1")))
        |> ignore
        wait(() => call(call(ui, "diff", [v("path")]), "fire", [v("change")]))
        |> ignore
        wait(() => call(call(ui, "diff", [v("keep")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "diff", [v("selected")]), "textContent"),
            combine(
              combine(combine(header.val, first.val), added_header.val),
              added.val,
            ),
          ])
        })
        |> ignore
        wait(() => stage(ui)) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            initial,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "session"), "excerpts"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(prop(prop(ui, "binding"), "session"), "excerpts"),
                v(0),
              ),
              "content_utf8",
            ),
            combine(
              combine(combine(header.val, first.val), added_header.val),
              added.val,
            ),
          ])
        })
        |> ignore
        wait(() => {
          call(call(ui, "source", [v("preview")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "source", [v("apply")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputs"),
            v(0),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "source", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputs"),
            v(1),
          ])
        })
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "readPacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(packet, "excerpts"), v(0)), "content_utf8"),
            combine(
              combine(combine(header.val, first.val), added_header.val),
              added.val,
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(lookup(prop(packet, "excerpts"), v(0)), "purpose"),
            make(global_value("RegExp"), [v("Request: Review only"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(lookup(prop(packet, "excerpts"), v(0)), "purpose"),
            make(global_value("RegExp"), [v("Checks: Check greeting"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "authority_granted"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(prop(ui, "composer"), "value"), "startsWith", [initial]),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "restaging replaces selected diff; a budget failure preserves the previous working set and draft",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface())
        wait(() => open_value(ui, undef())) |> ignore
        wait(() => call(call(ui, "diff", [v("keep")]), "fire", [v("click")]))
        |> ignore
        wait(() => stage(ui)) |> ignore
        @host.checked(() => {
          put(call(ui, "diff", [v("hunk")]), "value", v("0:1"))
        })
        |> ignore
        wait(() => call(call(ui, "diff", [v("hunk")]), "fire", [v("change")]))
        |> ignore
        wait(() => call(call(ui, "diff", [v("keep")]), "fire", [v("click")]))
        |> ignore
        wait(() => stage(ui)) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "session"), "excerpts"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(prop(prop(ui, "binding"), "session"), "excerpts"),
                v(0),
              ),
              "content_utf8",
            ),
            combine(combine(header.val, first.val), second.val),
          ])
        })
        |> ignore
        let before : V = @host.checked(() => {
          call(global_value("JSON"), "stringify", [
            prop(prop(ui, "binding"), "session"),
          ])
        })
        let draft : V = prop(prop(ui, "composer"), "value")
        wait(() => {
          open_value(
            ui,
            combine(
              combine(
                combine(header.val, v("@@ -1 +1 @@\n-old\n+")),
                call(v("x"), "repeat", [v(9000)]),
              ),
              v("\n"),
            ),
          )
        })
        |> ignore
        wait(() => call(call(ui, "diff", [v("keep")]), "fire", [v("click")]))
        |> ignore
        wait(() => stage(ui)) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "source", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("budget exceeded"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(global_value("JSON"), "stringify", [
              prop(prop(ui, "binding"), "session"),
            ]),
            before,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            draft,
          ])
        })
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "switching Work thread clears diff preparation; invalid import does not replace a valid opened diff",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface())
        wait(() => open_value(ui, undef())) |> ignore
        wait(() => call(call(ui, "diff", [v("keep")]), "fire", [v("click")]))
        |> ignore
        let selected : V = @host.checked(() => {
          prop(call(ui, "diff", [v("selected")]), "textContent")
        })
        wait(() => open_value(ui, v("notes"))) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "source", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("No Git unified diff"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "diff", [v("selected")]), "textContent"),
            selected,
          ])
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(ui, "context"),
            "textContent",
            call(global_value("JSON"), "stringify", [
              obj([("session_key", v("another-thread")), ("cwd", v("/other"))]),
            ]),
          )
        })
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "diff", [v("selected")]), "textContent"),
            v(""),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "diff", [v("request")]), "value"),
            v(""),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "session"), "sources"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "production source wiring retains existing composer input and ordinary Plan request path",
    ),
    v(fn() -> V {
      promise(() => {
        let group_9337 : V = wait(() => {
          call(global_value("Promise"), "all", [
            call(
              sequence([
                v("main/cowork_surface.mbt"),
                v("main/update.mbt"),
                v("bootstrap.js"),
              ]),
              "map",
              [
                v(fn(path : V) -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_3"), "readFile"),
                    [
                      make(global_value("URL"), [
                        path,
                        prop(prop(api_bindings, "meta"), "url"),
                      ]),
                      v("utf8"),
                    ],
                  )
                }),
              ],
            ),
          ])
        })
        let host : V = opt(group_9337, "0")
        let update : V = opt(group_9337, "1")
        let bootstrap : V = opt(group_9337, "2")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            bootstrap,
            make(global_value("RegExp"), [
              v("installSourceBrief\\(document\\)"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            host,
            make(global_value("RegExp"), [
              v("id=\"claw-procedure-composer\""),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            host,
            make(global_value("RegExp"), [
              v("on_input=value => dispatch\\(SetCoworkComposer\\(value\\)\\)"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            host,
            make(global_value("RegExp"), [v("StartCoworkPlan"), v("")]),
          ])
        })
        |> ignore
        let plan : V = @host.checked(() => {
          call(update, "slice", [
            call(update, "indexOf", [v("    StartCoworkPlan =>")]),
            combine(
              call(update, "indexOf", [v("    StartCoworkPlan =>")]),
              v(1100),
            ),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            plan,
            make(global_value("RegExp"), [
              v("cowork_composer_content\\(model, model.cowork_composer\\)"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            plan,
            make(global_value("RegExp"), [v("\\/plan"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            plan,
            make(global_value("RegExp"), [v("\"request_text\": content"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
