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
  truthy,
  string,
  same,
  obj,
  without,
  merge,
  sequence,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  optional_invoke,
  optional_lookup,
  type_name,
  wait,
  promise,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let filename_icon_map : Ref[V] = Ref(undef())

///|
let line_number_class_names : Ref[V] = Ref(undef())

///|
let dark_mode_class_names : Ref[V] = Ref(undef())

///|
let line_highlight_class_names : Ref[V] = Ref(undef())

///|
let line_diff_class_names : Ref[V] = Ref(undef())

///|
let line_focused_class_names : Ref[V] = Ref(undef())

///|
let word_highlight_class_names : Ref[V] = Ref(undef())

///|
let code_block_class_name : Ref[V] = Ref(undef())

///|
let code_block_context : Ref[V] = Ref(undef())

///|
let code_block : Ref[V] = Ref(undef())

///|
let code_block_header : Ref[V] = Ref(undef())

///|
let code_block_files : Ref[V] = Ref(undef())

///|
let code_block_filename : Ref[V] = Ref(undef())

///|
let code_block_select : Ref[V] = Ref(undef())

///|
let code_block_select_trigger : Ref[V] = Ref(undef())

///|
let code_block_select_value : Ref[V] = Ref(undef())

///|
let code_block_select_content : Ref[V] = Ref(undef())

///|
let code_block_select_item : Ref[V] = Ref(undef())

///|
let code_block_copy_button : Ref[V] = Ref(undef())

///|
let code_block_fallback : Ref[V] = Ref(undef())

///|
let code_block_body : Ref[V] = Ref(undef())

///|
let code_block_item : Ref[V] = Ref(undef())

