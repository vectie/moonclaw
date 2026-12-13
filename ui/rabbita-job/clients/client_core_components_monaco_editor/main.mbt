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
  truthy,
  string,
  number,
  same,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  optional_method,
  wait,
  promise,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn get_theme() -> V {
  return if truthy(
      call(
        prop(prop(global_value("document"), "body"), "classList"),
        "contains",
        [v("dark")],
      ),
    ) {
    v("custom-dark")
  } else {
    v("vs")
  }
}

///|
fn editor(props : V) -> V {
  let group_567 : V = props
  let editor_did_mount : V = prop(group_567, "editorDidMount")
  let container_ref : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "useRef"),
    [absent],
  )
  fn get_container() -> V {
    if truthy(v(!truthy(prop(container_ref, "current")))) {
      return throw_value(
        make(global_value("Error"), [v("Container ref is not set")]),
      )
    }
    return prop(container_ref, "current")
  }
  invoke(prop(prop(api_bindings, "dependency_3"), "useLayoutEffect"), [
    v(fn() -> V {
      let disposables : V = sequence([])
      let container : V = get_container()
      call(prop(container, "classList"), "add", [v("hideSuggestTextIcons")])
      |> ignore
      let model : V = call(
        prop(prop(api_bindings, "dependency_1"), "editor"),
        "createModel",
        [v(""), v("chat")],
      )
      let editor : V = call(
        prop(prop(api_bindings, "dependency_1"), "editor"),
        "create",
        [
          container,
          obj([
            ("model", model),
            ("fontFamily", v("inherit")),
            ("fontSize", v(16)),
            ("theme", get_theme()),
            ("autoDetectHighContrast", v(false)),
            ("minimap", obj([("enabled", v(false))])),
            ("wordWrap", v("on")),
            ("selectOnLineNumbers", v(false)),
            ("selectionHighlight", v(false)),
            ("matchBrackets", v("never")),
            ("renderLineHighlight", v("none")),
            ("scrollBeyondLastLine", v(false)),
            ("cursorStyle", v("line")),
            ("cursorBlinking", v("blink")),
            (
              "scrollbar",
              obj([
                ("vertical", v("hidden")),
                ("horizontal", v("hidden")),
                ("alwaysConsumeMouseWheel", v(false)),
              ]),
            ),
            ("stickyScroll", obj([("enabled", v(false))])),
            ("overviewRulerLanes", v(0)),
            ("glyphMargin", v(false)),
            ("folding", v(false)),
            ("lineNumbers", v("off")),
            ("lineDecorationsWidth", v(0)),
            ("lineNumbersMinChars", v(0)),
            ("occurrencesHighlight", v("off")),
            ("automaticLayout", v(true)),
            ("contextmenu", v(false)),
            ("tabSize", v(2)),
            ("placeholder", v("Input your task...")),
            ("cursorWidth", v(1)),
            ("padding", obj([("top", v(2)), ("bottom", v(2))])),
            ("wrappingStrategy", v("advanced")),
            ("bracketPairColorization", obj([("enabled", v(false))])),
            ("guides", obj([("indentation", v(false))])),
            (
              "suggest",
              obj([
                ("showIcons", v(true)),
                ("showSnippets", v(false)),
                ("showWords", v(true)),
                ("showStatusBar", v(false)),
                ("insertMode", v("insert")),
              ]),
            ),
            ("defaultColorDecorators", v("never")),
            ("quickSuggestions", v(true)),
            ("fixedOverflowWidgets", v(true)),
          ]),
        ],
      )
      let slash_command_decoration : V = invoke(
        prop(
          prop(api_bindings, "dependency_6"),
          "setupDynamicVariableDecoration",
        ),
        [v(editor)],
      )
      let update_height : V = v(fn() -> V {
        let height : V = call(global_value("Math"), "min", [
          v(124),
          call(v(editor), "getContentHeight", []),
        ])
        let width : V = prop(container, "clientWidth")
        put(prop(container, "style"), "height", v(string(height) + "px"))
        |> ignore
        call(v(editor), "layout", [obj([("width", width), ("height", height)])])
        |> ignore
        undef()
      })
      call(v(editor), "onDidContentSizeChange", [update_height]) |> ignore
      invoke(update_height, []) |> ignore
      let theme_observer : V = make(global_value("MutationObserver"), [
        v(fn(mutations : V) -> V {
          for mutation in entries(mutations) {
            if truthy(
                then_value(
                  then_value(v(same(prop(mutation, "type"), v("attributes"))), () => {
                    v(same(prop(mutation, "attributeName"), v("class")))
                  }),
                  () => {
                    call(
                      prop(@host.global_value("HTMLBodyElement"), "prototype"),
                      "isPrototypeOf",
                      [prop(mutation, "target")],
                    )
                  },
                ),
              ) {
              call(
                prop(prop(api_bindings, "dependency_1"), "editor"),
                "setTheme",
                [get_theme()],
              )
              |> ignore
            }
          }
          undef()
        }),
      ])
      call(theme_observer, "observe", [
        prop(global_value("document"), "body"),
        obj([
          ("attributes", v(true)),
          ("attributeFilter", sequence([v("class")])),
        ]),
      ])
      |> ignore
      call(disposables, "push", [model, v(editor), slash_command_decoration])
      |> ignore
      if truthy(
          v(
            same(
              prop(
                invoke(prop(prop(api_bindings, "dependency_4"), "RAL"), []),
                "platform",
              ),
              v("vsc-webview"),
            ),
          ),
        ) {
        let cut : V = call(v(editor), "addAction", [
          obj([
            ("id", v("vscode-extension-cut")),
            ("label", v("Cut")),
            (
              "keybindings",
              sequence([
                v(
                  number(
                    prop(
                      prop(prop(api_bindings, "dependency_1"), "KeyMod"),
                      "CtrlCmd",
                    ),
                  ).to_int() |
                  number(
                    prop(
                      prop(prop(api_bindings, "dependency_1"), "KeyCode"),
                      "KeyX",
                    ),
                  ).to_int(),
                ),
              ]),
            ),
            (
              "run",
              v(fn(editor2 : V) -> V {
                promise(() => {
                  let selection : V = @host.checked(() => {
                    call(editor2, "getSelection", [])
                  })
                  if truthy(
                      @host.checked(() => {
                        fallback(v(!truthy(selection)), () => {
                          call(selection, "isEmpty", [])
                        })
                      }),
                    ) {
                    return undef()
                  }
                  let text : V = @host.checked(() => {
                    optional_method(
                      call(editor2, "getModel", []),
                      "getValueInRange",
                      [selection],
                    )
                  })
                  if truthy(v(!truthy(text))) {
                    return undef()
                  }
                  @host.checked(() => {
                    call(editor2, "executeEdits", [
                      v("cut"),
                      sequence([obj([("range", selection), ("text", v(""))])]),
                    ])
                  })
                  |> ignore
                  wait(() => {
                    call(
                      prop(global_value("navigator"), "clipboard"),
                      "writeText",
                      [text],
                    )
                  })
                  |> ignore
                  undef()
                })
              }),
            ),
          ]),
        ])
        let paste : V = call(v(editor), "addAction", [
          obj([
            ("id", v("vscode-extension-paste")),
            ("label", v("Paste")),
            (
              "keybindings",
              sequence([
                v(
                  number(
                    prop(
                      prop(prop(api_bindings, "dependency_1"), "KeyMod"),
                      "CtrlCmd",
                    ),
                  ).to_int() |
                  number(
                    prop(
                      prop(prop(api_bindings, "dependency_1"), "KeyCode"),
                      "KeyV",
                    ),
                  ).to_int(),
                ),
              ]),
            ),
            (
              "run",
              v(fn(editor2 : V) -> V {
                promise(() => {
                  let text : V = wait(() => {
                    call(
                      prop(global_value("navigator"), "clipboard"),
                      "readText",
                      [],
                    )
                  })
                  let selection : V = @host.checked(() => {
                    call(editor2, "getSelection", [])
                  })
                  if truthy(v(!truthy(selection))) {
                    return undef()
                  }
                  @host.checked(() => {
                    call(editor2, "executeEdits", [
                      v("paste"),
                      sequence([
                        obj([
                          ("range", selection),
                          ("text", text),
                          ("forceMoveMarkers", v(true)),
                        ]),
                      ]),
                    ])
                  })
                  |> ignore
                  undef()
                })
              }),
            ),
          ]),
        ])
        call(disposables, "push", [cut, paste]) |> ignore
      }
      let d : V = invoke(editor_did_mount, [
        v(editor),
        prop(api_bindings, "dependency_1"),
      ])
      call(disposables, "push", [d]) |> ignore
      return v(fn() -> V {
        call(disposables, "forEach", [
          v(fn(d2 : V) -> V { return call(d2, "dispose", []) }),
        ])
        |> ignore
        call(theme_observer, "disconnect", []) |> ignore
        undef()
      })
    }),
    sequence([editor_did_mount]),
  ])
  |> ignore
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    obj([("ref", container_ref)]),
  ])
}

///|
let stdin_default : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  put(
    global_value("self"),
    "MonacoEnvironment",
    obj([
      (
        "getWorker",
        v(fn() -> V {
          return make(prop(prop(api_bindings, "dependency_2"), "default"), [])
        }),
      ),
    ]),
  )
  |> ignore
  stdin_default.val = invoke(prop(prop(api_bindings, "dependency_3"), "memo"), [
    v(editor),
  ])
  obj([("default", stdin_default.val)])
}
