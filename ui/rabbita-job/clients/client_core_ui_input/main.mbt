///|
using @host {type V, v, prop, invoke, obj, without, merge}

///|
let api_bindings : V = obj([])

///|
fn input(arg_0 : V) -> V {
  let group_94 : V = arg_0
  let class_name : V = prop(group_94, "className")
  let type_value : V = prop(group_94, "type")
  let props : V = without(group_94, ["className", "type"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    v("input"),
    merge([
      obj([
        ("type", type_value),
        ("data-slot", v("input")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
            v(
              "file:text-foreground placeholder:text-muted-foreground selection:bg-primary selection:text-primary-foreground dark:bg-input/30 border-input h-9 w-full min-w-0 rounded-md border bg-transparent px-3 py-1 text-base shadow-xs transition-[color,box-shadow] outline-none file:inline-flex file:h-7 file:border-0 file:bg-transparent file:text-sm file:font-medium disabled:pointer-events-none disabled:cursor-not-allowed disabled:opacity-50 md:text-sm",
            ),
            v(
              "focus-visible:border-ring focus-visible:ring-ring/50 focus-visible:ring-[3px]",
            ),
            v(
              "aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive",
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
  obj([("Input", v(input))])
}
