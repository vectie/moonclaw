///|
pub type Value = @js.Value

///|
#module("node:child_process")
extern "js" fn spawn(
  command : String,
  args : FixedArray[String],
  options : Value,
) -> Value = "spawn"

///|
#module("node:readline")
extern "js" fn readline(options : Value) -> Value = "createInterface"

///|
#module("node:url")
extern "js" fn file_url(url : Value) -> String = "fileURLToPath"

///|
#module("node:os")
extern "js" fn arch() -> String = "arch"

///|
#module("node:os")
extern "js" fn platform() -> String = "platform"

///|
fn[T] v(x : T) -> Value {
  @js.Value::cast_from(x)
}

///|
fn obj(fields : Array[(String, Value)]) -> Value {
  let out = v(@js.Object::new())
  for (key, value) in fields {
    out.set_with_string(key, value)
  }
  out
}

///|
fn call(target : Value, name : String, args : FixedArray[Value]) -> Value {
  target.apply_with_string(name, args)
}

///|
fn global(name : String) -> Value {
  @js.globalThis.get_with_string(name)
}

///|
fn reject(reason : Value) -> Value {
  call(global("Promise"), "reject", [reason])
}

///|
fn error(message : String) -> Value {
  global("Error").new([message])
}

///|
fn resolved(value : Value) -> Value {
  call(global("Promise"), "resolve", [value])
}

///|
fn done() -> Value {
  obj([("done", v(true))])
}

///|
priv struct Stream {
  child : Value
  lines : Value
  cursor : Value
  closed : Value
  mut stopped : Bool
}

///|
fn open(module_url : String, prompt : String) -> Stream {
  let path = "../bin/" +
    platform().to_lower() +
    "-" +
    arch().to_lower() +
    ".exe"
  let location : Value = global("URL").new([path, module_url])
  let stdio : FixedArray[String] = ["ignore", "pipe", "inherit"]
  let child = spawn(
    file_url(location),
    ["exec", prompt],
    obj([("stdio", v(stdio))]),
  )
  // Install both handlers before the first read, including on fast exits.
  let closed : Value = global("Promise").new([
    v((resolve : Value, _reject : Value) => {
      ignore(
        call(child, "once", [
          v("error"),
          v((reason : Value) => {
            let _ : Value = resolve.apply([obj([("error", reason)])])
          }),
        ]),
      )
      ignore(
        call(child, "once", [
          v("close"),
          v((code : Value) => {
            let _ : Value = resolve.apply([obj([("code", code)])])
          }),
        ]),
      )
    }),
  ])
  let lines = readline(
    obj([
      ("input", child.get_with_string("stdout")),
      ("crlfDelay", global("Infinity")),
    ]),
  )
  let cursor : Value = lines.apply_with_symbol(
    @js.async_iterator,
    ([] : FixedArray[Value]),
  )
  { child, lines, cursor, closed, stopped: false, }
}

///|
fn Stream::stop(self : Stream) -> Unit {
  if !self.stopped {
    self.stopped = true
    ignore(call(self.lines, "close", []))
    ignore(call(self.child, "kill", []))
  }
}

///|
fn Stream::read(self : Stream) -> Value {
  if self.stopped {
    return resolved(done())
  }
  call(call(self.cursor, "next", []), "then", [
    v((item : Value) => {
      if item.get_with_string("done") is true {
        self.stopped = true
        return call(self.closed, "then", [
          v((status : Value) => {
            let reason : Value = status.get_with_string("error")
            if !reason.is_undefined() {
              return reject(reason)
            }
            let code : Value = status.get_with_string("code")
            if code.is_null() || (code.cast() : Double) != 0.0 {
              let text : String = global("String").apply([code])
              return reject(
                error("moonclaw process failed with exit code: " + text),
              )
            }
            done()
          }),
        ])
      }
      let text : String = item.get_with_string("value")
      if text.trim().is_empty() {
        return self.read()
      }
      let parsed = @js.Error_::wrap(() => {
        call(global("JSON"), "parse", [v(text)])
      }) catch {
        _ => {
          self.stop()
          return reject(error("Failed to parse notification: " + text))
        }
      }
      obj([("done", v(false)), ("value", parsed)])
    }),
    v((reason : Value) => {
      self.stop()
      reject(reason)
    }),
  ])
}

///|
/// Async iterator with lazy acquisition. Closing an unfinished iterator
/// releases the reader and child even when a consumer stops midway.
fn start(module_url : String, prompt : String) -> Value {
  let mut stream : Stream? = None
  let mut ended = false
  let it = obj([])
  fn close() {
    ended = true
    if stream is Some(session) {
      session.stop()
    }
  }
  it.set_with_symbol(@js.async_iterator, () => it)
  it.set_with_string("next", () => {
    if ended {
      return resolved(done())
    }
    let session = match stream {
      Some(active) => active
      None => {
        let active = open(module_url, prompt)
        stream = Some(active)
        active
      }
    }
    session.read()
  })
  it.set_with_string("return", () => {
    close()
    resolved(done())
  })
  it.set_with_string("throw", (reason : Value) => {
    close()
    reject(reason)
  })
  it
}

///|
/// The package linker substitutes the literal with the module's own URL.
/// This keeps node_modules relocation independent of the working directory.
#export_name("moonclaw")
pub fn client() -> Value {
  let instance = obj([])
  let prototype : Value = v(client).get_with_string("prototype")
  ignore(call(global("Object"), "setPrototypeOf", [instance, prototype]))
  instance.set_with_string("start", (prompt : String) => {
    start("__MOONCLAW_MODULE_URL__", prompt)
  })
  instance
}
