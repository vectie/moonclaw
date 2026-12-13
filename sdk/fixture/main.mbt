///|
/// Offline executable implementing only the SDK fixture protocol.
fn main{
 let maria=@env.args().contains("--maria")
 guard @env.args()[1:] is ["exec","Hello?",..] else{@env.exit(4)}
 let events:Array[Json]=[
  {"method":"moonclaw.agent.conversation_start","params":{}},
  {"method":"moonclaw.agent.request_completed","params":{"usage":{"completion_tokens":1,"prompt_tokens":1,"total_tokens":2},"message":{"role":"assistant","content":"Offline fixture"}}},
  {"method":"moonclaw.agent.post_tool_call","params":{"tool_call":{"id":"fixture","type":"function","function":{"name":"inspect","arguments":"{}"}},"json":{"success":true},"text":"Local output"}},
  {"method":"moonclaw.agent.conversation_end","params":{}},
 ]
 for event in events{
  if @protocol.notification(event,maria) is Some(row){println(row.stringify())}
 }
}
