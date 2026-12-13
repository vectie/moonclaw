///|
/// Install a protocol-complete, workspace-bound fake MoonFort deployment for
/// provider-task white-box tests. The fake accepts only provider target IDs as
/// typed executable capabilities and never evaluates shell text from a test.
async fn install_provider_task_fixture_moonfort(
  workspace_root : String,
) -> Unit {
  @fsx.with_temporary_directory("provider-task-moonfort-XXXXXX", async fn(
    infrastructure,
  ) {
    // The fixture infrastructure must outlive this callback. Moving it below
    // the test workspace gives the outer temporary-directory owner the same
    // lifetime and cleanup boundary.
    let durable = @pathx.join(
      workspace_root,
      ".provider-task-moonfort-\{@pathx.basename(infrastructure)}",
    )
    @fsx.make_directory(durable, recursive=true, exists_ok=true)
    let pending = @pathx.join(durable, "pending")
    let consumed = @pathx.join(durable, "consumed")
    let receipts = @pathx.join(durable, "receipts")
    @fsx.make_directory(pending, recursive=true, exists_ok=true)
    @fsx.make_directory(consumed, recursive=true, exists_ok=true)
    @fsx.make_directory(receipts, recursive=true, exists_ok=true)
    let executor_config = @pathx.join(durable, "executor.json")
    @fsx.write_to_file(executor_config, "{}")
    let bridge = @execution_sandbox_fixture.install_bridge(durable)
    let config = {
      ..@execution_sandbox.local_sandbox_executor_config(
        bridge,
        bridge,
        @fsx.resolve(executor_config),
        @fsx.resolve(receipts),
        "provider-task-fixture",
        allow_degraded=true,
      ),
      allowed_commands: ["wiki-main", "coding-main", "finance-main", "moonbook"],
      grant_publisher_args: [
        "publish", pending, consumed, "provider", workspace_root,
      ],
      executor_args: ["execute", pending, consumed, "provider", workspace_root],
    }
    install_provider_task_fixture_sandbox_config(workspace_root, config)
  })
}
