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
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  wait,
  promise,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
fn get_nonce() -> V {
  let mut text : V = v("")
  let possible : V = v(
    "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789",
  )
  for i = v(0); truthy(v(number(i) < 32.0)); i = v(number(i) + 1.0) {
    ({
      text = combine(
        text,
        call(possible, "charAt", [
          call(global_value("Math"), "floor", [
            v(
              number(call(global_value("Math"), "random", [])) *
              scalar(possible, "length"),
            ),
          ]),
        ]),
      )
      text
    })
    |> ignore
  }
  return text
}

///|
#export_name("static__MoonBitAgentViewProvider__instance__1")
pub fn moon_bit_agent_view_provider_instance(receiver : V, cwd : V) -> V {
  promise(() => {
    if truthy(v(!truthy(prop(receiver, "_instance")))) {
      let daemon_service : V = wait(() => {
        call(
          prop(prop(api_bindings, "dependency_5"), "DaemonService"),
          "instance",
          [],
        )
      })
      let context : V = @host.checked(() => {
        call(prop(api_bindings, "dependency_6"), "get", [v("context")])
      })
      let task_id : V = wait(() => call(daemon_service, "getTaskIdOfDir", [cwd]))
      @host.checked(() => {
        put(
          receiver,
          "_instance",
          make(prop(api_bindings, "MoonBitAgentViewProvider"), [
            context, daemon_service, cwd, task_id,
          ]),
        )
      })
      |> ignore
    }
    return prop(receiver, "_instance")
  })
}

///|
#export_name("base__MoonBitAgentViewProvider__Object__4")
pub fn moon_bit_agent_view_provider_init(
  receiver : V,
  context : V,
  daemon_service : V,
  cwd : V,
  task_id : V,
) -> V {
  ignore(put(receiver, "_context", undef()))
  ignore(put(receiver, "_daemonService", undef()))
  ignore(put(receiver, "_taskId", undef()))
  ignore(put(receiver, "_cwd", undef()))
  ignore(put(receiver, "_view", undef()))
  put(receiver, "_context", context) |> ignore
  put(receiver, "_daemonService", daemon_service) |> ignore
  put(receiver, "_taskId", task_id) |> ignore
  put(receiver, "_cwd", cwd) |> ignore
  undef()
}

///|
#export_name("method__MoonBitAgentViewProvider___getHtmlForWebview__1")
pub fn moon_bit_agent_view_provider__get_html_for_webview(
  receiver : V,
  webview : V,
) -> V {
  let script_uri : V = call(webview, "asWebviewUri", [
    call(prop(prop(api_bindings, "dependency_3"), "Uri"), "joinPath", [
      prop(prop(receiver, "_context"), "extensionUri"),
      v("webview"),
      v("index.js"),
    ]),
  ])
  let style_uri : V = call(webview, "asWebviewUri", [
    call(prop(prop(api_bindings, "dependency_3"), "Uri"), "joinPath", [
      prop(prop(receiver, "_context"), "extensionUri"),
      v("webview"),
      v("index.css"),
    ]),
  ])
  let nonce : V = get_nonce()
  return v(
    "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n  <meta charset=\"UTF-8\">\n\n  <!--\n    Use a content security policy to only allow loading styles from our extension directory,\n    and only allow scripts that have a specific nonce.\n    (See the 'webview-sample' extension sample for img-src content security policy examples)\n  -->\n  <meta http-equiv=\"Content-Security-Policy\" content=\"default-src 'none'; connect-src http:; font-src " +
    string(prop(webview, "cspSource")) +
    " data: unsafe-inline; style-src " +
    string(prop(webview, "cspSource")) +
    " 'unsafe-inline'; script-src 'nonce-" +
    string(nonce) +
    "'; worker-src blob:;\">\n\n  <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n\n  <link href=\"" +
    string(style_uri) +
    "\" rel=\"stylesheet\">\n  <style>html, body, #root { height: 100%; margin: 0; }</style>\n  <script type=\"module\" nonce=\"" +
    string(nonce) +
    "\" src=\"" +
    string(script_uri) +
    "\"></script>\n\n  <title>MoonBit Agent</title>\n</head>\n<body>\n  <div id=\"root\" data-task-id=\"" +
    string(coalesce(prop(receiver, "_taskId"), () => v(""))) +
    "\" data-cwd=\"" +
    string(coalesce(prop(receiver, "_cwd"), () => v(""))) +
    "\"></div>\n</body>\n</html>",
  )
}

