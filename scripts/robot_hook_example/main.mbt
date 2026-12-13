///|
async fn main {
  let raw = @stdio.stdin.read_all().text()
  let response = @robot_bridge.example(raw)
  @stdio.stdout.write(response.stringify())
}
