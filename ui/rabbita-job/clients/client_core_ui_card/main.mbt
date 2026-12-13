///|
using @host {type V, v, prop, invoke, obj, without, merge}

///|
let api_bindings : V = obj([])

///|
fn card(arg_0 : V) -> V {
  let group_93 : V = arg_0
  let class_name : V = prop(group_93, "className")
  let props : V = without(group_93, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("card")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v(
              "bg-card text-card-foreground flex flex-col gap-6 rounded-xl border py-6 shadow-sm",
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
fn card_header(arg_0 : V) -> V {
  let group_383 : V = arg_0
  let class_name : V = prop(group_383, "className")
  let props : V = without(group_383, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("card-header")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v(
              "@container/card-header grid auto-rows-min grid-rows-[auto_auto] items-start gap-2 px-6 has-data-[slot=card-action]:grid-cols-[1fr_auto] [.border-b]:pb-6",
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
fn card_title(arg_0 : V) -> V {
  let group_750 : V = arg_0
  let class_name : V = prop(group_750, "className")
  let props : V = without(group_750, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("card-title")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v("leading-none font-semibold"),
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
fn card_description(arg_0 : V) -> V {
  let group_972 : V = arg_0
  let class_name : V = prop(group_972, "className")
  let props : V = without(group_972, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("card-description")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v("text-muted-foreground text-sm"),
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
fn card_action(arg_0 : V) -> V {
  let group_1198 : V = arg_0
  let class_name : V = prop(group_1198, "className")
  let props : V = without(group_1198, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("card-action")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v("col-start-2 row-span-2 row-start-1 self-start justify-self-end"),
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
fn card_content(arg_0 : V) -> V {
  let group_1477 : V = arg_0
  let class_name : V = prop(group_1477, "className")
  let props : V = without(group_1477, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("card-content")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v("px-6"),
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
fn card_footer(arg_0 : V) -> V {
  let group_1674 : V = arg_0
  let class_name : V = prop(group_1674, "className")
  let props : V = without(group_1674, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("div"),
    merge([
      obj([
        ("data-slot", v("card-footer")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v("flex items-center px-6 [.border-t]:pt-6"),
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
  obj([
    ("Card", v(card)),
    ("CardAction", v(card_action)),
    ("CardContent", v(card_content)),
    ("CardDescription", v(card_description)),
    ("CardFooter", v(card_footer)),
    ("CardHeader", v(card_header)),
    ("CardTitle", v(card_title)),
  ])
}
