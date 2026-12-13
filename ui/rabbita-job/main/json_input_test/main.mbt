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
let sample : Ref[V] = Ref(undef())

///|
let file : Ref[V] = Ref(undef())

///|
let context : Ref[V] = Ref(undef())

///|
fn selection() -> V {
  promise(() => {
    let value : V = make(
      prop(prop(api_bindings, "dependency_4"), "JSONSelection"),
      [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
            invoke(file.val, []),
            v("json"),
          ])
        }),
      ],
    )
    @host.checked(() => {
      call(value, "add", [
        invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
          v(1),
          v("/items/0/id"),
        ]),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(value, "add", [
        invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
          v(1),
          v("/items/1/ready"),
        ]),
      ])
    })
    |> ignore
    return value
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
  put(composer, "value", v("Explain the selected observations.\n")) |> ignore
  let root : V = if truthy(bind) {
    invoke(prop(prop(api_bindings, "dependency_5"), "mountJSONInput"), [
      document, anchor,
    ])
  } else {
    absent
  }
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [combine(v("claw-json-"), key)])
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
      invoke(prop(prop(api_bindings, "dependency_5"), "bindJSONInput"), [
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
fn add_u_i(ui : V, pointer : V, arg_2 : V) -> V {
  promise(() => {
    let document : V = default_value(arg_2, () => v(1))
    @host.checked(() => {
      put(
        call(ui, "get", [v("node")]),
        "value",
        invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
          document, pointer,
        ]),
      )
    })
    |> ignore
    wait(() => call(call(ui, "get", [v("node")]), "fire", [v("change")]))
    |> ignore
    wait(() => call(call(ui, "get", [v("add")]), "fire", [v("click")]))
    |> ignore
    undef()
  })
}

