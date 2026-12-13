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
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let old_text : Ref[V] = Ref(undef())

///|
let new_text : Ref[V] = Ref(undef())

///|
let mapping : Ref[V] = Ref(undef())

///|
let context : Ref[V] = Ref(undef())

///|
let file : Ref[V] = Ref(undef())

///|
fn comparison(arg_0 : V, arg_1 : V, arg_2 : V) -> V {
  promise(() => {
    let a : V = default_value(arg_0, () => old_text.val)
    let b : V = default_value(arg_1, () => new_text.val)
    let mapped : V = default_value(arg_2, () => mapping.val)
    return {
      let arguments : FixedArray[V] = [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
            invoke(file.val, [v("before.csv"), a]),
          ])
        }),
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readTableFile"), [
            invoke(file.val, [v("after.csv"), b]),
          ])
        }),
        mapped,
      ]
      @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_4"), "compareTables"),
          arguments,
        )
      })
    }
  })
}

///|
fn selected() -> V {
  promise(() => {
    let selection : V = make(
      prop(prop(api_bindings, "dependency_4"), "ChangeSelection"),
      [wait(() => comparison(undef(), undef(), undef()))],
    )
    for row in entries(prop(prop(selection, "comparison"), "records")) {
      @host.checked(() => call(selection, "add", [prop(row, "id")])) |> ignore
    }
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
  put(receiver, "isConnected", v(false)) |> ignore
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
#export_name("method__Node__setConnected__1")
pub fn node_set_connected(receiver : V, value : V) -> V {
  put(receiver, "isConnected", value) |> ignore
  for child in entries(prop(receiver, "children")) {
    call(child, "setConnected", [value]) |> ignore
  }
  undef()
}

///|
#export_name("method__Node__appendChild__1")
pub fn node_append_child(receiver : V, node : V) -> V {
  call(prop(receiver, "children"), "push", [node]) |> ignore
  call(node, "setConnected", [prop(receiver, "isConnected")]) |> ignore
  undef()
}

///|
#export_name("method__Node__replaceChildren__0")
pub fn node_replace_children(receiver : V) -> V {
  for node in entries(prop(receiver, "children")) {
    call(node, "setConnected", [v(false)]) |> ignore
  }
  put(receiver, "children", sequence([])) |> ignore
  put(receiver, "value", v("")) |> ignore
  undef()
}

///|
#export_name("method__Node__insertAdjacentElement__2")
pub fn node_insert_adjacent_element(receiver : V, __value : V, node : V) -> V {
  put(receiver, "after", node) |> ignore
  call(node, "setConnected", [prop(receiver, "isConnected")]) |> ignore
  undef()
}

///|
#export_name("method__Node__remove__0")
pub fn node_remove(receiver : V) -> V {
  call(receiver, "setConnected", [v(false)]) |> ignore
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
        let node : V = call(prop(receiver, "nodes"), "get", [id])
        return if truthy(opt(node, "isConnected")) { node } else { absent }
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
    call(node, "setConnected", [v(true)]) |> ignore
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
    v("Summarize selected changes. Do not execute formulas.\n"),
  )
  |> ignore
  let root : V = if truthy(bind) {
    invoke(prop(prop(api_bindings, "dependency_5"), "mountTableChanges"), [
      document, anchor,
    ])
  } else {
    absent
  }
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-changes-"), key)])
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
            ("base", v(fn() -> V { return v("/gateway") })),
            ("epoch", v(fn() -> V { return epoch })),
          ])
        }),
      ),
      ("inputEvent", v(fn() -> V { return obj([("type", v("input"))]) })),
    ]),
    "inputEvents",
    v(fn() -> V { return input_events }),
  )
  if truthy(bind) {
    put(
      ui,
      "binding",
      invoke(prop(prop(api_bindings, "dependency_5"), "bindTableChanges"), [
        document, ui,
      ]),
    )
    |> ignore
  }
  return ui
}

