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
  sequence,
  then_value,
}

///|
let api_bindings : V = obj([])

///|
let conversation : Ref[V] = Ref(undef())

///|
let conversation_content : Ref[V] = Ref(undef())

///|
let conversation_scroll_button : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  v("use client") |> ignore
  conversation.val = v(fn(arg_0 : V) -> V {
    let group_321 : V = arg_0
    let class_name : V = prop(group_321, "className")
    let props : V = without(group_321, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_3"), "StickToBottom"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
              v("relative flex-1 overflow-y-auto"),
              class_name,
            ]),
          ),
          ("initial", v("smooth")),
          ("resize", v("smooth")),
          ("role", v("log")),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  conversation_content.val = v(fn(arg_0 : V) -> V {
    let group_567 : V = arg_0
    let class_name : V = prop(group_567, "className")
    let props : V = without(group_567, ["className"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(prop(api_bindings, "dependency_3"), "StickToBottom"), "Content"),
      merge([
        obj([
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
              v("p-4"),
              class_name,
            ]),
          ),
        ]),
        props,
        obj([]),
      ]),
    ])
  })
  conversation_scroll_button.val = v(fn(arg_0 : V) -> V {
    let group_724 : V = arg_0
    let class_name : V = prop(group_724, "className")
    let props : V = without(group_724, ["className"])
    let group_766 : V = invoke(
      prop(prop(api_bindings, "dependency_3"), "useStickToBottomContext"),
      [],
    )
    let is_at_bottom : V = prop(group_766, "isAtBottom")
    let scroll_to_bottom : V = prop(group_766, "scrollToBottom")
    let handle_scroll_to_bottom : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "useCallback"),
      [
        v(fn() -> V {
          invoke(scroll_to_bottom, []) |> ignore
          undef()
        }),
        sequence([scroll_to_bottom]),
      ],
    )
    return then_value(v(!truthy(is_at_bottom)), () => {
      invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        prop(prop(api_bindings, "dependency_5"), "Button"),
        merge([
          obj([
            (
              "className",
              invoke(prop(prop(api_bindings, "dependency_4"), "cn"), [
                v(
                  "absolute bottom-4 left-[50%] translate-x-[-50%] rounded-full",
                ),
                class_name,
              ]),
            ),
            ("onClick", handle_scroll_to_bottom),
            ("size", v("icon")),
            ("type", v("button")),
            ("variant", v("outline")),
          ]),
          props,
          obj([
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_1"), "ArrowDownIcon"),
                obj([("className", v("size-4"))]),
              ]),
            ),
          ]),
        ]),
      ])
    })
  })
  obj([
    ("Conversation", conversation.val),
    ("ConversationContent", conversation_content.val),
    ("ConversationScrollButton", conversation_scroll_button.val),
  ])
}