///|
#export_name("method__MoonBitAgentViewProvider__resolveWebviewView__3")
pub fn moon_bit_agent_view_provider_resolve_webview_view(
  receiver : V,
  webview_view : V,
  _context : V,
  _token : V,
) -> V {
  put(receiver, "_view", webview_view) |> ignore
  put(
    prop(prop(receiver, "_view"), "webview"),
    "options",
    obj([("enableScripts", v(true))]),
  )
  |> ignore
  put(
    prop(prop(receiver, "_view"), "webview"),
    "html",
    call(receiver, "_getHtmlForWebview", [
      prop(prop(receiver, "_view"), "webview"),
    ]),
  )
  |> ignore
  let listeners : V = sequence([])
  call(prop(prop(receiver, "_view"), "webview"), "onDidReceiveMessage", [
    v(fn(message : V) -> V {
      for listener in entries(listeners) {
        invoke(listener, [obj([("data", message)])]) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  let endpoint_provider : V = obj([
    (
      "addEventListener",
      v(fn(_type : V, listener : V) -> V {
        call(listeners, "push", [listener]) |> ignore
        undef()
      }),
    ),
  ])
  let provide_endpoint : V = call(
    prop(api_bindings, "dependency_4"),
    "newEndpoint",
    [
      endpoint_provider,
      call(prop(prop(webview_view, "webview"), "postMessage"), "bind", [
        prop(webview_view, "webview"),
      ]),
      v("vscode-provider"),
    ],
  )
  let consume_endpoint : V = call(
    prop(api_bindings, "dependency_4"),
    "newEndpoint",
    [
      endpoint_provider,
      call(prop(prop(webview_view, "webview"), "postMessage"), "bind", [
        prop(webview_view, "webview"),
      ]),
      v("webview-provider"),
    ],
  )
  let vscode_api : V = obj([
    (
      "getUrl",
      v(fn() -> V { return prop(prop(receiver, "_daemonService"), "api") }),
    ),
    ("getDynamicVariables", v(get_dynamic_variables)),
  ])
  let webview_api : V = call(prop(api_bindings, "dependency_1"), "wrap", [
    consume_endpoint,
  ])
  call(prop(api_bindings, "dependency_6"), "set", [v("webviewApi"), webview_api])
  |> ignore
  call(prop(api_bindings, "dependency_1"), "expose", [
    vscode_api, provide_endpoint,
  ])
  |> ignore
  undef()
}

///|
fn to_monaco_completion_item_kind(kind : V) -> V {
  let variant_code = kind
  if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Text",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Text",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Method",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Method",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Function",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Function",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Constructor",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Constructor",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Field",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Field",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Variable",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Variable",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Class",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Class",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Interface",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Interface",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Module",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Module",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Property",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Property",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Unit",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Unit",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Value",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Value",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Enum",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Enum",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Keyword",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Keyword",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Snippet",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Snippet",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Color",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Color",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Reference",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Reference",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "File",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "File",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Folder",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Folder",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "EnumMember",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "EnumMember",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Constant",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Constant",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Struct",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Struct",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Event",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Event",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Operator",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Operator",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "TypeParameter",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "TypeParameter",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "User",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "User",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
        "Issue",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Issue",
    )
  }
  undef()
}

///|
fn symbol_kind_to_monaco_completion_kind(kind : V) -> V {
  let variant_code = kind
  if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "File"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "File",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Module"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Module",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Namespace"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Module",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Package"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Module",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Class"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Class",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Method"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Method",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Property"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Property",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Field"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Field",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "SymbolKind"),
        "Constructor",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Constructor",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Enum"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Enum",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Interface"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Interface",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Function"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Function",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Variable"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Variable",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Constant"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Constant",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "String"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Value",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Number"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Value",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Boolean"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Value",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Array"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Value",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Object"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Value",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Key"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Property",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Null"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Value",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "EnumMember"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "EnumMember",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Struct"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Struct",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Event"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Event",
    )
  } else if same(
      variant_code,
      prop(prop(prop(api_bindings, "dependency_3"), "SymbolKind"), "Operator"),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "Operator",
    )
  } else if same(
      variant_code,
      prop(
        prop(prop(api_bindings, "dependency_3"), "SymbolKind"),
        "TypeParameter",
      ),
    ) {
    return prop(
      prop(prop(api_bindings, "dependency_0"), "CompletionItemKind"),
      "TypeParameter",
    )
  }
  undef()
}

