///|
using @host {
  type V,
  v,
  prop,
  undef,
  invoke,
  obj,
  without,
  merge,
  sequence,
  default_value,
}

///|
let api_bindings : V = obj([])

///|
let loader_icon : Ref[V] = Ref(undef())

///|
let loader : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  loader_icon.val = v(fn(arg_0 : V) -> V {
    let group_111 : V = arg_0
    let size : V = default_value(prop(group_111, "size"), () => v(16))
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      v("svg"),
      obj([
        ("height", size),
        ("strokeLinejoin", v("round")),
        ("style", obj([("color", v("currentcolor"))])),
        ("viewBox", v("0 0 16 16")),
        ("width", size),
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("title"),
              obj([("children", v("Loader"))]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
              v("g"),
              obj([
                ("clipPath", v("url(#clip0_2393_1490)")),
                (
                  "children",
                  sequence([
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M8 0V4")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M8 16V12")),
                        ("opacity", v("0.5")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M3.29773 1.52783L5.64887 4.7639")),
                        ("opacity", v("0.9")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M12.7023 1.52783L10.3511 4.7639")),
                        ("opacity", v("0.1")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M12.7023 14.472L10.3511 11.236")),
                        ("opacity", v("0.4")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M3.29773 14.472L5.64887 11.236")),
                        ("opacity", v("0.6")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M15.6085 5.52783L11.8043 6.7639")),
                        ("opacity", v("0.2")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M0.391602 10.472L4.19583 9.23598")),
                        ("opacity", v("0.7")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M15.6085 10.4722L11.8043 9.2361")),
                        ("opacity", v("0.3")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                    invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                      v("path"),
                      obj([
                        ("d", v("M0.391602 5.52783L4.19583 6.7639")),
                        ("opacity", v("0.8")),
                        ("stroke", v("currentColor")),
                        ("strokeWidth", v("1.5")),
                      ]),
                    ]),
                  ]),
                ),
              ]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              v("defs"),
              obj([
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    v("clipPath"),
                    obj([
                      ("id", v("clip0_2393_1490")),
                      (
                        "children",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [
                            v("rect"),
                            obj([
                              ("fill", v("white")),
                              ("height", v("16")),
                              ("width", v("16")),
                            ]),
                          ],
                        ),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ]),
        ),
      ]),
    ])
  })
  loader.val = v(fn(arg_0 : V) -> V {
    let group_2800 : V = arg_0
    let class_name : V = prop(group_2800, "className")
    let size : V = default_value(prop(group_2800, "size"), () => v(16))
    let props : V = without(group_2800, ["className", "size"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
              v("inline-flex animate-spin items-center justify-center"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([
          (
            "children",
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              loader_icon.val,
              obj([("size", size)]),
            ]),
          ),
        ]),
      ]),
    ])
  })
  obj([("Loader", loader.val)])
}
