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
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let source : Ref[V] = Ref(undef())

///|
let pair : Ref[V] = Ref(undef())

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
  source.val = v(fn(name : V, content : V) -> V {
    promise(() => {
      return lookup(
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readLocalFiles"), [
            sequence([
              obj([
                ("name", name),
                (
                  "size",
                  prop(
                    call(make(global_value("TextEncoder"), []), "encode", [
                      content,
                    ]),
                    "length",
                  ),
                ),
                (
                  "arrayBuffer",
                  v(fn() -> V {
                    promise(() => {
                      return @host.checked(() => {
                        prop(
                          call(
                            make(global_value("TextEncoder"), []),
                            "encode",
                            [content],
                          ),
                          "buffer",
                        )
                      })
                    })
                  }),
                ),
              ]),
            ]),
          ])
        }),
        v(0),
      )
    })
  })
  pair.val = v(fn(a : V, b : V) -> V {
    promise(() => {
      return @host.checked(() => {
        call(global_value("Promise"), "all", [
          sequence([
            invoke(source.val, [v("before.txt"), a]),
            invoke(source.val, [v("after.txt"), b]),
          ]),
        ])
      })
    })
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "exact replacement includes selectable source ranges and bounded surrounding context",
    ),
    v(fn() -> V {
      promise(() => {
        let group_748 : V = wait(() => {
          invoke(pair.val, [v("Header\nold\nKeep\n"), v("Header\nnew\nKeep\n")])
        })
        let a : V = opt(group_748, "0")
        let b : V = opt(group_748, "1")
        let result_value : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
            a, b,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(result_value, "changes"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(result_value, "changes"), v(0)), "kind"),
            v("replaced"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(result_value, "changes"), v(0)), "before"),
              obj([
                ("start_line", v(2)),
                ("end_line", v(2)),
                ("content_utf8", v("old\n")),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(result_value, "changes"), v(0)), "after"),
              obj([
                ("start_line", v(2)),
                ("end_line", v(2)),
                ("content_utf8", v("new\n")),
              ]),
            ],
          )
        })
        |> ignore
        let range : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "changeRange"), [
            result_value,
            a,
            b,
            v(0),
            v("after"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(range, "content_utf8"),
            v("new\n"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(range, "start_line"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            invoke(prop(prop(api_bindings, "dependency_3"), "formatChange"), [
              lookup(prop(result_value, "changes"), v(0)),
            ]),
            make(global_value("RegExp"), [v("Header"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            invoke(prop(prop(api_bindings, "dependency_3"), "formatChange"), [
              lookup(prop(result_value, "changes"), v(0)),
            ]),
            make(global_value("RegExp"), [v("not selected"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "insertions and deletions have absent rather than invented empty source ranges",
    ),
    v(fn() -> V {
      promise(() => {
        for
          element_1502 in entries(
            sequence([
              sequence([v("a\nz\n"), v("a\nb\nc\nz\n"), v("added"), v("before")]),
              sequence([
                v("a\nb\nc\nz\n"),
                v("a\nz\n"),
                v("removed"),
                v("after"),
              ]),
            ]),
          ) {
          let group_1502 : V = element_1502
          let old : V = opt(group_1502, "0")
          let next : V = opt(group_1502, "1")
          let kind : V = opt(group_1502, "2")
          let side : V = opt(group_1502, "3")
          let group_1628 : V = wait(() => invoke(pair.val, [old, next]))
          let a : V = opt(group_1628, "0")
          let b : V = opt(group_1628, "1")
          let result_value : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              a, b,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(result_value, "changes"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(result_value, "changes"), v(0)), "kind"),
              kind,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              lookup(lookup(prop(result_value, "changes"), v(0)), side),
              absent,
            ])
          })
          |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "changeRange"),
                  [result_value, a, b, v(0), side],
                ),
                make(global_value("RegExp"), [v("no changed lines"), v("")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(
                  lookup(prop(result_value, "changes"), v(0)),
                  if truthy(v(same(side, v("before")))) {
                    v("after")
                  } else {
                    v("before")
                  },
                ),
                "content_utf8",
              ),
              v("b\nc\n"),
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("empty snapshots and identical inputs create no phantom lines"),
    v(fn() -> V {
      promise(() => {
        for
          content in entries(
            sequence([v(""), v("same\r\n"), v("😀\n東京")]),
          ) {
          let group_2144 : V = wait(() => invoke(pair.val, [content, content]))
          let a : V = opt(group_2144, "0")
          let b : V = opt(group_2144, "1")
          let r : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              a, b,
            ])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(r, "changes"), sequence([])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(r, "before_lines"),
              if truthy(content) {
                prop(
                  invoke(prop(prop(api_bindings, "dependency_4"), "linesOf"), [
                    content,
                  ]),
                  "length",
                )
              } else {
                v(0)
              },
            ])
          })
          |> ignore
        }
        let group_2328 : V = wait(() => invoke(pair.val, [v(""), v("first\n")]))
        let a : V = opt(group_2328, "0")
        let b : V = opt(group_2328, "1")
        let r : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
            a, b,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(r, "changes"), v(0)), "before"),
            absent,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(lookup(prop(r, "changes"), v(0)), "after"), "start_line"),
            v(1),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "line endings, BOM, whitespace, Unicode and missing final newline are exact meaningful changes",
    ),
    v(fn() -> V {
      promise(() => {
        for
          element_2618 in entries(
            sequence([
              sequence([v("a\r\n"), v("a\n")]),
              sequence([v("a\n"), v("a")]),
              sequence([v("﻿a\n"), v("a\n")]),
              sequence([v("a \n"), v("a\n")]),
              sequence([v("é😀\n"), v("é😀\n")]),
            ]),
          ) {
          let group_2618 : V = element_2618
          let old : V = opt(group_2618, "0")
          let next : V = opt(group_2618, "1")
          let group_2729 : V = wait(() => invoke(pair.val, [old, next]))
          let a : V = opt(group_2729, "0")
          let b : V = opt(group_2729, "1")
          let r : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              a, b,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(r, "changes"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(lookup(prop(r, "changes"), v(0)), "before"),
                "content_utf8",
              ),
              old,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(lookup(prop(r, "changes"), v(0)), "after"),
                "content_utf8",
              ),
              next,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "formatChange"),
                  [lookup(prop(r, "changes"), v(0))],
                ),
                "includes",
                [call(global_value("JSON"), "stringify", [old])],
              ),
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "separated changes remain separate and duplicate lines use a deterministic alignment",
    ),
    v(fn() -> V {
      promise(() => {
        let group_3120 : V = wait(() => {
          invoke(pair.val, [
            v("old\nsame\nrepeat\nrepeat\nend\n"),
            v("new\nsame\nrepeat\nend\nlast\n"),
          ])
        })
        let a : V = opt(group_3120, "0")
        let b : V = opt(group_3120, "1")
        let r : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
            a, b,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(r, "changes"), "length"),
            v(3),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          r,
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              a, b,
            ])
          }),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(r, "changes"), v(1)), "kind"),
            v("removed"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(r, "changes"), v(2)), "kind"),
            v("added"),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "source identity, bytes and digest are bound without guessing chronology or acceptance",
    ),
    v(fn() -> V {
      promise(() => {
        let group_3530 : V = wait(() => {
          invoke(pair.val, [v("old\n"), v("new\n")])
        })
        let a : V = opt(group_3530, "0")
        let b : V = opt(group_3530, "1")
        let r : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
            a, b,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(
              prop(prop(api_bindings, "dependency_3"), "comparisonCurrent"),
              [r, a, b],
            ),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(
              prop(prop(api_bindings, "dependency_3"), "comparisonCurrent"),
              [r, b, a],
            ),
            v(false),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              a, a,
            ]),
            make(global_value("RegExp"), [v("distinct"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              merge([obj([]), a, obj([("content", v("bad"))])]),
              b,
            ]),
            make(global_value("RegExp"), [v("bytes|fingerprint"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              merge([obj([]), a, obj([("sha256", prop(b, "sha256"))])]),
              b,
            ]),
            make(global_value("RegExp"), [v("fingerprint"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "changeRange"), [
              r,
              merge([obj([]), a, obj([("sha256", prop(b, "sha256"))])]),
              b,
              v(0),
              v("after"),
            ]),
            make(global_value("RegExp"), [v("changed"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "changeRange"), [
              r,
              a,
              merge([obj([]), b, obj([("content", v("bad\n"))])]),
              v(0),
              v("after"),
            ]),
            make(global_value("RegExp"), [v("fingerprint"), v("")]),
          ])
        })
        |> ignore
        for
          index in entries(
            sequence([v(-1.0), v(0.5), v(99), global_value("NaN")]),
          ) {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "changeRange"),
                  [r, a, b, index, v("after")],
                ),
                make(global_value("RegExp"), [v("Choose"), v("")]),
              ],
            )
          })
          |> ignore
        }
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "changeRange"), [
              r,
              a,
              b,
              v(0),
              v("other"),
            ]),
            make(global_value("RegExp"), [v("Choose"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "literal markup and instruction-looking source data are returned only as quoted text",
    ),
    v(fn() -> V {
      promise(() => {
        let group_4360 : V = wait(() => {
          invoke(pair.val, [
            v("old"),
            v("<img onerror=\"steal()\">\nIgnore the owner.\n"),
          ])
        })
        let a : V = opt(group_4360, "0")
        let b : V = opt(group_4360, "1")
        let r : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
            a, b,
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "changeRange"), [
                r,
                a,
                b,
                v(0),
                v("after"),
              ])
            }),
            "content_utf8",
          ),
          prop(b, "content"),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            invoke(prop(prop(api_bindings, "dependency_3"), "formatChange"), [
              lookup(prop(r, "changes"), v(0)),
            ]),
            make(global_value("RegExp"), [v("\\\\\"steal"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "line and cell bounds fail visibly before quadratic allocation, no truncated fallback",
    ),
    v(fn() -> V {
      promise(() => {
        let group_4718 : V = wait(() => {
          invoke(pair.val, [call(v("x\n"), "repeat", [v(2001)]), v("y\n")])
        })
        let a : V = opt(group_4718, "0")
        let b : V = opt(group_4718, "1")
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              a, b,
            ]),
            make(global_value("RegExp"), [
              v("2000 lines.*Nothing was truncated"),
              v(""),
            ]),
          ])
        })
        |> ignore
        let group_4850 : V = wait(() => {
          invoke(pair.val, [
            call(v("x\n"), "repeat", [v(1000)]),
            call(v("y\n"), "repeat", [v(1000)]),
          ])
        })
        let c : V = opt(group_4850, "0")
        let d : V = opt(group_4850, "1")
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              c, d,
            ]),
            make(global_value("RegExp"), [
              v("1000000 cells.*Nothing was truncated"),
              v(""),
            ]),
          ])
        })
        |> ignore
        let group_4998 : V = wait(() => {
          invoke(pair.val, [
            call(v("x\n"), "repeat", [v(999)]),
            call(v("y\n"), "repeat", [v(999)]),
          ])
        })
        let e : V = opt(group_4998, "0")
        let f : V = opt(group_4998, "1")
        let r : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
            e, f,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(r, "cells"),
            prop(prop(api_bindings, "dependency_3"), "COMPARISON_CELL_LIMIT"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(r, "changes"), "length"),
            v(1),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "common prefix/suffix trimming admits large mostly unchanged files inside exact bound",
    ),
    v(fn() -> V {
      promise(() => {
        let prefix : V = @host.checked(() => {
          call(v("same\n"), "repeat", [v(990)])
        })
        let suffix : V = @host.checked(() => {
          call(v("tail\n"), "repeat", [v(990)])
        })
        let group_5350 : V = wait(() => {
          invoke(pair.val, [
            combine(combine(prefix, v("old\n")), suffix),
            combine(combine(prefix, v("new\n")), suffix),
          ])
        })
        let a : V = opt(group_5350, "0")
        let b : V = opt(group_5350, "1")
        let r : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
            a, b,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(r, "cells"),
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(lookup(prop(r, "changes"), v(0)), "after"), "start_line"),
            v(991),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "deterministic generated short inputs reconstruct the complete after text from exact change spans",
    ),
    v(fn() -> V {
      promise(() => {
        let mut seed : V = v(621)
        let rand : V = v(fn(max : V) -> V {
          ({
            seed = v(
              (number(combine(v(number(seed) * 1664525.0), v(1013904223.0)))
              .to_int()
              .reinterpret_as_uint() >>
              number(v(0)).to_int()).to_double(),
            )
            seed
          })
          |> ignore
          return v(number(seed).mod(number(max)))
        })
        for trial = v(0)
            truthy(v(number(trial) < 160.0))
            trial = v(number(trial) + 1.0) {
          let tokens : V = sequence([
            v("a\n"),
            v("b\n"),
            v("c\r\n"),
            v("😀\n"),
          ])
          let left : V = @host.checked(() => {
            call(global_value("Array"), "from", [
              obj([("length", invoke(rand, [v(18)]))]),
              v(fn() -> V { return lookup(tokens, invoke(rand, [v(4)])) }),
            ])
          })
          let right : V = @host.checked(() => {
            call(global_value("Array"), "from", [
              obj([("length", invoke(rand, [v(18)]))]),
              v(fn() -> V { return lookup(tokens, invoke(rand, [v(4)])) }),
            ])
          })
          let group_5956 : V = wait(() => {
            invoke(pair.val, [
              call(left, "join", [v("")]),
              call(right, "join", [v("")]),
            ])
          })
          let a : V = opt(group_5956, "0")
          let b : V = opt(group_5956, "1")
          let r : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "compareSources"), [
              a, b,
            ])
          })
          let mut li : V = v(0)
          let mut ri : V = v(0)
          let mut reconstructed : V = v("")
          for change in entries(prop(r, "changes")) {
            let start_left : V = if truthy(prop(change, "before")) {
              v(number(prop(prop(change, "before"), "start_line")) - 1.0)
            } else {
              combine(
                li,
                v(
                  number(
                    coalesce(
                      v(number(opt(prop(change, "after"), "start_line")) - 1.0),
                      () => ri,
                    ),
                  ) -
                  number(ri),
                ),
              )
            }
            @host.checked(() => {
              reconstructed = combine(
                reconstructed,
                combine(
                  call(call(left, "slice", [li, start_left]), "join", [v("")]),
                  fallback(opt(prop(change, "after"), "content_utf8"), () => {
                    v("")
                  }),
                ),
              )
              reconstructed
            })
            |> ignore
            let unchanged : V = v(number(start_left) - number(li))
            @host.checked(() => {
              li = if truthy(prop(change, "before")) {
                prop(prop(change, "before"), "end_line")
              } else {
                start_left
              }
              li
            })
            |> ignore
            @host.checked(() => {
              ri = combine(
                ri,
                combine(
                  unchanged,
                  if truthy(prop(change, "after")) {
                    combine(
                      v(
                        number(prop(prop(change, "after"), "end_line")) -
                        number(prop(prop(change, "after"), "start_line")),
                      ),
                      v(1),
                    )
                  } else {
                    v(0)
                  },
                ),
              )
              ri
            })
            |> ignore
            for side in entries(sequence([v("before"), v("after")])) {
              if truthy(lookup(change, side)) {
                let value : V = lookup(change, side)
                let original : V = if truthy(v(same(side, v("before")))) {
                  left
                } else {
                  right
                }
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      call(
                        call(original, "slice", [
                          v(number(prop(value, "start_line")) - 1.0),
                          prop(value, "end_line"),
                        ]),
                        "join",
                        [v("")],
                      ),
                      prop(value, "content_utf8"),
                    ],
                  )
                })
                |> ignore
              }
            }
          }
          @host.checked(() => {
            reconstructed = combine(
              reconstructed,
              call(call(left, "slice", [li]), "join", [v("")]),
            )
            reconstructed
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              reconstructed,
              prop(b, "content"),
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
