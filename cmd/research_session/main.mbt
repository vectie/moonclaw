///|
async fn main {
  if @env.args() is [_, "resolve-capability", book, scope, participant] {
    println(@active_capability.resolve(book, scope, participant).stringify())
    return
  }
  guard @env.args() is [_, home, request] else {
    fail("research_session HOME REQUEST.json")
  }
  println(@session.turn(home, request).stringify())
}
