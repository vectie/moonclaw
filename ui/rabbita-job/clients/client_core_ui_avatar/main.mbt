///|
using @host {type V, v, prop, invoke, obj, without, merge}

///|
let api_bindings : V = obj([])

///|
fn avatar(arg_0 : V) -> V {
  let group_168 : V = arg_0
  let class_name : V = prop(group_168, "className")
  let props : V = without(group_168, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Root"),
    merge([
      obj([
        ("data-slot", v("avatar")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
            v("relative flex size-8 shrink-0 overflow-hidden rounded-full"),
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
fn avatar_image(arg_0 : V) -> V {
  let group_457 : V = arg_0
  let class_name : V = prop(group_457, "className")
  let props : V = without(group_457, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Image"),
    merge([
      obj([
        ("data-slot", v("avatar-image")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
            v("aspect-square size-full"),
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
fn avatar_fallback(arg_0 : V) -> V {
  let group_697 : V = arg_0
  let class_name : V = prop(group_697, "className")
  let props : V = without(group_697, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Fallback"),
    merge([
      obj([
        ("data-slot", v("avatar-fallback")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_2"), "cn"), [
            v(
              "bg-muted flex size-full items-center justify-center rounded-full",
            ),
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
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  obj([
    ("Avatar", v(avatar)),
    ("AvatarFallback", v(avatar_fallback)),
    ("AvatarImage", v(avatar_image)),
  ])
}
