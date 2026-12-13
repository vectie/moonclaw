# Offline native command verification

Use a new absolute directory for each run from the MoonClaw checkout. Install
MoonBit and make `sha256sum` available. Inputs are synthetic. The suites retain
them with the real command output and receipts.

## Journal commands

```sh
moon run scripts/verify-journals.mbtx -- "$PWD/_build/journal-evidence"
```

The 111 invocations in `journals.json.gz` cover listing and opening runs, HTML
reports, extraction, joined reviews, comparisons and CSV. The fixture contains
arguments, input files, expected exits and stdout captured on 2026-12-13 from
the native implementations at `4ab6599ae03c6cd10ad546ad16b1a33790476aaf`.
`$ROOT` and `$MARKDOWN` stand for the output path and its Markdown spelling.
The runner checks the SHA-256 of the expanded suite before running it.

The independent reference checks included parsed HTML, strict CSV and checksum
verification. The CSV reference had one stale expectation. The shared parser
treats a null step as run-level and keeps the original record. The fixture checks
that case and the rejection of a numeric step. The runner compares exact output
bytes, reopens the actual extracted file, rebuilds JSONL from the CSV, checks
relative artifact links, verifies packet checksums and checks input integrity.

## Artifact commands

```sh
moon run scripts/verify-artifacts.mbtx -- "$PWD/_build/artifact-evidence"
```

The runner generates synthetic stores at runtime. Across 113 invocations it
checks 27 comparisons, 20 exports, 32 searches and 34 import workflow steps.
The workflow exports a packet, copies it, moves its source store offline,
imports the copy, then searches, compares and exports the recovered outputs.
Separate packet variants exercise conflicting metadata, unsafe paths, broken
or changed members and records that grow past their limit on relocation.
The runner checks binary content and original record digests and independently
checks the exported checksum lists. It retains the sparse file and 2,049-entry
directory fixtures as well as each command's output and receipts.
