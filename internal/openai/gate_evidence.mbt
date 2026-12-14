///|
/// A oneoff may opt into local provenance. Nothing from the Book, request
/// body, operator or endpoint is written to the receipt or correlation ID.
async fn record_gate_round(
  headers : Map[String, String],
  model : String,
  body : String,
) -> Unit {
  guard @env.get_env_var("MOONCLAW_TRACE_DIR") is Some(dir) &&
    dir.has_prefix("/") &&
    !headers.contains("X-MoonGate-Round") else {
    return
  }
  let key = @uuid.generator(@rand.chacha8()).v4().to_string()
  let row : Json = {
    "schema": "moonclaw.round.v1",
    "roundKey": key,
    "model": model,
    "requestSha256": @crypto.bytes_to_hex_string(
      @crypto.sha256(@utf8.encode(body)),
    ),
  }
  @fs.write_file(
    dir + "/" + key + ".json",
    row.stringify(),
    create_mode=CreateNew,
    permission=0o600,
  )
  headers["X-MoonGate-Round"] = key
  headers["X-MoonGate-Evidence"] = "sha256"
}
