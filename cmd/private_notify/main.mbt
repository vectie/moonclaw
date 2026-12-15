///|
/// Only an explicit personal recipient on the selected application.
/// Never resolve a conversation, room, display name or last sender.
fn private_target(binding : Json, config : Json) -> (String, Json) raise {
  guard binding is { "open_id": String(target), "app_id": String(bound), .. } &&
    target.has_prefix("ou_") &&
    target.length() is (10..<=96) &&
    target
    .iter()
    .all(c => c is ('0'..<='9' | 'a'..<='z' | 'A'..<='Z' | '_' | '-')) &&
    config is { "channels": { "feishu": account, .. }, .. } &&
    account
    is {
      "enabled": true,
      "appId": String(app),
      "appSecret": String(secret),
      ..
    } &&
    bound == app &&
    app != "" &&
    secret != "" &&
    @feishu.account_config_from_json(account).domain == "feishu" else {
    fail("Check personal Feishu binding")
  }
  (target, account)
}

///|
async fn main {
  guard @env.args() is [_, file, request] else {
    fail("Expected private binding and local outbox file")
  }
  let binding = @json.parse(
    @fs.read_file(file).text(),
    reject_duplicate_keys=true,
  )
  guard binding is { "config": String(path), .. } && path.has_prefix("/") else {
    fail("Missing MoonClaw configuration path")
  }
  let (target, account) = private_target(
    binding,
    @json.parse(@fs.read_file(path).text(), reject_duplicate_keys=true),
  )
  guard @json.parse(@fs.read_file(request).text(), reject_duplicate_keys=true)
    is {
      "contract": "moonclaw.private-notice.v1",
      "event": String(id),
      "text": String(body),
      ..
    } &&
    body.length() is (1..<=3800) &&
    id.length() == 64 else {
    fail("Invalid private notice")
  }
  let client = @feishu.FeishuClient::new(
    @feishu.account_config_from_json(account),
  )
  guard client.send_text_message("open_id:" + target, body) is Ok(receipt) &&
    receipt.status == "sent" &&
    receipt.message_id != "" else {
    fail("No Feishu message receipt")
  }
  println(
    (
      {
        "event": id,
        "message_id": receipt.message_id,
        "channel": "feishu",
        "status": "sent",
      } : Json).stringify(),
  )
}
