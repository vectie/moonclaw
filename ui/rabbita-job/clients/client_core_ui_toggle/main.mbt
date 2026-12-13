///|
using @host {type V, v, prop, undef, invoke, obj, without, merge}

///|
let api_bindings : V = obj([])

///|
let toggle_variants : Ref[V] = Ref(undef())

///|
fn toggle(arg_0 : V) -> V {
  let group_1216 : V = arg_0
  let class_name : V = prop(group_1216, "className")
  let variant : V = prop(group_1216, "variant")
  let size : V = prop(group_1216, "size")
  let props : V = without(group_1216, ["className", "variant", "size"])
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_1"), "Root"),
    merge([
      obj([
        ("data-slot", v("toggle")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            invoke(toggle_variants.val, [
              obj([
                ("variant", variant),
                ("size", size),
                ("className", class_name),
              ]),
            ]),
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
  toggle_variants.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "cva"),
    [
      v(
        "inline-flex items-center justify-center gap-2 rounded-md text-sm font-medium hover:bg-muted hover:text-muted-foreground disabled:pointer-events-none disabled:opacity-50 data-[state=on]:bg-accent data-[state=on]:text-accent-foreground [&_svg]:pointer-events-none [&_svg:not([class*='size-'])]:size-4 [&_svg]:shrink-0 focus-visible:border-ring focus-visible:ring-ring/50 focus-visible:ring-[3px] outline-none transition-[color,box-shadow] aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive whitespace-nowrap",
      ),
      obj([
        (
          "variants",
          obj([
            (
              "variant",
              obj([
                ("default", v("bg-transparent")),
                (
                  "outline",
                  v(
                    "border border-input bg-transparent shadow-xs hover:bg-accent hover:text-accent-foreground",
                  ),
                ),
              ]),
            ),
            (
              "size",
              obj([
                ("default", v("h-9 px-2 min-w-9")),
                ("sm", v("h-8 px-1.5 min-w-8")),
                ("lg", v("h-10 px-2.5 min-w-10")),
              ]),
            ),
          ]),
        ),
        (
          "defaultVariants",
          obj([("variant", v("default")), ("size", v("default"))]),
        ),
      ]),
    ],
  )
  obj([("Toggle", v(toggle)), ("toggleVariants", toggle_variants.val)])
}