///|
fn select_u_i(ui : V) -> V {
  promise(() => {
    wait(() => import_u_i(ui, undef())) |> ignore
    wait(() => add_u_i(ui, v("/items/0/id"), undef())) |> ignore
    wait(() => add_u_i(ui, v("/items/1/ready"), undef())) |> ignore
    @host.checked(() => {
      put(
        call(ui, "get", [v("purpose")]),
        "value",
        v(
          "Explain these selected observations without inferring missing context",
        ),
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
  sample.val = v(
    "﻿{\r\n  \"items\": [{\"id\":9007199254740993,\"ready\":true,\"note\":\"a\\nb\",\"private\":\"omitted\"},{\"id\":-0,\"ready\":false}],\r\n  \"a/b~c\":{\"\":null},\"decimal\":1.2300e+400,\"escaped\":\"\\u20ac\"\r\n}\r\n",
  )
  file.val = v(fn(arg_0 : V, arg_1 : V) -> V {
    let name : V = default_value(arg_0, () => v("tasks.json"))
    let content : V = default_value(arg_1, () => sample.val)
    let bytes : V = call(make(global_value("TextEncoder"), []), "encode", [
      content,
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
  context.val = v(fn() -> V {
    return obj([
      ("session_key", v("thread-A")),
      ("cwd", v("/work")),
      ("cwd_override", v("")),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "mounted ordered fields preview every record cell and apply exact record-major values in a flat v1 packet",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        let source : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/json-projection/record-fields.json"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        wait(() => import_u_i(ui, invoke(file.val, [v("records.json"), source])))
        |> ignore
        let draft : V = prop(prop(ui, "composer"), "value")
        wait(() => add_u_i(ui, v("/items/2/id"), undef())) |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("node")]),
            "value",
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v("/items"),
            ]),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("node")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("projection-pointer")]),
            "value",
            v("[\"/id\",\"/a~1b~0\"]"),
          )
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-pointer")]), "fire", [v("input")])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("cohort-type")]), "value", v("boolean"))
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("cohort-pointer")]), "value", v("/ready"))
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("cohort-value")]), "value", v("true"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-preview")]), "fire", [v("click")])
        })
        |> ignore
        let projected : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(call(ui, "get", [v("projection-text")]), "textContent"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(projected, "fields"), sequence([v("/id"), v("/a~1b~0")])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(projected, "records"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(projected, "excluded_records"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(projected, "missing"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(projected, "rows"), "map", [
                v(fn(row : V) -> V { return prop(row, "record_pointer") }),
              ]),
              sequence([v("/items/0"), v("/items/1"), v("/items/2")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(projected, "rows"), "map", [
                v(fn(row : V) -> V {
                  return call(prop(row, "cells"), "map", [
                    v(fn(cell : V) -> V { return prop(cell, "state") }),
                  ])
                }),
              ]),
              sequence([
                sequence([v("present"), v("null")]),
                sequence([v("present"), v("missing")]),
                sequence([v("present"), v("present")]),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(prop(lookup(prop(projected, "rows"), v(0)), "cells"), v(1)),
              "json_text",
            ),
            v("null"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(prop(lookup(prop(projected, "rows"), v(1)), "cells"), v(1)),
              "present",
            ),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(global_value("Object"), "hasOwn", [
              lookup(prop(lookup(prop(projected, "rows"), v(1)), "cells"), v(1)),
              v("json_text"),
            ]),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(prop(lookup(prop(projected, "rows"), v(0)), "cells"), v(0)),
              "json_text",
            ),
            v("9007199254740993123"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(projected, "packet_shape"),
            make(global_value("RegExp"), [v("flat"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "ids"),
              sequence([
                invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                  v(1),
                  v("/items/2/id"),
                ]),
              ]),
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
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputEvents"),
            v(0),
          ])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                call(prop(prop(ui, "binding"), "selection"), "selected", []),
                "map",
                [v(fn(value : V) -> V { return prop(value, "json_text") })],
              ),
              sequence([
                v("1.2300e+400"),
                v("9007199254740993123"),
                v("null"),
                v("-0"),
                v("\"\\u0061\""),
              ]),
            ],
          )
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-preview")]), "fire", [v("click")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(ui, "binding"), "selection"), "ids"), "length"),
            v(5),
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
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Compare exact selected record fields"),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("purpose")]), "fire", [v("input")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            draft,
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readJSONPacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "contract_version"),
            v("moonclaw.selected-json.v1"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(global_value("Object"), "hasOwn", [packet, v("records")]),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "values"), "map", [
                v(fn(value : V) -> V {
                  return sequence([
                    prop(value, "document"),
                    prop(value, "pointer"),
                    prop(value, "json_text"),
                  ])
                }),
              ]),
              sequence([
                sequence([v(1), v("/items/2/id"), v("1.2300e+400")]),
                sequence([v(1), v("/items/0/id"), v("9007199254740993123")]),
                sequence([v(1), v("/items/0/a~1b~0"), v("null")]),
                sequence([v(1), v("/items/1/id"), v("-0")]),
                sequence([v(1), v("/items/2/a~1b~0"), v("\"\\u0061\"")]),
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
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "source_freshness_verified"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              prop(prop(ui, "composer"), "value"),
              make(global_value("RegExp"), [
                v("private|not selected|ready"),
                v(""),
              ]),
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
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "mounted JSONL fields preserve document identity, chosen field order, escaped keys and missing/null gaps",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        @host.checked(() => {
          put(call(ui, "get", [v("format")]), "value", v("jsonl"))
        })
        |> ignore
        wait(() => {
          import_u_i(
            ui,
            invoke(file.val, [
              v("records.jsonl"),
              v(
                "{\"id\":9007199254740993,\"line\\nbreak\":null}\n{\"id\":2,\"line\\nbreak\":\"\\u20ac\"}\nnull\n{\"id\":3}",
              ),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("projection-mode")]), "value", v("jsonl"))
        })
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("projection-pointer")]),
            "value",
            v("[\"/line\\nbreak\",\"/id\"]"),
          )
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-preview")]), "fire", [v("click")])
        })
        |> ignore
        let projected : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(call(ui, "get", [v("projection-text")]), "textContent"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(projected, "missing"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                prop(lookup(prop(projected, "rows"), v(2)), "cells"),
                "map",
                [v(fn(cell : V) -> V { return prop(cell, "state") })],
              ),
              sequence([v("missing"), v("missing")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(prop(lookup(prop(projected, "rows"), v(1)), "cells"), v(0)),
              "pointer",
            ),
            v("/line\nbreak"),
          ])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Compare supplied fields"),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readJSONPacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "values"), "map", [
                v(fn(value : V) -> V {
                  return sequence([
                    prop(value, "document"),
                    prop(value, "json_text"),
                  ])
                }),
              ]),
              sequence([
                sequence([v(1), v("null")]),
                sequence([v(1), v("9007199254740993")]),
                sequence([v(2), v("\"\\u20ac\"")]),
                sequence([v(2), v("2")]),
                sequence([v(4), v("3")]),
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
              call(prop(packet, "values"), "map", [
                v(fn(value : V) -> V { return prop(value, "start_line") }),
              ]),
              sequence([v(1), v(1), v(2), v(2), v(4)]),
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
      "mounted multi-field duplicate/overlap, count and byte failures keep the entire selection and draft",
    ),
    v(fn() -> V {
      promise(() => {
        for
          pointers in entries(
            sequence([
              v("[\"/id\",\"/id\"]"),
              v("[\"/id\",\"/id/x\"]"),
              v("[\"\",\"/id\"]"),
              v("[\"/absent\",\"/absent\"]"),
              v("[\"/bad~2\",\"/id\"]"),
            ]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          wait(() => import_u_i(ui, undef())) |> ignore
          let draft : V = prop(prop(ui, "composer"), "value")
          wait(() => add_u_i(ui, v("/decimal"), undef())) |> ignore
          let before : V = @host.checked(() => {
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    prop(prop(prop(ui, "binding"), "selection"), "ids"),
                  ]),
                ),
              ]).cast(),
            )
          })
          @host.checked(() => {
            put(
              call(ui, "get", [v("node")]),
              "value",
              invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                v(1),
                v("/items"),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(call(ui, "get", [v("projection-pointer")]), "value", pointers)
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("projection-preview")]), "fire", [
              v("click"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(ui, "get", [v("projection-add")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(prop(prop(ui, "binding"), "selection"), "ids"), before],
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
          @host.checked(() => call(prop(ui, "binding"), "dispose", []))
          |> ignore
        }
        for kind in entries(sequence([v("count"), v("bytes"), v("parent")])) {
          let ui : V = @host.checked(() => surface(undef()))
          let source : V = @host.checked(() => {
            if truthy(v(same(kind, v("count")))) {
              combine(
                combine(
                  v("["),
                  call(
                    call(invoke(global_value("Array"), [v(17)]), "fill", [
                      v("{\"id\":1,\"note\":null}"),
                    ]),
                    "join",
                    [v(",")],
                  ),
                ),
                v("]"),
              )
            } else {
              combine(
                combine(
                  v("[{\"id\":1,\"note\":\""),
                  call(v("é"), "repeat", [v(510)]),
                ),
                v("\"},{\"id\":2,\"note\":null}]"),
              )
            }
          })
          wait(() => {
            import_u_i(ui, invoke(file.val, [v("bounded.json"), source]))
          })
          |> ignore
          wait(() => {
            add_u_i(
              ui,
              if truthy(v(same(kind, v("parent")))) {
                v("/1")
              } else {
                v("/1/id")
              },
              undef(),
            )
          })
          |> ignore
          let prior : V = @host.checked(() => {
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    prop(prop(prop(ui, "binding"), "selection"), "ids"),
                  ]),
                ),
              ]).cast(),
            )
          })
          let draft : V = prop(prop(ui, "composer"), "value")
          @host.checked(() => {
            put(
              call(ui, "get", [v("node")]),
              "value",
              invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                v(1),
                v(""),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(ui, "get", [v("projection-pointer")]),
              "value",
              v("[\"/id\",\"/note\"]"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(call(ui, "get", [v("budget")]), "value", v("1024"))
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("projection-preview")]), "fire", [
              v("click"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(ui, "get", [v("status")]), "textContent"),
              if truthy(v(same(kind, v("count")))) {
                make(global_value("RegExp"), [v("32 selected"), v("")])
              } else if truthy(v(same(kind, v("bytes")))) {
                make(global_value("RegExp"), [v("byte budget"), v("")])
              } else {
                make(global_value("RegExp"), [v("overlaps"), v("")])
              },
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(prop(prop(ui, "binding"), "selection"), "ids"), prior],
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
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(ui, "inputEvents"),
              v(0),
            ])
          })
          |> ignore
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
      "mounted multi-field previews refuse stale field, selection, composer, import and scope changes",
    ),
    v(fn() -> V {
      promise(() => {
        for
          change in entries(
            sequence([
              v("field"),
              v("silent-field"),
              v("field-reorder"),
              v("silent-draft"),
              v("draft-event"),
              v("silent-budget"),
              v("silent-purpose"),
              v("selection"),
              v("import"),
              v("bad-import"),
              v("context"),
              v("access"),
              v("cancel"),
              v("close"),
            ]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          wait(() => import_u_i(ui, undef())) |> ignore
          @host.checked(() => {
            put(
              call(ui, "get", [v("node")]),
              "value",
              invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                v(1),
                v("/items"),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(ui, "get", [v("projection-pointer")]),
              "value",
              v("[\"/id\",\"/ready\"]"),
            )
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("projection-preview")]), "fire", [
              v("click"),
            ])
          })
          |> ignore
          if truthy(v(same(change, v("field")))) {
            wait(() => {
              call(call(ui, "get", [v("projection-pointer")]), "fire", [
                v("input"),
              ])
            })
            |> ignore
          }
          if truthy(v(same(change, v("silent-field")))) {
            @host.checked(() => {
              put(
                call(ui, "get", [v("projection-pointer")]),
                "value",
                v("[\"/id\",\"/note\"]"),
              )
            })
            |> ignore
          }
          if truthy(v(same(change, v("field-reorder")))) {
            @host.checked(() => {
              put(
                call(ui, "get", [v("projection-pointer")]),
                "value",
                v("[\"/ready\",\"/id\"]"),
              )
            })
            |> ignore
          }
          if truthy(v(same(change, v("silent-draft")))) {
            @host.checked(() => {
              put(
                prop(ui, "composer"),
                "value",
                combine(
                  prop(prop(ui, "composer"), "value"),
                  v(" Keep restrictions."),
                ),
              )
            })
            |> ignore
          }
          if truthy(v(same(change, v("draft-event")))) {
            wait(() => call(prop(ui, "composer"), "fire", [v("input")]))
            |> ignore
          }
          if truthy(v(same(change, v("silent-budget")))) {
            @host.checked(() => {
              put(call(ui, "get", [v("budget")]), "value", v("1024"))
            })
            |> ignore
          }
          if truthy(v(same(change, v("silent-purpose")))) {
            @host.checked(() => {
              put(call(ui, "get", [v("purpose")]), "value", v("New purpose"))
            })
            |> ignore
          }
          if truthy(v(same(change, v("selection")))) {
            @host.checked(() => {
              call(prop(prop(ui, "binding"), "selection"), "add", [
                invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                  v(1),
                  v("/decimal"),
                ]),
              ])
            })
            |> ignore
          }
          if truthy(v(same(change, v("import")))) {
            wait(() => {
              import_u_i(ui, invoke(file.val, [v("new.json"), v("[]")]))
            })
            |> ignore
          }
          if truthy(v(same(change, v("bad-import")))) {
            wait(() => import_u_i(ui, invoke(file.val, [v("bad.json"), v("{")])))
            |> ignore
          }
          if truthy(v(same(change, v("context")))) {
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
          }
          if truthy(v(same(change, v("access")))) {
            @host.checked(() => call(ui, "changeAccess", [])) |> ignore
          }
          if truthy(v(same(change, v("cancel")))) {
            wait(() => {
              call(call(ui, "get", [v("cancel")]), "fire", [v("click")])
            })
            |> ignore
          }
          if truthy(v(same(change, v("close")))) {
            @host.checked(() => put(prop(ui, "root"), "open", v(false)))
            |> ignore
            wait(() => call(prop(ui, "root"), "fire", [v("toggle")])) |> ignore
          }
          let draft : V = prop(prop(ui, "composer"), "value")
          wait(() => {
            call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              fallback(
                opt(
                  opt(prop(prop(ui, "binding"), "selection"), "ids"),
                  "length",
                ),
                () => v(0),
              ),
              if truthy(v(same(change, v("selection")))) {
                v(1)
              } else {
                v(0)
              },
              change,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(ui, "composer"), "value"),
              draft,
              change,
            ])
          })
          |> ignore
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
      "mounted task packet preview refuses silent ordered-field, budget, purpose and selection edits",
    ),
    v(fn() -> V {
      promise(() => {
        for
          change in entries(
            sequence([v("fields"), v("budget"), v("purpose"), v("selection")]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          wait(() => select_u_i(ui)) |> ignore
          let draft : V = prop(prop(ui, "composer"), "value")
          wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
          |> ignore
          if truthy(v(same(change, v("fields")))) {
            @host.checked(() => {
              put(
                call(ui, "get", [v("projection-pointer")]),
                "value",
                v("[\"/id\",\"/ready\"]"),
              )
            })
            |> ignore
          }
          if truthy(v(same(change, v("budget")))) {
            @host.checked(() => {
              put(call(ui, "get", [v("budget")]), "value", v("1024"))
            })
            |> ignore
          }
          if truthy(v(same(change, v("purpose")))) {
            @host.checked(() => {
              put(call(ui, "get", [v("purpose")]), "value", v("Changed reason"))
            })
            |> ignore
          }
          if truthy(v(same(change, v("selection")))) {
            @host.checked(() => {
              call(prop(prop(ui, "binding"), "selection"), "add", [
                invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                  v(1),
                  v("/decimal"),
                ]),
              ])
            })
            |> ignore
          }
          wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(ui, "composer"), "value"),
              draft,
              change,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(ui, "inputEvents"),
              v(0),
            ])
          })
          |> ignore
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
      "mounted typed cohort narrows forty records and applies only chosen exact fields to ordinary draft",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        let source : V = @host.checked(() => {
          combine(
            combine(
              v("["),
              call(
                call(global_value("Array"), "from", [
                  obj([("length", v(40))]),
                  v(fn(__value : V, i : V) -> V {
                    return combine(
                      combine(
                        combine(
                          combine(
                            v("{\"status\":"),
                            if truthy(v(same(v(number(i).mod(10.0)), v(0)))) {
                              v("\"\\u0072eady\"")
                            } else {
                              v("\"later\"")
                            },
                          ),
                          v(",\"id\":"),
                        ),
                        if truthy(v(same(i, v(0)))) {
                          v("9007199254740993123")
                        } else {
                          i
                        },
                      ),
                      v(",\"private\":\"omitted\"}"),
                    )
                  }),
                ]),
                "join",
                [v(",")],
              ),
            ),
            v("]"),
          )
        })
        wait(() => import_u_i(ui, invoke(file.val, [v("cohort.json"), source])))
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("node")]),
            "value",
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v(""),
            ]),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("node")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("projection-pointer")]), "value", v("/id"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-pointer")]), "fire", [v("input")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-preview")]), "fire", [v("click")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("32 selected"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(prop(prop(ui, "binding"), "selection"), "ids"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("cohort-type")]), "value", v("string"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("cohort-type")]), "fire", [v("change")])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("cohort-pointer")]), "value", v("/status"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("cohort-pointer")]), "fire", [v("input")])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("cohort-value")]), "value", v("\"ready\""))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("cohort-value")]), "fire", [v("input")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-preview")]), "fire", [v("click")])
        })
        |> ignore
        let preview : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(call(ui, "get", [v("projection-text")]), "textContent"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(preview, "total_records"),
            v(40),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(preview, "records"),
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(preview, "excluded_records"),
            v(36),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(preview, "rows"), "map", [
                v(fn(row : V) -> V { return prop(row, "record_pointer") }),
              ]),
              sequence([v("/0"), v("/10"), v("/20"), v("/30")]),
            ],
          )
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Inspect ready identifiers"),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("purpose")]), "fire", [v("input")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readJSONPacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "values"), "map", [
                v(fn(value : V) -> V { return prop(value, "json_text") }),
              ]),
              sequence([v("9007199254740993123"), v("10"), v("20"), v("30")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              prop(prop(ui, "composer"), "value"),
              make(global_value("RegExp"), [v("private|omitted|status"), v("")]),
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
        wait(() => call(call(ui, "get", [v("clear")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("cohort-type")]), "value"),
            v("all"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("cohort-value")]), "value"),
            v(""),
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
      "mounted cohort fields invalidate previews, including silent changes, and reject wrong types",
    ),
    v(fn() -> V {
      promise(() => {
        for
          key in entries(
            sequence([v("cohort-type"), v("cohort-pointer"), v("cohort-value")]),
          ) {
          for silent in entries(sequence([v(false), v(true)])) {
            let ui : V = @host.checked(() => surface(undef()))
            wait(() => import_u_i(ui, undef())) |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [v("node")]),
                "value",
                invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                  v(1),
                  v("/items"),
                ]),
              )
            })
            |> ignore
            wait(() => call(call(ui, "get", [v("node")]), "fire", [v("change")]))
            |> ignore
            @host.checked(() => {
              put(call(ui, "get", [v("projection-pointer")]), "value", v("/id"))
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "get", [v("cohort-type")]), "value", v("boolean"))
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "get", [v("cohort-pointer")]), "value", v("/ready"))
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "get", [v("cohort-value")]), "value", v("true"))
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("projection-preview")]), "fire", [
                v("click"),
              ])
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "get", [key]),
                "value",
                if truthy(v(same(key, v("cohort-type")))) {
                  v("null")
                } else if truthy(v(same(key, v("cohort-pointer")))) {
                  v("/id")
                } else {
                  v("false")
                },
              )
            })
            |> ignore
            if truthy(v(!truthy(silent))) {
              wait(() => {
                call(call(ui, "get", [key]), "fire", [
                  if truthy(v(same(key, v("cohort-type")))) {
                    v("change")
                  } else {
                    v("input")
                  },
                ])
              })
              |> ignore
            }
            wait(() => {
              call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [
                  prop(prop(prop(ui, "binding"), "selection"), "ids"),
                  sequence([]),
                  key,
                ],
              )
            })
            |> ignore
            @host.checked(() => call(prop(ui, "binding"), "dispose", []))
            |> ignore
          }
        }
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => import_u_i(ui, undef())) |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("node")]),
            "value",
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v("/items"),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("cohort-type")]), "value", v("number"))
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("cohort-value")]), "value", v("\"1\""))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-preview")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("matching the chosen type"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("projection-add")]), "disabled"),
            v(true),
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
      "mounted array projection previews missing fields then places exact selected fields in the ordinary task",
    ),
    v(fn() -> V {
      promise(() => {
        let source : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/json-projection/work-items.json"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => {
          import_u_i(ui, invoke(file.val, [v("work-items.json"), source]))
        })
        |> ignore
        let before : V = prop(prop(ui, "composer"), "value")
        @host.checked(() => {
          put(
            call(ui, "get", [v("node")]),
            "value",
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v("/items"),
            ]),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("node")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("projection-pointer")]),
            "value",
            v("/details/amount"),
          )
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-pointer")]), "fire", [v("input")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-preview")]), "fire", [v("click")])
        })
        |> ignore
        let preview : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(call(ui, "get", [v("projection-text")]), "textContent"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(preview, "records"),
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(preview, "matched"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(preview, "missing"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(prop(prop(ui, "binding"), "selection"), "ids"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            before,
          ])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(ui, "binding"), "selection"), "ids"), "length"),
            v(3),
          ])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(ui, "binding"), "selection"), "ids"), "length"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Compare the supplied amounts, retaining missing context"),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("purpose")]), "fire", [v("input")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readJSONPacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "values"), "map", [
                v(fn(value : V) -> V { return prop(value, "json_text") }),
              ]),
              sequence([v("1.2300e+02"), v("9007199254740993123"), v("null")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              prop(prop(ui, "composer"), "value"),
              make(global_value("RegExp"), [v("private-owner"), v("")]),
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
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(packet, "authority_granted"),
            v(false),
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
      "mounted JSONL projection handles missing fields and blank relative pointer explicitly",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        @host.checked(() => {
          put(call(ui, "get", [v("format")]), "value", v("jsonl"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("format")]), "fire", [v("change")]))
        |> ignore
        wait(() => {
          import_u_i(
            ui,
            invoke(file.val, [
              v("items.jsonl"),
              v("{\"id\":1}\nnull\n{\"id\":2}"),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("projection-mode")]), "value", v("jsonl"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-mode")]), "fire", [v("change")])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("projection-pointer")]), "value", v("/id"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-pointer")]), "fire", [v("input")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-preview")]), "fire", [v("click")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "ids"),
              sequence([
                invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                  v(1),
                  v("/id"),
                ]),
                invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                  v(3),
                  v("/id"),
                ]),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("projection-pointer")]), "value", v(""))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-pointer")]), "fire", [v("input")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-preview")]), "fire", [v("click")])
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("overlaps"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(ui, "binding"), "selection"), "ids"), "length"),
            v(2),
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
      "projected cohorts cannot apply after changed fields, draft, import, context, cancel or close",
    ),
    v(fn() -> V {
      promise(() => {
        for
          change in entries(
            sequence([
              v("field-input"),
              v("silent-field"),
              v("query"),
              v("draft"),
              v("import"),
              v("context"),
              v("access"),
              v("cancel"),
              v("close"),
            ]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          wait(() => import_u_i(ui, undef())) |> ignore
          @host.checked(() => {
            put(
              call(ui, "get", [v("node")]),
              "value",
              invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                v(1),
                v("/items"),
              ]),
            )
          })
          |> ignore
          wait(() => call(call(ui, "get", [v("node")]), "fire", [v("change")]))
          |> ignore
          @host.checked(() => {
            put(call(ui, "get", [v("cohort-type")]), "value", v("boolean"))
          })
          |> ignore
          @host.checked(() => {
            put(call(ui, "get", [v("cohort-pointer")]), "value", v("/ready"))
          })
          |> ignore
          @host.checked(() => {
            put(call(ui, "get", [v("cohort-value")]), "value", v("true"))
          })
          |> ignore
          @host.checked(() => {
            put(call(ui, "get", [v("projection-pointer")]), "value", v("/id"))
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("projection-pointer")]), "fire", [
              v("input"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(ui, "get", [v("projection-preview")]), "fire", [
              v("click"),
            ])
          })
          |> ignore
          if truthy(v(same(change, v("field-input")))) {
            wait(() => {
              call(call(ui, "get", [v("projection-pointer")]), "fire", [
                v("input"),
              ])
            })
            |> ignore
          }
          if truthy(v(same(change, v("silent-field")))) {
            @host.checked(() => {
              put(
                call(ui, "get", [v("projection-pointer")]),
                "value",
                v("/ready"),
              )
            })
            |> ignore
          }
          if truthy(v(same(change, v("query")))) {
            wait(() => call(call(ui, "get", [v("query")]), "fire", [v("input")]))
            |> ignore
          }
          if truthy(v(same(change, v("draft")))) {
            wait(() => call(prop(ui, "composer"), "fire", [v("input")]))
            |> ignore
          }
          if truthy(v(same(change, v("import")))) {
            wait(() => {
              import_u_i(ui, invoke(file.val, [v("new.json"), v("[]")]))
            })
            |> ignore
          }
          if truthy(v(same(change, v("context")))) {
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
          }
          if truthy(v(same(change, v("access")))) {
            @host.checked(() => call(ui, "changeAccess", [])) |> ignore
            @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
          }
          if truthy(v(same(change, v("cancel")))) {
            wait(() => {
              call(call(ui, "get", [v("cancel")]), "fire", [v("click")])
            })
            |> ignore
          }
          if truthy(v(same(change, v("close")))) {
            @host.checked(() => put(prop(ui, "root"), "open", v(false)))
            |> ignore
            wait(() => call(prop(ui, "root"), "fire", [v("toggle")])) |> ignore
          }
          wait(() => {
            call(call(ui, "get", [v("projection-add")]), "fire", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              fallback(
                opt(
                  opt(prop(prop(ui, "binding"), "selection"), "ids"),
                  "length",
                ),
                () => v(0),
              ),
              v(0),
              change,
            ])
          })
          |> ignore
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
      "exact JSON selection retains large numeric lexemes, escapes, types, physical spans and RFC6901 paths",
    ),
    v(fn() -> V {
      promise(() => {
        let snapshot : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
            invoke(file.val, []),
            v("json"),
          ])
        })
        let mut find : V = undef()
        find = v(fn(pointer : V) -> V {
          return call(prop(snapshot, "nodes"), "find", [
            v(fn(value : V) -> V {
              return v(same(prop(value, "pointer"), pointer))
            }),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(snapshot, "source"), "sha256"),
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_8"), "sha256"), [
              sample.val,
            ])
          }),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(snapshot, "documents"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("/items/0/id")]), "json_text"),
            v("9007199254740993"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("/items/1/id")]), "json_text"),
            v("-0"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("/decimal")]), "json_text"),
            v("1.2300e+400"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("/escaped")]), "json_text"),
            v("\"\\u20ac\""),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("/a~1b~0c/")]), "json_text"),
            v("null"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("/a~1b~0c/")]), "type"),
            v("null"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("/items/0/note")]), "json_text"),
            v("\"a\\nb\""),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("/items/0/id")]), "start_line"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("")]), "start_line"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(invoke(find, [v("")]), "end_line"),
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(global_value("Object"), "isFrozen", [invoke(find, [v("")])]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
                    [v("\"😀\"")],
                  ),
                  "nodes",
                ),
                v(0),
              ),
              "type",
            ),
            v("string"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
                    [v("[]")],
                  ),
                  "nodes",
                ),
                v(0),
              ),
              "type",
            ),
            v("array"),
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
      "JSON Lines gives each physical document a separate root and never guesses the format",
    ),
    v(fn() -> V {
      let lines : V = v("﻿{\"id\":1}\r\n{\"id\":2}\nnull\n")
      let result_value : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
        [lines, v("jsonl")],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(result_value, "documents"),
        v(3),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          call(prop(result_value, "nodes"), "filter", [
            v(fn(value : V) -> V {
              return v(same(prop(value, "pointer"), v("")))
            }),
          ]),
          "map",
          [
            v(fn(value : V) -> V {
              return sequence([
                prop(value, "document"),
                prop(value, "start_line"),
                prop(value, "json_text"),
              ])
            }),
          ],
        ),
        sequence([
          sequence([v(1), v(1), v("{\"id\":1}")]),
          sequence([v(2), v(2), v("{\"id\":2}")]),
          sequence([v(3), v(3), v("null")]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
            [lines, v("json")],
          )
        }),
        make(global_value("RegExp"), [v("Unexpected content"), v("")]),
      ])
      |> ignore
      for
        invalid in entries(
          sequence([
            v("\n{}"),
            v("{}\n\n{}"),
            v("{}\n\n"),
            v("{\n\"id\":1\n}"),
            v(""),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
              [invalid, v("jsonl")],
            )
          }),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "strict grammar rejects ambiguity, lossy Unicode and non-JSON syntax without partial results",
    ),
    v(fn() -> V {
      for
        bad in entries(
          sequence([
            v(""),
            v(" "),
            v("{} {}"),
            v("{\"x\":1,\"x\":2}"),
            v("{\"a\":1,\"\\u0061\":2}"),
            v("[1,]"),
            v("{\"x\":1,}"),
            v("{x:1}"),
            v("NaN"),
            v("Infinity"),
            v("01"),
            v("+1"),
            v("1."),
            v("1e"),
            v("truefalse"),
            v("\"\\uD800\""),
            @host.combine(
              @host.v("\""),
              @host.combine(
                @host.call(@host.global_value("String"), "fromCharCode", [
                  @host.v(57343),
                ]),
                @host.v("\""),
              ),
            ),
            v("\"a\nb\""),
            v("\"\\q\""),
            v("/*c*/{}"),
            v("{\"a\":}"),
            v("["),
            v("\"a"),
            v("{}\u0000"),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
              [bad],
            )
          }),
          bad,
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
              [v("{\"__proto__\":{\"polluted\":true},\"constructor\":0}")],
            ),
            "nodes",
          ),
          "length",
        ),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(obj([]), "polluted"),
        undef(),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "depth, node, document, path and byte bounds reject instead of truncating",
    ),
    v(fn() -> V {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
              [
                combine(
                  combine(call(v("["), "repeat", [v(32)]), v("0")),
                  call(v("]"), "repeat", [v(32)]),
                ),
              ],
            ),
            "nodes",
          ),
          "length",
        ),
        v(33),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
            [
              combine(
                combine(call(v("["), "repeat", [v(33)]), v("0")),
                call(v("]"), "repeat", [v(33)]),
              ),
            ],
          )
        }),
        make(global_value("RegExp"), [v("32 levels"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
              [
                combine(
                  combine(
                    v("["),
                    call(
                      call(invoke(global_value("Array"), [v(4095)]), "fill", [
                        v("0"),
                      ]),
                      "join",
                      [v(",")],
                    ),
                  ),
                  v("]"),
                ),
              ],
            ),
            "nodes",
          ),
          "length",
        ),
        v(4096),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
            [
              combine(
                combine(
                  v("["),
                  call(
                    call(invoke(global_value("Array"), [v(4096)]), "fill", [
                      v("0"),
                    ]),
                    "join",
                    [v(",")],
                  ),
                ),
                v("]"),
              ),
            ],
          )
        }),
        make(global_value("RegExp"), [v("4096"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_4"), "parseJSONSource"), [
            call(
              call(invoke(global_value("Array"), [v(1000)]), "fill", [v("null")]),
              "join",
              [v("\n")],
            ),
            v("jsonl"),
          ]),
          "documents",
        ),
        v(1000),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
            [
              call(
                call(invoke(global_value("Array"), [v(1001)]), "fill", [
                  v("null"),
                ]),
                "join",
                [v("\n")],
              ),
              v("jsonl"),
            ],
          )
        }),
        make(global_value("RegExp"), [v("1000"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
            [
              combine(
                combine(v("{\""), call(v("a"), "repeat", [v(4096)])),
                v("\":0}"),
              ),
            ],
          )
        }),
        make(global_value("RegExp"), [v("pointer"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_4"), "parseJSONSource"),
            [
              combine(
                combine(v("\""), call(v("x"), "repeat", [v(262144)])),
                v("\""),
              ),
            ],
          )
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
      "file validation rejects invalid UTF8, changed lengths and non-basename input before adoption",
    ),
    v(fn() -> V {
      promise(() => {
        let mut read : V = v(false)
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
              obj([
                ("name", v("large.json")),
                ("size", v(262145)),
                (
                  "arrayBuffer",
                  v(fn() -> V {
                    ({
                      read = v(true)
                      read
                    })
                    |> ignore
                    undef()
                  }),
                ),
              ]),
              v("json"),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            read,
            v(false),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
              merge([obj([]), invoke(file.val, []), obj([("size", v(1))])]),
              v("json"),
            ]),
            make(global_value("RegExp"), [v("changed"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
              obj([
                ("name", v("bad.json")),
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
              v("json"),
            ]),
            make(global_value("RegExp"), [v("UTF-8"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
              invoke(file.val, [v("../data.json")]),
              v("json"),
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
      "ordered selection omits unselected siblings and parent-child overlap without conflating JSONL documents",
    ),
    v(fn() -> V {
      promise(() => {
        let selected : V = wait(() => selection())
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return call(selected, "add", [
                invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                  v(1),
                  v("/items"),
                ]),
              ])
            }),
            make(global_value("RegExp"), [v("overlap"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return call(selected, "add", [
                invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                  v(1),
                  v("/items/0/id"),
                ]),
              ])
            }),
            make(global_value("RegExp"), [v("Already"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(selected, "move", [
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v("/items/1/ready"),
            ]),
            v(-1.0),
          ])
        })
        |> ignore
        let packet : V = wait(() => {
          call(selected, "packet", [
            invoke(context.val, []),
            v("Review only these"),
            v(1024),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "values"), "map", [
                v(fn(value : V) -> V { return prop(value, "json_text") }),
              ]),
              sequence([v("false"), v("9007199254740993")]),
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
              make(global_value("RegExp"), [v("omitted|private"), v("")]),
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
          call(selected, "remove", [
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v("/items/1/ready"),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(selected, "ids"), "length"),
            v(1),
          ])
        })
        |> ignore
        let jsonl : V = make(
          prop(prop(api_bindings, "dependency_4"), "JSONSelection"),
          [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
                invoke(file.val, [v("runs.jsonl"), v("{\"x\":0}\n{\"x\":1}")]),
                v("jsonl"),
              ])
            }),
          ],
        )
        @host.checked(() => {
          call(jsonl, "add", [
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(2),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(jsonl, "add", [
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v("/x"),
            ]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              wait(() => {
                call(jsonl, "packet", [
                  invoke(context.val, []),
                  v("Compare"),
                  v(1024),
                ])
              }),
              "values",
            ),
            "length",
          ),
          v(2),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "selection packet validates fields, claimed types/spans, hashes, budget and context",
    ),
    v(fn() -> V {
      promise(() => {
        let packet : V = {
          let pending_item = call(wait(() => selection()), "packet", [
            invoke(context.val, []),
            v("Reason"),
            v(1024),
          ])
          wait(() => pending_item)
        }
        for
          change in entries(
            sequence([
              v(fn(p : V) -> V {
                put(p, "extra", v(true)) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(p, "authority_granted", v(true)) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(prop(p, "source"), "format", v("yaml")) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(lookup(prop(p, "values"), v(0)), "type", v("string"))
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(lookup(prop(p, "values"), v(0)), "json_text", v("0"))
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(lookup(prop(p, "values"), v(0)), "pointer", v("/bad~2"))
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                ({
                  let prior = prop(lookup(prop(p, "values"), v(0)), "end_line")
                  put(
                    lookup(prop(p, "values"), v(0)),
                    "end_line",
                    combine(
                      prop(lookup(prop(p, "values"), v(0)), "end_line"),
                      v(1),
                    ),
                  )
                  |> ignore
                  prior
                })
                |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(lookup(prop(p, "values"), v(0)), "document", v(2)) |> ignore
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
                put(p, "value_budget_bytes", v(100)) |> ignore
                undef()
              }),
              v(fn(p : V) -> V {
                put(p, "session_key", v("")) |> ignore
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
                  prop(prop(api_bindings, "dependency_4"), "validateJSONPacket"),
                  [next],
                ),
              ],
            )
          })
          |> ignore
        }
        let oversized : V = make(
          prop(prop(api_bindings, "dependency_4"), "JSONSelection"),
          [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
                invoke(file.val, [
                  v("large.json"),
                  combine(
                    combine(
                      v("{\"text\":\""),
                      call(v("x"), "repeat", [v(2000)]),
                    ),
                    v("\"}"),
                  ),
                ]),
                v("json"),
              ])
            }),
          ],
        )
        @host.checked(() => {
          call(oversized, "add", [
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v("/text"),
            ]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            call(oversized, "packet", [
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
      "compose, replace and detach preserve task whitespace and unrelated blocks; malformed owned blocks stay untouched",
    ),
    v(fn() -> V {
      promise(() => {
        let packet : V = {
          let pending_item = call(wait(() => selection()), "packet", [
            invoke(context.val, []),
            v("Reason"),
            v(1024),
          ])
          wait(() => pending_item)
        }
        let draft : V = v("  Task\r\n[Other packet]\n")
        let first : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "composeJSON"), [
            draft, packet,
          ])
        })
        let suffix : V = v("\r\n Later restriction ")
        let second : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "composeJSON"), [
            combine(first, suffix),
            merge([obj([]), packet, obj([("purpose", v("New reason"))])]),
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
                prop(prop(api_bindings, "dependency_4"), "readJSONPacket"),
                [second],
              )
            }),
            "purpose",
          ),
          v("New reason"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "removeJSON"), [
              second,
            ])
          }),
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
                  prop(prop(api_bindings, "dependency_4"), "composeJSON"),
                  [bad, packet],
                ),
              ],
            )
          })
          |> ignore
        }
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "composeJSON"), [
              v(" "),
              packet,
            ]),
            make(global_value("RegExp"), [v("Describe"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_4"), "composeJSON"), [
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
      "detach restores the exact original task and repeated attach-detach never accumulates owned notices",
    ),
    v(fn() -> V {
      promise(() => {
        let packet : V = {
          let pending_item = call(wait(() => selection()), "packet", [
            invoke(context.val, []),
            v("Reason"),
            v(1024),
          ])
          wait(() => pending_item)
        }
        let original : V = v(
          "  User task\r\n[Unrelated packet]\nKeep this literal user-authored source-data warning.  ",
        )
        let mut draft : V = original
        for cycle = v(0)
            truthy(v(number(cycle) < 3.0))
            cycle = v(number(cycle) + 1.0) {
          ({
            draft = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "composeJSON"), [
                draft, packet,
              ])
            })
            draft
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                call(draft, "split", [v("Selected JSON values below")]),
                "length",
              ),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              v(
                number(
                  call(draft, "indexOf", [
                    prop(prop(api_bindings, "dependency_4"), "BEGIN"),
                  ]),
                ) <
                number(
                  call(draft, "indexOf", [v("Selected JSON values below")]),
                ),
              ),
            ])
          })
          |> ignore
          ({
            draft = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "removeJSON"), [
                draft,
              ])
            })
            draft
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              draft, original,
            ])
          })
          |> ignore
        }
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => select_u_i(ui)) |> ignore
        let before : V = prop(prop(ui, "composer"), "value")
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("detach")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            before,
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
      "production mounted controls complete sample import, search, inspect, select, reorder, preview, apply, edit and detach",
    ),
    v(fn() -> V {
      promise(() => {
        let source : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/json-input/work-items.json"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => {
          import_u_i(ui, invoke(file.val, [v("work-items.json"), source]))
        })
        |> ignore
        let before : V = prop(prop(ui, "composer"), "value")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(ui, "binding"), "selection"), "ids"), "length"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("query")]), "value", v("uncertain"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("query")]), "fire", [v("input")]))
        |> ignore
        wait(() => add_u_i(ui, v("/items/1/status"), undef())) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("node-text")]), "textContent"),
            make(global_value("RegExp"), [v("\"uncertain\""), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("query")]), "value", v("9007199254740993"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("query")]), "fire", [v("input")]))
        |> ignore
        wait(() => add_u_i(ui, v("/items/0/id"), undef())) |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("selected")]),
            "value",
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v("/items/0/id"),
            ]),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("up")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Keep the exact identifier and describe the reported status"),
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
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            before,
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
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(ui, "inputEvents"),
            v(1),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          call(
            prop(
              wait(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "readJSONPacket"),
                  [prop(prop(ui, "composer"), "value")],
                )
              }),
              "values",
            ),
            "map",
            [
              v(fn(value : V) -> V {
                return sequence([
                  prop(value, "pointer"),
                  prop(value, "json_text"),
                ])
              }),
            ],
          ),
          sequence([
            sequence([v("/items/0/id"), v("9007199254740993")]),
            sequence([v("/items/1/status"), v("\"uncertain\"")]),
          ]),
        ])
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
          put(
            call(ui, "get", [v("selected")]),
            "value",
            invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
              v(1),
              v("/items/0/id"),
            ]),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("selected")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("query")]), "value"),
            v(""),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("down")]), "fire", [v("click")]))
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
                    prop(prop(api_bindings, "dependency_4"), "readJSONPacket"),
                    [prop(prop(ui, "composer"), "value")],
                  )
                }),
                "values",
              ),
              v(0),
            ),
            "pointer",
          ),
          v("/items/1/status"),
        ])
        |> ignore
        wait(() => call(call(ui, "get", [v("remove")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(ui, "binding"), "selection"), "ids"), "length"),
            v(1),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("detach")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "readJSONPacket"), [
              prop(prop(ui, "composer"), "value"),
            ])
          }),
          absent,
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(prop(ui, "composer"), "value"), "startsWith", [before]),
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
      "format selection opens JSON Lines and can select whole independent documents",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        @host.checked(() => {
          put(call(ui, "get", [v("format")]), "value", v("jsonl"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("format")]), "fire", [v("change")]))
        |> ignore
        wait(() => {
          import_u_i(
            ui,
            invoke(file.val, [
              v("runs.jsonl"),
              v("{\"ready\":false}\n{\"ready\":true}"),
            ]),
          )
        })
        |> ignore
        wait(() => add_u_i(ui, v(""), v(2))) |> ignore
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Inspect the second observation"),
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
                    prop(prop(api_bindings, "dependency_4"), "readJSONPacket"),
                    [prop(prop(ui, "composer"), "value")],
                  )
                }),
                "values",
              ),
              v(0),
            ),
            "document",
          ),
          v(2),
        ])
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("format")]), "value", v("json"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("format")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "snapshot"),
              "format",
            ),
            v("jsonl"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("next import"), v("")]),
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
      "every authoring, filtering and composer edit invalidates preview, even edit and restore",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => select_u_i(ui)) |> ignore
        for
          key in entries(
            sequence([
              v("purpose"),
              v("budget"),
              v("query"),
              v("cohort-pointer"),
              v("cohort-value"),
            ]),
          ) {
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
            sequence([v("node"), v("selected"), v("format"), v("cohort-type")]),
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
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "invalid replacement preserves previous selection and draft; valid replacement starts unselected",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => select_u_i(ui)) |> ignore
        let old : V = prop(prop(ui, "binding"), "selection")
        let draft : V = prop(prop(ui, "composer"), "value")
        wait(() => {
          import_u_i(
            ui,
            invoke(file.val, [v("bad.json"), v("{\"a\":1,\"a\":2}")]),
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "binding"), "selection"),
            old,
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
            make(global_value("RegExp"), [v("Duplicate"), v("")]),
          ])
        })
        |> ignore
        wait(() => import_u_i(ui, invoke(file.val, [v("new.json"), v("{}")])))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(prop(prop(ui, "binding"), "selection"), "snapshot"),
                "source",
              ),
              "name",
            ),
            v("new.json"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(prop(prop(ui, "binding"), "selection"), "ids"), sequence([])],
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
      "late file reads cannot survive cancel, newer import, close, detach, context or gateway changes",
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
              v("format"),
            ]),
          ) {
          let ui : V = @host.checked(() => surface(undef()))
          wait(() => select_u_i(ui)) |> ignore
          let draft : V = prop(prop(ui, "composer"), "value")
          let old : V = prop(prop(ui, "binding"), "selection")
          let mut release : V = undef()
          put(
            call(ui, "get", [v("file")]),
            "files",
            sequence([
              merge([
                obj([]),
                invoke(file.val, [v("slow.json")]),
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
              import_u_i(ui, invoke(file.val, [v("new.json"), v("{}")]))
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
          if truthy(v(same(action, v("format")))) {
            @host.checked(() => {
              put(call(ui, "get", [v("format")]), "value", v("jsonl"))
            })
            |> ignore
            wait(() => {
              call(call(ui, "get", [v("format")]), "fire", [v("change")])
            })
            |> ignore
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
                      prop(prop(prop(ui, "binding"), "selection"), "snapshot"),
                      "source",
                    ),
                    "name",
                  ),
                  v("new.json"),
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
                [prop(prop(ui, "binding"), "selection"), old],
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
      "preview interruption or a newer task restriction cannot apply an obsolete packet",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => select_u_i(ui)) |> ignore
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
            combine(
              prop(prop(ui, "composer"), "value"),
              v(" Keep source caveats."),
            ),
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
            combine(draft, v(" Keep source caveats.")),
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
      "JSON and CSV mounted controllers coexist and invalidate previews via the real composer event",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => select_u_i(ui)) |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "mountTableInput"), [
            prop(ui, "document"),
            prop(ui, "anchor"),
          ])
        })
        |> ignore
        let table : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "bindTableInput"), [
            prop(ui, "document"),
            ui,
          ])
        })
        let get_value : V = v(fn(key : V) -> V {
          return call(prop(ui, "document"), "getElementById", [
            combine(v("claw-table-"), key),
          ])
        })
        @host.checked(() => {
          put(
            invoke(get_value, [v("file")]),
            "files",
            sequence([invoke(file.val, [v("table.csv"), v("Name\nexample")])]),
          )
        })
        |> ignore
        wait(() => call(invoke(get_value, [v("file")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          put(invoke(get_value, [v("record")]), "value", v("2"))
        })
        |> ignore
        wait(() => {
          call(invoke(get_value, [v("add-record")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          put(invoke(get_value, [v("column")]), "value", v("1"))
        })
        |> ignore
        wait(() => {
          call(invoke(get_value, [v("add-column")]), "fire", [v("click")])
        })
        |> ignore
        @host.checked(() => {
          put(invoke(get_value, [v("purpose")]), "value", v("Extra context"))
        })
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
        let csv : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "readTablePacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [csv])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "readTablePacket"),
              [prop(prop(ui, "composer"), "value")],
            )
          }),
          csv,
        ])
        |> ignore
        wait(() => call(call(ui, "get", [v("detach")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "readTablePacket"),
              [prop(prop(ui, "composer"), "value")],
            )
          }),
          csv,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "readJSONPacket"), [
              prop(prop(ui, "composer"), "value"),
            ])
          }),
          absent,
        ])
        |> ignore
        @host.checked(() => call(table, "dispose", [])) |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "all bounded nodes remain reachable and selected paths survive an empty filter",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => {
          import_u_i(
            ui,
            invoke(file.val, [
              v("many.json"),
              combine(
                combine(
                  v("["),
                  call(
                    call(invoke(global_value("Array"), [v(4095)]), "fill", [
                      v("0"),
                    ]),
                    "join",
                    [v(",")],
                  ),
                ),
                v("]"),
              ),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(call(ui, "get", [v("node")]), "children"), "length"),
            v(4097),
          ])
        })
        |> ignore
        wait(() => add_u_i(ui, v("/4094"), undef())) |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("query")]), "value", v("no-match"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("query")]), "fire", [v("input")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(call(ui, "get", [v("node")]), "children"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(prop(ui, "binding"), "selection"), "ids"),
              sequence([
                invoke(prop(prop(api_bindings, "dependency_4"), "nodeId"), [
                  v(1),
                  v("/4094"),
                ]),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_4"), "matchingJSONNodes"),
                [
                  prop(prop(prop(ui, "binding"), "selection"), "snapshot"),
                  v("/4094"),
                ],
              ),
              "length",
            ),
            v(1),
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
      "install and dispose follows Work anchors without retaining detached controls",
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
          prop(prop(api_bindings, "dependency_5"), "installJSONInput"),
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
