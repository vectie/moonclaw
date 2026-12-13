///|
/// Browser objects, promises and buffers retain their host identity.
pub type V = @js.Value

///|
#inline
pub fn[T] v(item : T) -> V {
  @js.Value::cast_from(item)
}

///|
#inline
pub fn prop(target : V, key : String) -> V {
  target.get_with_string(key)
}

///|
#inline
pub fn global_value(key : String) -> V {
  prop(@js.globalThis, key)
}

///|
#inline
pub fn undef() -> V {
  v((@js.Optional::undefined() : @js.Optional[V]))
}

///|
pub let absent : V = v((@js.Nullable::null() : @js.Nullable[V]))

///|
#inline
pub fn exists(item : V) -> Bool {
  !item.is_null() && !item.is_undefined()
}

///|
#inline
pub fn opt(target : V, key : String) -> V {
  if exists(target) {
    prop(target, key)
  } else {
    undef()
  }
}

///|
#inline
pub fn call(target : V, key : String, args : FixedArray[V]) -> V {
  target.apply_with_string(key, args)
}

///|
#inline
pub fn invoke(target : V, args : FixedArray[V]) -> V {
  target.apply(args)
}

///|
#inline
pub fn make(target : V, args : FixedArray[V]) -> V {
  target.new(args)
}

///|
#inline
pub fn put(target : V, key : String, item : V) -> V {
  target.set_with_string(key, item)
  item
}

///|
#inline
pub fn lookup(target : V, key : V) -> V {
  if key.is_number() {
    target.get_with_index(key.cast())
  } else {
    prop(target, string(key))
  }
}

///|
#inline
pub fn truthy(item : V) -> Bool {
  global_value("Boolean").apply([item])
}

///|
#inline
pub fn string(item : V) -> String {
  global_value("String").apply([item])
}

///|
#inline
pub fn number(item : V) -> Double {
  if item.is_number() {
    item.cast()
  } else {
    global_value("Number").apply([item])
  }
}

///|
#inline
pub fn same(a : V, b : V) -> Bool {
  if a.is_number() && b.is_number() {
    number(a) == number(b)
  } else {
    global_value("Object").apply_with_string("is", [a, b])
  }
}

///|
#inline
pub fn combine(a : V, b : V) -> V {
  if a.is_string() || b.is_string() {
    v(string(a) + string(b))
  } else {
    v(number(a) + number(b))
  }
}

///|
pub fn obj(fields : Array[(String, V)]) -> V {
  let result = @js.Object::new()
  for (key, value) in fields {
    if key == "__proto__" {
      own_field(result.to_value(), key, value)
    } else {
      result[key] = value
    }
  }
  result.to_value()
}

///|
pub fn without(source : V, excluded : Array[String]) -> V {
  let result = merge([obj([]), source])
  for key in excluded {
    ignore(call(global_value("Reflect"), "deleteProperty", [result, v(key)]))
  }
  result
}

///|
pub fn accessor(target : V, key : String, read : V) -> V {
  let descriptor = obj([
    ("get", read),
    ("enumerable", v(true)),
    ("configurable", v(true)),
  ])
  // A paired setter was installed as an own method during construction.
  if truthy(call(global_value("Object"), "hasOwn", [target, v(key)])) {
    ignore(put(descriptor, "set", prop(target, key)))
  }
  call(global_value("Object"), "defineProperty", [target, v(key), descriptor])
}

///|
/// Object spread creates own data fields, even when a user-supplied name
/// matches a prototype accessor. Keep the shared binding table identity.
fn own_field(target : V, key : String, item : V) -> Unit {
  let descriptor = obj([
    ("value", item),
    ("enumerable", v(true)),
    ("configurable", v(true)),
    ("writable", v(true)),
  ])
  call_void(global_value("Object"), "defineProperty", [
    target,
    v(key),
    descriptor,
  ])
}

///|
pub fn merge(items : FixedArray[V]) -> V {
  let dest = items[0]
  for i in 1..<items.length() {
    let source = items[i]
    if !exists(source) {
      continue
    }
    let keys = call(global_value("Object"), "keys", [source])
    for key in entries(keys) {
      let name = string(key)
      if name == "__proto__" {
        own_field(dest, name, prop(source, name))
      } else {
        ignore(put(dest, name, prop(source, name)))
      }
    }
  }
  dest
}

