///|
let compiled : Ref[Bytes?] = Ref(None)

///|
let build_lock : @semaphore.Semaphore = @semaphore.Semaphore(1)

///|
/// Only tests create this peer. Keep the compiler away from the tested
/// checkout, build once per process and copy into each fixture's private
/// directory. Production deployments never select this helper.
pub async fn install_bridge(directory : String) -> String {
  build_lock.acquire()
  defer build_lock.release()
  let bytes = match compiled.val {
    Some(b) => b
    None => {
      let b = @fsx.with_temporary_directory("moonclaw-peer-build-XXXXXX", async fn(
        tmp,
      ) {
        let src = tmp + "/bridge.mbtx"
        @fs.write_file(src, fixture_source, create_mode=CreateNew)
        let result = @shell.Cmd(
          "moon",
          ["build", src, "--target", "native", "--output-json"],
          cwd=tmp,
        ).output(timeout_ms=120000)
        result.check()
        for line in result.stdout().split("\n") {
          if (@json.parse(line) catch { _ => continue })
            is {
              "$message_type": String("artifact"),
              "target_backend": String("native"),
              "path": String(path),
              ..
            } {
            return @fs.read_file(path).binary()
          }
        }
        fail("Missing native protocol fixture")
      })
      compiled.val = Some(b)
      b
    }
  }
  let path = directory + "/fixture-moonfort"
  @fs.write_file(path, bytes, permission=0o700, create_mode=CreateNew)
  @fs.realpath(path)
}
