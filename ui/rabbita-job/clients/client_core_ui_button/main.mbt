///|
using @host {
  type V,
  v,
  prop,
  undef,
  invoke,
  truthy,
  obj,
  without,
  merge,
  default_value,
}

///|
let api_bindings : V = obj([])

///|
let button_variants : Ref[V] = Ref(undef())

///|
fn button(arg_0 : V) -> V {
  let group_1702 : V = arg_0
  let class_name : V = prop(group_1702, "className")
  let variant : V = prop(group_1702, "variant")
  let size : V = prop(group_1702, "size")
  let as_child : V = default_value(prop(group_1702, "asChild"), () => v(false))
  let props : V = without(group_1702, [
    "className", "variant", "size", "asChild",
  ])
  let comp : V = if truthy(as_child) {
    prop(prop(api_bindings, "dependency_1"), "Slot")
  } else {
    v("button")
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    comp,
    merge([
      obj([
        ("data-slot", v("button")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            invoke(button_variants.val, [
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
  button_variants.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "cva"),
    [
      v(
        "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-md text-sm font-medium transition-all disabled:pointer-events-none disabled:opacity-50 [&_svg]:pointer-events-none [&_svg:not([class*='size-'])]:size-4 shrink-0 [&_svg]:shrink-0 outline-none focus-visible:border-ring focus-visible:ring-ring/50 focus-visible:ring-[3px] aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive",
      ),
      obj([
        (
          "variants",
          obj([
            (
              "variant",
              obj([
                (
                  "default",
                  v("bg-primary text-primary-foreground hover:bg-primary/90"),
                ),
                (
                  "destructive",
                  v(
                    "bg-destructive text-white hover:bg-destructive/90 focus-visible:ring-destructive/20 dark:focus-visible:ring-destructive/40 dark:bg-destructive/60",
                  ),
                ),
                (
                  "outline",
                  v(
                    "border bg-background shadow-xs hover:bg-accent hover:text-accent-foreground dark:bg-input/30 dark:border-input dark:hover:bg-input/50",
                  ),
                ),
                (
                  "secondary",
                  v(
                    "bg-secondary text-secondary-foreground hover:bg-secondary/80",
                  ),
                ),
                (
                  "ghost",
                  v(
                    "hover:bg-accent hover:text-accent-foreground dark:hover:bg-accent/50",
                  ),
                ),
                ("link", v("text-primary underline-offset-4 hover:underline")),
              ]),
            ),
            (
              "size",
              obj([
                ("default", v("h-9 px-4 py-2 has-[>svg]:px-3")),
                ("sm", v("h-8 rounded-md gap-1.5 px-3 has-[>svg]:px-2.5")),
                ("lg", v("h-10 rounded-md px-6 has-[>svg]:px-4")),
                ("icon", v("size-9")),
                ("icon-sm", v("size-8")),
                ("icon-lg", v("size-10")),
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
  obj([("Button", v(button)), ("buttonVariants", button_variants.val)])
}