///|
let code_block_content : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  filename_icon_map.val = obj([
    (".env", prop(prop(api_bindings, "dependency_1"), "SiDotenv")),
    ("*.astro", prop(prop(api_bindings, "dependency_1"), "SiAstro")),
    ("biome.json", prop(prop(api_bindings, "dependency_1"), "SiBiome")),
    (".bowerrc", prop(prop(api_bindings, "dependency_1"), "SiBower")),
    ("bun.lockb", prop(prop(api_bindings, "dependency_1"), "SiBun")),
    ("*.c", prop(prop(api_bindings, "dependency_1"), "SiC")),
    ("*.cpp", prop(prop(api_bindings, "dependency_1"), "SiCplusplus")),
    (
      ".circleci/config.yml",
      prop(prop(api_bindings, "dependency_1"), "SiCircleci"),
    ),
    ("*.coffee", prop(prop(api_bindings, "dependency_1"), "SiCoffeescript")),
    ("*.module.css", prop(prop(api_bindings, "dependency_1"), "SiCssmodules")),
    ("*.css", prop(prop(api_bindings, "dependency_1"), "SiCss")),
    ("*.dart", prop(prop(api_bindings, "dependency_1"), "SiDart")),
    ("Dockerfile", prop(prop(api_bindings, "dependency_1"), "SiDocker")),
    (
      "docusaurus.config.js",
      prop(prop(api_bindings, "dependency_1"), "SiDocusaurus"),
    ),
    (
      ".editorconfig",
      prop(prop(api_bindings, "dependency_1"), "SiEditorconfig"),
    ),
    (".eslintrc", prop(prop(api_bindings, "dependency_1"), "SiEslint")),
    ("eslint.config.*", prop(prop(api_bindings, "dependency_1"), "SiEslint")),
    ("gatsby-config.*", prop(prop(api_bindings, "dependency_1"), "SiGatsby")),
    (".gitignore", prop(prop(api_bindings, "dependency_1"), "SiGitignoredotio")),
    ("*.go", prop(prop(api_bindings, "dependency_1"), "SiGo")),
    ("*.graphql", prop(prop(api_bindings, "dependency_1"), "SiGraphql")),
    ("*.sh", prop(prop(api_bindings, "dependency_1"), "SiGnubash")),
    ("Gruntfile.*", prop(prop(api_bindings, "dependency_1"), "SiGrunt")),
    ("gulpfile.*", prop(prop(api_bindings, "dependency_1"), "SiGulp")),
    ("*.hbs", prop(prop(api_bindings, "dependency_1"), "SiHandlebarsdotjs")),
    ("*.html", prop(prop(api_bindings, "dependency_1"), "SiHtml5")),
    ("*.js", prop(prop(api_bindings, "dependency_1"), "SiJavascript")),
    ("*.json", prop(prop(api_bindings, "dependency_1"), "SiJson")),
    ("*.test.js", prop(prop(api_bindings, "dependency_1"), "SiJest")),
    ("*.less", prop(prop(api_bindings, "dependency_1"), "SiLess")),
    ("*.md", prop(prop(api_bindings, "dependency_1"), "SiMarkdown")),
    ("*.mdx", prop(prop(api_bindings, "dependency_1"), "SiMdx")),
    ("mintlify.json", prop(prop(api_bindings, "dependency_1"), "SiMintlify")),
    ("mocha.opts", prop(prop(api_bindings, "dependency_1"), "SiMocha")),
    (
      "*.mustache",
      prop(prop(api_bindings, "dependency_1"), "SiHandlebarsdotjs"),
    ),
    ("*.sql", prop(prop(api_bindings, "dependency_1"), "SiMysql")),
    ("next.config.*", prop(prop(api_bindings, "dependency_1"), "SiNextdotjs")),
    ("*.pl", prop(prop(api_bindings, "dependency_1"), "SiPerl")),
    ("*.php", prop(prop(api_bindings, "dependency_1"), "SiPhp")),
    ("postcss.config.*", prop(prop(api_bindings, "dependency_1"), "SiPostcss")),
    (
      "prettier.config.*",
      prop(prop(api_bindings, "dependency_1"), "SiPrettier"),
    ),
    ("*.prisma", prop(prop(api_bindings, "dependency_1"), "SiPrisma")),
    ("*.pug", prop(prop(api_bindings, "dependency_1"), "SiPug")),
    ("*.py", prop(prop(api_bindings, "dependency_1"), "SiPython")),
    ("*.r", prop(prop(api_bindings, "dependency_1"), "SiR")),
    ("*.rb", prop(prop(api_bindings, "dependency_1"), "SiRuby")),
    ("*.jsx", prop(prop(api_bindings, "dependency_1"), "SiReact")),
    ("*.js", prop(prop(api_bindings, "dependency_1"), "SiReact")),
    ("readme.md", prop(prop(api_bindings, "dependency_1"), "SiReadme")),
    ("*.rdb", prop(prop(api_bindings, "dependency_1"), "SiRedis")),
    ("remix.config.*", prop(prop(api_bindings, "dependency_1"), "SiRemix")),
    ("*.riv", prop(prop(api_bindings, "dependency_1"), "SiRive")),
    (
      "rollup.config.*",
      prop(prop(api_bindings, "dependency_1"), "SiRollupdotjs"),
    ),
    ("sanity.config.*", prop(prop(api_bindings, "dependency_1"), "SiSanity")),
    ("*.sass", prop(prop(api_bindings, "dependency_1"), "SiSass")),
    ("*.scss", prop(prop(api_bindings, "dependency_1"), "SiSass")),
    ("*.sc", prop(prop(api_bindings, "dependency_1"), "SiScala")),
    ("*.scala", prop(prop(api_bindings, "dependency_1"), "SiScala")),
    (
      "sentry.client.config.*",
      prop(prop(api_bindings, "dependency_1"), "SiSentry"),
    ),
    ("components.json", prop(prop(api_bindings, "dependency_1"), "SiShadcnui")),
    (
      "storybook.config.*",
      prop(prop(api_bindings, "dependency_1"), "SiStorybook"),
    ),
    (
      "stylelint.config.*",
      prop(prop(api_bindings, "dependency_1"), "SiStylelint"),
    ),
    (
      ".sublime-settings",
      prop(prop(api_bindings, "dependency_1"), "SiSublimetext"),
    ),
    ("*.svelte", prop(prop(api_bindings, "dependency_1"), "SiSvelte")),
    ("*.svg", prop(prop(api_bindings, "dependency_1"), "SiSvg")),
    ("*.swift", prop(prop(api_bindings, "dependency_1"), "SiSwift")),
    (
      "tailwind.config.*",
      prop(prop(api_bindings, "dependency_1"), "SiTailwindcss"),
    ),
    ("*.toml", prop(prop(api_bindings, "dependency_1"), "SiToml")),
    ("*.js", prop(prop(api_bindings, "dependency_1"), "SiTypescript")),
    ("vercel.json", prop(prop(api_bindings, "dependency_1"), "SiVercel")),
    ("vite.config.*", prop(prop(api_bindings, "dependency_1"), "SiVite")),
    ("*.vue", prop(prop(api_bindings, "dependency_1"), "SiVuedotjs")),
    ("*.wasm", prop(prop(api_bindings, "dependency_1"), "SiWebassembly")),
  ])
  line_number_class_names.val = invoke(
    prop(prop(api_bindings, "dependency_5"), "cn"),
    [
      v("[&_code]:[counter-reset:line]"),
      v("[&_code]:[counter-increment:line_0]"),
      v("[&_.line]:before:content-[counter(line)]"),
      v("[&_.line]:before:inline-block"),
      v("[&_.line]:before:[counter-increment:line]"),
      v("[&_.line]:before:w-4"),
      v("[&_.line]:before:mr-4"),
      v("[&_.line]:before:text-[13px]"),
      v("[&_.line]:before:text-right"),
      v("[&_.line]:before:text-muted-foreground/50"),
      v("[&_.line]:before:font-mono"),
      v("[&_.line]:before:select-none"),
    ],
  )
  dark_mode_class_names.val = invoke(
    prop(prop(api_bindings, "dependency_5"), "cn"),
    [
      v("dark:[&_.shiki]:!text-[var(--shiki-dark)]"),
      v("dark:[&_.shiki]:!bg-[var(--shiki-dark-bg)]"),
      v("dark:[&_.shiki]:![font-style:var(--shiki-dark-font-style)]"),
      v("dark:[&_.shiki]:![font-weight:var(--shiki-dark-font-weight)]"),
      v("dark:[&_.shiki]:![text-decoration:var(--shiki-dark-text-decoration)]"),
      v("dark:[&_.shiki_span]:!text-[var(--shiki-dark)]"),
      v("dark:[&_.shiki_span]:![font-style:var(--shiki-dark-font-style)]"),
      v("dark:[&_.shiki_span]:![font-weight:var(--shiki-dark-font-weight)]"),
      v(
        "dark:[&_.shiki_span]:![text-decoration:var(--shiki-dark-text-decoration)]",
      ),
    ],
  )
  line_highlight_class_names.val = invoke(
    prop(prop(api_bindings, "dependency_5"), "cn"),
    [
      v("[&_.line.highlighted]:bg-blue-50"),
      v("[&_.line.highlighted]:after:bg-blue-500"),
      v("[&_.line.highlighted]:after:absolute"),
      v("[&_.line.highlighted]:after:left-0"),
      v("[&_.line.highlighted]:after:top-0"),
      v("[&_.line.highlighted]:after:bottom-0"),
      v("[&_.line.highlighted]:after:w-0.5"),
      v("dark:[&_.line.highlighted]:!bg-blue-500/10"),
    ],
  )
  line_diff_class_names.val = invoke(
    prop(prop(api_bindings, "dependency_5"), "cn"),
    [
      v("[&_.line.diff]:after:absolute"),
      v("[&_.line.diff]:after:left-0"),
      v("[&_.line.diff]:after:top-0"),
      v("[&_.line.diff]:after:bottom-0"),
      v("[&_.line.diff]:after:w-0.5"),
      v("[&_.line.diff.add]:bg-emerald-50"),
      v("[&_.line.diff.add]:after:bg-emerald-500"),
      v("[&_.line.diff.remove]:bg-rose-50"),
      v("[&_.line.diff.remove]:after:bg-rose-500"),
      v("dark:[&_.line.diff.add]:!bg-emerald-500/10"),
      v("dark:[&_.line.diff.remove]:!bg-rose-500/10"),
    ],
  )
  line_focused_class_names.val = invoke(
    prop(prop(api_bindings, "dependency_5"), "cn"),
    [
      v("[&_code:has(.focused)_.line]:blur-[2px]"),
      v("[&_code:has(.focused)_.line.focused]:blur-none"),
    ],
  )
  word_highlight_class_names.val = invoke(
    prop(prop(api_bindings, "dependency_5"), "cn"),
    [
      v("[&_.highlighted-word]:bg-blue-50"),
      v("dark:[&_.highlighted-word]:!bg-blue-500/10"),
    ],
  )
  code_block_class_name.val = invoke(
    prop(prop(api_bindings, "dependency_5"), "cn"),
    [
      v("mt-0 bg-background text-sm"),
      v("[&_pre]:py-4"),
      v("[&_.shiki]:!bg-[var(--shiki-bg)]"),
      v("[&_code]:w-full"),
      v("[&_code]:grid"),
      v("[&_code]:overflow-x-auto"),
      v("[&_code]:bg-transparent"),
      v("[&_.line]:px-4"),
      v("[&_.line]:w-full"),
      v("[&_.line]:relative"),
    ],
  )
  code_block_context.val = invoke(
    prop(prop(api_bindings, "dependency_4"), "createContext"),
    [
      obj([
        (
          "value",
          {
            v(0) |> ignore
            undef()
          },
        ),
        (
          "onValueChange",
          {
            v(0) |> ignore
            undef()
          },
        ),
        ("data", sequence([])),
      ]),
    ],
  )
  code_block.val = v(fn(arg_0 : V) -> V {
    let group_5815 : V = arg_0
    let controlled_value : V = prop(group_5815, "value")
    let controlled_on_value_change : V = prop(group_5815, "onValueChange")
    let default_value_value : V = prop(group_5815, "defaultValue")
    let class_name : V = prop(group_5815, "className")
    let data : V = prop(group_5815, "data")
    let props : V = without(group_5815, [
      "value", "onValueChange", "defaultValue", "className", "data",
    ])
    let group_5949 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useControllableState"),
      [
        obj([
          ("defaultProp", coalesce(default_value_value, () => v(""))),
          ("prop", controlled_value),
          ("onChange", controlled_on_value_change),
        ]),
      ],
    )
    let value : V = opt(group_5949, "0")
    let on_value_change : V = opt(group_5949, "1")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(code_block_context.val, "Provider"),
      obj([
        (
          "value",
          obj([
            ("value", value),
            ("onValueChange", on_value_change),
            ("data", data),
          ]),
        ),
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("div"),
            merge([
              obj([
                (
                  "className",
                  invoke(prop(prop(api_bindings, "dependency_5"), "cn"), [
                    v("size-full overflow-hidden rounded-md border"),
                    class_name,
                  ]),
                ),
              ]),
              props,
              obj([]),
            ]),
          ]),
        ),
      ]),
    ])
  })
  code_block_header.val = v(fn(arg_0 : V) -> V {
    let group_6386 : V = arg_0
    let class_name : V = prop(group_6386, "className")
    let props : V = without(group_6386, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_5"), "cn"), [
              v("bg-secondary flex flex-row items-center border-b p-1"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  code_block_files.val = v(fn(arg_0 : V) -> V {
    let group_6600 : V = arg_0
    let class_name : V = prop(group_6600, "className")
    let children : V = prop(group_6600, "children")
    let props : V = without(group_6600, ["className", "children"])
    let group_6654 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useContext"),
      [code_block_context.val],
    )
    let data : V = prop(group_6654, "data")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_5"), "cn"), [
              v("flex grow flex-row items-center gap-2"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([("children", call(data, "map", [children]))]),
      ]),
    ])
  })
  code_block_filename.val = v(fn(arg_0 : V) -> V {
    let group_6907 : V = arg_0
    let _class_name : V = prop(group_6907, "className")
    let icon : V = prop(group_6907, "icon")
    let value : V = prop(group_6907, "value")
    let children : V = prop(group_6907, "children")
    let props : V = without(group_6907, [
      "className", "icon", "value", "children",
    ])
    let group_6978 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useContext"),
      [code_block_context.val],
    )
    let active_value : V = prop(group_6978, "value")
    let default_icon : V = optional_lookup(
      call(
        call(global_value("Object"), "entries", [filename_icon_map.val]),
        "find",
        [
          v(fn(arg_0 : V) -> V {
            let group_7093 : V = arg_0
            let pattern : V = opt(group_7093, "0")
            let regex : V = make(global_value("RegExp"), [
              v(
                "^" +
                string(
                  call(
                    call(
                      call(pattern, "replace", [
                        make(global_value("RegExp"), [v("\\\\"), v("g")]),
                        v("\\\\"),
                      ]),
                      "replace",
                      [
                        make(global_value("RegExp"), [v("\\."), v("g")]),
                        v("\\."),
                      ],
                    ),
                    "replace",
                    [make(global_value("RegExp"), [v("\\*"), v("g")]), v(".*")],
                  ),
                ) +
                "$",
              ),
            ])
            return call(regex, "test", [children])
          }),
        ],
      ),
      v(1),
    )
    let icon : V = coalesce(icon, () => default_icon)
    if truthy(v(!same(value, active_value))) {
      return absent
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            v(
              "bg-secondary text-muted-foreground flex items-center gap-2 px-4 py-1.5 text-xs",
            ),
          ),
        ]),
        props,
        obj([
          (
            "children",
            sequence([
              then_value(icon, () => {
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  icon,
                  obj([("className", v("h-4 w-4 shrink-0"))]),
                ])
              }),
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                v("span"),
                obj([
                  ("className", v("flex-1 truncate")),
                  ("children", children),
                ]),
              ]),
            ]),
          ),
        ]),
      ]),
    ])
  })
  code_block_select.val = v(fn(props : V) -> V {
    let group_7771 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useContext"),
      [code_block_context.val],
    )
    let value : V = prop(group_7771, "value")
    let on_value_change : V = prop(group_7771, "onValueChange")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_7"), "Select"),
      merge([
        obj([("onValueChange", on_value_change), ("value", value)]),
        props,
        obj([]),
      ]),
    ])
  })
  code_block_select_trigger.val = v(fn(arg_0 : V) -> V {
    let group_7937 : V = arg_0
    let class_name : V = prop(group_7937, "className")
    let props : V = without(group_7937, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_7"), "SelectTrigger"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_5"), "cn"), [
              v("text-muted-foreground w-fit border-none text-xs shadow-none"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  code_block_select_value.val = v(fn(props : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_7"), "SelectValue"),
      merge([obj([]), props, obj([])]),
    ])
  })
  code_block_select_content.val = v(fn(arg_0 : V) -> V {
    let group_8262 : V = arg_0
    let children : V = prop(group_8262, "children")
    let props : V = without(group_8262, ["children"])
    let group_8303 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useContext"),
      [code_block_context.val],
    )
    let data : V = prop(group_8303, "data")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_7"), "SelectContent"),
      merge([obj([]), props, obj([("children", call(data, "map", [children]))])]),
    ])
  })
  code_block_select_item.val = v(fn(arg_0 : V) -> V {
    let group_8465 : V = arg_0
    let class_name : V = prop(group_8465, "className")
    let props : V = without(group_8465, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_7"), "SelectItem"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_5"), "cn"), [
              v("text-sm"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  code_block_copy_button.val = v(fn(arg_0 : V) -> V {
    let group_8610 : V = arg_0
    let as_child : V = prop(group_8610, "asChild")
    let on_copy : V = prop(group_8610, "onCopy")
    let on_error : V = prop(group_8610, "onError")
    let timeout : V = default_value(prop(group_8610, "timeout"), () => v(2000))
    let children : V = prop(group_8610, "children")
    let class_name : V = prop(group_8610, "className")
    let props : V = without(group_8610, [
      "asChild", "onCopy", "onError", "timeout", "children", "className",
    ])
    let group_8713 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useState"),
      [v(false)],
    )
    let is_copied : V = opt(group_8713, "0")
    let set_is_copied : V = opt(group_8713, "1")
    let group_8764 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useContext"),
      [code_block_context.val],
    )
    let data : V = prop(group_8764, "data")
    let value : V = prop(group_8764, "value")
    let code : V = opt(
      call(data, "find", [
        v(fn(item : V) -> V { return v(same(prop(item, "language"), value)) }),
      ]),
      "code",
    )
    let copy_to_clipboard : V = v(fn() -> V {
      if truthy(
          fallback(
            fallback(
              v(same(v(type_name(global_value("window"))), v("undefined"))),
              () => {
                v(
                  !truthy(
                    prop(
                      prop(global_value("navigator"), "clipboard"),
                      "writeText",
                    ),
                  ),
                )
              },
            ),
            () => v(!truthy(code)),
          ),
        ) {
        return undef()
      }
      call(
        call(prop(global_value("navigator"), "clipboard"), "writeText", [code]),
        "then",
        [
          v(fn() -> V {
            invoke(set_is_copied, [v(true)]) |> ignore
            optional_invoke(on_copy, []) |> ignore
            invoke(global_value("setTimeout"), [
              v(fn() -> V { return invoke(set_is_copied, [v(false)]) }),
              timeout,
            ])
            |> ignore
            undef()
          }),
          on_error,
        ],
      )
      |> ignore
      undef()
    })
    if truthy(as_child) {
      return invoke(prop(prop(api_bindings, "dependency_4"), "cloneElement"), [
        children,
        obj([("onClick", copy_to_clipboard)]),
      ])
    }
    let icon : V = if truthy(is_copied) {
      prop(prop(api_bindings, "dependency_3"), "CheckIcon")
    } else {
      prop(prop(api_bindings, "dependency_3"), "CopyIcon")
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_6"), "Button"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_5"), "cn"), [
              v("shrink-0"),
              class_name,
            ]),
          ),
          ("onClick", copy_to_clipboard),
          ("size", v("icon")),
          ("variant", v("ghost")),
        ]),
        props,
        obj([
          (
            "children",
            coalesce(children, () => {
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                icon,
                obj([("className", v("text-muted-foreground")), ("size", v(14))]),
              ])
            }),
          ),
        ]),
      ]),
    ])
  })
  code_block_fallback.val = v(fn(arg_0 : V) -> V {
    let group_9714 : V = arg_0
    let children : V = prop(group_9714, "children")
    let props : V = without(group_9714, ["children"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([]),
        props,
        obj([
          (
            "children",
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("pre"),
              obj([
                ("className", v("w-full")),
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    v("code"),
                    obj([
                      (
                        "children",
                        optional_method(
                          optional_method(
                            optional_method(children, "toString", []),
                            "split",
                            [v("\n")],
                          ),
                          "map",
                          [
                            v(fn(line : V, i : V) -> V {
                              return invoke(
                                prop(prop(api_bindings, "dependency_0"), "jsx"),
                                [
                                  v("span"),
                                  obj([
                                    ("className", v("line")),
                                    ("children", line),
                                  ]),
                                  i,
                                ],
                              )
                            }),
                          ],
                        ),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ),
        ]),
      ]),
    ])
  })
  code_block_body.val = v(fn(arg_0 : V) -> V {
    let group_10044 : V = arg_0
    let children : V = prop(group_10044, "children")
    let props : V = without(group_10044, ["children"])
    let group_10081 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useContext"),
      [code_block_context.val],
    )
    let data : V = prop(group_10081, "data")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([obj([]), props, obj([("children", call(data, "map", [children]))])]),
    ])
  })
  code_block_item.val = v(fn(arg_0 : V) -> V {
    let group_10229 : V = arg_0
    let children : V = prop(group_10229, "children")
    let line_numbers : V = default_value(prop(group_10229, "lineNumbers"), () => {
      v(true)
    })
    let class_name : V = prop(group_10229, "className")
    let value : V = prop(group_10229, "value")
    let props : V = without(group_10229, [
      "children", "lineNumbers", "className", "value",
    ])
    let group_10314 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useContext"),
      [code_block_context.val],
    )
    let active_value : V = prop(group_10314, "value")
    if truthy(v(!same(value, active_value))) {
      return absent
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_5"), "cn"), [
              code_block_class_name.val,
              line_highlight_class_names.val,
              line_diff_class_names.val,
              line_focused_class_names.val,
              word_highlight_class_names.val,
              dark_mode_class_names.val,
              then_value(line_numbers, () => line_number_class_names.val),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([("children", children)]),
      ]),
    ])
  })
  code_block_content.val = v(fn(arg_0 : V) -> V {
    let group_10813 : V = arg_0
    let children : V = prop(group_10813, "children")
    let themes : V = default_value(prop(group_10813, "themes"), () => {
      obj([("light", v("vitesse-light")), ("dark", v("vitesse-dark"))])
    })
    let language : V = default_value(prop(group_10813, "language"), () => {
      v("typescript")
    })
    let syntax_highlighting : V = default_value(
      prop(group_10813, "syntaxHighlighting"),
      () => v(true),
    )
    let props : V = without(group_10813, [
      "children", "themes", "language", "syntaxHighlighting",
    ])
    let group_10981 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useState"),
      [v("")],
    )
    let highlighted_code : V = opt(group_10981, "0")
    let set_highlighted_code : V = opt(group_10981, "1")
    let group_11043 : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "useState"),
      [syntax_highlighting],
    )
    let is_loading : V = opt(group_11043, "0")
    let set_is_loading : V = opt(group_11043, "1")
    invoke(prop(prop(api_bindings, "dependency_4"), "useEffect"), [
      v(fn() -> V {
        if truthy(v(!truthy(syntax_highlighting))) {
          invoke(set_is_loading, [v(false)]) |> ignore
          return undef()
        }
        let load_highlighted_code : V = v(fn() -> V {
          promise(() => {
            let attempted = wrap_async(() => {
              let group_11271 : V = wait(() => {
                invoke(prop(api_bindings, "load_0"), [])
              })
              let code_to_html : V = prop(group_11271, "codeToHtml")
              let html : V = wait(() => {
                invoke(code_to_html, [
                  children,
                  obj([
                    ("lang", language),
                    (
                      "themes",
                      obj([
                        ("light", prop(themes, "light")),
                        ("dark", prop(themes, "dark")),
                      ]),
                    ),
                  ]),
                ])
              })
              @host.checked(() => invoke(set_highlighted_code, [html]))
              |> ignore
              @host.checked(() => invoke(set_is_loading, [v(false)])) |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                @host.checked(() => {
                  call(global_value("console"), "error", [
                    v(
                      "Failed to highlight code for language \"" +
                      string(language) +
                      "\":",
                    ),
                    error_value,
                  ])
                })
                |> ignore
                @host.checked(() => invoke(set_is_loading, [v(false)]))
                |> ignore
              }
            }
            undef()
          })
        })
        invoke(load_highlighted_code, []) |> ignore
        undef()
      }),
      sequence([children, language, themes, syntax_highlighting]),
    ])
    |> ignore
    if truthy(fallback(v(!truthy(syntax_highlighting)), () => is_loading)) {
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        code_block_fallback.val,
        merge([obj([]), props, obj([("children", children)])]),
      ])
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([("dangerouslySetInnerHTML", obj([("__html", highlighted_code)]))]),
        props,
        obj([]),
      ]),
    ])
  })
  obj([
    ("CodeBlock", code_block.val),
    ("CodeBlockBody", code_block_body.val),
    ("CodeBlockContent", code_block_content.val),
    ("CodeBlockCopyButton", code_block_copy_button.val),
    ("CodeBlockFilename", code_block_filename.val),
    ("CodeBlockFiles", code_block_files.val),
    ("CodeBlockHeader", code_block_header.val),
    ("CodeBlockItem", code_block_item.val),
    ("CodeBlockSelect", code_block_select.val),
    ("CodeBlockSelectContent", code_block_select_content.val),
    ("CodeBlockSelectItem", code_block_select_item.val),
    ("CodeBlockSelectTrigger", code_block_select_trigger.val),
    ("CodeBlockSelectValue", code_block_select_value.val),
  ])
}
