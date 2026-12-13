///|
test "native SDK forwards records while Maria selects its discriminated union"{
 for key in ["request_completed","post_tool_call"]{
  let params:Json={"payload":true}
  let input:Json={"method":Json("moonclaw.agent."+key),"params":params}
  let expected:Json={"method":Json("maria.agent."+key),"params":params}
  assert_true(@protocol.notification(input,false)==Some(input))
  assert_true(@protocol.notification(input,true)==Some(expected))
 }
 let start:Json={"method":"moonclaw.agent.conversation_start","params":{}}
 assert_true(@protocol.notification(start,true) is None)
 let error:Json={"error":{"code":-1}}
 assert_true(@protocol.notification(error,true)==Some(error))
}
