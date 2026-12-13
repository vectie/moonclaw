# MoonClaw build utilities

Run the following commands from the MoonClaw checkout.

| Command | Result |
| --- | --- |
| `moon run scripts/buildinfo.mbtx` | Refreshes the version derived from moon.mod and Git. This also runs during the native build. |
| `moon run scripts/embed.mbtx -- all --check` | Checks embedded prompts, system skills and their fingerprint. Use `prompts` or `skills` without `--check` to regenerate one group. |
| `./scripts/package-release.sh dist` | Creates the platform archive, checksum and release manifest. The native build uses a clean staging path and the compiler's reported binary. |
| `moon run scripts/bundle.mbtx -- sdk OUTPUT_DIRECTORY` | Builds the SDK executable and stages it under the corresponding Java, Node and Python client resource paths. Omit all arguments to use sdk/. |
| `moon run scripts/package.mbtx -- stage NEW_DIRECTORY` | Checks and tests the checkout and validates a new native library source tree. Omit all arguments to stage in publish/. |
| `moon run scripts/update_star_growth.mbtx -- --stars 42 --history history.json --readme sample.md` | Updates a local history file and chart in a pre-existing Markdown file. Omitting `--stars` requests the repository count from GitHub. |

Library staging includes the generated build version. Downstream builds keep
that version regardless of their own Git history. The separate explicit
`publish` mode of package.mbtx requires publish/moon.mod and local
.moon/credentials.json. No staging command publishes a package.

For a standalone staging test including the native compiler check, set
`MOONCLAW_PACKAGE_TEST_DIR` to a fresh absolute directory and run
`moon test scripts/package.mbtx`. The normal script tests also check which
kinds of source files belong in the package.

## Offline CLI verification

Use a fresh absolute destination for each [artifact review replay](../testdata/artifact-review/README.md)
and [journal or artifact suite](../testdata/offline-cli/README.md). These checks
build the native commands and retain synthetic evidence locally.

```sh
moon run scripts/verify-artifact-review.mbtx -- "$PWD/_build/review-evidence"
moon run scripts/verify-journals.mbtx -- "$PWD/_build/journal-evidence"
moon run scripts/verify-artifacts.mbtx -- "$PWD/_build/artifact-evidence"
```
