# Custom Robot Bridge Start Guide

This is the fastest path to connect MoonClaw to your own board + DDS stack.

## What MoonClaw Already Supports

MoonClaw now supports:

- `execution_mode: "robot.dds"`
- `execution_target: "<target-id>"`
- bridge targets configured in `moonclaw.json`
- one-shot JSON stdin/stdout bridge execution

That means you do not need to teach MoonClaw DDS directly.

You only need to provide a bridge program.

## Build the native bridge

From the repository root, build all three MoonBit executables and run the offline tests.

```sh
moon build --target native --release scripts/robot_dds_bridge scripts/robot_dds_bridge_stub scripts/robot_hook_example
moon test --target native scripts/robot_bridge
```

Use the absolute path printed by the build for each command. The examples
assume the checkout at `/Users/kq/Workspace/moonclaw`. Replace that prefix
when installing elsewhere.

- [Main bridge](../scripts/robot_dds_bridge/main.mbt) uses the shared
  [action policy](../scripts/robot_bridge/actions.mbt) and defaults to a stub.
- [Minimal stub](../scripts/robot_dds_bridge_stub/main.mbt) only echoes
  request metadata using its original `robot_params` and
  `robot_safety_class` fields.
- [Synthetic hook](../scripts/robot_hook_example/main.mbt) responds to board
  and DDS messages without opening a device or network connection.

The main bridge prefers `metadata.robot_action` over prompt inference and
merges explicit `robot_params` onto action defaults. Motion actions always
carry the `high_level_motion` class. Omitted or weaker labels cannot bypass
the target policy. `ROBOT_ALLOWED_ACTIONS` can restrict the target further.

See the [target configuration](examples/robot_dds_moonclaw.json) and
[example messages](examples/robot_bridge_examples.md).

## How To Test Immediately

Add this to your `moonclaw.json`:

```json
{
  "robots": {
    "targets": {
      "robot-main": {
        "command": "/Users/kq/Workspace/moonclaw/_build/native/release/build/scripts/robot_dds_bridge/robot_dds_bridge.exe",
        "args": []
      }
    }
  }
}
```

Then trigger a job that uses:

- `execution_mode: "robot.dds"`
- `execution_target: "robot-main"`

## How To Replace The Stub

Configure helper executables through the target environment. The
[hook runner](../scripts/robot_bridge/hooks.mbt) passes each one a single
JSON object on stdin. It splits quoted arguments directly without a shell.
The publish and result helpers must both be configured before dispatch.
A nonzero exit or explicit `failed` or `error` status stops the chain.
The result helper must return a JSON object.

The hook names in call order are

- `ROBOT_BOARD_CONNECT_COMMAND`
- `ROBOT_BOARD_SAFE_MODE_COMMAND`
- `ROBOT_DDS_CONNECT_COMMAND`
- `ROBOT_DDS_PUBLISH_COMMAND`
- `ROBOT_DDS_WAIT_COMMAND`

See the [synthetic hook](../scripts/robot_hook_example/main.mbt).

Recommended structure:

1. parse request
2. map explicit `robot_action` metadata to an action
3. only fall back to prompt inference when metadata is absent
4. initialize board transport
5. validate robot safe mode
6. initialize DDS/domain participant
7. publish a high-level task request
8. wait for success/failure
9. return concise JSON

## Recommended First Actions

Implement these first:

- `wave`
- `stand`
- `walk`
- `turn`
- `go_home`
- `stop`

Do not start with pickup/manipulation.

## How To Switch From Stub To Your Real Backend

The starter script supports:

- stub backend by default
- custom backend when:

```bash
MOONCLAW_ROBOT_BACKEND=custom
```

So your target config can later become:

```json
{
  "robots": {
    "targets": {
      "robot-main": {
        "command": "/Users/kq/Workspace/moonclaw/_build/native/release/build/scripts/robot_dds_bridge/robot_dds_bridge.exe",
        "args": [],
        "env": {
          "MOONCLAW_ROBOT_BACKEND": "custom",
          "MOONCLAW_ROBOT_DRY_RUN": "true",
          "ROBOT_DDS_DOMAIN": "17",
          "ROBOT_DDS_TASK_TOPIC": "robot/task_request",
          "ROBOT_DDS_STATUS_TOPIC": "robot/task_status",
          "ROBOT_BOARD_URI": "board://main-controller"
        }
      }
    }
  }
}
```

Start with `MOONCLAW_ROBOT_DRY_RUN=true`.

Omitting the flag keeps dry-run enabled. The custom backend invokes hooks only when dry-run is explicitly disabled. Invalid settings fail before any hook runs.

For real hardware, keep:

- `MOONCLAW_ROBOT_ALLOW_MOTION=false`

until you intentionally want that target to move.

## Recommended Profile Metadata

In `moonclaw.jobs.json`, prefer explicit dispatch metadata like:

```json
{
  "execution_mode": "robot.dds",
  "execution_target": "robot-main",
  "robot_action": "wave",
  "robot_params": {
    "arm": "right"
  },
  "robot_safety_class": "high_level_motion"
}
```

That is much more stable than expecting the bridge to infer the intended action
from natural language every time.

## Where The SDK In `../sdk` Fits

If you want to borrow from the Noetix SDK in
[/Users/kq/Workspace/sdk](/Users/kq/Workspace/sdk):

- treat it as a reference for a board-side adapter
- do not point MoonClaw directly at `highcontrol`
- instead, adapt the SDK inside a dedicated board-side hook or a separate bridge process

That keeps MoonClaw general and your board runtime replaceable.