///|
fn import_u_i(ui : V, side : V, value : V, arg_3 : V) -> V {
  promise(() => {
    let name : V = default_value(arg_3, () => combine(side, v(".csv")))
    @host.checked(() => {
      put(
        call(ui, "get", [combine(side, v("-file"))]),
        "files",
        sequence([invoke(file.val, [name, value])]),
      )
    })
    |> ignore
    wait(() => {
      call(call(ui, "get", [combine(side, v("-file"))]), "fire", [v("change")])
    })
    |> ignore
    undef()
  })
}

///|
fn prepare(ui : V) -> V {
  promise(() => {
    wait(() => import_u_i(ui, v("before"), old_text.val, undef())) |> ignore
    wait(() => import_u_i(ui, v("after"), new_text.val, undef())) |> ignore
    for
      element_4582 in entries(
        sequence([
          sequence([v("before-keys"), v("1")]),
          sequence([v("after-keys"), v("2")]),
          sequence([v("before-columns"), v("2,3")]),
          sequence([v("after-columns"), v("4,1")]),
        ]),
      ) {
      let group_4582 : V = element_4582
      let name : V = opt(group_4582, "0")
      let value : V = opt(group_4582, "1")
      @host.checked(() => put(call(ui, "get", [name]), "value", value))
      |> ignore
      wait(() => call(call(ui, "get", [name]), "fire", [v("input")])) |> ignore
    }
    wait(() => call(call(ui, "get", [v("compare")]), "fire", [v("click")]))
    |> ignore
    for
      row in entries(
        prop(
          prop(prop(prop(ui, "binding"), "selection"), "comparison"),
          "records",
        ),
      ) {
      @host.checked(() => {
        put(call(ui, "get", [v("record")]), "value", prop(row, "id"))
      })
      |> ignore
      wait(() => call(call(ui, "get", [v("record")]), "fire", [v("change")]))
      |> ignore
      wait(() => call(call(ui, "get", [v("add")]), "fire", [v("click")]))
      |> ignore
    }
    @host.checked(() => {
      put(
        call(ui, "get", [v("purpose")]),
        "value",
        v("Explain these selected changes"),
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
  old_text.val = v(
    "ID,Status,Note,Private\n001,waiting,\"First line\nsecond, line\",old-private\n002,ready,unchanged,private-2\n003,closed,remove,private-3\n",
  )
  new_text.val = v(
    "Memo,Item,Private,State\nunchanged,002,changed-private,ready\n\"First line\nnew line\",001,new-private,active\n=SUM(A1),004,private-4,new\n",
  )
  mapping.val = obj([
    ("beforeKeys", sequence([v(1)])),
    ("afterKeys", sequence([v(2)])),
    ("beforeColumns", sequence([v(2), v(3)])),
    ("afterColumns", sequence([v(4), v(1)])),
  ])
  context.val = v(fn() -> V {
    return obj([
      ("session_key", v("thread-A")),
      ("cwd", v("/work")),
      ("cwd_override", v("")),
    ])
  })
  file.val = v(fn(name : V, value : V) -> V {
    let bytes : V = call(make(global_value("TextEncoder"), []), "encode", [
      value,
    ])
    return obj([
      ("name", name),
      ("size", prop(bytes, "byteLength")),
      (
        "arrayBuffer",
        v(fn() -> V { promise(() => { return prop(bytes, "buffer") }) }),
      ),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "literal key matching survives reorder and header remapping; omitted-column changes are not compared",
    ),
    v(fn() -> V {
      promise(() => {
        let value : V = wait(() => comparison(undef(), undef(), undef()))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(value, "unchanged"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(value, "records"), "map", [
                v(fn(row : V) -> V {
                  return sequence([prop(row, "key"), prop(row, "kind")])
                }),
              ]),
              sequence([
                sequence([sequence([v("001")]), v("changed")]),
                sequence([sequence([v("003")]), v("removed")]),
                sequence([sequence([v("004")]), v("added")]),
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
              prop(
                prop(lookup(prop(value, "records"), v(0)), "before"),
                "cells",
              ),
              sequence([v("waiting"), v("First line\nsecond, line")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(lookup(prop(value, "records"), v(0)), "after"), "cells"),
              sequence([v("active"), v("First line\nnew line")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(value, "records"), v(0)), "before"),
              obj([
                ("record_number", v(2)),
                ("start_line", v(2)),
                ("end_line", v(3)),
                (
                  "cells",
                  sequence([v("waiting"), v("First line\nsecond, line")]),
                ),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(lookup(prop(value, "records"), v(0)), "after"),
              "record_number",
            ),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(
              prop(prop(lookup(prop(value, "records"), v(2)), "after"), "cells"),
              v(1),
            ),
            v("=SUM(A1)"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(value, "keys"),
              sequence([
                obj([
                  (
                    "before",
                    obj([("column_number", v(1)), ("header", v("ID"))]),
                  ),
                  (
                    "after",
                    obj([("column_number", v(2)), ("header", v("Item"))]),
                  ),
                ]),
              ]),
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
      "composite keys are exact and collision-free, with duplicate/blank headers and literal whitespace",
    ),
    v(fn() -> V {
      promise(() => {
        let value : V = wait(() => {
          comparison(
            v(",,Text\n\"a,b\",c,x\na,\"b,c\",y\n 01 ,z,old"),
            v(",,Text\na,\"b,c\",Y\n\"a,b\",c,x\n01,z,new"),
            obj([
              ("beforeKeys", sequence([v(1), v(2)])),
              ("afterKeys", sequence([v(1), v(2)])),
              ("beforeColumns", sequence([v(3)])),
              ("afterColumns", sequence([v(3)])),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(value, "unchanged"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(value, "records"), "map", [
                v(fn(row : V) -> V { return prop(row, "kind") }),
              ]),
              sequence([v("changed"), v("removed"), v("added")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(value, "records"), v(0)), "key"),
              sequence([v("a"), v("b,c")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              invoke(prop(prop(api_bindings, "dependency_4"), "positions"), [
                v(" 1, 3 "),
              ]),
              sequence([v(1), v(3)]),
            ],
          )
        })
        |> ignore
        for
          invalid in entries(
            sequence([
              v(""),
              v("0"),
              v("1,1"),
              v("1,,2"),
              v("-1"),
              v("1.5"),
              v("1e2"),
              v("1,"),
              v("9007199254740992"),
            ]),
          ) {
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_4"), "positions"),
                    [invalid],
                  )
                }),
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
      "blank, repeated and ambiguous keys reject instead of matching by position",
    ),
    v(fn() -> V {
      promise(() => {
        let map_value : V = obj([
          ("beforeKeys", sequence([v(1)])),
          ("afterKeys", sequence([v(1)])),
          ("beforeColumns", sequence([v(2)])),
          ("afterColumns", sequence([v(2)])),
        ])
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            comparison(v("ID,V\na,x\na,y"), v("ID,V\na,z"), map_value),
            make(global_value("RegExp"), [v("before records 2 and 3"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            comparison(v("ID,V\na,x"), v("ID,V\na,z\na,q"), map_value),
            make(global_value("RegExp"), [v("after records 2 and 3"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            comparison(v("ID,V\n ,x"), v("ID,V\na,z"), map_value),
            make(global_value("RegExp"), [v("blank key"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            comparison(
              old_text.val,
              new_text.val,
              merge([
                obj([]),
                mapping.val,
                obj([("afterKeys", sequence([v(99)]))]),
              ]),
            ),
            make(global_value("RegExp"), [v("does not exist"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            comparison(
              old_text.val,
              new_text.val,
              merge([
                obj([]),
                mapping.val,
                obj([("afterKeys", sequence([v(2), v(1)]))]),
              ]),
            ),
            make(global_value("RegExp"), [v("same nonzero"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            comparison(
              old_text.val,
              new_text.val,
              merge([
                obj([]),
                mapping.val,
                obj([("beforeColumns", sequence([v(2), v(2)]))]),
              ]),
            ),
            make(global_value("RegExp"), [v("distinct"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("unchanged tables and pure reorder produce no selectable changes"),
    v(fn() -> V {
      promise(() => {
        let value : V = wait(() => {
          comparison(
            v("ID,V\na,one\nb,two"),
            v("ID,V\nb,two\na,one"),
            obj([
              ("beforeKeys", sequence([v(1)])),
              ("afterKeys", sequence([v(1)])),
              ("beforeColumns", sequence([v(2)])),
              ("afterColumns", sequence([v(2)])),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(value, "unchanged"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(value, "records"), sequence([])],
          )
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            call(
              make(
                prop(prop(api_bindings, "dependency_4"), "ChangeSelection"),
                [value],
              ),
              "packet",
              [invoke(context.val, []), v("Explain"), v(1024)],
            ),
            make(global_value("RegExp"), [v("at least one"), v("")]),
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
      "selection preserves both original identities and only chosen keys/cells, order, literal Unicode and formulas",
    ),
    v(fn() -> V {
      promise(() => {
        let selection : V = wait(() => selected())
        @host.checked(() => {
          call(selection, "move", [
            lookup(prop(selection, "ids"), v(2)),
            v(-1.0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(selection, "remove", [lookup(prop(selection, "ids"), v(2))])
        })
        |> ignore
        let packet : V = wait(() => {
          call(selection, "packet", [
            invoke(context.val, []),
            v("Explain"),
            v(1024),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "records"), "map", [
                v(fn(row : V) -> V { return prop(row, "key") }),
              ]),
              sequence([sequence([v("001")]), sequence([v("004")])]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(
              prop(
                prop(lookup(prop(packet, "records"), v(1)), "after"),
                "cells",
              ),
              v(1),
            ),
            v("=SUM(A1)"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(packet, "before_source"), "sha256"),
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "sha256"), [
              old_text.val,
            ])
          }),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(packet, "after_source"), "sha256"),
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "sha256"), [
              new_text.val,
            ])
          }),
        ])
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              call(global_value("JSON"), "stringify", [packet]),
              make(global_value("RegExp"), [
                v(
                  "old-private|private-2|private-3|new-private|private-4|changed-private",
                ),
                v(""),
              ]),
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
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "accepted_knowledge"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return call(selection, "add", [
                lookup(prop(selection, "ids"), v(0)),
              ])
            }),
            make(global_value("RegExp"), [v("Already"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return call(selection, "add", [v("missing")]) }),
          ])
        })
        |> ignore
        let pending : V = @host.checked(() => {
          call(selection, "packet", [
            invoke(context.val, []),
            v("Captured"),
            v(1024),
          ])
        })
        @host.checked(() => call(prop(selection, "ids"), "reverse", []))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(lookup(prop(wait(() => pending), "records"), v(0)), "key"),
          sequence([v("001")]),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("byte, row and column bounds refuse without silent truncation"),
    v(fn() -> V {
      promise(() => {
        let map_value : V = obj([
          ("beforeKeys", sequence([v(1)])),
          ("afterKeys", sequence([v(1)])),
          ("beforeColumns", sequence([v(2)])),
          ("afterColumns", sequence([v(2)])),
        ])
        let changes : V = wait(() => {
          comparison(
            combine(
              v("ID,V\n"),
              call(
                call(global_value("Array"), "from", [
                  obj([("length", v(51))]),
                  v(fn(__value : V, i : V) -> V { return combine(i, v(",old")) }),
                ]),
                "join",
                [v("\n")],
              ),
            ),
            combine(
              v("ID,V\n"),
              call(
                call(global_value("Array"), "from", [
                  obj([("length", v(51))]),
                  v(fn(__value : V, i : V) -> V { return combine(i, v(",new")) }),
                ]),
                "join",
                [v("\n")],
              ),
            ),
            map_value,
          )
        })
        let selection : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_4"), "ChangeSelection"), [
            changes,
          ])
        })
        for
          row in entries(call(prop(changes, "records"), "slice", [v(0), v(50)])) {
          @host.checked(() => call(selection, "add", [prop(row, "id")]))
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return call(selection, "add", [
                prop(lookup(prop(changes, "records"), v(50)), "id"),
              ])
            }),
            make(global_value("RegExp"), [v("50"), v("")]),
          ])
        })
        |> ignore
        let unicode : V = make(
          prop(prop(api_bindings, "dependency_4"), "ChangeSelection"),
          [
            wait(() => {
              comparison(
                v("ID,V\na,x"),
                combine(v("ID,V\na,"), call(v("€"), "repeat", [v(342)])),
                map_value,
              )
            }),
          ],
        )
        @host.checked(() => {
          call(unicode, "add", [
            prop(
              lookup(prop(prop(unicode, "comparison"), "records"), v(0)),
              "id",
            ),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            call(unicode, "packet", [
              invoke(context.val, []),
              v("Explain"),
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
                call(unicode, "packet", [
                  invoke(context.val, []),
                  v("Explain"),
                  v(2048),
                ])
              }),
              "records",
            ),
            "length",
          ),
          v(1),
        ])
        |> ignore
        for
          budget in entries(
            sequence([v(1023), v(16385), v(1024.5), global_value("NaN")]),
          ) {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                call(unicode, "packet", [
                  invoke(context.val, []),
                  v("Explain"),
                  budget,
                ]),
              ],
            )
          })
          |> ignore
        }
        let wide : V = @host.checked(() => {
          combine(
            combine(
              call(
                call(global_value("Array"), "from", [
                  obj([("length", v(33))]),
                  v(fn(__value : V, i : V) -> V { return combine(v("h"), i) }),
                ]),
                "join",
                [v(",")],
              ),
              v("\n"),
            ),
            call(
              call(invoke(global_value("Array"), [v(33)]), "fill", [v("v")]),
              "join",
              [v(",")],
            ),
          )
        })
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            comparison(
              wide,
              wide,
              obj([
                ("beforeKeys", sequence([v(33)])),
                ("afterKeys", sequence([v(33)])),
                (
                  "beforeColumns",
                  call(global_value("Array"), "from", [
                    obj([("length", v(32))]),
                    v(fn(__value : V, i : V) -> V { return combine(i, v(1)) }),
                  ]),
                ),
                (
                  "afterColumns",
                  call(global_value("Array"), "from", [
                    obj([("length", v(32))]),
                    v(fn(__value : V, i : V) -> V { return combine(i, v(1)) }),
                  ]),
                ),
              ]),
            ),
            make(global_value("RegExp"), [v("32 distinct"), v("")]),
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
      "packet validation rejects tampered identities, keys, positions, claims and kinds",
    ),
    v(fn() -> V {
      promise(() => {
        let packet : V = {
          let pending_item = call(wait(() => selected()), "packet", [
            invoke(context.val, []),
            v("Explain"),
            v(2048),
          ])
          wait(() => pending_item)
        }
        for
          change in entries(
            sequence([
              v(fn(p : V) -> V {
                put(
                  prop(prop(lookup(prop(p, "records"), v(0)), "after"), "cells"),
                  string(v(0)),
                  v("tamper"),
                )
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(p, "authority_granted", v(true)) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(prop(p, "before_source"), "name", v("/private/file"))
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(prop(p, "after_source"), "sha256", v("bad")) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(p, "extra", v(true)) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(lookup(prop(p, "records"), v(0)), "kind", v("added"))
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(
                  prop(lookup(prop(p, "records"), v(0)), "before"),
                  "record_number",
                  v(1),
                )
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
                put(lookup(prop(p, "records"), v(0)), "key", sequence([v("")]))
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(
                  prop(lookup(prop(p, "key_columns"), v(0)), "after"),
                  "column_number",
                  v(99),
                )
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
                put(
                  prop(lookup(prop(p, "records"), v(0)), "after"),
                  "cells",
                  sequence([v("short")]),
                )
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
                    "validateChangesPacket",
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
      "composing/reapplying/removing changes preserves surrounding task and existing selected-table packet",
    ),
    v(fn() -> V {
      promise(() => {
        let comparison : V = wait(() => selected())
        let packet : V = wait(() => {
          call(v(comparison), "packet", [
            invoke(context.val, []),
            v("Explain"),
            v(2048),
          ])
        })
        let table : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_7"), "TableSelection"), [
            prop(prop(v(comparison), "comparison"), "before"),
          ])
        })
        @host.checked(() => call(table, "add", [v("columns"), v(1)])) |> ignore
        @host.checked(() => call(table, "add", [v("records"), v(2)])) |> ignore
        let old_packet : V = wait(() => {
          call(table, "packet", [
            invoke(context.val, []),
            v("Single table"),
            v(1024),
          ])
        })
        let original : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "composeTable"), [
            v("  Work\r\n"),
            old_packet,
          ])
        })
        let first : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "composeChanges"), [
            original, packet,
          ])
        })
        let suffix : V = v("\n Do not publish. \r\n")
        let second : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "composeChanges"), [
            combine(first, suffix),
            merge([obj([]), packet, obj([("purpose", v("Revised reason"))])]),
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
            call(second, "endsWith", [suffix]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "readTablePacket"),
              [second],
            )
          }),
          old_packet,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_4"), "readChangesPacket"),
                [second],
              )
            }),
            "purpose",
          ),
          v("Revised reason"),
        ])
        |> ignore
        let removed : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "removeChanges"), [
            second,
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "readChangesPacket"),
              [removed],
            )
          }),
          absent,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "readTablePacket"),
              [removed],
            )
          }),
          old_packet,
        ])
        |> ignore
        for
          invalid in entries(
            sequence([
              combine(
                v("Task"),
                prop(prop(api_bindings, "dependency_4"), "BEGIN"),
              ),
              combine(
                v("Task"),
                prop(prop(api_bindings, "dependency_4"), "END"),
              ),
              combine(first, first),
              combine(
                combine(
                  combine(
                    v("Task"),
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
                  prop(prop(api_bindings, "dependency_4"), "composeChanges"),
                  [invalid, packet],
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
      "mounted production journey imports, maps, compares, inspects, selects, reorders and applies exact task input",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => prepare(ui)) |> ignore
        let original : V = prop(prop(ui, "composer"), "value")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("counts")]), "textContent"),
            make(global_value("RegExp"), [
              v("1 added · 1 removed · 1 changed · 1 unchanged"),
              v(""),
            ]),
          ])
        })
        |> ignore
        let added : V = lookup(
          prop(prop(prop(ui, "binding"), "selection"), "ids"),
          v(2),
        )
        @host.checked(() => {
          put(call(ui, "get", [v("selected")]), "value", added)
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("up")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("kind")]), "value", v("changed"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("kind")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(call(ui, "get", [v("record")]), "children"), "length"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(ui, "binding"), "selection"), "ids"), "length"),
            v(3),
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
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            original,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              prop(call(ui, "get", [v("preview-text")]), "textContent"),
              make(global_value("RegExp"), [v("old-private|new-private"), v("")]),
            ],
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_4"), "readChangesPacket"),
            [prop(prop(ui, "composer"), "value")],
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "records"), "map", [
                v(fn(row : V) -> V { return prop(row, "kind") }),
              ]),
              sequence([v("changed"), v("added"), v("removed")]),
            ],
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
        wait(() => call(call(ui, "get", [v("detach")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "readChangesPacket"),
              [prop(prop(ui, "composer"), "value")],
            )
          }),
          absent,
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(ui, "binding"), "selection"), "ids"), "length"),
            v(3),
          ])
        })
        |> ignore
        let draft : V = prop(prop(ui, "composer"), "value")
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
      "mapping edits invalidate comparison; other authoring and composer events invalidate previews",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => prepare(ui)) |> ignore
        for key in entries(sequence([v("purpose"), v("budget")])) {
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
        for key in entries(sequence([v("kind"), v("record"), v("selected")])) {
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
        @host.checked(() => {
          put(
            prop(ui, "composer"),
            "value",
            combine(prop(prop(ui, "composer"), "value"), v("New restriction")),
          )
        })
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
        wait(() => {
          call(call(ui, "get", [v("before-keys")]), "fire", [v("input")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "binding"), "selection"),
            absent,
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("Compare the current"), v("")]),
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
      "invalid replacement preserves snapshots and selections; valid replacement requires new comparison",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => prepare(ui)) |> ignore
        let selection : V = prop(prop(ui, "binding"), "selection")
        let before : V = prop(prop(ui, "binding"), "before")
        let draft : V = prop(prop(ui, "composer"), "value")
        wait(() => import_u_i(ui, v("before"), v("ID,V\na"), undef())) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "binding"), "before"),
            before,
          ])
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
        wait(() => import_u_i(ui, v("after"), v("ID,V\na,b"), undef()))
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
            prop(prop(ui, "binding"), "before"),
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
      "late file reads cannot win after cancel, newer input, close, unmount, dispose, context or access changes",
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
          wait(() => prepare(ui)) |> ignore
          let old : V = prop(prop(ui, "binding"), "before")
          let draft : V = prop(prop(ui, "composer"), "value")
          let mut release : V = undef()
          put(
            call(ui, "get", [v("before-file")]),
            "files",
            sequence([
              merge([
                obj([]),
                invoke(file.val, [v("slow.csv"), old_text.val]),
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
                                        invoke(file.val, [
                                          v("slow.csv"),
                                          old_text.val,
                                        ]),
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
            call(call(ui, "get", [v("before-file")]), "fire", [v("change")])
          })
          if truthy(v(same(action, v("cancel")))) {
            wait(() => {
              call(call(ui, "get", [v("cancel")]), "fire", [v("click")])
            })
            |> ignore
          }
          if truthy(v(same(action, v("new-file")))) {
            wait(() => import_u_i(ui, v("before"), v("ID,V\na,b"), v("new.csv")))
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
                    prop(prop(prop(ui, "binding"), "before"), "source"),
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
                [prop(prop(ui, "binding"), "before"), absent],
              )
            })
            |> ignore
          } else {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(ui, "binding"), "before"), old],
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
    v("cancelled hashes and newer composer text never apply a stale preview"),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => prepare(ui)) |> ignore
        let draft : V = prop(prop(ui, "composer"), "value")
        let pending : V = @host.checked(() => {
          call(call(ui, "get", [v("preview")]), "fire", [v("click")])
        })
        wait(() => call(call(ui, "get", [v("cancel")]), "fire", [v("click")]))
        |> ignore
        wait(() => pending) |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            draft,
          ])
        })
        |> ignore
        let next : V = @host.checked(() => {
          call(call(ui, "get", [v("preview")]), "fire", [v("click")])
        })
        @host.checked(() => {
          put(
            prop(ui, "composer"),
            "value",
            combine(prop(prop(ui, "composer"), "value"), v(" New restriction")),
          )
        })
        |> ignore
        wait(() => call(prop(ui, "composer"), "fire", [v("input")])) |> ignore
        wait(() => next) |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            combine(draft, v(" New restriction")),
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
    v("all bounded changed records remain inspectable; no first-page cutoff"),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => {
          import_u_i(
            ui,
            v("before"),
            combine(
              v("ID,V\n"),
              call(
                call(global_value("Array"), "from", [
                  obj([("length", v(2000))]),
                  v(fn(__value : V, i : V) -> V { return combine(i, v(",old")) }),
                ]),
                "join",
                [v("\n")],
              ),
            ),
            undef(),
          )
        })
        |> ignore
        wait(() => {
          import_u_i(
            ui,
            v("after"),
            combine(
              v("ID,V\n"),
              call(
                call(global_value("Array"), "from", [
                  obj([("length", v(2000))]),
                  v(fn(__value : V, i : V) -> V { return combine(i, v(",new")) }),
                ]),
                "join",
                [v("\n")],
              ),
            ),
            undef(),
          )
        })
        |> ignore
        for side in entries(sequence([v("before"), v("after")])) {
          @host.checked(() => {
            put(call(ui, "get", [combine(side, v("-keys"))]), "value", v("1"))
          })
          |> ignore
          @host.checked(() => {
            put(
              call(ui, "get", [combine(side, v("-columns"))]),
              "value",
              v("2"),
            )
          })
          |> ignore
        }
        wait(() => call(call(ui, "get", [v("compare")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(call(ui, "get", [v("record")]), "children"), "length"),
            v(2001),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("record")]), "value", v("[\"1999\"]"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("add")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "ids"),
              sequence([v("[\"1999\"]")]),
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
      "mount/install/dispose tracks replacement Work anchors without duplicate controls",
    ),
    v(fn() -> V {
      let prior : V = prop(global_value("globalThis"), "MutationObserver")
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
          prop(prop(api_bindings, "dependency_5"), "installTableChanges"),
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
        let anchor : V = call(prop(ui, "document"), "createElement", [
          v("details"),
        ])
        put(anchor, "id", v("claw-procedure-panel")) |> ignore
        call(anchor, "setConnected", [v(true)]) |> ignore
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
      put(global_value("globalThis"), "MutationObserver", prior) |> ignore
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => return throw_value(thrown)
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "document ID lookup cannot see detached descendants while the CSV-change surface is constructed",
    ),
    v(fn() -> V {
      let ui : V = surface(v(false))
      let detached : V = call(prop(ui, "document"), "createElement", [
        v("details"),
      ])
      let child : V = call(prop(ui, "document"), "createElement", [v("select")])
      put(child, "id", v("detached-kind")) |> ignore
      call(detached, "appendChild", [child]) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        call(prop(ui, "document"), "getElementById", [v("detached-kind")]),
        absent,
      ])
      |> ignore
      let root : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "mountTableChanges"),
        [prop(ui, "document"), prop(ui, "anchor")],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(root, "isConnected"),
        v(true),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(call(ui, "get", [v("kind")]), "children"), "length"),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(call(ui, "get", [v("kind")]), "value"),
        v("all"),
      ])
      |> ignore
      call(root, "remove", []) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        call(ui, "get", [v("kind")]),
        absent,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "portable example files produce the documented selected change packet through production",
    ),
    v(fn() -> V {
      promise(() => {
        let before : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/table-changes/before.csv"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        let after : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/table-changes/after.csv"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        let selection : V = make(
          prop(prop(api_bindings, "dependency_4"), "ChangeSelection"),
          [wait(() => comparison(before, after, undef()))],
        )
        for row in entries(prop(prop(selection, "comparison"), "records")) {
          @host.checked(() => call(selection, "add", [prop(row, "id")]))
          |> ignore
        }
        let packet : V = wait(() => {
          call(selection, "packet", [
            invoke(context.val, []),
            v("Explain selected changes; omit private owner notes."),
            v(2048),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "records"), "map", [
                v(fn(row : V) -> V { return prop(row, "kind") }),
              ]),
              sequence([v("changed"), v("removed"), v("added")]),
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
              make(global_value("RegExp"), [v("private-owner"), v("")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(global_value("console"), "log", [
            combine(
              v("TABLE_CHANGES_SAMPLE="),
              call(global_value("JSON"), "stringify", [packet]),
            ),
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
