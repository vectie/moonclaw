///|
using @host {type V, v, prop, undef, invoke, string, obj, without, merge}

///|
let api_bindings : V = obj([])

///|
let image : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  image.val = v(fn(arg_0 : V) -> V {
    let group_100 : V = arg_0
    let base64 : V = prop(group_100, "base64")
    let _uint8_array : V = prop(group_100, "uint8Array")
    let media_type : V = prop(group_100, "mediaType")
    let props : V = without(group_100, ["base64", "uint8Array", "mediaType"])
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v("img"),
      merge([
        obj([]),
        props,
        obj([
          ("alt", prop(props, "alt")),
          (
            "className",
            invoke(prop(prop(api_bindings, "dependency_1"), "cn"), [
              v("h-auto max-w-full overflow-hidden rounded-md"),
              prop(props, "className"),
            ]),
          ),
          ("src", v("data:" + string(media_type) + ";base64," + string(base64))),
        ]),
      ]),
    ])
  })
  obj([("Image", image.val)])
}
