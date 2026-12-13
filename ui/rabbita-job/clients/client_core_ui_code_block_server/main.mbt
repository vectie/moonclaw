///|
using @host {
  type V,
  v,
  prop,
  undef,
  invoke,
  truthy,
  obj,
  without,
  merge,
  sequence,
  coalesce,
  default_value,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let code_block_content : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  code_block_content.val = v(fn(arg_0 : V) -> V {
    promise(() => {
      let group_307 : V = arg_0
      let children : V = prop(group_307, "children")
      let themes : V = prop(group_307, "themes")
      let language : V = prop(group_307, "language")
      let syntax_highlighting : V = default_value(
        prop(group_307, "syntaxHighlighting"),
        () => v(true),
      )
      let props : V = without(group_307, [
        "children", "themes", "language", "syntaxHighlighting",
      ])
      let html : V = if truthy(syntax_highlighting) {
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "codeToHtml"), [
            children,
            obj([
              ("lang", coalesce(language, () => v("typescript"))),
              (
                "themes",
                coalesce(themes, () => {
                  obj([
                    ("light", v("vitesse-light")),
                    ("dark", v("vitesse-dark")),
                  ])
                }),
              ),
              (
                "transformers",
                sequence([
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_1"),
                      "transformerNotationDiff",
                    ),
                    [obj([("matchAlgorithm", v("v3"))])],
                  ),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_1"),
                      "transformerNotationHighlight",
                    ),
                    [obj([("matchAlgorithm", v("v3"))])],
                  ),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_1"),
                      "transformerNotationWordHighlight",
                    ),
                    [obj([("matchAlgorithm", v("v3"))])],
                  ),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_1"),
                      "transformerNotationFocus",
                    ),
                    [obj([("matchAlgorithm", v("v3"))])],
                  ),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_1"),
                      "transformerNotationErrorLevel",
                    ),
                    [obj([("matchAlgorithm", v("v3"))])],
                  ),
                ]),
              ),
            ]),
          ])
        })
      } else {
        children
      }
      return @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("div"),
          merge([
            obj([("dangerouslySetInnerHTML", obj([("__html", html)]))]),
            props,
            obj([]),
          ]),
        ])
      })
    })
  })
  obj([("CodeBlockContent", code_block_content.val)])
}
