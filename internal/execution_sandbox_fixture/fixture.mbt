///|
/// Run a test body with a fixture-owned MoonFort protocol deployment. Each
/// capability is bound to one canonical executable before the grant is
/// created. The fake executor consumes grants exactly once and reports its
/// shared-kernel limitation as degraded; it is never a production fallback.
pub async fn[T] with_fixture_moonfort(
  workspace : String,
  capabilities : Map[String, String],
  body : async (@execution_sandbox.SandboxExecutorConfig) -> T,
) -> T {
  @fsx.with_temporary_directory("execution-sandbox-fixture-XXXXXX", async fn(
    infrastructure,
  ) {
    let canonical_workspace = @fsx.resolve(workspace)
    let pending = @pathx.join(infrastructure, "pending")
    let consumed = @pathx.join(infrastructure, "consumed")
    let receipts = @pathx.join(infrastructure, "receipts")
    @fsx.make_directory(pending)
    @fsx.make_directory(consumed)
    @fsx.make_directory(receipts)
    let executor_config = @pathx.join(infrastructure, "executor.json")
    @fsx.write_to_file(executor_config, "{}")
    let capability_file = @pathx.join(infrastructure, "capabilities.json")
    let capability_json : Map[String, Json] = Map([])
    for capability, executable in capabilities {
      guard !capability.is_blank() else {
        fail("fixture MoonFort capability must be non-empty")
      }
      let canonical_executable = @fsx.resolve(executable)
      guard @fsx.exists_as_file(canonical_executable) else {
        fail("fixture MoonFort executable must be a canonical regular file")
      }
      capability_json[capability] = Json::string(canonical_executable)
    }
    @fsx.write_to_file(
      capability_file,
      Json::object(capability_json).stringify(),
    )
    let bridge = install_bridge(infrastructure)
    let allowed_commands = capabilities.keys().to_array()
    allowed_commands.sort()
    let config = {
      ..@execution_sandbox.local_sandbox_executor_config(
        bridge,
        bridge,
        @fsx.resolve(executor_config),
        @fsx.resolve(receipts),
        "fixture-workspace",
        allow_degraded=true,
      ),
      allowed_commands,
      grant_publisher_args: [
        "publish", pending, consumed, "workspace", canonical_workspace, capability_file,
      ],
      executor_args: [
        "execute", pending, consumed, "workspace", canonical_workspace, capability_file,
      ],
    }
    body(config)
  })
}