///|
fn file_uri_to_vscode_protocol(uri : V, position : V) -> V {
  let fs_path : V = prop(uri, "fsPath")
  let mut pos : V = v("")
  if truthy(position) {
    ({
      pos = v(
        ":" +
        string(combine(prop(position, "line"), v(1))) +
        ":" +
        string(combine(prop(position, "character"), v(1))),
      )
      pos
    })
    |> ignore
  }
  return v("vscode://file" + string(fs_path) + string(pos))
}

///|
fn get_dynamic_variables(query : V) -> V {
  promise(() => {
    let pattern : V = @host.checked(() => {
      call(
        call(call(query, "split", [v("")]), "map", [
          v(fn(char : V) -> V {
            let lower : V = call(char, "toLowerCase", [])
            let upper : V = call(char, "toUpperCase", [])
            return if truthy(v(!same(lower, upper))) {
              v("[" + string(lower) + string(upper) + "]")
            } else {
              char
            }
          }),
        ]),
        "join",
        [v("")],
      )
    })
    let files : V = wait(() => {
      call(prop(prop(api_bindings, "dependency_3"), "workspace"), "findFiles", [
        v("**/*" + string(pattern) + "*"),
        v("**/{node_modules,target}/**"),
        v(10),
      ])
    })
    let workspace_symbols : V = wait(() => {
      call(
        prop(prop(api_bindings, "dependency_3"), "commands"),
        "executeCommand",
        [v("vscode.executeWorkspaceSymbolProvider"), query],
      )
    })
    let file_variables : V = @host.checked(() => {
      call(files, "map", [
        v(fn(file : V) -> V {
          return obj([
            ("kind", v("file")),
            (
              "name",
              call(prop(api_bindings, "dependency_2"), "basename", [
                prop(file, "fsPath"),
              ]),
            ),
            (
              "itemKind",
              to_monaco_completion_item_kind(
                prop(
                  prop(prop(api_bindings, "dependency_3"), "CompletionItemKind"),
                  "File",
                ),
              ),
            ),
            ("uri", file_uri_to_vscode_protocol(file, undef())),
          ])
        }),
      ])
    })
    let symbol_variables : V = @host.checked(() => {
      call(workspace_symbols, "map", [
        v(fn(symbol : V) -> V {
          return obj([
            ("kind", v("symbol")),
            ("name", prop(symbol, "name")),
            (
              "itemKind",
              symbol_kind_to_monaco_completion_kind(prop(symbol, "kind")),
            ),
            (
              "uri",
              file_uri_to_vscode_protocol(
                prop(prop(symbol, "location"), "uri"),
                prop(prop(prop(symbol, "location"), "range"), "start"),
              ),
            ),
          ])
        }),
      ])
    })
    return @host.checked(() => {
      sequence(
        spread([
          v(call(global_value("Array"), "from", [file_variables])),
          v(call(global_value("Array"), "from", [symbol_variables])),
        ]).cast(),
      )
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  ignore(
    put(
      prop(api_bindings, "MoonBitAgentViewProvider"),
      "viewType",
      v("moonbit-agent.view"),
    ),
  )
  ignore(
    put(prop(api_bindings, "MoonBitAgentViewProvider"), "_instance", undef()),
  )
  obj([
    ("MoonBitAgentViewProvider", prop(api_bindings, "MoonBitAgentViewProvider")),
  ])
}
