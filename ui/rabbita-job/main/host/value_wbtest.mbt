///|
test "object spread preserves data labels and the destination identity" {
  let dest = obj([])
  let item = obj([("name", v("A"))])
  let result = merge([dest, obj([("__proto__", item)]), obj([("name", v("B"))])])
  assert_true(same(dest, result))
  assert_true(same(prop(dest, "__proto__"), item))
  assert_true(
    same(
      call(global_value("Object"), "getPrototypeOf", [dest]),
      prop(global_value("Object"), "prototype"),
    ),
  )
  assert_eq(string(prop(result, "name")), "B")
}

///|
test "a property retains both halves of a paired accessor" {
  let mut value = "before"
  let element = accessor(
    obj([("field", v((s : String) => value = s))]),
    "field",
    v(() => value),
  )
  ignore(put(element, "field", v("after")))
  assert_eq(string(prop(element, "field")), "after")
}
