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
  same,
  obj,
  without,
  merge,
  sequence,
  fallback,
  default_value,
  optional_method,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let carousel_context : Ref[V] = Ref(undef())

///|
fn use_carousel() -> V {
  let context : V = call(prop(api_bindings, "dependency_3"), "useContext", [
    carousel_context.val,
  ])
  if truthy(v(!truthy(context))) {
    return throw_value(
      make(global_value("Error"), [
        v("useCarousel must be used within a <Carousel />"),
      ]),
    )
  }
  return context
}

///|
fn carousel(arg_0 : V) -> V {
  let group_519 : V = arg_0
  let orientation : V = default_value(prop(group_519, "orientation"), () => {
    v("horizontal")
  })
  let opts : V = prop(group_519, "opts")
  let set_api : V = prop(group_519, "setApi")
  let plugins : V = prop(group_519, "plugins")
  let class_name : V = prop(group_519, "className")
  let children : V = prop(group_519, "children")
  let props : V = without(group_519, [
    "orientation", "opts", "setApi", "plugins", "className", "children",
  ])
  let group_629 : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "default"),
    [
      merge([
        obj([]),
        opts,
        obj([
          (
            "axis",
            if truthy(v(same(orientation, v("horizontal")))) {
              v("x")
            } else {
              v("y")
            },
          ),
        ]),
      ]),
      plugins,
    ],
  )
  let carousel_ref : V = opt(group_629, "0")
  let api : V = opt(group_629, "1")
  let group_774 : V = call(prop(api_bindings, "dependency_3"), "useState", [
    v(false),
  ])
  let can_scroll_prev : V = opt(group_774, "0")
  let set_can_scroll_prev : V = opt(group_774, "1")
  let group_841 : V = call(prop(api_bindings, "dependency_3"), "useState", [
    v(false),
  ])
  let can_scroll_next : V = opt(group_841, "0")
  let set_can_scroll_next : V = opt(group_841, "1")
  let on_select : V = call(prop(api_bindings, "dependency_3"), "useCallback", [
    v(fn(api2 : V) -> V {
      if truthy(v(!truthy(api2))) {
        return undef()
      }
      invoke(set_can_scroll_prev, [call(api2, "canScrollPrev", [])]) |> ignore
      invoke(set_can_scroll_next, [call(api2, "canScrollNext", [])]) |> ignore
      undef()
    }),
    sequence([]),
  ])
  let scroll_prev : V = call(
    prop(api_bindings, "dependency_3"),
    "useCallback",
    [
      v(fn() -> V {
        optional_method(api, "scrollPrev", []) |> ignore
        undef()
      }),
      sequence([api]),
    ],
  )
  let scroll_next : V = call(
    prop(api_bindings, "dependency_3"),
    "useCallback",
    [
      v(fn() -> V {
        optional_method(api, "scrollNext", []) |> ignore
        undef()
      }),
      sequence([api]),
    ],
  )
  let handle_key_down : V = call(
    prop(api_bindings, "dependency_3"),
    "useCallback",
    [
      v(fn(event : V) -> V {
        if truthy(v(same(prop(event, "key"), v("ArrowLeft")))) {
          call(event, "preventDefault", []) |> ignore
          invoke(scroll_prev, []) |> ignore
        } else if truthy(v(same(prop(event, "key"), v("ArrowRight")))) {
          call(event, "preventDefault", []) |> ignore
          invoke(scroll_next, []) |> ignore
        }
        undef()
      }),
      sequence([scroll_prev, scroll_next]),
    ],
  )
  call(prop(api_bindings, "dependency_3"), "useEffect", [
    v(fn() -> V {
      if truthy(fallback(v(!truthy(api)), () => v(!truthy(set_api)))) {
        return undef()
      }
      invoke(set_api, [api]) |> ignore
      undef()
    }),
    sequence([api, set_api]),
  ])
  |> ignore
  call(prop(api_bindings, "dependency_3"), "useEffect", [
    v(fn() -> V {
      if truthy(v(!truthy(api))) {
        return undef()
      }
      invoke(on_select, [api]) |> ignore
      call(api, "on", [v("reInit"), on_select]) |> ignore
      call(api, "on", [v("select"), on_select]) |> ignore
      return v(fn() -> V {
        optional_method(api, "off", [v("select"), on_select]) |> ignore
        undef()
      })
    }),
    sequence([api, on_select]),
  ])
  |> ignore
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(carousel_context.val, "Provider"),
    obj([
      (
        "value",
        obj([
          ("carouselRef", carousel_ref),
          ("api", api),
          ("opts", opts),
          (
            "orientation",
            fallback(orientation, () => {
              if truthy(v(same(opt(opts, "axis"), v("y")))) {
                v("vertical")
              } else {
                v("horizontal")
              }
            }),
          ),
          ("scrollPrev", scroll_prev),
          ("scrollNext", scroll_next),
          ("canScrollPrev", can_scroll_prev),
          ("canScrollNext", can_scroll_next),
        ]),
      ),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("div"),
          merge([
            obj([
              ("onKeyDownCapture", handle_key_down),
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
                  v("relative"),
                  class_name,
                ]),
              ),
              ("role", v("region")),
              ("aria-roledescription", v("carousel")),
              ("data-slot", v("carousel")),
            ]),
            props,
            obj([("children", children)]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn carousel_content(arg_0 : V) -> V {
  let group_2516 : V = arg_0
  let class_name : V = prop(group_2516, "className")
  let props : V = without(group_2516, ["className"])
  let group_2551 : V = use_carousel()
  let carousel_ref : V = prop(group_2551, "carouselRef")
  let orientation : V = prop(group_2551, "orientation")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    obj([
      ("ref", carousel_ref),
      ("className", v("overflow-hidden")),
      ("data-slot", v("carousel-content")),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("div"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
                  v("flex"),
                  if truthy(v(same(orientation, v("horizontal")))) {
                    v("-ml-4")
                  } else {
                    v("-mt-4 flex-col")
                  },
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
}

///|
fn carousel_item(arg_0 : V) -> V {
  let group_3028 : V = arg_0
  let class_name : V = prop(group_3028, "className")
  let props : V = without(group_3028, ["className"])
  let group_3063 : V = use_carousel()
  let orientation : V = prop(group_3063, "orientation")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("role", v("group")),
        ("aria-roledescription", v("slide")),
        ("data-slot", v("carousel-item")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
            v("min-w-0 shrink-0 grow-0 basis-full"),
            if truthy(v(same(orientation, v("horizontal")))) {
              v("pl-4")
            } else {
              v("pt-4")
            },
            class_name,
          ]),
        ),
      ]),
      props,
      obj([]),
    ]),
  ])
}

