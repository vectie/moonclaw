///|
/// Preserve all native notifications for Node. The Maria client contract
/// is a discriminated union containing two event kinds.
pub fn notification(event:Json,maria:Bool)->Json?{
 if !maria{return Some(event)}
 match event{
  {"method":String("moonclaw.agent.request_completed"),"params":params,..}=>Some({"method":"maria.agent.request_completed","params":params})
  {"method":String("moonclaw.agent.post_tool_call"),"params":params,..}=>Some({"method":"maria.agent.post_tool_call","params":params})
  {"error":_,..}=>Some(event)
  _=>None
 }
}
