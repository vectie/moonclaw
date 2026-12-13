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
let badge_variants : Ref[V] = Ref(undef())

///|
fn badge(arg_0 : V) -> V {
  let group_1223 : V = arg_0
  let class_name : V = prop(group_1223, "className")
  let variant : V = prop(group_1223, "variant")
  let as_child : V = default_value(prop(group_1223, "asChild"), () => v(false))
  let props : V = without(group_1223, ["className", "variant", "asChild"])
  let comp : V = if truthy(as_child) {
    prop(prop(api_bindings, "dependency_1"), "Slot")
  } else {
    v("span")
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    comp,
    merge([
      obj([
        ("data-slot", v("badge")),
        (
          "className",
          invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
            invoke(badge_variants.val, [obj([("variant", variant)])]),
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
  badge_variants.val = invoke(prop(prop(api_bindings, "dependency_2"), "cva"), [
    v(
      "inline-flex items-center justify-center rounded-full border px-2 py-0.5 text-xs font-medium w-fit whitespace-nowrap shrink-0 [&>svg]:size-3 gap-1 [&>svg]:pointer-events-none focus-visible:border-ring focus-visible:ring-ring/50 focus-visible:ring-[3px] aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive transition-[color,box-shadow] overflow-hidden",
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
                v(
                  "border-transparent bg-primary text-primary-foreground [a&]:hover:bg-primary/90",
                ),
              ),
              (
                "secondary",
                v(
                  "border-transparent bg-secondary text-secondary-foreground [a&]:hover:bg-secondary/90",
                ),
              ),
              (
                "destructive",
                v(
                  "border-transparent bg-destructive text-white [a&]:hover:bg-destructive/90 focus-visible:ring-destructive/20 dark:focus-visible:ring-destructive/40 dark:bg-destructive/60",
                ),
              ),
              (
                "outline",
                v(
                  "text-foreground [a&]:hover:bg-accent [a&]:hover:text-accent-foreground",
                ),
              ),
            ]),
          ),
        ]),
      ),
      ("defaultVariants", obj([("variant", v("default"))])),
    ]),
  ])
  obj([("Badge", v(badge)), ("badgeVariants", badge_variants.val)])
}
