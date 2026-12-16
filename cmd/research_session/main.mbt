///|
async fn main {
  guard @env.args() is [_, home, request] else {
    fail("research_session HOME REQUEST.json")
  }
  println(@session.turn(home, request).stringify())
}
