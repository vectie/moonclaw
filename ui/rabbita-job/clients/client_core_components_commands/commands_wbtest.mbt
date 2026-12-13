///|
test "editor commands forward zero and multiple arguments, then unsubscribe" {
  let api = initialize(undef())
  let key = v("test")
  let counts : Array[Int32] = []
  let subscription = call(api, "registerCommand", [
    key,
    @host.wrap_method((_, args) => {
      counts.push(@host.number(@host.prop(args, "length")).to_int())
      undef()
    }),
  ])
  call(api, "executeCommand", [key]) |> ignore
  call(api, "executeCommand", [key, v("first"), v("second")]) |> ignore
  assert_eq(counts, [0, 2])
  call(subscription, "dispose", []) |> ignore
  assert_false(@host.exists(lookup(commands.val, key)))
}
