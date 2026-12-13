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
  lookup,
  truthy,
  string,
  combine,
  obj,
  without,
  merge,
  sequence,
  coalesce,
  then_value,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
let carousel_api_context : Ref[V] = Ref(undef())

///|
let use_carousel_api : Ref[V] = Ref(undef())

///|
let inline_citation : Ref[V] = Ref(undef())

///|
let inline_citation_text : Ref[V] = Ref(undef())

///|
let inline_citation_card : Ref[V] = Ref(undef())

///|
let inline_citation_card_trigger : Ref[V] = Ref(undef())

///|
let inline_citation_card_body : Ref[V] = Ref(undef())

///|
let inline_citation_carousel : Ref[V] = Ref(undef())

///|
let inline_citation_carousel_content : Ref[V] = Ref(undef())

///|
let inline_citation_carousel_item : Ref[V] = Ref(undef())

///|
let inline_citation_carousel_header : Ref[V] = Ref(undef())

///|
let inline_citation_carousel_index : Ref[V] = Ref(undef())

///|
let inline_citation_carousel_prev : Ref[V] = Ref(undef())

///|
let inline_citation_carousel_next : Ref[V] = Ref(undef())

///|
let inline_citation_source : Ref[V] = Ref(undef())

///|
let inline_citation_quote : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  carousel_api_context.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "createContext"),
    [
      {
        v(0) |> ignore
        undef()
      },
    ],
  )
  use_carousel_api.val = v(fn() -> V {
    let api : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useContext"),
      [carousel_api_context.val],
    )
    return api
  })
  inline_citation.val = v(fn(arg_0 : V) -> V {
    let group_645 : V = arg_0
    let class_name : V = prop(group_645, "className")
    let props : V = without(group_645, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("span"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("group inline items-center gap-1"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  inline_citation_text.val = v(fn(arg_0 : V) -> V {
    let group_825 : V = arg_0
    let class_name : V = prop(group_825, "className")
    let props : V = without(group_825, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("span"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("group-hover:bg-accent transition-colors"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  inline_citation_card.val = v(fn(props : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_6"), "HoverCard"),
      merge([obj([("closeDelay", v(0)), ("openDelay", v(0))]), props, obj([])]),
    ])
  })
  inline_citation_card_trigger.val = v(fn(arg_0 : V) -> V {
    let group_1133 : V = arg_0
    let sources : V = prop(group_1133, "sources")
    let class_name : V = prop(group_1133, "className")
    let props : V = without(group_1133, ["sources", "className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_6"), "HoverCardTrigger"),
      obj([
        ("asChild", v(true)),
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_4"), "Badge"),
            merge([
              obj([
                (
                  "className",
                  invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                    v("ml-1 rounded-full"),
                    class_name,
                  ]),
                ),
                ("variant", v("secondary")),
              ]),
              props,
              obj([
                (
                  "children",
                  if truthy(prop(sources, "length")) {
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                      prop(prop(api_bindings, "dependency_0"), "Fragment"),
                      obj([
                        (
                          "children",
                          sequence([
                            prop(
                              make(global_value("URL"), [lookup(sources, v(0))]),
                              "hostname",
                            ),
                            v(" "),
                            then_value(v(scalar(sources, "length") > 1.0), () => {
                              v(
                                "+" + string(v(scalar(sources, "length") - 1.0)),
                              )
                            }),
                          ]),
                        ),
                      ]),
                    ])
                  } else {
                    v("unknown")
                  },
                ),
              ]),
            ]),
          ]),
        ),
      ]),
    ])
  })
  inline_citation_card_body.val = v(fn(arg_0 : V) -> V {
    let group_1605 : V = arg_0
    let class_name : V = prop(group_1605, "className")
    let props : V = without(group_1605, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_6"), "HoverCardContent"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("relative w-80 p-0"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  inline_citation_carousel.val = v(fn(arg_0 : V) -> V {
    let group_1769 : V = arg_0
    let class_name : V = prop(group_1769, "className")
    let children : V = prop(group_1769, "children")
    let props : V = without(group_1769, ["className", "children"])
    let group_1823 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useState"),
      [],
    )
    let api : V = opt(group_1823, "0")
    let set_api : V = opt(group_1823, "1")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(carousel_api_context.val, "Provider"),
      obj([
        ("value", api),
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_5"), "Carousel"),
            merge([
              obj([
                (
                  "className",
                  invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                    v("w-full"),
                    class_name,
                  ]),
                ),
                ("setApi", set_api),
              ]),
              props,
              obj([("children", children)]),
            ]),
          ]),
        ),
      ]),
    ])
  })
  inline_citation_carousel_content.val = v(fn(props : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_5"), "CarouselContent"),
      merge([obj([]), props, obj([])]),
    ])
  })
  inline_citation_carousel_item.val = v(fn(arg_0 : V) -> V {
    let group_2175 : V = arg_0
    let class_name : V = prop(group_2175, "className")
    let props : V = without(group_2175, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_5"), "CarouselItem"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("w-full space-y-2 p-4"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  inline_citation_carousel_header.val = v(fn(arg_0 : V) -> V {
    let group_2344 : V = arg_0
    let class_name : V = prop(group_2344, "className")
    let props : V = without(group_2344, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v(
                "bg-secondary flex items-center justify-between gap-2 rounded-t-md p-2",
              ),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  inline_citation_carousel_index.val = v(fn(arg_0 : V) -> V {
    let group_2588 : V = arg_0
    let children : V = prop(group_2588, "children")
    let class_name : V = prop(group_2588, "className")
    let props : V = without(group_2588, ["children", "className"])
    let api : V = invoke(use_carousel_api.val, [])
    let group_2674 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useState"),
      [v(0)],
    )
    let current_value : V = opt(group_2674, "0")
    let set_current : V = opt(group_2674, "1")
    let group_2719 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useState"),
      [v(0)],
    )
    let count : V = opt(group_2719, "0")
    let set_count : V = opt(group_2719, "1")
    invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
      v(fn() -> V {
        if truthy(v(!truthy(api))) {
          return undef()
        }
        invoke(set_count, [prop(call(api, "scrollSnapList", []), "length")])
        |> ignore
        invoke(set_current, [combine(call(api, "selectedScrollSnap", []), v(1))])
        |> ignore
        call(api, "on", [
          v("select"),
          v(fn() -> V {
            invoke(set_current, [
              combine(call(api, "selectedScrollSnap", []), v(1)),
            ])
            |> ignore
            undef()
          }),
        ])
        |> ignore
        undef()
      }),
      sequence([api]),
    ])
    |> ignore
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v(
                "text-muted-foreground flex flex-1 items-center justify-end px-3 py-1 text-xs",
              ),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([
          (
            "children",
            coalesce(children, () => {
              v(string(current_value) + "/" + string(count))
            }),
          ),
        ]),
      ]),
    ])
  })
  inline_citation_carousel_prev.val = v(fn(arg_0 : V) -> V {
    let group_3294 : V = arg_0
    let class_name : V = prop(group_3294, "className")
    let props : V = without(group_3294, ["className"])
    let api : V = invoke(use_carousel_api.val, [])
    let handle_click : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useCallback"),
      [
        v(fn() -> V {
          if truthy(api) {
            call(api, "scrollPrev", []) |> ignore
          }
          undef()
        }),
        sequence([api]),
      ],
    )
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("button"),
      merge([
        obj([
          ("aria-label", v("Previous")),
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("shrink-0"),
              class_name,
            ]),
          ),
          ("onClick", handle_click),
          ("type", v("button")),
        ]),
        props,
        obj([
          (
            "children",
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_1"), "ArrowLeftIcon"),
              obj([("className", v("text-muted-foreground size-4"))]),
            ]),
          ),
        ]),
      ]),
    ])
  })
  inline_citation_carousel_next.val = v(fn(arg_0 : V) -> V {
    let group_3800 : V = arg_0
    let class_name : V = prop(group_3800, "className")
    let props : V = without(group_3800, ["className"])
    let api : V = invoke(use_carousel_api.val, [])
    let handle_click : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useCallback"),
      [
        v(fn() -> V {
          if truthy(api) {
            call(api, "scrollNext", []) |> ignore
          }
          undef()
        }),
        sequence([api]),
      ],
    )
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("button"),
      merge([
        obj([
          ("aria-label", v("Next")),
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("shrink-0"),
              class_name,
            ]),
          ),
          ("onClick", handle_click),
          ("type", v("button")),
        ]),
        props,
        obj([
          (
            "children",
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_1"), "ArrowRightIcon"),
              obj([("className", v("text-muted-foreground size-4"))]),
            ]),
          ),
        ]),
      ]),
    ])
  })
  inline_citation_source.val = v(fn(arg_0 : V) -> V {
    let group_4297 : V = arg_0
    let title : V = prop(group_4297, "title")
    let url : V = prop(group_4297, "url")
    let description : V = prop(group_4297, "description")
    let class_name : V = prop(group_4297, "className")
    let children : V = prop(group_4297, "children")
    let props : V = without(group_4297, [
      "title", "url", "description", "className", "children",
    ])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("space-y-1"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([
          (
            "children",
            sequence([
              then_value(title, () => {
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  v("h4"),
                  obj([
                    (
                      "className",
                      v("truncate text-sm leading-tight font-medium"),
                    ),
                    ("children", title),
                  ]),
                ])
              }),
              then_value(url, () => {
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  v("p"),
                  obj([
                    (
                      "className",
                      v("text-muted-foreground truncate text-xs break-all"),
                    ),
                    ("children", url),
                  ]),
                ])
              }),
              then_value(description, () => {
                invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                  v("p"),
                  obj([
                    (
                      "className",
                      v(
                        "text-muted-foreground line-clamp-3 text-sm leading-relaxed",
                      ),
                    ),
                    ("children", description),
                  ]),
                ])
              }),
              children,
            ]),
          ),
        ]),
      ]),
    ])
  })
  inline_citation_quote.val = v(fn(arg_0 : V) -> V {
    let group_4885 : V = arg_0
    let children : V = prop(group_4885, "children")
    let class_name : V = prop(group_4885, "className")
    let props : V = without(group_4885, ["children", "className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("blockquote"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v(
                "border-muted text-muted-foreground border-l-2 pl-3 text-sm italic",
              ),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([("children", children)]),
      ]),
    ])
  })
  obj([
    ("InlineCitation", inline_citation.val),
    ("InlineCitationCard", inline_citation_card.val),
    ("InlineCitationCardBody", inline_citation_card_body.val),
    ("InlineCitationCardTrigger", inline_citation_card_trigger.val),
    ("InlineCitationCarousel", inline_citation_carousel.val),
    ("InlineCitationCarouselContent", inline_citation_carousel_content.val),
    ("InlineCitationCarouselHeader", inline_citation_carousel_header.val),
    ("InlineCitationCarouselIndex", inline_citation_carousel_index.val),
    ("InlineCitationCarouselItem", inline_citation_carousel_item.val),
    ("InlineCitationCarouselNext", inline_citation_carousel_next.val),
    ("InlineCitationCarouselPrev", inline_citation_carousel_prev.val),
    ("InlineCitationQuote", inline_citation_quote.val),
    ("InlineCitationSource", inline_citation_source.val),
    ("InlineCitationText", inline_citation_text.val),
  ])
}
