///|
async fn main {
  let raw = @stdio.stdin.read_all().text()
  let response = @robot_bridge.bridge(raw, @env.get_env_vars())
  @stdio.stdout.write(response.stringify())
}
