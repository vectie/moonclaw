# MoonClaw for Node

The `moonclaw` package exports the `moonclaw` constructor. Its `start(prompt)`
method returns an async iterator of native SDK notifications. It starts the
child on the first read. Breaking out of a loop closes the reader and stops
the unfinished child. Parse errors and nonzero exits reject the iterator.
Node 18 or newer is required.

Install a package built with a compatible native executable using
`npm install moonclaw`. The [example](examples/main.mbt) consumes assistant
messages and tool results. The included TypeScript declarations describe
the request-completed and post-tool-call events.

## Build and test

Edit [the MoonBit client](src/client.mbt). Run `npm run build` from this
directory to compile the SDK and example. Run `npm run check:generated` to
compare emitted files byte for byte. `npm test` also builds the offline
MoonBit fixture and tests the package from an isolated directory. It never
loads model configuration. These commands require the MoonBit toolchain.

For distribution, build `moon build sdk --target native --release` from the
repository root. Copy the resulting executable to
`sdk/nodejs/bin/<platform>-<arch>.exe`, using the Node OS and architecture
names for the target. For example, an Apple Silicon build uses
`darwin-arm64.exe`. Include each supported target in the package. Check
`npm pack --dry-run` before publishing.

## License

Apache License 2.0
