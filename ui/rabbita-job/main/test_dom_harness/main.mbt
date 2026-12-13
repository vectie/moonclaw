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
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  optional_lookup,
  scalar,
  throw_value,
  wrap_exception,
}

///|
let api_bindings : V = obj([])

///|
let void_elements : Ref[V] = Ref(undef())

///|
let boolean_attributes : Ref[V] = Ref(undef())

///|
let escape_text : Ref[V] = Ref(undef())

///|
let escape_attribute : Ref[V] = Ref(undef())

///|
fn serialize_node(node : V) -> V {
  if truthy(v(same(prop(node, "nodeType"), v(3)))) {
    return if truthy(
        then_value(
          v(
            same(
              opt(prop(node, "parentElement"), "namespaceURI"),
              v("http://www.w3.org/1999/xhtml"),
            ),
          ),
          () => {
            call(sequence([v("script"), v("style")]), "includes", [
              prop(prop(node, "parentElement"), "localName"),
            ])
          },
        ),
      ) {
      prop(node, "data")
    } else {
      invoke(escape_text.val, [prop(node, "data")])
    }
  }
  if truthy(v(same(prop(node, "nodeType"), v(8)))) {
    return v("<!--" + string(prop(node, "data")) + "-->")
  }
  if truthy(v(!same(prop(node, "nodeType"), v(1)))) {
    return call(
      call(
        sequence(
          spread([
            v(call(global_value("Array"), "from", [prop(node, "childNodes")])),
          ]).cast(),
        ),
        "map",
        [v(serialize_node)],
      ),
      "join",
      [v("")],
    )
  }
  let mut attributes : V = call(
    call(
      sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(node, "attributes")])),
        ]).cast(),
      ),
      "map",
      [
        v(fn(attribute : V) -> V {
          return if truthy(
              then_value(v(same(prop(attribute, "value"), v(""))), () => {
                call(boolean_attributes.val, "has", [prop(attribute, "name")])
              }),
            ) {
            v(" " + string(prop(attribute, "name")))
          } else {
            v(
              " " +
              string(prop(attribute, "name")) +
              "=\"" +
              string(invoke(escape_attribute.val, [prop(attribute, "value")])) +
              "\"",
            )
          }
        }),
      ],
    ),
    "join",
    [v("")],
  )
  if truthy(
      then_value(
        then_value(
          v(same(prop(node, "namespaceURI"), v("http://www.w3.org/2000/svg"))),
          () => v(same(prop(node, "localName"), v("svg"))),
        ),
        () => v(!truthy(call(node, "hasAttribute", [v("xmlns")]))),
      ),
    ) {
    ({
      attributes = v(
        " xmlns=\"" +
        string(prop(node, "namespaceURI")) +
        "\"" +
        string(attributes),
      )
      attributes
    })
    |> ignore
  }
  let opening : V = v(
    "<" + string(prop(node, "localName")) + string(attributes) + ">",
  )
  let children : V = if truthy(
      then_value(v(same(prop(node, "localName"), v("template"))), () => {
        prop(node, "content")
      }),
    ) {
    prop(prop(node, "content"), "childNodes")
  } else {
    prop(node, "childNodes")
  }
  return if truthy(
      then_value(
        v(same(prop(node, "namespaceURI"), v("http://www.w3.org/1999/xhtml"))),
        () => call(void_elements.val, "has", [prop(node, "localName")]),
      ),
    ) {
    opening
  } else {
    v(
      string(opening) +
      string(
        call(
          call(
            sequence(
              spread([v(call(global_value("Array"), "from", [children]))]).cast(),
            ),
            "map",
            [v(serialize_node)],
          ),
          "join",
          [v("")],
        ),
      ) +
      "</" +
      string(prop(node, "localName")) +
      ">",
    )
  }
}