///|
#inline
pub fn sequence(items : FixedArray[V]) -> V {
  v(items)
}

///|
pub fn entries(item : V) -> FixedArray[V] {
  if global_value("Array").apply_with_string("isArray", [item]) {
    item.cast()
  } else {
    call(global_value("Array"), "from", [item]).cast()
  }
}

///|
pub fn spread(items : FixedArray[V]) -> V {
  call(v(items), "flat", [])
}

///|
#inline
pub fn fallback(item : V, other : () -> V) -> V {
  if truthy(item) {
    item
  } else {
    other()
  }
}

///|
#inline
pub fn coalesce(item : V, other : () -> V) -> V {
  if exists(item) {
    item
  } else {
    other()
  }
}

///|
#inline
pub fn then_value(item : V, next : () -> V) -> V {
  if truthy(item) {
    next()
  } else {
    item
  }
}

///|
#inline
pub fn default_value(item : V, other : () -> V) -> V {
  if item.is_undefined() {
    other()
  } else {
    item
  }
}

///|
pub fn optional_method(target : V, key : String, args : FixedArray[V]) -> V {
  if exists(opt(target, key)) {
    call(target, key, args)
  } else {
    undef()
  }
}

///|
pub fn optional_invoke(target : V, args : FixedArray[V]) -> V {
  if exists(target) {
    invoke(target, args)
  } else {
    undef()
  }
}

///|
pub fn type_name(item : V) -> String {
  if item.is_number() {
    "number"
  } else if item.is_bool() {
    "boolean"
  } else if item.is_string() {
    "string"
  } else if item.is_undefined() {
    "undefined"
  } else if item.is_symbol() {
    "symbol"
  } else if !item.is_null() && exists(opt(item, "call")) {
    "function"
  } else {
    "object"
  }
}

///|
pub fn checked(op : () -> V) -> V raise {
  @js.Error_::wrap(op)
}

///|
pub fn promise(work : async () -> V) -> V {
  v(
    @js.Promise::from_async(() => {
      work() catch {
        BrowserError(err) | @js.Error_(err) =>
          call(global_value("Promise"), "reject", [err])
        err =>
          call(global_value("Promise"), "reject", [
            create("Error", [v(err.to_string())]),
          ])
      }
    }),
  )
}

///|
pub async fn wait(op : () -> V) -> V {
  let pending = call(global_value("Promise"), "resolve", [checked(op)])
  let result : @js.Promise[Result[V, V]] = call(pending, "then", [
    v((item : V) => (Ok(item) : Result[V, V])),
    v((reason : V) => (Err(reason) : Result[V, V])),
  ]).cast()
  match result.wait() {
    Ok(value) => value
    Err(reason) => raise BrowserError(reason)
  }
}

///|
pub fn call_void(target : V, key : String, args : FixedArray[V]) -> Unit {
  ignore(call(target, key, args))
}

///|
pub fn create(name : String, args : FixedArray[V]) -> V {
  make(global_value(name), args)
}

///|
pub fn scalar(target : V, key : String) -> Double {
  number(prop(target, key))
}

///|
pub fn optional_lookup(target : V, key : V) -> V {
  if exists(target) {
    lookup(target, key)
  } else {
    undef()
  }
}

///|
pub let fallthrough : V = obj([])

///|
pub fn wrap_exception(op : () -> V) -> Result[V, V] {
  Ok(@js.Error_::wrap(op)) catch {
    Error_(err) => Err(err)
  }
}

///|
pub async fn wrap_async(op : async () -> V) -> Result[V, V] {
  Ok(op()) catch {
    BrowserError(err) | @js.Error_(err) => Err(err)
    err => Err(create("Error", [v(err.to_string())]))
  }
}

///|
priv suberror BrowserError {
  BrowserError(V)
}

///|
pub fn reject(reason : V) -> V raise {
  raise BrowserError(reason)
}
