# Offline artifact review fixtures

On 2026-12-13 the six artifact review suites at commit
`4ab6599ae03c6cd10ad546ad16b1a33790476aaf` passed all 51 workflows against
both the reference CLI and the native implementation. The reference run recorded
333 invocations, including help, in `cases.jsonl.gz`. The SHA-256 of the
uncompressed JSON Lines data is
`1ff699f7f1cf678945a2caf7673799c633e2d794a642952c1e27917cdf2aefb2`.

Each line contains the test name, synthetic input files in base64, arguments,
expected exit code and successful output. A link entry stores target bytes.
`$ROOT/` marks paths relative to a fresh per-command directory. Input snapshots
are independent so one regression cannot change a later test's expected inputs.

```sh
moon run scripts/verify-artifact-review.mbtx -- "$PWD/_build/review-evidence"
```

Use a new absolute directory for each run. The runner builds the native CLI,
recreates each input, checks that its bytes stay unchanged and retains the request,
stdout and stderr for inspection. It compares structured JSON by value and CSV
and Markdown byte for byte. Refusals must return the expected exit status with
empty stdout and a diagnostic. Help must describe collection reporting and focus.
The suite exercises offline review of exported packets. It requires no provider,
runtime store or live export.