///|
fn carousel_previous(arg_0 : V) -> V {
  let group_3443 : V = arg_0
  let class_name : V = prop(group_3443, "className")
  let variant : V = default_value(prop(group_3443, "variant"), () => {
    v("outline")
  })
  let size : V = default_value(prop(group_3443, "size"), () => v("icon"))
  let props : V = without(group_3443, ["className", "variant", "size"])
  let group_3522 : V = use_carousel()
  let orientation : V = prop(group_3522, "orientation")
  let scroll_prev : V = prop(group_3522, "scrollPrev")
  let can_scroll_prev : V = prop(group_3522, "canScrollPrev")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_5"), "Button"),
    merge([
      obj([
        ("data-slot", v("carousel-previous")),
        ("variant", variant),
        ("size", size),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
            v("absolute size-8 rounded-full"),
            if truthy(v(same(orientation, v("horizontal")))) {
              v("top-1/2 -left-12 -translate-y-1/2")
            } else {
              v("-top-12 left-1/2 -translate-x-1/2 rotate-90")
            },
            class_name,
          ]),
        ),
        ("disabled", v(!truthy(can_scroll_prev))),
        ("onClick", scroll_prev),
      ]),
      props,
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_2"), "ArrowLeft"),
              obj([]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("span"),
              obj([
                ("className", v("sr-only")),
                ("children", v("Previous slide")),
              ]),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
fn carousel_next(arg_0 : V) -> V {
  let group_4180 : V = arg_0
  let class_name : V = prop(group_4180, "className")
  let variant : V = default_value(prop(group_4180, "variant"), () => {
    v("outline")
  })
  let size : V = default_value(prop(group_4180, "size"), () => v("icon"))
  let props : V = without(group_4180, ["className", "variant", "size"])
  let group_4259 : V = use_carousel()
  let orientation : V = prop(group_4259, "orientation")
  let scroll_next : V = prop(group_4259, "scrollNext")
  let can_scroll_next : V = prop(group_4259, "canScrollNext")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_5"), "Button"),
    merge([
      obj([
        ("data-slot", v("carousel-next")),
        ("variant", variant),
        ("size", size),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
            v("absolute size-8 rounded-full"),
            if truthy(v(same(orientation, v("horizontal")))) {
              v("top-1/2 -right-12 -translate-y-1/2")
            } else {
              v("-bottom-12 left-1/2 -translate-x-1/2 rotate-90")
            },
            class_name,
          ]),
        ),
        ("disabled", v(!truthy(can_scroll_next))),
        ("onClick", scroll_next),
      ]),
      props,
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_2"), "ArrowRight"),
              obj([]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("span"),
              obj([("className", v("sr-only")), ("children", v("Next slide"))]),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  carousel_context.val = call(
    prop(api_bindings, "dependency_3"),
    "createContext",
    [absent],
  )
  obj([
    ("Carousel", v(carousel)),
    ("CarouselContent", v(carousel_content)),
    ("CarouselItem", v(carousel_item)),
    ("CarouselNext", v(carousel_next)),
    ("CarouselPrevious", v(carousel_previous)),
  ])
}
