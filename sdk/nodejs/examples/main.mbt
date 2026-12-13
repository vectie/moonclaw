///|
type Value = @js.Value

///|
#module("moonclaw")
extern "js" fn client() -> Value = "moonclaw"

///|
fn show(event : Value) -> Unit {
  let params : Value = event.get_with_string("params")
  match (event.get_with_string("method") : String) {
    "moonclaw.agent.request_completed" => {
      let message : Value = params.get_with_string("message")
      let content : Value = message.get_with_string("content")
      if content.is_string() {
        println((content.cast() : String))
      }
    }
    "moonclaw.agent.post_tool_call" => {
      let tool : Value = params.get_with_string("tool_call")
      let function_info : Value = tool.get_with_string("function")
      let name : String = function_info.get_with_string("name")
      let raw : String = function_info.get_with_string("arguments")
      let args = @json.parse(raw).stringify(indent=2) catch { _ => raw }
      println("% " + name + " " + args)
      for line in (params.get_with_string("text") : String).split("\n") {
        println("> " + line.to_owned())
      }
    }
    _ => ()
  }
}

///|
async fn main {
  let stream : Value = client().apply_with_string("start", ["Hello?"])
  while true {
    let next : @js.Promise[Value] = stream.apply_with_string(
      "next",
      ([] : FixedArray[Value]),
    )
    let row = next.wait()
    if row.get_with_string("done") is true {
      break
    }
    show(row.get_with_string("value"))
  }
}
