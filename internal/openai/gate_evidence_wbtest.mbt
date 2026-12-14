///|
async test "trace hashes the actual serialized request for loopback only" {
  let dir = @fs.realpath(@fs.tmpdir(prefix="claw-trace-"))
  defer @fs.rmdir(dir, recursive=true)
  let previous = @env.get_env_var("MOONCLAW_TRACE_DIR")
  @env.set_env_var("MOONCLAW_TRACE_DIR", dir)
  defer (match previous {
    Some(path) => @env.set_env_var("MOONCLAW_TRACE_DIR", path)
    None => @env.unset_env_var("MOONCLAW_TRACE_DIR")
  })
  for
    base in [
      "https://other.invalid/openclaw/v1", "http://127.0.0.1:15733/openclaw/v1",
    ] {
    let model = @model.new(
      api_key="never-in-receipt",
      base_url=base,
      name="trace-test",
      safe_zone_tokens=16000,
    )
    let _ = chat(
      model~,
      chat_completion(
        model="trace-test",
        messages=[user_message(content="sensitive 你好")],
        stream=false,
      ),
      transport=(request, _) => {
        if base.has_prefix("https") {
          assert_false(request.headers.contains("X-MoonGate-Evidence"))
          assert_false(request.headers.contains("X-MoonGate-Round"))
        } else {
          assert_eq(request.headers["X-MoonGate-Evidence"], "sha256")
          let key = request.headers["X-MoonGate-Round"]
          let file = @fs.read_file(dir + "/" + key + ".json").text()
          assert_false(
            file.contains("sensitive") || file.contains("never-in-receipt"),
          )
          let hash = @crypto.bytes_to_hex_string(
            @crypto.sha256(@utf8.encode(request.body)),
          )
          assert_true(
            @json.parse(file) is { "requestSha256": String(actual), .. } &&
            actual == hash,
          )
        }
        transport_fixture_completion("ok")
      },
    )
  }
  assert_eq(@fs.readdir(dir).length(), 1)
}
