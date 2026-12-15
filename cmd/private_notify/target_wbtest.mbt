///|
test "only the explicit open id of the configured Feishu app is valid" {
  let cfg : Json = {
    "channels": {
      "feishu": { "appId": "app", "appSecret": "fixture", "enabled": true },
    },
  }
  let who = "ou_personal_test"
  assert_eq(private_target({ "open_id": who, "app_id": "app" }, cfg).0, who)
  for id in ["oc_group_room", "chat:oc_demo", "ou_bad:room", ""] {
    assert_true(
      (Some(private_target({ "open_id": id, "app_id": "app" }, cfg)) catch {
        _ => None
      })
      is None,
    )
  }
  assert_true(
    (Some(private_target({ "open_id": who, "app_id": "other" }, cfg)) catch {
      _ => None
    })
    is None,
  )
}
