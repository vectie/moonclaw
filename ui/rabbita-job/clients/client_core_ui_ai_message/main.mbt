///|
using @host {
  type V,
  v,
  prop,
  undef,
  invoke,
  truthy,
  same,
  obj,
  without,
  merge,
  sequence,
  fallback,
  optional_method,
}

///|
let api_bindings : V = obj([])

///|
let message : Ref[V] = Ref(undef())

///|
let message_content : Ref[V] = Ref(undef())

///|
let message_avatar : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  message.val = v(fn(arg_0 : V) -> V {
    let group_176 : V = arg_0
    let class_name : V = prop(group_176, "className")
    let from_value : V = prop(group_176, "from")
    let props : V = without(group_176, ["className", "from"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
              v("group flex w-full items-end justify-end gap-2 py-4"),
              if truthy(v(same(from_value, v("user")))) {
                v("is-user")
              } else {
                v("is-assistant flex-row-reverse justify-end")
              },
              v("[&>div]:max-w-[80%]"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  message_content.val = v(fn(arg_0 : V) -> V {
    let group_500 : V = arg_0
    let children : V = prop(group_500, "children")
    let class_name : V = prop(group_500, "className")
    let props : V = without(group_500, ["children", "className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
              v(
                "text-foreground bg-secondary flex flex-col gap-2 overflow-hidden rounded-lg px-4 py-3 text-sm",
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
  message_avatar.val = v(fn(arg_0 : V) -> V {
    let group_780 : V = arg_0
    let src : V = prop(group_780, "src")
    let name : V = prop(group_780, "name")
    let class_name : V = prop(group_780, "className")
    let props : V = without(group_780, ["src", "name", "className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_2"), "Avatar"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
              v("ring-border size-8 ring ring-1"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([
          (
            "children",
            sequence([
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_2"), "AvatarImage"),
                obj([
                  ("alt", v("")),
                  ("className", v("mt-0 mb-0")),
                  ("src", src),
                ]),
              ]),
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_2"), "AvatarFallback"),
                obj([
                  (
                    "children",
                    fallback(optional_method(name, "slice", [v(0), v(2)]), () => {
                      v("ME")
                    }),
                  ),
                ]),
              ]),
            ]),
          ),
        ]),
      ]),
    ])
  })
  obj([
    ("Message", message.val),
    ("MessageAvatar", message_avatar.val),
    ("MessageContent", message_content.val),
  ])
}
