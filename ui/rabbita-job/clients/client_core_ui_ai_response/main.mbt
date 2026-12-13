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
  without,
  merge,
  sequence,
  fallback,
  then_value,
  default_value,
  type_name,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
fn parse_incomplete_markdown(text : V) -> V {
  if truthy(
      fallback(v(!truthy(text)), () => v(!same(v(type_name(text)), v("string")))),
    ) {
    return text
  }
  let mut result_value : V = text
  let link_image_pattern : V = make(global_value("RegExp"), [
    v("(!?\\[)([^\\]]*?)$"),
    v(""),
  ])
  let link_match : V = call(result_value, "match", [link_image_pattern])
  if truthy(link_match) {
    let start_index : V = call(result_value, "lastIndexOf", [
      lookup(link_match, v(1)),
    ])
    ({
      result_value = call(result_value, "substring", [v(0), start_index])
      result_value
    })
    |> ignore
  }
  let bold_pattern : V = make(global_value("RegExp"), [
    v("(\\*\\*)([^*]*?)$"),
    v(""),
  ])
  let bold_match : V = call(result_value, "match", [bold_pattern])
  if truthy(bold_match) {
    let asterisk_pairs : V = prop(
      fallback(
        call(result_value, "match", [
          make(global_value("RegExp"), [v("\\*\\*"), v("g")]),
        ]),
        () => sequence([]),
      ),
      "length",
    )
    if truthy(v(same(v(number(asterisk_pairs).mod(2.0)), v(1)))) {
      ({
        result_value = v(string(result_value) + "**")
        result_value
      })
      |> ignore
    }
  }
  let italic_pattern : V = make(global_value("RegExp"), [
    v("(__)([^_]*?)$"),
    v(""),
  ])
  let italic_match : V = call(result_value, "match", [italic_pattern])
  if truthy(italic_match) {
    let underscore_pairs : V = prop(
      fallback(
        call(result_value, "match", [
          make(global_value("RegExp"), [v("__"), v("g")]),
        ]),
        () => sequence([]),
      ),
      "length",
    )
    if truthy(v(same(v(number(underscore_pairs).mod(2.0)), v(1)))) {
      ({
        result_value = v(string(result_value) + "__")
        result_value
      })
      |> ignore
    }
  }
  let single_asterisk_pattern : V = make(global_value("RegExp"), [
    v("(\\*)([^*]*?)$"),
    v(""),
  ])
  let single_asterisk_match : V = call(result_value, "match", [
    single_asterisk_pattern,
  ])
  if truthy(single_asterisk_match) {
    let single_asterisks : V = call(
      call(result_value, "split", [v("")]),
      "reduce",
      [
        v(fn(acc : V, char : V, index : V) -> V {
          if truthy(v(same(char, v("*")))) {
            let prev_char : V = lookup(result_value, v(number(index) - 1.0))
            let next_char : V = lookup(result_value, combine(index, v(1)))
            if truthy(
                then_value(v(!same(prev_char, v("*"))), () => {
                  v(!same(next_char, v("*")))
                }),
              ) {
              return combine(acc, v(1))
            }
          }
          return acc
        }),
        v(0),
      ],
    )
    if truthy(v(same(v(number(single_asterisks).mod(2.0)), v(1)))) {
      ({
        result_value = v(string(result_value) + "*")
        result_value
      })
      |> ignore
    }
  }
  let single_underscore_pattern : V = make(global_value("RegExp"), [
    v("(_)([^_]*?)$"),
    v(""),
  ])
  let single_underscore_match : V = call(result_value, "match", [
    single_underscore_pattern,
  ])
  if truthy(single_underscore_match) {
    let single_underscores : V = call(
      call(result_value, "split", [v("")]),
      "reduce",
      [
        v(fn(acc : V, char : V, index : V) -> V {
          if truthy(v(same(char, v("_")))) {
            let prev_char : V = lookup(result_value, v(number(index) - 1.0))
            let next_char : V = lookup(result_value, combine(index, v(1)))
            if truthy(
                then_value(v(!same(prev_char, v("_"))), () => {
                  v(!same(next_char, v("_")))
                }),
              ) {
              return combine(acc, v(1))
            }
          }
          return acc
        }),
        v(0),
      ],
    )
    if truthy(v(same(v(number(single_underscores).mod(2.0)), v(1)))) {
      ({
        result_value = v(string(result_value) + "_")
        result_value
      })
      |> ignore
    }
  }
  let inline_code_pattern : V = make(global_value("RegExp"), [
    v("(`)([^`]*?)$"),
    v(""),
  ])
  let inline_code_match : V = call(result_value, "match", [inline_code_pattern])
  if truthy(inline_code_match) {
    let all_triple_backticks : V = prop(
      fallback(
        call(result_value, "match", [
          make(global_value("RegExp"), [v("```"), v("g")]),
        ]),
        () => sequence([]),
      ),
      "length",
    )
    let inside_incomplete_code_block : V = v(
      same(v(number(all_triple_backticks).mod(2.0)), v(1)),
    )
    if truthy(v(!truthy(inside_incomplete_code_block))) {
      let mut single_backtick_count : V = v(0)
      for i = v(0)
          truthy(v(number(i) < scalar(result_value, "length")))
          i = v(number(i) + 1.0) {
        if truthy(v(same(lookup(result_value, i), v("`")))) {
          let is_triple_start : V = v(
            same(
              call(result_value, "substring", [i, combine(i, v(3))]),
              v("```"),
            ),
          )
          let is_triple_middle : V = then_value(v(number(i) > 0.0), () => {
            v(
              same(
                call(result_value, "substring", [
                  v(number(i) - 1.0),
                  combine(i, v(2)),
                ]),
                v("```"),
              ),
            )
          })
          let is_triple_end : V = then_value(v(number(i) > 1.0), () => {
            v(
              same(
                call(result_value, "substring", [
                  v(number(i) - 2.0),
                  combine(i, v(1)),
                ]),
                v("```"),
              ),
            )
          })
          if truthy(
              v(
                !truthy(
                  fallback(fallback(is_triple_start, () => is_triple_middle), () =>
                    is_triple_end),
                ),
              ),
            ) {
            ({
              let prior = single_backtick_count
              ({
                single_backtick_count = combine(single_backtick_count, v(1))
                single_backtick_count
              })
              |> ignore
              prior
            })
            |> ignore
          }
        }
      }
      if truthy(v(same(v(number(single_backtick_count).mod(2.0)), v(1)))) {
        ({
          result_value = v(string(result_value) + "`")
          result_value
        })
        |> ignore
      }
    }
  }
  let strikethrough_pattern : V = make(global_value("RegExp"), [
    v("(~~)([^~]*?)$"),
    v(""),
  ])
  let strikethrough_match : V = call(result_value, "match", [
    strikethrough_pattern,
  ])
  if truthy(strikethrough_match) {
    let tilde_pairs : V = prop(
      fallback(
        call(result_value, "match", [
          make(global_value("RegExp"), [v("~~"), v("g")]),
        ]),
        () => sequence([]),
      ),
      "length",
    )
    if truthy(v(same(v(number(tilde_pairs).mod(2.0)), v(1)))) {
      ({
        result_value = v(string(result_value) + "~~")
        result_value
      })
      |> ignore
    }
  }
  return result_value
}