///|
fn render_with_d_o_m(mount : V, arg_1 : V) -> V {
  let rabbita_snapshot : V = default_value(arg_1, () => v(false))
  let dom : V = make(prop(prop(api_bindings, "dependency_0"), "JSDOM"), [
    v(
      "<!doctype html><html><body><div id=\"rabbita-test-root\"></div></body></html>",
    ),
    obj([("url", v("http://localhost.test/")), ("pretendToBeVisual", v(true))]),
  ])
  let group_2477 : V = dom
  let window : V = prop(group_2477, "window")
  let root : V = call(prop(window, "document"), "getElementById", [
    v("rabbita-test-root"),
  ])
  let markers : V = make(global_value("WeakSet"), [])
  let create_comment : V = call(
    prop(prop(window, "document"), "createComment"),
    "bind",
    [prop(window, "document")],
  )
  put(
    prop(window, "document"),
    "createComment",
    v(fn(text : V) -> V {
      let node : V = invoke(create_comment, [text])
      if truthy(
          fallback(v(same(text, v("start"))), () => v(same(text, v("end")))),
        ) {
        call(markers, "add", [node]) |> ignore
      }
      return node
    }),
  )
  |> ignore
  let observer : V = make(prop(window, "MutationObserver"), [
    v(fn() -> V { undef() }),
  ])
  let names : V = call(
    sequence([
      v("window"),
      v("document"),
      v("navigator"),
      v("location"),
      v("history"),
      v("Node"),
      v("Element"),
      v("HTMLElement"),
      v("SVGElement"),
      v("HTMLInputElement"),
      v("HTMLTextAreaElement"),
      v("HTMLSelectElement"),
      v("HTMLButtonElement"),
      v("HTMLDialogElement"),
      v("Event"),
      v("MouseEvent"),
      v("KeyboardEvent"),
      v("CustomEvent"),
      v("Text"),
      v("DocumentFragment"),
      v("MutationObserver"),
      v("requestAnimationFrame"),
      v("cancelAnimationFrame"),
      v("fetch"),
    ]),
    "concat",
    [
      call(
        call(global_value("Object"), "getOwnPropertyNames", [window]),
        "filter",
        [
          v(fn(name : V) -> V {
            return call(
              make(global_value("RegExp"), [v("^(?:HTML|SVG).+Element$"), v("")]),
              "test",
              [name],
            )
          }),
        ],
      ),
    ],
  )
  let previous : V = make(global_value("Map"), [
    call(names, "map", [
      v(fn(name : V) -> V {
        return sequence([
          name,
          call(global_value("Object"), "getOwnPropertyDescriptor", [
            global_value("globalThis"),
            name,
          ]),
        ])
      }),
    ]),
  ])
  let attempted = wrap_exception(() => {
    for name in entries(names) {
      let value : V = if truthy(v(same(name, v("window")))) {
        window
      } else if truthy(v(same(name, v("fetch")))) {
        v(fn() -> V {
          return throw_value(
            make(global_value("Error"), [
              v("DOM projection must not make network requests"),
            ]),
          )
        })
      } else if truthy(
          fallback(v(same(name, v("requestAnimationFrame"))), () => {
            v(same(name, v("cancelAnimationFrame")))
          }),
        ) {
        call(lookup(window, name), "bind", [window])
      } else {
        lookup(window, name)
      }
      call(global_value("Object"), "defineProperty", [
        global_value("globalThis"),
        name,
        obj([("configurable", v(true)), ("writable", v(true)), ("value", value)]),
      ])
      |> ignore
    }
    call(observer, "observe", [root, obj([("childList", v(true))])]) |> ignore
    invoke(mount, [v("rabbita-test-root")]) |> ignore
    let records : V = call(observer, "takeRecords", [])
    let mut bootstrap : V = undef()
    if truthy(rabbita_snapshot) {
      ({
        bootstrap = optional_lookup(
          opt(lookup(records, v(0)), "addedNodes"),
          v(0),
        )
        bootstrap
      })
      |> ignore
      if truthy(
          fallback(
            fallback(
              fallback(v(!same(opt(lookup(records, v(0)), "target"), root)), () => {
                v(
                  !same(
                    prop(prop(lookup(records, v(0)), "addedNodes"), "length"),
                    v(1),
                  ),
                )
              }),
              () => v(!same(opt(bootstrap, "localName"), v("div"))),
            ),
            () => v(!same(prop(prop(bootstrap, "childNodes"), "length"), v(0))),
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [
            v(
              "Unsupported Rabbita mount bootstrap; projection snapshot cannot be normalized",
            ),
          ]),
        )
      }
    }
    let snapshot : V = call(root, "cloneNode", [v(true)])
    let pairs : V = sequence([sequence([root, snapshot])])
    while truthy(v(scalar(pairs, "length") > 0.0)) {
      let group_4546 : V = call(pairs, "pop", [])
      let original : V = opt(group_4546, "0")
      let copy : V = opt(group_4546, "1")
      if truthy(v(same(prop(original, "localName"), v("input")))) {
        if truthy(
            fallback(v(!same(prop(original, "value"), v(""))), () => {
              call(original, "hasAttribute", [v("value")])
            }),
          ) {
          call(copy, "setAttribute", [v("value"), prop(original, "value")])
          |> ignore
        }
        if truthy(prop(original, "checked")) {
          call(copy, "setAttribute", [v("checked"), v("")]) |> ignore
        } else {
          call(copy, "removeAttribute", [v("checked")]) |> ignore
        }
      } else if truthy(v(same(prop(original, "localName"), v("textarea")))) {
        put(copy, "textContent", prop(original, "value")) |> ignore
        continue
      } else if truthy(v(same(prop(original, "localName"), v("option")))) {
        if truthy(prop(original, "selected")) {
          call(copy, "setAttribute", [v("selected"), v("")]) |> ignore
        } else {
          call(copy, "removeAttribute", [v("selected")]) |> ignore
        }
      }
      if truthy(
          then_value(v(same(prop(original, "localName"), v("template"))), () => {
            prop(original, "content")
          }),
        ) {
        call(pairs, "push", [
          sequence([prop(original, "content"), prop(copy, "content")]),
        ])
        |> ignore
      }
      let originals : V = sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(original, "childNodes")])),
        ]).cast(),
      )
      let copies : V = sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(copy, "childNodes")])),
        ]).cast(),
      )
      for index = v(0)
          truthy(v(number(index) < scalar(originals, "length")))
          index = v(number(index) + 1.0) {
        if truthy(
            then_value(rabbita_snapshot, () => {
              fallback(v(same(lookup(originals, index), bootstrap)), () => {
                call(markers, "has", [lookup(originals, index)])
              })
            }),
          ) {
          call(lookup(copies, index), "remove", []) |> ignore
        } else {
          call(pairs, "push", [
            sequence([lookup(originals, index), lookup(copies, index)]),
          ])
          |> ignore
        }
      }
    }
    return call(
      call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [prop(snapshot, "childNodes")]),
            ),
          ]).cast(),
        ),
        "map",
        [v(serialize_node)],
      ),
      "join",
      [v("")],
    )
  })
  call(observer, "disconnect", []) |> ignore
  call(window, "close", []) |> ignore
  for element_6033 in entries(previous) {
    let group_6033 : V = element_6033
    let name : V = opt(group_6033, "0")
    let descriptor : V = opt(group_6033, "1")
    if truthy(descriptor) {
      call(global_value("Object"), "defineProperty", [
        global_value("globalThis"),
        name,
        descriptor,
      ])
      |> ignore
    } else {
      call(global_value("Reflect"), "deleteProperty", [
        global_value("globalThis"),
        v(string(name)),
      ])
      |> ignore
    }
  }
  match attempted {
    Ok(value) => return value
    Err(thrown) => return throw_value(thrown)
  }
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  void_elements.val = make(global_value("Set"), [
    sequence([
      v("area"),
      v("base"),
      v("br"),
      v("col"),
      v("embed"),
      v("hr"),
      v("img"),
      v("input"),
      v("link"),
      v("meta"),
      v("param"),
      v("source"),
      v("track"),
      v("wbr"),
    ]),
  ])
  boolean_attributes.val = make(global_value("Set"), [
    sequence([
      v("open"),
      v("checked"),
      v("disabled"),
      v("selected"),
      v("required"),
      v("multiple"),
      v("autofocus"),
      v("readonly"),
      v("hidden"),
      v("controls"),
      v("loop"),
      v("muted"),
      v("autoplay"),
      v("async"),
      v("defer"),
      v("novalidate"),
      v("formnovalidate"),
      v("reversed"),
      v("ismap"),
      v("nomodule"),
      v("allowfullscreen"),
      v("playsinline"),
    ]),
  ])
  escape_text.val = v(fn(value : V) -> V {
    return call(
      call(call(value, "replaceAll", [v("&"), v("&amp;")]), "replaceAll", [
        v("<"),
        v("&lt;"),
      ]),
      "replaceAll",
      [v(">"), v("&gt;")],
    )
  })
  escape_attribute.val = v(fn(value : V) -> V {
    return call(
      call(invoke(escape_text.val, [value]), "replaceAll", [
        v("\""),
        v("&quot;"),
      ]),
      "replaceAll",
      [v("'"), v("&#39;")],
    )
  })
  obj([("renderWithDOM", v(render_with_d_o_m))])
}
