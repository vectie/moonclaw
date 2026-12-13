///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  truthy,
  number,
  same,
  combine,
  obj,
  without,
  merge,
  sequence,
  coalesce,
  default_value,
  optional_invoke,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let branch_context : Ref[V] = Ref(undef())

///|
let use_branch : Ref[V] = Ref(undef())

///|
let branch : Ref[V] = Ref(undef())

///|
let branch_messages : Ref[V] = Ref(undef())

///|
let branch_selector : Ref[V] = Ref(undef())

///|
let branch_previous : Ref[V] = Ref(undef())

///|
let branch_next : Ref[V] = Ref(undef())

///|
let branch_page : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  branch_context.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "createContext"),
    [absent],
  )
  use_branch.val = v(fn() -> V {
    let context : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useContext"),
      [branch_context.val],
    )
    if truthy(v(!truthy(context))) {
      return throw_value(
        make(global_value("Error"), [
          v("Branch components must be used within Branch"),
        ]),
      )
    }
    return context
  })
  branch.val = v(fn(arg_0 : V) -> V {
    let group_533 : V = arg_0
    let default_branch : V = default_value(prop(group_533, "defaultBranch"), () => {
      v(0)
    })
    let on_branch_change : V = prop(group_533, "onBranchChange")
    let class_name : V = prop(group_533, "className")
    let props : V = without(group_533, [
      "defaultBranch", "onBranchChange", "className",
    ])
    let group_614 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useState"),
      [default_branch],
    )
    let current_branch : V = opt(group_614, "0")
    let set_current_branch : V = opt(group_614, "1")
    let group_683 : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useState"),
      [sequence([])],
    )
    let branches : V = opt(group_683, "0")
    let set_branches : V = opt(group_683, "1")
    let handle_branch_change : V = v(fn(new_branch : V) -> V {
      invoke(set_current_branch, [new_branch]) |> ignore
      optional_invoke(on_branch_change, [new_branch]) |> ignore
      undef()
    })
    let go_to_previous : V = v(fn() -> V {
      let new_branch : V = if truthy(v(number(current_branch) > 0.0)) {
        v(number(current_branch) - 1.0)
      } else {
        v(scalar(branches, "length") - 1.0)
      }
      invoke(handle_branch_change, [new_branch]) |> ignore
      undef()
    })
    let go_to_next : V = v(fn() -> V {
      let new_branch : V = if truthy(
          v(number(current_branch) < scalar(branches, "length") - 1.0),
        ) {
        combine(current_branch, v(1))
      } else {
        v(0)
      }
      invoke(handle_branch_change, [new_branch]) |> ignore
      undef()
    })
    let context_value : V = obj([
      ("currentBranch", current_branch),
      ("totalBranches", prop(branches, "length")),
      ("goToPrevious", go_to_previous),
      ("goToNext", go_to_next),
      ("branches", branches),
      ("setBranches", set_branches),
    ])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(branch_context.val, "Provider"),
      obj([
        ("value", context_value),
        (
          "children",
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("div"),
            merge([
              obj([
                (
                  "className",
                  invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                    v("grid w-full gap-2 [&>div]:pb-0"),
                    class_name,
                  ]),
                ),
              ]),
              props,
              obj([]),
            ]),
          ]),
        ),
      ]),
    ])
  })
  branch_messages.val = v(fn(arg_0 : V) -> V {
    let group_1537 : V = arg_0
    let children : V = prop(group_1537, "children")
    let props : V = without(group_1537, ["children"])
    let group_1574 : V = invoke(use_branch.val, [])
    let current_branch : V = prop(group_1574, "currentBranch")
    let set_branches : V = prop(group_1574, "setBranches")
    let branches : V = prop(group_1574, "branches")
    let children_array : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useMemo"),
      [
        v(fn() -> V {
          return if truthy(call(global_value("Array"), "isArray", [children])) {
            children
          } else {
            sequence([children])
          }
        }),
        sequence([children]),
      ],
    )
    invoke(prop(prop(api_bindings, "dependency_2"), "useEffect"), [
      v(fn() -> V {
        if truthy(
            v(!same(prop(branches, "length"), prop(children_array, "length"))),
          ) {
          invoke(set_branches, [children_array]) |> ignore
        }
        undef()
      }),
      sequence([children_array, branches, set_branches]),
    ])
    |> ignore
    return call(children_array, "map", [
      v(fn(branch : V, index : V) -> V {
        return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          v("div"),
          merge([
            obj([
              (
                "className",
                invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
                  v("grid gap-2 overflow-hidden [&>div]:pb-0"),
                  if truthy(v(same(index, current_branch))) {
                    v("block")
                  } else {
                    v("hidden")
                  },
                ]),
              ),
            ]),
            props,
            obj([("children", branch)]),
          ]),
          prop(branch, "key"),
        ])
      }),
    ])
  })
  branch_selector.val = v(fn(arg_0 : V) -> V {
    let group_2212 : V = arg_0
    let class_name : V = prop(group_2212, "className")
    let from_value : V = prop(group_2212, "from")
    let props : V = without(group_2212, ["className", "from"])
    let group_2262 : V = invoke(use_branch.val, [])
    let total_branches : V = prop(group_2262, "totalBranches")
    if truthy(v(number(total_branches) <= 1.0)) {
      return absent
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("flex items-center gap-2 self-end px-10"),
              if truthy(v(same(from_value, v("assistant")))) {
                v("justify-start")
              } else {
                v("justify-end")
              },
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  branch_previous.val = v(fn(arg_0 : V) -> V {
    let group_2606 : V = arg_0
    let class_name : V = prop(group_2606, "className")
    let children : V = prop(group_2606, "children")
    let props : V = without(group_2606, ["className", "children"])
    let group_2660 : V = invoke(use_branch.val, [])
    let go_to_previous : V = prop(group_2660, "goToPrevious")
    let total_branches : V = prop(group_2660, "totalBranches")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_4"), "Button"),
      merge([
        obj([
          ("aria-label", v("Previous branch")),
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v(
                "text-muted-foreground size-7 shrink-0 rounded-full transition-colors",
              ),
              v("hover:bg-accent hover:text-foreground"),
              v("disabled:pointer-events-none disabled:opacity-50"),
              class_name,
            ]),
          ),
          ("disabled", v(number(total_branches) <= 1.0)),
          ("onClick", go_to_previous),
          ("size", v("icon")),
          ("type", v("button")),
          ("variant", v("ghost")),
        ]),
        props,
        obj([
          (
            "children",
            coalesce(children, () => {
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_1"), "ChevronLeftIcon"),
                obj([("size", v(14))]),
              ])
            }),
          ),
        ]),
      ]),
    ])
  })
  branch_next.val = v(fn(arg_0 : V) -> V {
    let group_3291 : V = arg_0
    let class_name : V = prop(group_3291, "className")
    let children : V = prop(group_3291, "children")
    let props : V = without(group_3291, ["className", "children"])
    let group_3345 : V = invoke(use_branch.val, [])
    let go_to_next : V = prop(group_3345, "goToNext")
    let total_branches : V = prop(group_3345, "totalBranches")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_4"), "Button"),
      merge([
        obj([
          ("aria-label", v("Next branch")),
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v(
                "text-muted-foreground size-7 shrink-0 rounded-full transition-colors",
              ),
              v("hover:bg-accent hover:text-foreground"),
              v("disabled:pointer-events-none disabled:opacity-50"),
              class_name,
            ]),
          ),
          ("disabled", v(number(total_branches) <= 1.0)),
          ("onClick", go_to_next),
          ("size", v("icon")),
          ("type", v("button")),
          ("variant", v("ghost")),
        ]),
        props,
        obj([
          (
            "children",
            coalesce(children, () => {
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_1"), "ChevronRightIcon"),
                obj([("size", v(14))]),
              ])
            }),
          ),
        ]),
      ]),
    ])
  })
  branch_page.val = v(fn(arg_0 : V) -> V {
    let group_3965 : V = arg_0
    let class_name : V = prop(group_3965, "className")
    let props : V = without(group_3965, ["className"])
    let group_4003 : V = invoke(use_branch.val, [])
    let current_branch : V = prop(group_4003, "currentBranch")
    let total_branches : V = prop(group_4003, "totalBranches")
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      v("span"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("text-muted-foreground text-xs font-medium tabular-nums"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([
          (
            "children",
            sequence([combine(current_branch, v(1)), v(" of "), total_branches]),
          ),
        ]),
      ]),
    ])
  })
  obj([
    ("Branch", branch.val),
    ("BranchMessages", branch_messages.val),
    ("BranchNext", branch_next.val),
    ("BranchPage", branch_page.val),
    ("BranchPrevious", branch_previous.val),
    ("BranchSelector", branch_selector.val),
  ])
}