///|
let components : Ref[V] = Ref(undef())

///|
let response : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  components.val = obj([
    (
      "ol",
      v(fn(arg_0 : V) -> V {
        let group_3532 : V = arg_0
        let _node : V = prop(group_3532, "node")
        let children : V = prop(group_3532, "children")
        let class_name : V = prop(group_3532, "className")
        let props : V = without(group_3532, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("ol"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("ml-4 list-outside list-decimal"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "li",
      v(fn(arg_0 : V) -> V {
        let group_3694 : V = arg_0
        let _node : V = prop(group_3694, "node")
        let children : V = prop(group_3694, "children")
        let class_name : V = prop(group_3694, "className")
        let props : V = without(group_3694, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("li"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("py-1"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "ul",
      v(fn(arg_0 : V) -> V {
        let group_3830 : V = arg_0
        let _node : V = prop(group_3830, "node")
        let children : V = prop(group_3830, "children")
        let class_name : V = prop(group_3830, "className")
        let props : V = without(group_3830, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("ul"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("ml-4 list-outside list-disc"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "hr",
      v(fn(arg_0 : V) -> V {
        let group_3989 : V = arg_0
        let _node : V = prop(group_3989, "node")
        let class_name : V = prop(group_3989, "className")
        let props : V = without(group_3989, ["node", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("hr"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("border-border my-6"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([]),
          ]),
        ])
      }),
    ),
    (
      "strong",
      v(fn(arg_0 : V) -> V {
        let group_4123 : V = arg_0
        let _node : V = prop(group_4123, "node")
        let children : V = prop(group_4123, "children")
        let class_name : V = prop(group_4123, "className")
        let props : V = without(group_4123, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("span"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("font-semibold"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "a",
      v(fn(arg_0 : V) -> V {
        let group_4269 : V = arg_0
        let _node : V = prop(group_4269, "node")
        let children : V = prop(group_4269, "children")
        let class_name : V = prop(group_4269, "className")
        let props : V = without(group_4269, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("a"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("text-primary font-medium underline"),
                  class_name,
                ]),
              ),
              ("rel", v("noreferrer")),
              ("target", v("_blank")),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "h1",
      v(fn(arg_0 : V) -> V {
        let group_4517 : V = arg_0
        let _node : V = prop(group_4517, "node")
        let children : V = prop(group_4517, "children")
        let class_name : V = prop(group_4517, "className")
        let props : V = without(group_4517, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("h1"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("mt-6 mb-2 text-3xl font-semibold"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "h2",
      v(fn(arg_0 : V) -> V {
        let group_4715 : V = arg_0
        let _node : V = prop(group_4715, "node")
        let children : V = prop(group_4715, "children")
        let class_name : V = prop(group_4715, "className")
        let props : V = without(group_4715, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("h2"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("mt-6 mb-2 text-2xl font-semibold"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "h3",
      v(fn(arg_0 : V) -> V {
        let group_4913 : V = arg_0
        let _node : V = prop(group_4913, "node")
        let children : V = prop(group_4913, "children")
        let class_name : V = prop(group_4913, "className")
        let props : V = without(group_4913, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("h3"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("mt-6 mb-2 text-xl font-semibold"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "h4",
      v(fn(arg_0 : V) -> V {
        let group_5076 : V = arg_0
        let _node : V = prop(group_5076, "node")
        let children : V = prop(group_5076, "children")
        let class_name : V = prop(group_5076, "className")
        let props : V = without(group_5076, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("h4"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("mt-6 mb-2 text-lg font-semibold"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "h5",
      v(fn(arg_0 : V) -> V {
        let group_5239 : V = arg_0
        let _node : V = prop(group_5239, "node")
        let children : V = prop(group_5239, "children")
        let class_name : V = prop(group_5239, "className")
        let props : V = without(group_5239, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("h5"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("mt-6 mb-2 text-base font-semibold"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "h6",
      v(fn(arg_0 : V) -> V {
        let group_5438 : V = arg_0
        let _node : V = prop(group_5438, "node")
        let children : V = prop(group_5438, "children")
        let class_name : V = prop(group_5438, "className")
        let props : V = without(group_5438, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("h6"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("mt-6 mb-2 text-sm font-semibold"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "table",
      v(fn(arg_0 : V) -> V {
        let group_5604 : V = arg_0
        let _node : V = prop(group_5604, "node")
        let children : V = prop(group_5604, "children")
        let class_name : V = prop(group_5604, "className")
        let props : V = without(group_5604, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("div"),
          obj([
            ("className", v("my-4 overflow-x-auto")),
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                v("table"),
                merge([
                  obj([
                    (
                      "className",
                      invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                        v("border-border w-full border-collapse border"),
                        class_name,
                      ]),
                    ),
                  ]),
                  props,
                  obj([("children", children)]),
                ]),
              ]),
            ),
          ]),
        ])
      }),
    ),
    (
      "thead",
      v(fn(arg_0 : V) -> V {
        let group_5896 : V = arg_0
        let _node : V = prop(group_5896, "node")
        let children : V = prop(group_5896, "children")
        let class_name : V = prop(group_5896, "className")
        let props : V = without(group_5896, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("thead"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("bg-muted/50"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "tbody",
      v(fn(arg_0 : V) -> V {
        let group_6045 : V = arg_0
        let _node : V = prop(group_6045, "node")
        let children : V = prop(group_6045, "children")
        let class_name : V = prop(group_6045, "className")
        let props : V = without(group_6045, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("tbody"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("divide-border divide-y"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "tr",
      v(fn(arg_0 : V) -> V {
        let group_6202 : V = arg_0
        let _node : V = prop(group_6202, "node")
        let children : V = prop(group_6202, "children")
        let class_name : V = prop(group_6202, "className")
        let props : V = without(group_6202, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("tr"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("border-border border-b"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "th",
      v(fn(arg_0 : V) -> V {
        let group_6356 : V = arg_0
        let _node : V = prop(group_6356, "node")
        let children : V = prop(group_6356, "children")
        let class_name : V = prop(group_6356, "className")
        let props : V = without(group_6356, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("th"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("px-4 py-2 text-left text-sm font-semibold"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "td",
      v(fn(arg_0 : V) -> V {
        let group_6563 : V = arg_0
        let _node : V = prop(group_6563, "node")
        let children : V = prop(group_6563, "children")
        let class_name : V = prop(group_6563, "className")
        let props : V = without(group_6563, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("td"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("px-4 py-2 text-sm"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "blockquote",
      v(fn(arg_0 : V) -> V {
        let group_6720 : V = arg_0
        let _node : V = prop(group_6720, "node")
        let children : V = prop(group_6720, "children")
        let class_name : V = prop(group_6720, "className")
        let props : V = without(group_6720, ["node", "children", "className"])
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("blockquote"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v(
                    "border-muted-foreground/30 text-muted-foreground my-4 border-l-4 pl-4 italic",
                  ),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ])
      }),
    ),
    (
      "code",
      v(fn(arg_0 : V) -> V {
        let group_6996 : V = arg_0
        let node : V = prop(group_6996, "node")
        let class_name : V = prop(group_6996, "className")
        let props : V = without(group_6996, ["node", "className"])
        let inline : V = v(
          same(
            opt(opt(opt(node, "position"), "start"), "line"),
            opt(opt(opt(node, "position"), "end"), "line"),
          ),
        )
        if truthy(v(!truthy(inline))) {
          return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("code"),
            merge([obj([("className", class_name)]), props, obj([])]),
          ])
        }
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("code"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                  v("bg-muted rounded px-1.5 py-0.5 font-mono text-sm"),
                  class_name,
                ]),
              ),
            ]),
            props,
            obj([]),
          ]),
        ])
      }),
    ),
    (
      "pre",
      v(fn(arg_0 : V) -> V {
        let group_7415 : V = arg_0
        let node : V = prop(group_7415, "node")
        let class_name : V = prop(group_7415, "className")
        let children : V = prop(group_7415, "children")
        let mut language : V = v("javascript")
        if truthy(
            v(
              same(
                v(type_name(opt(opt(node, "properties"), "className"))),
                v("string"),
              ),
            ),
          ) {
          ({
            language = call(
              prop(prop(node, "properties"), "className"),
              "replace",
              [v("language-"), v("")],
            )
            language
          })
          |> ignore
        }
        let mut code : V = v("")
        if truthy(
            then_value(
              then_value(
                invoke(
                  prop(prop(api_bindings, "dependency_2"), "isValidElement"),
                  [children],
                ),
                () => prop(children, "props"),
              ),
              () => {
                v(
                  same(
                    v(type_name(prop(prop(children, "props"), "children"))),
                    v("string"),
                  ),
                )
              },
            ),
          ) {
          ({
            code = prop(prop(children, "props"), "children")
            code
          })
          |> ignore
        } else if truthy(v(same(v(type_name(children)), v("string")))) {
          ({
            code = children
            code
          })
          |> ignore
        }
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_8"), "CodeBlock"),
          obj([
            (
              "className",
              invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                v("my-4 h-auto"),
                class_name,
              ]),
            ),
            ("code", code),
            ("language", language),
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_8"), "CodeBlockCopyButton"),
                obj([
                  (
                    "onCopy",
                    v(fn() -> V {
                      return call(global_value("console"), "log", [
                        v("Copied code to clipboard"),
                      ])
                    }),
                  ),
                  (
                    "onError",
                    v(fn() -> V {
                      return call(global_value("console"), "error", [
                        v("Failed to copy code to clipboard"),
                      ])
                    }),
                  ),
                ]),
              ]),
            ),
          ]),
        ])
      }),
    ),
  ])
  response.val = invoke(prop(prop(api_bindings, "dependency_2"), "memo"), [
    v(fn(arg_0 : V) -> V {
      let group_8286 : V = arg_0
      let class_name : V = prop(group_8286, "className")
      let options : V = prop(group_8286, "options")
      let children : V = prop(group_8286, "children")
      let should_parse_incomplete_markdown : V = default_value(
        prop(group_8286, "parseIncompleteMarkdown"),
        () => v(true),
      )
      let props : V = without(group_8286, [
        "className", "options", "children", "parseIncompleteMarkdown",
      ])
      let parsed_children : V = if truthy(
          then_value(v(same(v(type_name(children)), v("string"))), () =>
            should_parse_incomplete_markdown),
        ) {
        parse_incomplete_markdown(children)
      } else {
        children
      }
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        v("div"),
        merge([
          obj([
            (
              "className",
              invoke(prop(prop(api_bindings, "dependency_7"), "cn"), [
                v("size-full [&>*:first-child]:mt-0 [&>*:last-child]:mb-0"),
                class_name,
              ]),
            ),
          ]),
          props,
          obj([
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_3"), "default"),
                merge([
                  obj([
                    ("components", components.val),
                    (
                      "rehypePlugins",
                      sequence([
                        prop(prop(api_bindings, "dependency_4"), "default"),
                      ]),
                    ),
                    (
                      "remarkPlugins",
                      sequence([
                        prop(prop(api_bindings, "dependency_5"), "default"),
                        prop(prop(api_bindings, "dependency_6"), "default"),
                      ]),
                    ),
                    ("urlTransform", v(fn(url : V) -> V { return url })),
                  ]),
                  options,
                  obj([("children", parsed_children)]),
                ]),
              ]),
            ),
          ]),
        ]),
      ])
    }),
    v(fn(prev_props : V, next_props : V) -> V {
      return v(same(prop(prev_props, "children"), prop(next_props, "children")))
    }),
  ])
  put(response.val, "displayName", v("Response")) |> ignore
  obj([("Response", response.val)])
}
