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
  accessor,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let csv : Ref[V] = Ref(undef())

///|
let file : Ref[V] = Ref(undef())

///|
let context : Ref[V] = Ref(undef())

///|
fn selected(arg_0 : V) -> V {
  promise(() => {
    let text : V = default_value(arg_0, () => csv.val)
    let selection : V = make(
      prop(prop(api_bindings, "dependency_4"), "TableSelection"),
      [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
            invoke(file.val, [v("table.csv"), text]),
          ])
        }),
      ],
    )
    @host.checked(() => call(selection, "add", [v("records"), v(3)])) |> ignore
    @host.checked(() => call(selection, "add", [v("records"), v(2)])) |> ignore
    @host.checked(() => call(selection, "add", [v("columns"), v(2)])) |> ignore
    @host.checked(() => call(selection, "add", [v("columns"), v(1)])) |> ignore
    return selection
  })
}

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
  put(receiver, "attributes", obj([])) |> ignore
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
#export_name("method__Node__setAttribute__2")
pub fn node_set_attribute(receiver : V, key : V, value : V) -> V {
  put(prop(receiver, "attributes"), string(key), value) |> ignore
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
#export_name("method__Node__remove__0")
pub fn node_remove(receiver : V) -> V {
  put(receiver, "isConnected", v(false)) |> ignore
  call(prop(prop(receiver, "document"), "nodes"), "delete", [
    prop(receiver, "id"),
  ])
  |> ignore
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
fn surface(arg_0 : V) -> V {
  let bind : V = default_value(arg_0, () => v(true))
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
    let node : V = call(document, "createElement", [v("div")])
    put(node, "id", id) |> ignore
    return node
  })
  let anchor : V = invoke(add, [v("claw-procedure-panel")])
  let ctx : V = invoke(add, [v("claw-procedure-context")])
  let composer : V = invoke(add, [v("claw-procedure-composer")])
  put(
    ctx,
    "textContent",
    call(global_value("JSON"), "stringify", [invoke(context.val, [])]),
  )
  |> ignore
  put(
    composer,
    "value",
    v("Compare selected work items. Do not execute formulas.\n"),
  )
  |> ignore
  let root : V = if truthy(bind) {
    invoke(prop(prop(api_bindings, "dependency_5"), "mountTableInput"), [
      document, anchor,
    ])
  } else {
    absent
  }
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-table-"), key)])
  })
  let mut epoch : V = v(0)
  let mut input_events : V = v(0)
  call(composer, "addEventListener", [
    v("input"),
    v(fn() -> V {
      return {
        let prior = input_events
        ({
          input_events = combine(input_events, v(1))
          input_events
        })
        |> ignore
        prior
      }
    }),
  ])
  |> ignore
  let ui : V = accessor(
    obj([
      ("document", document),
      ("anchor", anchor),
      ("context", ctx),
      ("composer", composer),
      ("root", root),
      ("get", get_value),
      (
        "changeAccess",
        v(fn() -> V {
          ({
            let prior = epoch
            ({
              epoch = combine(epoch, v(1))
              epoch
            })
            |> ignore
            prior
          })
          |> ignore
          undef()
        }),
      ),
      (
        "transport",
        v(fn() -> V {
          return obj([
            ("base", v(fn() -> V { return v("http://fixture") })),
            ("epoch", v(fn() -> V { return epoch })),
          ])
        }),
      ),
    ]),
    "inputEvents",
    v(fn() -> V { return input_events }),
  )
  if truthy(bind) {
    put(
      ui,
      "binding",
      invoke(prop(prop(api_bindings, "dependency_5"), "bindTableInput"), [
        document, ui,
      ]),
    )
    |> ignore
  }
  return ui
}

///|
fn import_u_i(ui : V, arg_1 : V) -> V {
  promise(() => {
    let value : V = default_value(arg_1, () => invoke(file.val, []))
    @host.checked(() => {
      put(call(ui, "get", [v("file")]), "files", sequence([value]))
    })
    |> ignore
    wait(() => call(call(ui, "get", [v("file")]), "fire", [v("change")]))
    |> ignore
    undef()
  })
}

///|
fn add_u_i(ui : V, kind : V, id : V) -> V {
  promise(() => {
    @host.checked(() => {
      put(
        call(ui, "get", [kind]),
        "value",
        invoke(global_value("String"), [id]),
      )
    })
    |> ignore
    wait(() => call(call(ui, "get", [kind]), "fire", [v("change")])) |> ignore
    wait(() => {
      call(call(ui, "get", [combine(v("add-"), kind)]), "fire", [v("click")])
    })
    |> ignore
    undef()
  })
}

