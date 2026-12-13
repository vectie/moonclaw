///|
using @host {type V, prop, undef, invoke, obj, merge}

///|
let api_bindings : V = obj([])

///|
let create_app_slice : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  create_app_slice.val = invoke(
    prop(prop(api_bindings, "dependency_0"), "buildCreateSlice"),
    [
      obj([
        (
          "creators",
          obj([
            (
              "asyncThunk",
              prop(prop(api_bindings, "dependency_0"), "asyncThunkCreator"),
            ),
          ]),
        ),
      ]),
    ],
  )
  obj([("createAppSlice", create_app_slice.val)])
}
