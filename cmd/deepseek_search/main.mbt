///|
/// Only the Search API. No chat request, account-cookie reuse or redirects.
fn request(query : String) -> Json raise {
  guard !query.is_blank() && query.iter().count() <= 128 else {
    fail("Invalid search query")
  }
  { "query": query, "count": 10 }
}

///|
async fn main {
  guard @env.args() is [_, "--paid-search", query] &&
    @env.get_env_var("DEEPSEEK_API_KEY") is Some(key) &&
    !key.is_blank() &&
    !key.contains("\r") &&
    !key.contains("\n") else {
    fail("Set DEEPSEEK_API_KEY and pass --paid-search QUERY")
  }
  let body = request(query).stringify()
  let client = @http.Client("https://api.deepseek.com", headers={
    "Content-Type": "application/json",
    "Authorization": "Bearer " + key,
  })
  defer client.close()
  let payload = @async.with_timeout(18000, () => {
    let r = client.post("/v1/tools/search", body)
    guard r.code == 200 else { fail("Search HTTP \{r.code}") }
    client.read_all().text()
  })
  guard @json.parse(payload) is { "results": Array(items), .. } &&
    items.length() <= 10 else {
    fail("Unexpected Search response")
  }
  println(payload)
}