///|
fn select_u_i(ui : V) -> V {
  promise(() => {
    wait(() => import_u_i(ui, undef())) |> ignore
    wait(() => add_u_i(ui, v("column"), v(2))) |> ignore
    wait(() => add_u_i(ui, v("column"), v(1))) |> ignore
    wait(() => add_u_i(ui, v("record"), v(3))) |> ignore
    wait(() => add_u_i(ui, v("record"), v(2))) |> ignore
    @host.checked(() => {
      put(
        call(ui, "get", [v("purpose")]),
        "value",
        v("Compare the exact selected notes in this order"),
      )
    })
    |> ignore
    wait(() => call(call(ui, "get", [v("purpose")]), "fire", [v("input")]))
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
  csv.val = v(
    "﻿Item,Note,Note,,Private\r\n001,\"First line\r\nsecond, line\",\"say \"\"hello\"\"\",=SUM(A1),private-A\r\n002,Later,€,  spaced  ,private-B\r\n003,Ready,😀,,private-C",
  )
  file.val = v(fn(arg_0 : V, arg_1 : V) -> V {
    let name : V = default_value(arg_0, () => v("table.csv"))
    let text : V = default_value(arg_1, () => csv.val)
    let bytes : V = call(make(global_value("TextEncoder"), []), "encode", [text])
    return obj([
      ("name", name),
      ("size", prop(bytes, "byteLength")),
      (
        "arrayBuffer",
        v(fn() -> V { promise(() => { return prop(bytes, "buffer") }) }),
      ),
    ])
  })
  context.val = v(fn() -> V {
    return obj([
      ("session_key", v("thread-A")),
      ("cwd", v("/work")),
      ("cwd_override", v("")),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "column filters combine literal exact/contains/empty predicates without coercion or incidental other-column matches",
    ),
    v(fn() -> V {
      promise(() => {
        let table : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
            invoke(file.val, [
              v("filter.csv"),
              v(
                "ID,Status,Owner,Note,Note\n001,waiting,Alex,ready,\n002,ready,Alex,waiting, \n003,waiting,Sam,ready,\n004,Waiting,Alex,waiting,\n005,waiting,Alex,\"a\nb\",",
              ),
            ]),
          ])
        })
        let filters : V = sequence([
          obj([
            ("column", v(2)),
            ("operator", v("equals")),
            ("value", v("waiting")),
          ]),
          obj([
            ("column", v(3)),
            ("operator", v("equals")),
            ("value", v("Alex")),
          ]),
        ])
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "matchingRecords"),
                  [table, v(""), filters],
                ),
                "map",
                [v(fn(row : V) -> V { return prop(row, "record_number") })],
              ),
              sequence([v(2), v(6)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "matchingRecords"),
                  [table, v("A\nB"), filters],
                ),
                "map",
                [v(fn(row : V) -> V { return prop(row, "record_number") })],
              ),
              sequence([v(6)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "matchingRecords"),
                  [
                    table,
                    v(""),
                    sequence([
                      obj([
                        ("column", v(5)),
                        ("operator", v("blank")),
                        ("value", v("ignored")),
                      ]),
                    ]),
                  ],
                ),
                "map",
                [v(fn(row : V) -> V { return prop(row, "record_number") })],
              ),
              sequence([v(2), v(4), v(5), v(6)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "matchingRecords"),
                  [
                    table,
                    v(""),
                    sequence([
                      obj([
                        ("column", v(4)),
                        ("operator", v("contains")),
                        ("value", v("a\nb")),
                      ]),
                    ]),
                  ],
                ),
                "map",
                [v(fn(row : V) -> V { return prop(row, "record_number") })],
              ),
              sequence([v(6)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_4"), "matchingRecords"),
                [
                  table,
                  v(""),
                  sequence([
                    obj([
                      ("column", v(1)),
                      ("operator", v("equals")),
                      ("value", v("1")),
                    ]),
                  ]),
                ],
              ),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_4"), "matchingRecords"),
                [
                  table,
                  v(""),
                  call(
                    sequence(
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            invoke(global_value("Array"), [v(9)]),
                          ]),
                        ),
                      ]).cast(),
                    ),
                    "map",
                    [v(fn() -> V { return lookup(filters, v(0)) })],
                  ),
                ],
              )
            }),
            make(global_value("RegExp"), [v("eight"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_4"), "matchingRecords"),
                [
                  table,
                  v(""),
                  sequence([
                    obj([
                      ("column", v(0)),
                      ("operator", v("equals")),
                      ("value", v("")),
                    ]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("column"), v("")]),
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
      "bulk selection appends new matching IDs in source order and fails atomically above the existing bound",
    ),
    v(fn() -> V {
      promise(() => {
        let selection : V = make(
          prop(prop(api_bindings, "dependency_4"), "TableSelection"),
          [
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_4"), "readTableFile"),
                [
                  invoke(file.val, [
                    v("many.csv"),
                    combine(
                      v("ID,Status\n"),
                      call(
                        call(global_value("Array"), "from", [
                          obj([("length", v(51))]),
                          v(fn(__value : V, i : V) -> V {
                            return v(
                              string(i) +
                              "," +
                              string(
                                if truthy(v(number(i) < 49.0)) {
                                  v("waiting")
                                } else {
                                  v("done")
                                },
                              ),
                            )
                          }),
                        ]),
                        "join",
                        [v("\n")],
                      ),
                    ),
                  ]),
                ],
              )
            }),
          ],
        )
        @host.checked(() => call(selection, "add", [v("records"), v(50)]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(selection, "addMatching", [
              v(""),
              sequence([
                obj([
                  ("column", v(2)),
                  ("operator", v("equals")),
                  ("value", v("waiting")),
                ]),
              ]),
            ]),
            v(48),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(selection, "records"),
              sequence(
                spread([
                  sequence([v(50)]),
                  v(
                    call(global_value("Array"), "from", [
                      call(global_value("Array"), "from", [
                        obj([("length", v(48))]),
                        v(fn(__value : V, i : V) -> V {
                          return combine(i, v(2))
                        }),
                      ]),
                    ]),
                  ),
                ]).cast(),
              ),
            ],
          )
        })
        |> ignore
        let before : V = @host.checked(() => {
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [prop(selection, "records")]),
              ),
            ]).cast(),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return call(selection, "addMatching", [v(""), sequence([])])
            }),
            make(global_value("RegExp"), [v("Nothing was added"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(selection, "records"), before],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(selection, "addMatching", [v("no match"), sequence([])]),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(selection, "addMatching", [
              v(""),
              sequence([
                obj([
                  ("column", v(2)),
                  ("operator", v("equals")),
                  ("value", v("waiting")),
                ]),
              ]),
            ]),
            v(0),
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
      "operator imports fixture, filters two columns, inspects matches, bulk-selects, and applies exact ordinary task input",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        let text : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/table-filter/work-items.csv"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        wait(() => import_u_i(ui, invoke(file.val, [v("work-items.csv"), text])))
        |> ignore
        for
          element_6719 in entries(
            sequence([
              sequence([v(2), v("waiting")]),
              sequence([v(3), v("Alex")]),
            ]),
          ) {
          let group_6719 : V = element_6719
          let column : V = opt(group_6719, "0")
          let value : V = opt(group_6719, "1")
          @host.checked(() => {
            put(
              call(ui, "get", [v("filter-column")]),
              "value",
              invoke(global_value("String"), [column]),
            )
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("filter-column")]), "fire", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            put(call(ui, "get", [v("filter-value")]), "value", value)
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("filter-value")]), "fire", [v("input")])
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("add-filter")]), "fire", [v("click")])
          })
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("matches")]), "textContent"),
            make(global_value("RegExp"), [v("^2 of 4"), v("")]),
          ])
        })
        |> ignore
        let inspected : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(call(ui, "get", [v("matching-text")]), "textContent"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(inspected, "matching_records"), "map", [
                v(fn(row : V) -> V { return prop(row, "record_number") }),
              ]),
              sequence([v(2), v(5)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              sequence([]),
            ],
          )
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("add-matches")]), "fire", [v("click")])
        })
        |> ignore
        wait(() => add_u_i(ui, v("column"), v(1))) |> ignore
        wait(() => add_u_i(ui, v("column"), v(4))) |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Summarize the waiting tasks assigned to Alex"),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("purpose")]), "fire", [v("input")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("apply")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readTablePacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "records"), "map", [
                v(fn(row : V) -> V { return prop(row, "record_number") }),
              ]),
              sequence([v(2), v(5)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "columns"), "map", [
                v(fn(column : V) -> V { return prop(column, "column_number") }),
              ]),
              sequence([v(1), v(4)]),
            ],
          )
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
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              call(global_value("JSON"), "stringify", [prop(packet, "records")]),
              make(global_value("RegExp"), [v("Alex|Sam"), v("")]),
            ],
          )
        })
        |> ignore
        let draft : V = prop(prop(ui, "composer"), "value")
        wait(() => {
          call(call(ui, "get", [v("clear-filters")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              sequence([v(2), v(5)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            draft,
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("filter-value")]), "value", v("new"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("filter-value")]), "fire", [v("input")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("apply")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(ui, "context"),
            "textContent",
            call(global_value("JSON"), "stringify", [
              merge([
                obj([]),
                invoke(context.val, []),
                obj([("session_key", v("other"))]),
              ]),
            ]),
          )
        })
        |> ignore
        @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(call(ui, "get", [v("selected-filter")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "binding"), "selection"),
            absent,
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
      "filter removal and rejected bulk action preserve selected records and composer",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => {
          import_u_i(
            ui,
            invoke(file.val, [
              v("many.csv"),
              combine(
                v("ID,Status\n"),
                call(
                  call(global_value("Array"), "from", [
                    obj([("length", v(51))]),
                    v(fn(__value : V, i : V) -> V {
                      return v(string(i) + ",waiting")
                    }),
                  ]),
                  "join",
                  [v("\n")],
                ),
              ),
            ]),
          )
        })
        |> ignore
        wait(() => add_u_i(ui, v("record"), v(3))) |> ignore
        let draft : V = prop(prop(ui, "composer"), "value")
        wait(() => {
          call(call(ui, "get", [v("add-matches")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("Nothing was added"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              sequence([v(3)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            draft,
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("filter-column")]), "value", v("1"))
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("filter-value")]), "value", v("1"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("add-filter")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("matches")]), "textContent"),
            make(global_value("RegExp"), [v("^1 of 51"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("selected-filter")]), "value", v("1"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("remove-filter")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("matches")]), "textContent"),
            make(global_value("RegExp"), [v("^51 of 51"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              sequence([v(3)]),
            ],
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
      "CSV decodes exact cells, escaped quotes, multiline CRLF and no-final-newline while retaining logical/physical positions",
    ),
    v(fn() -> V {
      promise(() => {
        let table : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
            invoke(file.val, []),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(table, "source"), "sha256"),
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "sha256"), [csv.val])
          }),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(table, "source"), "bytes"),
            invoke(prop(prop(api_bindings, "dependency_7"), "byteLength"), [
              csv.val,
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(table, "header"), "cells"),
              sequence([v("Item"), v("Note"), v("Note"), v(""), v("Private")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(table, "records"), "map", [
                v(fn(row : V) -> V {
                  return sequence([
                    prop(row, "record_number"),
                    prop(row, "start_line"),
                    prop(row, "end_line"),
                  ])
                }),
              ]),
              sequence([
                sequence([v(2), v(2), v(3)]),
                sequence([v(3), v(4), v(4)]),
                sequence([v(4), v(5), v(5)]),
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
              prop(lookup(prop(table, "records"), v(0)), "cells"),
              sequence([
                v("001"),
                v("First line\r\nsecond, line"),
                v("say \"hello\""),
                v("=SUM(A1)"),
                v("private-A"),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(prop(lookup(prop(table, "records"), v(1)), "cells"), v(3)),
            v("  spaced  "),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(prop(lookup(prop(table, "records"), v(2)), "cells"), v(2)),
            v("😀"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(prop(prop(api_bindings, "dependency_4"), "columnLabel"), [
              table,
              v(2),
            ]),
            v("Column 3: Note"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(prop(prop(api_bindings, "dependency_4"), "columnLabel"), [
              table,
              v(3),
            ]),
            v("Column 4: (blank header)"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(global_value("Object"), "isFrozen", [
              prop(lookup(prop(table, "records"), v(0)), "cells"),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "matchingRecords"),
                  [table, v("SECOND, LINE")],
                ),
                "map",
                [v(fn(row : V) -> V { return prop(row, "record_number") })],
              ),
              sequence([v(2)]),
            ],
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
      "CSV accepts empty cells and quoted headers; trailing newline is not an extra record",
    ),
    v(fn() -> V {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(
          prop(
            invoke(prop(prop(api_bindings, "dependency_4"), "parseCSV"), [
              v("\"head\nline\",\na,\n"),
            ]),
            "header",
          ),
          "cells",
        ),
        sequence([v("head\nline"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        lookup(
          prop(
            invoke(prop(prop(api_bindings, "dependency_4"), "parseCSV"), [
              v("\"head\nline\",\na,\n"),
            ]),
            "records",
          ),
          v(0),
        ),
        obj([
          ("record_number", v(2)),
          ("start_line", v(3)),
          ("end_line", v(3)),
          ("cells", sequence([v("a"), v("")])),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        lookup(
          prop(
            lookup(
              prop(
                invoke(prop(prop(api_bindings, "dependency_4"), "parseCSV"), [
                  v("header\n\n"),
                ]),
                "records",
              ),
              v(0),
            ),
            "cells",
          ),
          v(0),
        ),
        v(""),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        lookup(
          prop(
            lookup(
              prop(
                invoke(prop(prop(api_bindings, "dependency_4"), "parseCSV"), [
                  v("header\n\"a\rb\""),
                ]),
                "records",
              ),
              v(0),
            ),
            "cells",
          ),
          v(0),
        ),
        v("a\rb"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "malformed dialects and unequal widths reject atomically rather than guessing or dropping cells",
    ),
    v(fn() -> V {
      for
        bad in entries(
          sequence([
            v(""),
            v("﻿"),
            v("header\n"),
            v("a,b\nx"),
            v("a\nx,y"),
            v("a\n\"unclosed"),
            v("a\nx\"y"),
            v("a\n\"x\" y"),
            v("a\rx"),
            v("a\nx\u0000y"),
            @host.combine(
              @host.v("a\n"),
              @host.call(@host.global_value("String"), "fromCharCode", [
                @host.v(55296),
              ]),
            ),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_4"), "parseCSV"),
              [bad],
            )
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(prop(prop(api_bindings, "dependency_4"), "parseCSV"), [
            combine(
              combine(
                call(
                  call(invoke(global_value("Array"), [v(129)]), "fill", [v("h")]),
                  "join",
                  [v(",")],
                ),
                v("\n"),
              ),
              call(
                call(invoke(global_value("Array"), [v(129)]), "fill", [v("v")]),
                "join",
                [v(",")],
              ),
            ),
          ])
        }),
        make(global_value("RegExp"), [v("128"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(
            invoke(prop(prop(api_bindings, "dependency_4"), "parseCSV"), [
              combine(
                v("h\n"),
                call(
                  call(invoke(global_value("Array"), [v(2000)]), "fill", [
                    v("v"),
                  ]),
                  "join",
                  [v("\n")],
                ),
              ),
            ]),
            "records",
          ),
          "length",
        ),
        v(2000),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(prop(prop(api_bindings, "dependency_4"), "parseCSV"), [
            combine(
              v("h\n"),
              call(
                call(invoke(global_value("Array"), [v(2001)]), "fill", [v("v")]),
                "join",
                [v("\n")],
              ),
            ),
          ])
        }),
        make(global_value("RegExp"), [v("2000"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(prop(prop(api_bindings, "dependency_4"), "parseCSV"), [
            combine(v("h\n"), call(v("x"), "repeat", [v(262144)])),
          ])
        }),
        make(global_value("RegExp"), [v("256 KiB"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "file reading rejects oversize, changed lengths, invalid UTF-8, binary content and non-basename input",
    ),
    v(fn() -> V {
      promise(() => {
        let mut called : V = v(false)
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
              obj([
                ("name", v("big.csv")),
                ("size", v(262145)),
                (
                  "arrayBuffer",
                  v(fn() -> V {
                    ({
                      called = v(true)
                      called
                    })
                    |> ignore
                    undef()
                  }),
                ),
              ]),
            ]),
            make(global_value("RegExp"), [v("256 KiB"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            called,
            v(false),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
              merge([obj([]), invoke(file.val, []), obj([("size", v(2))])]),
            ]),
            make(global_value("RegExp"), [v("changed"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
              obj([
                ("name", v("bad.csv")),
                ("size", v(1)),
                (
                  "arrayBuffer",
                  v(fn() -> V {
                    promise(() => {
                      return @host.checked(() => {
                        prop(
                          call(global_value("Uint8Array"), "of", [v(255)]),
                          "buffer",
                        )
                      })
                    })
                  }),
                ),
              ]),
            ]),
            make(global_value("RegExp"), [v("UTF-8"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
              invoke(file.val, [v("bad.csv"), v("a\nx\u0000")]),
            ]),
            make(global_value("RegExp"), [v("NUL"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
              invoke(file.val, [v("../table.csv")]),
            ]),
            make(global_value("RegExp"), [v("basename"), v("")]),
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
      "ordered row/column selection preserves values and original identity while omitting private columns",
    ),
    v(fn() -> V {
      promise(() => {
        let selection : V = wait(() => selected(undef()))
        let packet : V = wait(() => {
          call(selection, "packet", [
            invoke(context.val, []),
            v("Compare these notes"),
            v(1024),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(packet, "columns"),
              sequence([
                obj([("column_number", v(2)), ("header", v("Note"))]),
                obj([("column_number", v(1)), ("header", v("Item"))]),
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
              lookup(prop(packet, "records"), v(0)),
              obj([
                ("record_number", v(3)),
                ("start_line", v(4)),
                ("end_line", v(4)),
                ("cells", sequence([v("Later"), v("002")])),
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
              prop(lookup(prop(packet, "records"), v(1)), "cells"),
              sequence([v("First line\r\nsecond, line"), v("001")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              call(global_value("JSON"), "stringify", [packet]),
              make(global_value("RegExp"), [
                v("private-A|private-B|private-C|SUM\\(A1\\)"),
                v(""),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "selected_bytes"),
            invoke(prop(prop(api_bindings, "dependency_7"), "byteLength"), [
              v("NoteItemLater002First line\r\nsecond, line001"),
            ]),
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
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "source_freshness_verified"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(selection, "move", [v("records"), v(2), v(-1.0)])
        })
        |> ignore
        @host.checked(() => {
          call(selection, "move", [v("columns"), v(1), v(-1.0)])
        })
        |> ignore
        @host.checked(() => call(selection, "remove", [v("records"), v(3)]))
        |> ignore
        let next : V = wait(() => {
          call(selection, "packet", [
            invoke(context.val, []),
            v("Revised reason"),
            v(2048),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(next, "records"), v(0)), "cells"),
              sequence([v("001"), v("First line\r\nsecond, line")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(next, "records"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return call(selection, "add", [v("records"), v(2)]) }),
            make(global_value("RegExp"), [v("Already"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return call(selection, "add", [v("columns"), v(1)]) }),
            make(global_value("RegExp"), [v("Already"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return call(selection, "add", [v("records"), v(1)]) }),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return call(selection, "add", [v("columns"), v(0)]) }),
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
      "selection limits and UTF-8 budget are enforced with no silent truncation",
    ),
    v(fn() -> V {
      promise(() => {
        let selection : V = make(
          prop(prop(api_bindings, "dependency_4"), "TableSelection"),
          [
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_4"), "readTableFile"),
                [
                  invoke(file.val, [
                    v("big.csv"),
                    combine(
                      combine(
                        call(
                          call(invoke(global_value("Array"), [v(33)]), "fill", [
                            v("h"),
                          ]),
                          "join",
                          [v(",")],
                        ),
                        v("\n"),
                      ),
                      call(
                        call(invoke(global_value("Array"), [v(51)]), "fill", [
                          call(
                            call(
                              invoke(global_value("Array"), [v(33)]),
                              "fill",
                              [v("v")],
                            ),
                            "join",
                            [v(",")],
                          ),
                        ]),
                        "join",
                        [v("\n")],
                      ),
                    ),
                  ]),
                ],
              )
            }),
          ],
        )
        for i = v(1); truthy(v(number(i) <= 32.0)); i = v(number(i) + 1.0) {
          @host.checked(() => call(selection, "add", [v("columns"), i]))
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return call(selection, "add", [v("columns"), v(33)]) }),
            make(global_value("RegExp"), [v("32"), v("")]),
          ])
        })
        |> ignore
        for i = v(2); truthy(v(number(i) <= 51.0)); i = v(number(i) + 1.0) {
          @host.checked(() => call(selection, "add", [v("records"), i]))
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return call(selection, "add", [v("records"), v(52)]) }),
            make(global_value("RegExp"), [v("50"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            call(selection, "packet", [
              invoke(context.val, []),
              v("Reason"),
              v(1024),
            ]),
            make(global_value("RegExp"), [v("budget"), v("")]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              wait(() => {
                call(selection, "packet", [
                  invoke(context.val, []),
                  v("Reason"),
                  v(2048),
                ])
              }),
              "records",
            ),
            "length",
          ),
          v(50),
        ])
        |> ignore
        for
          budget in entries(
            sequence([v(1), v(1023), v(16385), v(1024.5), global_value("NaN")]),
          ) {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                call(selection, "packet", [
                  invoke(context.val, []),
                  v("Reason"),
                  budget,
                ]),
              ],
            )
          })
          |> ignore
        }
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            call(selection, "packet", [invoke(context.val, []), v(""), v(2048)]),
          ])
        })
        |> ignore
        @host.checked(() => put(selection, "records", sequence([]))) |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            call(selection, "packet", [
              invoke(context.val, []),
              v("Reason"),
              v(2048),
            ]),
            make(global_value("RegExp"), [v("at least one"), v("")]),
          ])
        })
        |> ignore
        let unicode : V = make(
          prop(prop(api_bindings, "dependency_4"), "TableSelection"),
          [
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_4"), "readTableFile"),
                [
                  invoke(file.val, [
                    v("unicode.csv"),
                    combine(v("h\n"), call(v("€"), "repeat", [v(342)])),
                  ]),
                ],
              )
            }),
          ],
        )
        @host.checked(() => call(unicode, "add", [v("records"), v(2)]))
        |> ignore
        @host.checked(() => call(unicode, "add", [v("columns"), v(1)]))
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            call(unicode, "packet", [
              invoke(context.val, []),
              v("Reason"),
              v(1024),
            ]),
            make(global_value("RegExp"), [v("budget"), v("")]),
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
      "packet snapshot is stable across edits during hashing; changed cell/identity/claims fail validation",
    ),
    v(fn() -> V {
      promise(() => {
        let selection : V = wait(() => selected(undef()))
        let pending : V = @host.checked(() => {
          call(selection, "packet", [
            invoke(context.val, []),
            v("Reason"),
            v(2048),
          ])
        })
        @host.checked(() => call(prop(selection, "records"), "reverse", []))
        |> ignore
        @host.checked(() => call(prop(selection, "columns"), "reverse", []))
        |> ignore
        let packet : V = wait(() => pending)
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(packet, "records"), v(0)), "record_number"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(packet, "columns"), v(0)), "column_number"),
            v(2),
          ])
        })
        |> ignore
        for
          change in entries(
            sequence([
              v(fn(p : V) -> V {
                put(p, "authority_granted", v(true)) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(p, "source_freshness_verified", v(true)) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(p, "accepted_knowledge", v(true)) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(p, "token", v("no")) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(
                  prop(lookup(prop(p, "records"), v(0)), "cells"),
                  string(v(0)),
                  v("changed"),
                )
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(lookup(prop(p, "columns"), v(0)), "header", v("changed"))
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                call(prop(p, "records"), "push", [
                  lookup(prop(p, "records"), v(0)),
                ])
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                call(prop(p, "columns"), "push", [
                  lookup(prop(p, "columns"), v(0)),
                ])
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(prop(p, "source"), "sha256", v("bad")) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(prop(p, "source"), "name", v("/private/name")) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(lookup(prop(p, "records"), v(0)), "record_number", v(1))
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(lookup(prop(p, "records"), v(0)), "start_line", v(0))
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                ({
                  let prior = prop(p, "selected_bytes")
                  put(
                    p,
                    "selected_bytes",
                    combine(prop(p, "selected_bytes"), v(1)),
                  )
                  |> ignore
                  prior
                })
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                call(global_value("Reflect"), "deleteProperty", [
                  p,
                  v("purpose"),
                ])
                |> ignore
                undef()
              }),
            ]),
          ) {
          let next : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [packet])
          })
          @host.checked(() => invoke(change, [next])) |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_4"),
                    "validateTablePacket",
                  ),
                  [next],
                ),
              ],
            )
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
      "compose/reapply/remove preserves surrounding text and other packets exactly, and blocks ambiguous owned blocks",
    ),
    v(fn() -> V {
      promise(() => {
        let selection : V = wait(() => selected(undef()))
        let packet : V = wait(() => {
          call(selection, "packet", [
            invoke(context.val, []),
            v("Reason"),
            v(2048),
          ])
        })
        let draft : V = v("  Task\r\n[other packet]\r\n")
        let first : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "composeTable"), [
            draft, packet,
          ])
        })
        let suffix : V = v("\n  Later restriction  \r\n")
        let second : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "composeTable"), [
            combine(first, suffix),
            merge([obj([]), packet, obj([("purpose", v("Changed reason"))])]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              call(second, "split", [
                prop(prop(api_bindings, "dependency_4"), "BEGIN"),
              ]),
              "length",
            ),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(second, "startsWith", [draft]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(second, "endsWith", [suffix]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_4"), "readTablePacket"),
                [second],
              )
            }),
            "purpose",
          ),
          v("Changed reason"),
        ])
        |> ignore
        let removed : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "removeTable"), [
            second,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            removed,
            combine(
              call(second, "slice", [
                v(0),
                call(second, "indexOf", [
                  prop(prop(api_bindings, "dependency_4"), "BEGIN"),
                ]),
              ]),
              suffix,
            ),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "readTablePacket"),
              [removed],
            )
          }),
          absent,
        ])
        |> ignore
        for
          bad in entries(
            sequence([
              combine(draft, prop(prop(api_bindings, "dependency_4"), "BEGIN")),
              combine(draft, prop(prop(api_bindings, "dependency_4"), "END")),
              combine(first, first),
              combine(
                combine(
                  combine(
                    draft,
                    prop(prop(api_bindings, "dependency_4"), "BEGIN"),
                  ),
                  v("{}"),
                ),
                prop(prop(api_bindings, "dependency_4"), "END"),
              ),
            ]),
          ) {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "composeTable"),
                  [bad, packet],
                ),
              ],
            )
          })
          |> ignore
        }
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "composeTable"), [
              v(" "),
              packet,
            ]),
            make(global_value("RegExp"), [v("Describe"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "composeTable"), [
              call(v("x"), "repeat", [v(131072)]),
              packet,
            ]),
            make(global_value("RegExp"), [v("128 KiB"), v("")]),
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
      "production controls complete compact real CSV→inspect/filter→order/edit→preview/apply→revise→remove journey",
    ),
    v(fn() -> V {
      promise(() => {
        let csv_sample : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/table-input/work-items.csv"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        let expected : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
              make(global_value("URL"), [
                v("../../docs/examples/table-input/expected-selection.json"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
              v("utf8"),
            ])
          }),
        ])
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => {
          import_u_i(ui, invoke(file.val, [v("work-items.csv"), csv_sample]))
        })
        |> ignore
        let draft : V = prop(prop(ui, "composer"), "value")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "columns"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("query")]), "value", v("waiting"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("query")]), "fire", [v("input")]))
        |> ignore
        wait(() => add_u_i(ui, v("record"), v(3))) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("record-text")]), "textContent"),
            make(global_value("RegExp"), [v("Record|record"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("record-text")]), "textContent"),
            make(global_value("RegExp"), [v("private-owner-b"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("query")]), "value", v("multiline"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("query")]), "fire", [v("input")]))
        |> ignore
        wait(() => add_u_i(ui, v("record"), v(2))) |> ignore
        wait(() => add_u_i(ui, v("column"), v(3))) |> ignore
        wait(() => add_u_i(ui, v("column"), v(1))) |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("selected-column")]), "value", v("1"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("column-up")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v(
              "Draft a short status summary for these two records. Keep their task order.",
            ),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("purpose")]), "fire", [v("input")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            draft,
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("apply")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              prop(call(ui, "get", [v("preview-text")]), "textContent"),
              make(global_value("RegExp"), [v("private-owner"), v("")]),
            ],
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readTablePacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(packet, "columns"), prop(expected, "columns")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(packet, "records"), prop(expected, "records")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputEvents"),
            v(1),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputEvents"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("selected-record")]), "value", v("2"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("selected-record")]), "fire", [v("change")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("query")]), "value"),
            v(""),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("record-up")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Lead with the multiline record"),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("purpose")]), "fire", [v("input")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "readTablePacket"),
                    [prop(prop(ui, "composer"), "value")],
                  )
                }),
                "records",
              ),
              v(0),
            ),
            "record_number",
          ),
          v(2),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              call(prop(prop(ui, "composer"), "value"), "split", [
                prop(prop(api_bindings, "dependency_4"), "BEGIN"),
              ]),
              "length",
            ),
            v(2),
          ])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("remove-record")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("detach")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "readTablePacket"),
              [prop(prop(ui, "composer"), "value")],
            )
          }),
          absent,
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(prop(ui, "composer"), "value"), "startsWith", [draft]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        let after : V = prop(prop(ui, "composer"), "value")
        wait(() => call(call(ui, "get", [v("clear")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "binding"), "selection"),
            absent,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            after,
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
      "every authoring or composer change invalidates preview, including edit-and-restore and duplicate selections",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => select_u_i(ui)) |> ignore
        for key in entries(sequence([v("purpose"), v("budget"), v("query")])) {
          wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
          |> ignore
          wait(() => call(call(ui, "get", [key]), "fire", [v("input")]))
          |> ignore
          wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(ui, "inputEvents"),
              v(0),
            ])
          })
          |> ignore
        }
        for
          key in entries(
            sequence([
              v("record"),
              v("column"),
              v("selected-record"),
              v("selected-column"),
            ]),
          ) {
          wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
          |> ignore
          wait(() => call(call(ui, "get", [key]), "fire", [v("change")]))
          |> ignore
          wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(ui, "inputEvents"),
              v(0),
            ])
          })
          |> ignore
        }
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(prop(ui, "composer"), "fire", [v("input")])) |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputEvents"),
            v(1),
          ])
        })
        |> ignore
        wait(() => add_u_i(ui, v("record"), v(2))) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("Already"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              sequence([v(3), v(2)]),
            ],
          )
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
      "invalid import preserves an existing selection and applied draft; a valid replacement clears selection only after success",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => select_u_i(ui)) |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let draft : V = prop(prop(ui, "composer"), "value")
        let selection : V = prop(prop(ui, "binding"), "selection")
        wait(() => {
          import_u_i(ui, invoke(file.val, [v("invalid.csv"), v("a,b\nx")]))
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "binding"), "selection"),
            selection,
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
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("column count"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          import_u_i(ui, invoke(file.val, [v("next.csv"), v("New\nvalue")]))
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(prop(prop(ui, "binding"), "selection"), "table"),
                "source",
              ),
              "name",
            ),
            v("next.csv"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              sequence([]),
            ],
          )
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
      "table and focused-source production controllers coexist and invalidate each other through the ordinary composer event",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => select_u_i(ui)) |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "mountSourceBrief"), [
            prop(ui, "document"),
            prop(ui, "anchor"),
          ])
        })
        |> ignore
        let sources : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "bindSourceBrief"), [
            prop(ui, "document"),
            ui,
          ])
        })
        let get_value : V = v(fn(key : V) -> V {
          return call(prop(ui, "document"), "getElementById", [
            combine(v("claw-sources-"), key),
          ])
        })
        @host.checked(() => {
          put(
            invoke(get_value, [v("files")]),
            "files",
            sequence([
              invoke(file.val, [
                v("context.txt"),
                v("Independent note\nKeep the chosen record order.\n"),
              ]),
            ]),
          )
        })
        |> ignore
        wait(() => call(invoke(get_value, [v("files")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          put(
            invoke(get_value, [v("source")]),
            "value",
            invoke(prop(prop(api_bindings, "dependency_9"), "sourceKey"), [
              obj([("name", v("context.txt"))]),
            ]),
          )
        })
        |> ignore
        wait(() => call(invoke(get_value, [v("source")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          put(invoke(get_value, [v("start")]), "value", v("2"))
        })
        |> ignore
        @host.checked(() => put(invoke(get_value, [v("end")]), "value", v("2")))
        |> ignore
        @host.checked(() => {
          put(invoke(get_value, [v("purpose")]), "value", v("Ordering context"))
        })
        |> ignore
        wait(() => call(invoke(get_value, [v("add")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(invoke(get_value, [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(invoke(get_value, [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("apply")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "readTablePacket"),
              [prop(prop(ui, "composer"), "value")],
            )
          }),
          absent,
        ])
        |> ignore
        let source_packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "readPacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(source_packet, "excerpts"), v(0)), "content_utf8"),
            v("Keep the chosen record order.\n"),
          ])
        })
        |> ignore
        wait(() => call(invoke(get_value, [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(get_value, [v("apply")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "readPacket"), [
              prop(prop(ui, "composer"), "value"),
            ])
          }),
          source_packet,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "readTablePacket"),
                    [prop(prop(ui, "composer"), "value")],
                  )
                }),
                "records",
              ),
              v(0),
            ),
            "record_number",
          ),
          v(3),
        ])
        |> ignore
        wait(() => call(call(ui, "get", [v("detach")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "readPacket"), [
              prop(prop(ui, "composer"), "value"),
            ])
          }),
          source_packet,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "readTablePacket"),
              [prop(prop(ui, "composer"), "value")],
            )
          }),
          absent,
        ])
        |> ignore
        @host.checked(() => call(sources, "dispose", [])) |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "cancel/new-file/close/unmount/dispose/context A→B→A/access changes discard late file reads",
    ),
    v(fn() -> V {
      promise(() => {
        for
          action in entries(
            sequence([
              v("cancel"),
              v("new-file"),
              v("close"),
              v("unmount"),
              v("dispose"),
              v("context"),
              v("access"),
            ]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          wait(() => select_u_i(ui)) |> ignore
          let draft : V = prop(prop(ui, "composer"), "value")
          let original : V = prop(prop(ui, "binding"), "selection")
          let mut release : V = undef()
          put(
            call(ui, "get", [v("file")]),
            "files",
            sequence([
              merge([
                obj([]),
                invoke(file.val, [v("slow.csv")]),
                obj([
                  (
                    "arrayBuffer",
                    v(fn() -> V {
                      return make(global_value("Promise"), [
                        v(fn(resolve : V) -> V {
                          ({
                            release = v(fn() -> V {
                              promise(() => {
                                return {
                                  let arguments : FixedArray[V] = [
                                    wait(() => {
                                      call(
                                        invoke(file.val, []),
                                        "arrayBuffer",
                                        [],
                                      )
                                    }),
                                  ]
                                  @host.checked(() => invoke(resolve, arguments))
                                }
                              })
                            })
                            release
                          })
                          |> ignore
                          undef()
                        }),
                      ])
                    }),
                  ),
                ]),
              ]),
            ]),
          )
          |> ignore
          let pending : V = @host.checked(() => {
            call(call(ui, "get", [v("file")]), "fire", [v("change")])
          })
          if truthy(v(same(action, v("cancel")))) {
            wait(() => {
              call(call(ui, "get", [v("cancel")]), "fire", [v("click")])
            })
            |> ignore
          }
          if truthy(v(same(action, v("new-file")))) {
            wait(() => {
              import_u_i(ui, invoke(file.val, [v("new.csv"), v("New\nvalue")]))
            })
            |> ignore
          }
          if truthy(v(same(action, v("close")))) {
            @host.checked(() => put(prop(ui, "root"), "open", v(false)))
            |> ignore
            wait(() => call(prop(ui, "root"), "fire", [v("toggle")])) |> ignore
          }
          if truthy(v(same(action, v("unmount")))) {
            @host.checked(() => put(prop(ui, "root"), "isConnected", v(false)))
            |> ignore
          }
          if truthy(v(same(action, v("dispose")))) {
            @host.checked(() => call(prop(ui, "binding"), "dispose", []))
            |> ignore
          }
          if truthy(v(same(action, v("context")))) {
            @host.checked(() => {
              put(
                prop(ui, "context"),
                "textContent",
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    invoke(context.val, []),
                    obj([("session_key", v("B"))]),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
            @host.checked(() => {
              put(
                prop(ui, "context"),
                "textContent",
                call(global_value("JSON"), "stringify", [
                  invoke(context.val, []),
                ]),
              )
            })
            |> ignore
            @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
          }
          if truthy(v(same(action, v("access")))) {
            @host.checked(() => call(ui, "changeAccess", [])) |> ignore
            @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
          }
          wait(() => invoke(release, [])) |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(ui, "composer"), "value"),
              draft,
            ])
          })
          |> ignore
          if truthy(v(same(action, v("new-file")))) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      prop(prop(prop(ui, "binding"), "selection"), "table"),
                      "source",
                    ),
                    "name",
                  ),
                  v("new.csv"),
                ],
              )
            })
            |> ignore
          } else if truthy(
              @host.checked(() => {
                call(sequence([v("context"), v("access")]), "includes", [action])
              }),
            ) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(ui, "binding"), "selection"), absent],
              )
            })
            |> ignore
          } else {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(ui, "binding"), "selection"), original],
              )
            })
            |> ignore
          }
          @host.checked(() => call(prop(ui, "binding"), "dispose", []))
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "filtering keeps stable original IDs and every bounded matching record is reachable",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => {
          import_u_i(
            ui,
            invoke(file.val, [
              v("many.csv"),
              combine(
                v("Item\n"),
                call(
                  call(global_value("Array"), "from", [
                    obj([("length", v(2000))]),
                    v(fn(__value : V, i : V) -> V {
                      return combine(v("Value "), combine(i, v(1)))
                    }),
                  ]),
                  "join",
                  [v("\n")],
                ),
              ),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(call(ui, "get", [v("record")]), "children"), "length"),
            v(2001),
          ])
        })
        |> ignore
        wait(() => add_u_i(ui, v("record"), v(2001))) |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              sequence([v(2001)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("query")]), "value", v("no match"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("query")]), "fire", [v("input")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(call(ui, "get", [v("record")]), "children"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "records"),
              sequence([v(2001)]),
            ],
          )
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
      "preview cancellation and newer draft updates cannot apply asynchronously prepared cells",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => select_u_i(ui)) |> ignore
        let before : V = prop(prop(ui, "composer"), "value")
        let preparing : V = @host.checked(() => {
          call(call(ui, "get", [v("preview")]), "fire", [v("click")])
        })
        wait(() => call(call(ui, "get", [v("cancel")]), "fire", [v("click")]))
        |> ignore
        wait(() => preparing) |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            before,
          ])
        })
        |> ignore
        let preparing_again : V = @host.checked(() => {
          call(call(ui, "get", [v("preview")]), "fire", [v("click")])
        })
        @host.checked(() => {
          put(
            prop(ui, "composer"),
            "value",
            combine(prop(prop(ui, "composer"), "value"), v(" New restriction.")),
          )
        })
        |> ignore
        wait(() => call(prop(ui, "composer"), "fire", [v("input")])) |> ignore
        wait(() => preparing_again) |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            combine(before, v(" New restriction.")),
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
      "mount/install/dispose follows replaced Work anchors without duplicating controllers",
    ),
    v(fn() -> V {
      let previous : V = prop(global_value("globalThis"), "MutationObserver")
      let mut update : V = undef()
      let mut disconnected : V = v(false)
      put(
        global_value("globalThis"),
        "MutationObserver",
        @host.wrap_constructor(fn(args_list : V) -> V {
          let fn_value = prop(args_list, "0")
          ({
            update = fn_value
            update
          })
          |> ignore
          obj([
            ("observe", v(fn() -> V { undef() })),
            (
              "disconnect",
              v(fn() -> V {
                ({
                  disconnected = v(true)
                  disconnected
                })
                |> ignore
                undef()
              }),
            ),
          ])
        }),
      )
      |> ignore
      let attempted = wrap_exception(() => {
        let ui : V = surface(v(false))
        let stop : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "installTableInput"),
          [prop(ui, "document")],
        )
        let first : V = call(ui, "get", [v("panel")])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [first])
        |> ignore
        invoke(update, []) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          call(ui, "get", [v("panel")]),
          first,
        ])
        |> ignore
        let second_anchor : V = call(prop(ui, "document"), "createElement", [
          v("details"),
        ])
        put(second_anchor, "id", v("claw-procedure-panel")) |> ignore
        invoke(update, []) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "notEqual", [
          call(ui, "get", [v("panel")]),
          first,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(first, "isConnected"),
          v(false),
        ])
        |> ignore
        invoke(stop, []) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          disconnected,
          v(true),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          call(ui, "get", [v("panel")]),
          absent,
        ])
        |> ignore
        fallthrough
      })
      put(global_value("globalThis"), "MutationObserver", previous) |> ignore
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => return throw_value(thrown)
      }
      undef()
    }),
  ])
  |> ignore
  obj([])
}
