///|
using @host {type V, v, prop, invoke, obj, without, merge}

///|
let api_bindings : V = obj([])

///|
fn textarea(arg_0 : V) -> V {
  let group_97 : V = arg_0
  let class_name : V = prop(group_97, "className")
  let props : V = without(group_97, ["className"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("textarea"),
    merge([
      obj([
        ("data-slot", v("textarea")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v(
              "border-input placeholder:text-muted-foreground focus-visible:border-ring focus-visible:ring-ring/50 aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive dark:bg-input/30 flex field-sizing-content min-h-16 w-full rounded-md border bg-transparent px-3 py-2 text-base shadow-xs transition-[color,box-shadow] outline-none focus-visible:ring-[3px] disabled:cursor-not-allowed disabled:opacity-50 md:text-sm",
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
  obj([("Textarea", v(textarea))])
}
