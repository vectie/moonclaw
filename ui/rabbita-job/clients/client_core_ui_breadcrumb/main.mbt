///|
using @host {
  type V,
  v,
  prop,
  invoke,
  truthy,
  obj,
  without,
  merge,
  sequence,
  coalesce,
}

///|
let api_bindings : V = obj([])

///|
fn breadcrumb(arg_0 : V) -> V {
  let group_211 : V = arg_0
  let props : V = without(group_211, [])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("nav"),
    merge([
      obj([("aria-label", v("breadcrumb")), ("data-slot", v("breadcrumb"))]),
      props,
      obj([]),
    ]),
  ])
}

///|
fn breadcrumb_list(arg_0 : V) -> V {
  let group_359 : V = arg_0
  let class_name : V = prop(group_359, "className")
  let props : V = without(group_359, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("ol"),
    merge([
      obj([
        ("data-slot", v("breadcrumb-list")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v(
              "text-muted-foreground flex flex-wrap items-center gap-1.5 text-sm break-words sm:gap-2.5",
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
fn breadcrumb_item(arg_0 : V) -> V {
  let group_670 : V = arg_0
  let class_name : V = prop(group_670, "className")
  let props : V = without(group_670, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("li"),
    merge([
      obj([
        ("data-slot", v("breadcrumb-item")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("inline-flex items-center gap-1.5"),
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
fn breadcrumb_link(arg_0 : V) -> V {
  let group_901 : V = arg_0
  let as_child : V = prop(group_901, "asChild")
  let class_name : V = prop(group_901, "className")
  let props : V = without(group_901, ["asChild", "className"])
  let comp : V = if truthy(as_child) {
    prop(prop(api_bindings, "dependency_1"), "Slot")
  } else {
    v("a")
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    comp,
    merge([
      obj([
        ("data-slot", v("breadcrumb-link")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("hover:text-foreground transition-colors"),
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
fn breadcrumb_page(arg_0 : V) -> V {
  let group_1191 : V = arg_0
  let class_name : V = prop(group_1191, "className")
  let props : V = without(group_1191, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("span"),
    merge([
      obj([
        ("data-slot", v("breadcrumb-page")),
        ("role", v("link")),
        ("aria-disabled", v("true")),
        ("aria-current", v("page")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("text-foreground font-normal"),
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
fn breadcrumb_separator(arg_0 : V) -> V {
  let group_1505 : V = arg_0
  let children : V = prop(group_1505, "children")
  let class_name : V = prop(group_1505, "className")
  let props : V = without(group_1505, ["children", "className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("li"),
    merge([
      obj([
        ("data-slot", v("breadcrumb-separator")),
        ("role", v("presentation")),
        ("aria-hidden", v("true")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("[&>svg]:size-3.5"),
            class_name,
          ]),
        ),
      ]),
      props,
      obj([
        (
          "children",
          coalesce(children, () => {
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_2"), "ChevronRight"),
              obj([]),
            ])
          }),
        ),
      ]),
    ]),
  ])
}

///|
fn breadcrumb_ellipsis(arg_0 : V) -> V {
  let group_1869 : V = arg_0
  let class_name : V = prop(group_1869, "className")
  let props : V = without(group_1869, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    v("span"),
    merge([
      obj([
        ("data-slot", v("breadcrumb-ellipsis")),
        ("role", v("presentation")),
        ("aria-hidden", v("true")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            v("flex size-9 items-center justify-center"),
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
              prop(prop(api_bindings, "dependency_2"), "MoreHorizontal"),
              obj([("className", v("size-4"))]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("span"),
              obj([("className", v("sr-only")), ("children", v("More"))]),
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
  obj([
    ("Breadcrumb", v(breadcrumb)),
    ("BreadcrumbEllipsis", v(breadcrumb_ellipsis)),
    ("BreadcrumbItem", v(breadcrumb_item)),
    ("BreadcrumbLink", v(breadcrumb_link)),
    ("BreadcrumbList", v(breadcrumb_list)),
    ("BreadcrumbPage", v(breadcrumb_page)),
    ("BreadcrumbSeparator", v(breadcrumb_separator)),
  ])
}
