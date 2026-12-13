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
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let file : Ref[V] = Ref(undef())

///|
let old_text : Ref[V] = Ref(undef())

///|
let new_text : Ref[V] = Ref(undef())

///|
let context : Ref[V] = Ref(undef())

///|
fn model() -> V {
  promise(() => {
    return make(prop(prop(api_bindings, "dependency_5"), "JSONChanges"), [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
          invoke(file.val, [v("old.json"), old_text.val]),
          v("json"),
        ])
      }),
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
          invoke(file.val, [v("new.json"), new_text.val]),
          v("json"),
        ])
      }),
    ])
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
    invoke(prop(prop(api_bindings, "dependency_6"), "mountJSONChanges"), [
      document, anchor,
    ])
  } else {
    absent
  }
  let get_value : V = v(fn(key : V) -> V {
    return call(document, "getElementById", [
      combine(v("claw-json-changes-"), key),
    ])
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
      invoke(prop(prop(api_bindings, "dependency_6"), "bindJSONChanges"), [
        document, ui,
      ]),
    )
    |> ignore
  }
  return ui
}

///|
fn import_u_i(ui : V, side : V, text : V, arg_3 : V) -> V {
  promise(() => {
    let format : V = default_value(arg_3, () => v("json"))
    @host.checked(() => {
      put(call(ui, "get", [combine(side, v("-format"))]), "value", format)
    })
    |> ignore
    @host.checked(() => {
      put(
        call(ui, "get", [combine(side, v("-file"))]),
        "files",
        sequence([
          invoke(file.val, [combine(combine(side, v(".")), format), text]),
        ]),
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
fn choose(ui : V, old_pointer : V, arg_2 : V, arg_3 : V, arg_4 : V) -> V {
  promise(() => {
    let new_pointer : V = default_value(arg_2, () => old_pointer)
    let old_document : V = default_value(arg_3, () => v(1))
    let new_document : V = default_value(arg_4, () => v(1))
    for
      element_3930 in entries(
        sequence([
          sequence([v("old-pointer"), old_pointer]),
          sequence([v("new-pointer"), new_pointer]),
          sequence([
            v("old-document"),
            invoke(global_value("String"), [old_document]),
          ]),
          sequence([
            v("new-document"),
            invoke(global_value("String"), [new_document]),
          ]),
        ]),
      ) {
      let group_3930 : V = element_3930
      let key : V = opt(group_3930, "0")
      let value : V = opt(group_3930, "1")
      @host.checked(() => put(call(ui, "get", [key]), "value", value)) |> ignore
      wait(() => call(call(ui, "get", [key]), "fire", [v("input")])) |> ignore
    }
    wait(() => call(call(ui, "get", [v("inspect")]), "fire", [v("click")]))
    |> ignore
    wait(() => call(call(ui, "get", [v("add")]), "fire", [v("click")]))
    |> ignore
    undef()
  })
}

///|
fn ready(ui : V) -> V {
  promise(() => {
    wait(() => import_u_i(ui, v("old"), old_text.val, undef())) |> ignore
    wait(() => import_u_i(ui, v("new"), new_text.val, undef())) |> ignore
    wait(() => choose(ui, v("/id"), undef(), undef(), undef())) |> ignore
    @host.checked(() => {
      put(
        call(ui, "get", [v("purpose")]),
        "value",
        v("Explain this exact identifier change"),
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
  file.val = v(fn(name : V, content : V) -> V {
    let bytes : V = call(make(global_value("TextEncoder"), []), "encode", [
      content,
    ])
    return obj([
      ("name", name),
      ("size", prop(bytes, "length")),
      (
        "arrayBuffer",
        v(fn() -> V { promise(() => { return prop(bytes, "buffer") }) }),
      ),
    ])
  })
  old_text.val = v(
    "{\"id\":9007199254740993,\"gone\":null,\"empty\":null,\"same\":true,\"a/b~c\":-0,\"items\":[{\"id\":\"A\"},{\"id\":\"B\"}],\"secret\":\"old-private\"}",
  )
  new_text.val = v(
    "{\"id\":9007199254740994,\"added\":null,\"empty\":\"null\",\"same\":true,\"a/b~c\":0,\"items\":[{\"id\":\"B\"},{\"id\":\"A\"}],\"secret\":\"new-private\"}",
  )
  context.val = v(fn() -> V {
    return obj([("session_key", v("A")), ("cwd", v("/work"))])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "exact typed tokens distinguish absent, null, added, removed, type changes and unchanged values",
    ),
    v(fn() -> V {
      promise(() => {
        let m : V = wait(() => model())
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(call(m, "inspect", [v(1), v("/id"), v(1), v("/id")]), "old"),
              "json_text",
            ),
            v("9007199254740993"),
          ])
        })
        |> ignore
        for
          element_4675 in entries(
            sequence([
              sequence([v("/id"), v("changed")]),
              sequence([v("/added"), v("added")]),
              sequence([v("/gone"), v("removed")]),
              sequence([v("/empty"), v("changed")]),
              sequence([v("/same"), v("unchanged")]),
              sequence([v("/missing"), v("both_absent")]),
              sequence([v("/a~1b~0c"), v("changed")]),
            ]),
          ) {
          let group_4675 : V = element_4675
          let pointer : V = opt(group_4675, "0")
          let status : V = opt(group_4675, "1")
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(m, "inspect", [v(1), pointer, v(1), pointer]), "status"),
              status,
            ])
          })
          |> ignore
        }
        let added : V = @host.checked(() => {
          call(m, "inspect", [v(1), v("/added"), v(1), v("/added")])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(added, "old"),
              obj([
                ("document", v(1)),
                ("pointer", v("/added")),
                ("present", v(false)),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(added, "new"), "type"),
            v("null"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return call(m, "add", [v(1), v("/same"), v(1), v("/same")])
            }),
            make(global_value("RegExp"), [v("no change"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return call(m, "inspect", [v(2), v("/id"), v(1), v("/id")])
            }),
            make(global_value("RegExp"), [v("existing document"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return call(m, "inspect", [v(1), v("/bad~2"), v(1), v("/id")])
            }),
            make(global_value("RegExp"), [v("valid JSON Pointer"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => call(m, "add", [v(1), v("/id"), v(1), v("/id")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return call(m, "add", [v(1), v("/id"), v(1), v("/id")])
            }),
            make(global_value("RegExp"), [v("already"), v("")]),
          ])
        })
        |> ignore
        let packet : V = wait(() => {
          call(m, "packet", [
            invoke(context.val, []),
            v("Inspect exact numbers"),
            v(1024),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              call(global_value("JSON"), "stringify", [packet]),
              make(global_value("RegExp"), [v("private|secret"), v("")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [
              prop(prop(packet, "old_source"), "sha256"),
              prop(prop(packet, "new_source"), "sha256"),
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
      "explicit cross-document and cross-array pointers never infer record identity",
    ),
    v(fn() -> V {
      promise(() => {
        let m : V = wait(() => model())
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              call(m, "inspect", [
                v(1),
                v("/items/0/id"),
                v(1),
                v("/items/1/id"),
              ]),
              "status",
            ),
            v("unchanged"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              call(m, "inspect", [
                v(1),
                v("/items/0/id"),
                v(1),
                v("/items/0/id"),
              ]),
              "status",
            ),
            v("changed"),
          ])
        })
        |> ignore
        let old : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
            invoke(file.val, [v("old.jsonl"), v("{\"n\":1e0}\n{\"n\":-0}")]),
            v("jsonl"),
          ])
        })
        let next : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
            invoke(file.val, [v("new.jsonl"), v("{\"n\":0}\n{\"n\":1.0}")]),
            v("jsonl"),
          ])
        })
        let pair : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "compareLocations"), [
            old,
            next,
            v(1),
            v("/n"),
            v(2),
            v("/n"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(pair, "status"),
            v("changed"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(pair, "old"), "json_text"),
            v("1e0"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(pair, "new"), "json_text"),
            v("1.0"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(pair, "new"), "start_line"),
            v(2),
          ])
        })
        |> ignore
        let root : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "compareLocations"), [
            old,
            next,
            v(2),
            v(""),
            v(1),
            v(""),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(root, "old"), "type"),
            v("object"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(root, "status"),
            v("changed"),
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
      "packet validation and task replacement preserve other content and reject altered claims",
    ),
    v(fn() -> V {
      promise(() => {
        let m : V = wait(() => model())
        @host.checked(() => {
          call(m, "add", [v(1), v("/added"), v(1), v("/added")])
        })
        |> ignore
        @host.checked(() => call(m, "add", [v(1), v("/id"), v(1), v("/id")]))
        |> ignore
        let p : V = wait(() => {
          call(m, "packet", [
            invoke(context.val, []),
            v("Inspect chosen changes"),
            v(1024),
          ])
        })
        for
          alter in entries(
            sequence([
              v(fn(p : V) -> V { return put(p, "authority_granted", v(true)) }),
              v(fn(p : V) -> V {
                return put(
                  lookup(prop(p, "changes"), v(0)),
                  "status",
                  v("changed"),
                )
              }),
              v(fn(p : V) -> V {
                return put(
                  prop(lookup(prop(p, "changes"), v(1)), "old"),
                  "json_text",
                  v("9"),
                )
              }),
              v(fn(p : V) -> V {
                return {
                  let prior = prop(p, "selected_bytes")
                  put(
                    p,
                    "selected_bytes",
                    combine(prop(p, "selected_bytes"), v(1)),
                  )
                  |> ignore
                  prior
                }
              }),
              v(fn(p : V) -> V {
                return put(
                  prop(lookup(prop(p, "changes"), v(0)), "old"),
                  "pointer",
                  v(""),
                )
              }),
              v(fn(p : V) -> V {
                return put(prop(p, "new_source"), "documents", v(0))
              }),
            ]),
          ) {
          let changed : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [p])
          })
          @host.checked(() => invoke(alter, [changed])) |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_5"),
                    "validateChangesPacket",
                  ),
                  [changed],
                ),
              ],
            )
          })
          |> ignore
        }
        let draft : V = v("  Task\r\n[Other block]\n")
        let first : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "composeChanges"), [
            draft, p,
          ])
        })
        let second : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "composeChanges"), [
            combine(first, v("\nTail")),
            merge([obj([]), p, obj([("purpose", v("New purpose"))])]),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_5"), "readChangesPacket"),
                [second],
              )
            }),
            "purpose",
          ),
          v("New purpose"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_5"), "removeChanges"), [
              second,
            ])
          }),
          combine(draft, v("\nTail")),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              call(second, "split", [
                prop(prop(api_bindings, "dependency_5"), "BEGIN"),
              ]),
              "length",
            ),
            v(2),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_5"), "composeChanges"), [
              combine(draft, prop(prop(api_bindings, "dependency_5"), "BEGIN")),
              p,
            ]),
            make(global_value("RegExp"), [v("ambiguous"), v("")]),
          ])
        })
        |> ignore
        let big : V = make(
          prop(prop(api_bindings, "dependency_5"), "JSONChanges"),
          [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
                invoke(file.val, [
                  v("o.json"),
                  combine(
                    combine(v("{\"x\":\""), call(v("a"), "repeat", [v(1200)])),
                    v("\"}"),
                  ),
                ]),
                v("json"),
              ])
            }),
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "readJSONFile"), [
                invoke(file.val, [v("n.json"), v("{\"x\":\"b\"}")]),
                v("json"),
              ])
            }),
          ],
        )
        @host.checked(() => call(big, "add", [v(1), v("/x"), v(1), v("/x")]))
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            call(big, "packet", [invoke(context.val, []), v("Reason"), v(1024)]),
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
      "mounted production panel imports, explicitly inspects, chooses, previews, applies and detaches",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => ready(ui)) |> ignore
        let original : V = prop(prop(ui, "composer"), "value")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "changes"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("inspection")]), "textContent"),
            make(global_value("RegExp"), [v("9007199254740993"), v("")]),
          ])
        })
        |> ignore
        wait(() => choose(ui, v("/added"), undef(), undef(), undef())) |> ignore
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
              make(global_value("RegExp"), [v("private|secret"), v("")]),
            ],
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_5"), "readChangesPacket"),
            [prop(prop(ui, "composer"), "value")],
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "changes"), "map", [
                v(fn(c : V) -> V { return prop(c, "status") }),
              ]),
              sequence([v("changed"), v("added")]),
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
        @host.checked(() => {
          put(call(ui, "get", [v("selected")]), "value", v("0"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("remove")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "changes"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              wait(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_5"), "readChangesPacket"),
                  [prop(prop(ui, "composer"), "value")],
                )
              }),
              "changes",
            ),
            "length",
          ),
          v(1),
        ])
        |> ignore
        wait(() => call(call(ui, "get", [v("detach")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            original,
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
      "explicit document selection is required and changing paths invalidates inspection",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => import_u_i(ui, v("old"), old_text.val, undef())) |> ignore
        wait(() => import_u_i(ui, v("new"), new_text.val, undef())) |> ignore
        wait(() => call(call(ui, "get", [v("inspect")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("existing document"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "changes"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        wait(() => choose(ui, v("/id"), undef(), undef(), undef())) |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("old-pointer")]), "value", v("/gone"))
        })
        |> ignore
        wait(() => {
          call(call(ui, "get", [v("old-pointer")]), "fire", [v("input")])
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("add")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(call(ui, "get", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("Inspect"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "changes"),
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
    v("source replacements and draft/context edits invalidate stale previews"),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => ready(ui)) |> ignore
        let draft : V = prop(prop(ui, "composer"), "value")
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          put(call(ui, "get", [v("purpose")]), "value", v("Revised"))
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("purpose")]), "fire", [v("input")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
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
        wait(() => call(prop(ui, "composer"), "fire", [v("input")])) |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "composer"), "value"),
            draft,
          ])
        })
        |> ignore
        let selected : V = prop(prop(ui, "binding"), "selection")
        wait(() => import_u_i(ui, v("new"), v("{bad}"), undef())) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "binding"), "selection"),
            selected,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(ui, "get", [v("apply")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        wait(() => import_u_i(ui, v("new"), v("{}"), undef())) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(ui, "binding"), "selection"), "changes"),
              "length",
            ),
            v(0),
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
        wait(() => ready(ui)) |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => call(ui, "changeAccess", [])) |> ignore
        @host.checked(() => call(prop(ui, "binding"), "sync", [])) |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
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
    v("interrupted asynchronous imports cannot overwrite frozen selection"),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => ready(ui)) |> ignore
        let selected : V = prop(prop(ui, "binding"), "selection")
        let mut release : V = undef()
        @host.checked(() => {
          put(
            call(ui, "get", [v("old-file")]),
            "files",
            sequence([
              merge([
                obj([]),
                invoke(file.val, [v("slow.json"), v("{}")]),
                obj([
                  (
                    "arrayBuffer",
                    v(fn() -> V {
                      return make(global_value("Promise"), [
                        v(fn(resolve : V) -> V {
                          ({
                            release = v(fn() -> V {
                              return invoke(resolve, [
                                prop(
                                  call(
                                    make(global_value("TextEncoder"), []),
                                    "encode",
                                    [v("{}")],
                                  ),
                                  "buffer",
                                ),
                              ])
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
        })
        |> ignore
        let pending : V = @host.checked(() => {
          call(call(ui, "get", [v("old-file")]), "fire", [v("change")])
        })
        wait(() => call(call(ui, "get", [v("cancel")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => invoke(release, [])) |> ignore
        wait(() => pending) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(ui, "binding"), "selection"),
            selected,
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
      "shipped bootstrap installs the controller and installer follows the live Work anchor",
    ),
    v(fn() -> V {
      promise(() => {
        let bootstrap : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("./bootstrap.js"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            bootstrap,
            make(global_value("RegExp"), [
              v(
                "import \\{ installJSONChanges \\} from '\\.\\/json-changes-controls.js'",
              ),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            bootstrap,
            make(global_value("RegExp"), [
              v("installJSONChanges\\(document\\)"),
              v(""),
            ]),
          ])
        })
        |> ignore
        let previous : V = prop(global_value("globalThis"), "MutationObserver")
        let mut update : V = undef()
        @host.checked(() => {
          put(
            global_value("globalThis"),
            "MutationObserver",
            @host.wrap_constructor(fn(args_list : V) -> V {
              let fn_value = prop(args_list, "0")
              update = fn_value
              obj([
                ("observe", v(fn() -> V { undef() })),
                ("disconnect", v(fn() -> V { undef() })),
              ])
            }),
          )
        })
        |> ignore
        let attempted = wrap_async(() => {
          let ui : V = @host.checked(() => surface(v(false)))
          let stop : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "installJSONChanges"),
              [prop(ui, "document")],
            )
          })
          let first : V = @host.checked(() => call(ui, "get", [v("panel")]))
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              first,
            ])
          })
          |> ignore
          @host.checked(() => invoke(update, [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(ui, "get", [v("panel")]),
              first,
            ])
          })
          |> ignore
          let anchor : V = @host.checked(() => {
            call(prop(ui, "document"), "createElement", [v("details")])
          })
          @host.checked(() => put(anchor, "id", v("claw-procedure-panel")))
          |> ignore
          @host.checked(() => invoke(update, [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(first, "isConnected"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "notEqual",
              [call(ui, "get", [v("panel")]), first],
            )
          })
          |> ignore
          @host.checked(() => invoke(stop, [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(ui, "get", [v("panel")]),
              absent,
            ])
          })
          |> ignore
          fallthrough
        })
        @host.checked(() => {
          put(global_value("globalThis"), "MutationObserver", previous)
        })
        |> ignore
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => return @host.reject(thrown)
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "documented fixtures preserve exact numbers and omit unrelated fields in chosen packet",
    ),
    v(fn() -> V {
      promise(() => {
        let before : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/json-changes/before.jsonl"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        let after : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
            make(global_value("URL"), [
              v("../../docs/examples/json-changes/after.jsonl"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        })
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => import_u_i(ui, v("old"), before, v("jsonl"))) |> ignore
        wait(() => import_u_i(ui, v("new"), after, v("jsonl"))) |> ignore
        for
          pointer in entries(
            sequence([v("/count"), v("/retired"), v("/receipt")]),
          ) {
          wait(() => choose(ui, pointer, pointer, v(1), v(2))) |> ignore
        }
        @host.checked(() => {
          put(
            call(ui, "get", [v("purpose")]),
            "value",
            v("Explain only the explicitly paired alpha observations"),
          )
        })
        |> ignore
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        let packet : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_5"), "readChangesPacket"),
            [prop(prop(ui, "composer"), "value")],
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(packet, "changes"), "map", [
                v(fn(c : V) -> V { return prop(c, "status") }),
              ]),
              sequence([v("changed"), v("removed"), v("added")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(lookup(prop(packet, "changes"), v(0)), "old"),
              "json_text",
            ),
            v("9007199254740993"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(lookup(prop(packet, "changes"), v(0)), "new"), "document"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              call(global_value("JSON"), "stringify", [packet]),
              make(global_value("RegExp"), [
                v("private_note|queued|running"),
                v(""),
              ]),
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
      "ordinary JSON selection and comparison share composer invalidation without replacing each other",
    ),
    v(fn() -> V {
      promise(() => {
        let ui : V = @host.checked(() => surface(undef()))
        wait(() => ready(ui)) |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "mountJSONInput"), [
            prop(ui, "document"),
            prop(ui, "anchor"),
          ])
        })
        |> ignore
        let other : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "bindJSONInput"), [
            prop(ui, "document"),
            ui,
          ])
        })
        let get_value : V = v(fn(key : V) -> V {
          return call(prop(ui, "document"), "getElementById", [
            combine(v("claw-json-"), key),
          ])
        })
        @host.checked(() => {
          put(
            invoke(get_value, [v("file")]),
            "files",
            sequence([
              invoke(file.val, [
                v("context.json"),
                v("{\"reason\":\"reported observation\"}"),
              ]),
            ]),
          )
        })
        |> ignore
        wait(() => call(invoke(get_value, [v("file")]), "fire", [v("change")]))
        |> ignore
        @host.checked(() => {
          put(
            invoke(get_value, [v("node")]),
            "value",
            invoke(prop(prop(api_bindings, "dependency_8"), "nodeId"), [
              v(1),
              v("/reason"),
            ]),
          )
        })
        |> ignore
        wait(() => call(invoke(get_value, [v("add")]), "fire", [v("click")]))
        |> ignore
        @host.checked(() => {
          put(
            invoke(get_value, [v("purpose")]),
            "value",
            v("Context for comparison"),
          )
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
        let single : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "readJSONPacket"), [
            prop(prop(ui, "composer"), "value"),
          ])
        })
        wait(() => call(call(ui, "get", [v("preview")]), "fire", [v("click")]))
        |> ignore
        wait(() => call(call(ui, "get", [v("apply")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_8"), "readJSONPacket"), [
              prop(prop(ui, "composer"), "value"),
            ])
          }),
          single,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_5"), "readChangesPacket"),
              [prop(prop(ui, "composer"), "value")],
            )
          }),
        ])
        |> ignore
        wait(() => call(call(ui, "get", [v("detach")]), "fire", [v("click")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_8"), "readJSONPacket"), [
              prop(prop(ui, "composer"), "value"),
            ])
          }),
          single,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_5"), "readChangesPacket"),
              [prop(prop(ui, "composer"), "value")],
            )
          }),
          absent,
        ])
        |> ignore
        @host.checked(() => call(other, "dispose", [])) |> ignore
        @host.checked(() => call(prop(ui, "binding"), "dispose", [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
