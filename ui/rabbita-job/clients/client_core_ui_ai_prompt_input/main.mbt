///|
using @host {
  type V,
  v,
  prop,
  undef,
  call,
  invoke,
  truthy,
  number,
  same,
  obj,
  without,
  merge,
  coalesce,
  then_value,
  default_value,
  optional_invoke,
}

///|
let api_bindings : V = obj([])

///|
let prompt_input : Ref[V] = Ref(undef())

///|
let prompt_input_textarea : Ref[V] = Ref(undef())

///|
let prompt_input_toolbar : Ref[V] = Ref(undef())

///|
let prompt_input_tools : Ref[V] = Ref(undef())

///|
let prompt_input_button : Ref[V] = Ref(undef())

///|
let prompt_input_submit : Ref[V] = Ref(undef())

///|
let prompt_input_model_select : Ref[V] = Ref(undef())

///|
let prompt_input_model_select_trigger : Ref[V] = Ref(undef())

///|
let prompt_input_model_select_content : Ref[V] = Ref(undef())

///|
let prompt_input_model_select_item : Ref[V] = Ref(undef())

///|
let prompt_input_model_select_value : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  prompt_input.val = v(fn(arg_0 : V) -> V {
    let group_413 : V = arg_0
    let class_name : V = prop(group_413, "className")
    let props : V = without(group_413, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("form"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v(
                "bg-background w-full divide-y overflow-hidden rounded-xl border shadow-sm",
              ),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  prompt_input_textarea.val = v(fn(arg_0 : V) -> V {
    let group_650 : V = arg_0
    let on_change : V = prop(group_650, "onChange")
    let class_name : V = prop(group_650, "className")
    let placeholder : V = default_value(prop(group_650, "placeholder"), () => {
      v("What would you like to know?")
    })
    let _min_height : V = default_value(prop(group_650, "minHeight"), () => {
      v(48)
    })
    let _max_height : V = default_value(prop(group_650, "maxHeight"), () => {
      v(164)
    })
    let props : V = without(group_650, [
      "onChange", "className", "placeholder", "minHeight", "maxHeight",
    ])
    let handle_key_down : V = v(fn(e : V) -> V {
      if truthy(prop(prop(e, "nativeEvent"), "isComposing")) {
        return undef()
      }
      if truthy(v(same(prop(e, "key"), v("Enter")))) {
        if truthy(prop(e, "shiftKey")) {
          return undef()
        }
        call(e, "preventDefault", []) |> ignore
        let form : V = prop(prop(e, "currentTarget"), "form")
        if truthy(form) {
          call(form, "requestSubmit", []) |> ignore
        }
      }
      undef()
    })
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_6"), "Textarea"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v(
                "w-full resize-none rounded-none border-none p-3 shadow-none ring-0 outline-none",
              ),
              v(
                "field-sizing-content max-h-[6lh] bg-transparent dark:bg-transparent",
              ),
              v("focus-visible:ring-0"),
              class_name,
            ]),
          ),
          ("name", v("message")),
          (
            "onChange",
            v(fn(e : V) -> V {
              optional_invoke(on_change, [e]) |> ignore
              undef()
            }),
          ),
          ("onKeyDown", handle_key_down),
          ("placeholder", placeholder),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  prompt_input_toolbar.val = v(fn(arg_0 : V) -> V {
    let group_1570 : V = arg_0
    let class_name : V = prop(group_1570, "className")
    let props : V = without(group_1570, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("flex items-center justify-between p-1"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  prompt_input_tools.val = v(fn(arg_0 : V) -> V {
    let group_1753 : V = arg_0
    let class_name : V = prop(group_1753, "className")
    let props : V = without(group_1753, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("div"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("flex items-center gap-1"),
              v("[&_button:first-child]:rounded-bl-xl"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  prompt_input_button.val = v(fn(arg_0 : V) -> V {
    let group_1987 : V = arg_0
    let variant : V = default_value(prop(group_1987, "variant"), () => {
      v("ghost")
    })
    let class_name : V = prop(group_1987, "className")
    let size : V = prop(group_1987, "size")
    let props : V = without(group_1987, ["variant", "className", "size"])
    let new_size : V = if truthy(
        coalesce(size, () => {
          v(
            number(
              call(
                prop(prop(api_bindings, "dependency_2"), "Children"),
                "count",
                [prop(props, "children")],
              ),
            ) >
            1.0,
          )
        }),
      ) {
      v("default")
    } else {
      v("icon")
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_4"), "Button"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("shrink-0 gap-1.5 rounded-lg"),
              then_value(v(same(variant, v("ghost"))), () => {
                v("text-muted-foreground")
              }),
              then_value(v(same(new_size, v("default"))), () => v("px-3")),
              class_name,
            ]),
          ),
          ("size", new_size),
          ("type", v("button")),
          ("variant", variant),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  prompt_input_submit.val = v(fn(arg_0 : V) -> V {
    let group_2479 : V = arg_0
    let class_name : V = prop(group_2479, "className")
    let variant : V = default_value(prop(group_2479, "variant"), () => {
      v("default")
    })
    let size : V = default_value(prop(group_2479, "size"), () => v("icon"))
    let status : V = prop(group_2479, "status")
    let children : V = prop(group_2479, "children")
    let props : V = without(group_2479, [
      "className", "variant", "size", "status", "children",
    ])
    let mut icon : V = invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_1"), "SendIcon"),
      obj([("className", v("size-4"))]),
    ])
    if truthy(v(same(status, v("submitted")))) {
      ({
        icon = invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "Loader2Icon"),
          obj([("className", v("size-4 animate-spin"))]),
        ])
        icon
      })
      |> ignore
    } else if truthy(v(same(status, v("streaming")))) {
      ({
        icon = invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "SquareIcon"),
          obj([("className", v("size-4"))]),
        ])
        icon
      })
      |> ignore
    } else if truthy(v(same(status, v("error")))) {
      ({
        icon = invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_1"), "XIcon"),
          obj([("className", v("size-4"))]),
        ])
        icon
      })
      |> ignore
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_4"), "Button"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v("gap-1.5 rounded-lg"),
              class_name,
            ]),
          ),
          ("size", size),
          ("type", v("submit")),
          ("variant", variant),
        ]),
        props,
        obj([("children", coalesce(children, () => icon))]),
      ]),
    ])
  })
  prompt_input_model_select.val = v(fn(props : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_5"), "Select"),
      merge([obj([]), props, obj([])]),
    ])
  })
  prompt_input_model_select_trigger.val = v(fn(arg_0 : V) -> V {
    let group_3308 : V = arg_0
    let class_name : V = prop(group_3308, "className")
    let props : V = without(group_3308, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_5"), "SelectTrigger"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [
              v(
                "text-muted-foreground border-none bg-transparent font-medium shadow-none transition-colors",
              ),
              v(
                "hover:bg-accent hover:text-foreground [&[aria-expanded=\"true\"]]:bg-accent [&[aria-expanded=\"true\"]]:text-foreground",
              ),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  prompt_input_model_select_content.val = v(fn(arg_0 : V) -> V {
    let group_3708 : V = arg_0
    let class_name : V = prop(group_3708, "className")
    let props : V = without(group_3708, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_5"), "SelectContent"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [class_name]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  prompt_input_model_select_item.val = v(fn(arg_0 : V) -> V {
    let group_3852 : V = arg_0
    let class_name : V = prop(group_3852, "className")
    let props : V = without(group_3852, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_5"), "SelectItem"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [class_name]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  prompt_input_model_select_value.val = v(fn(arg_0 : V) -> V {
    let group_3994 : V = arg_0
    let class_name : V = prop(group_3994, "className")
    let props : V = without(group_3994, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_5"), "SelectValue"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_3"), "cn"), [class_name]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  obj([
    ("PromptInput", prompt_input.val),
    ("PromptInputButton", prompt_input_button.val),
    ("PromptInputModelSelect", prompt_input_model_select.val),
    ("PromptInputModelSelectContent", prompt_input_model_select_content.val),
    ("PromptInputModelSelectItem", prompt_input_model_select_item.val),
    ("PromptInputModelSelectTrigger", prompt_input_model_select_trigger.val),
    ("PromptInputModelSelectValue", prompt_input_model_select_value.val),
    ("PromptInputSubmit", prompt_input_submit.val),
    ("PromptInputTextarea", prompt_input_textarea.val),
    ("PromptInputToolbar", prompt_input_toolbar.val),
    ("PromptInputTools", prompt_input_tools.val),
  ])
}
