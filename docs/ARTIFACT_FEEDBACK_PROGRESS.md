# Compare two feedback passes on the same exported revisions

After reviewers return another pass, compare the two saved feedback collections
without manually matching every note. This extends the existing artifact review
CLI and the [collection workflow](ARTIFACT_FEEDBACK_COLLECTION.md). It compares
reviewer statements, not artifact bytes, runtime completion, or human acceptance.

## Use

From the MoonClaw root with MoonBit, create the two collections using
`collect` as documented. Both must refer to the exact same exported packet:

```sh
moon run cmd/artifact_review -- collection-compare review-folder feedback.json feedback-next.json > feedback-progress.json
moon run cmd/artifact_review -- collection-compare review-folder feedback.json feedback-next.json --markdown > review-folder/feedback-progress.md
```

Save to new filenames; shell redirection can truncate an input before execution.
Keep Markdown beside the packet's manifest so content/record links resolve.
Copy the packet and collections elsewhere to reopen the comparison; individual
worksheet paths and the original runtime store are unnecessary.

The report retains both collection byte digests, titles, the verified manifest
identity, every artifact's run/job/revision and copied-file references, and both
worksheet digests for every reviewer. Reviewers are matched using the collection's
trimmed, Unicode-casefolded label identity; original labels remain visible.
Reviewer order follows the before collection, with after-only labels appended.
Artifact order is the packet order. Changing only input ordering or JSON formatting
does not create note changes; changed collection/worksheet hashes still disclose
those exact-byte differences.

For each artifact/reviewer pair, `added`, `removed`, `changed` or `unchanged`
describes presence or exact state/note equality. A note edit with an unchanged
state counts as changed. Both complete notes are retained, including Unicode and
line breaks. Markdown escapes supplied text, retaining safe local copied-file
links. Aggregate counts count annotation pairs, not artifacts or resolved tasks.

A reviewer absent from one collection is not presumed to have withdrawn a note
or completed inspection. `needs-changes` becoming `inspected` is merely a reported
checklist transition. There is no automatic resolution, majority, acceptance,
authenticated identity, chronology inference, semantic comparison or transfer of
feedback to another artifact revision. Before/after are the operator's labels.
Use the original collections for independently retained evidence.

## Validation and limits

Both complete collections and every embedded worksheet are verified against the
same packet before output, including unchanged entries. Changed packet content,
a different manifest, changed embedded bytes without matching hashes or repeated
reviewer labels refuse. This uses the existing 1–32-artifact packet verifier,
1–16-reviewer bounds per collection and 16 MiB collection input/output caps.
A union of up to 32 reviewer labels is possible. The Markdown or JSON report
must fit 16 MiB and is buffered before output. Large notes can reach that cap;
no note is silently truncated. Single-reviewer and collection formats are unchanged.

Exit 0 is success, 1 validation/read failure (stderr, no successful stdout), 2
argument error. Output I/O failures can leave partial redirected files. Work from
stable files; reads are not an atomic snapshot against external concurrent edits.
The packet's optional README/checksum-list files are not checked by this reader.
Notes may contain sensitive data; nothing is scrubbed, uploaded, sent, executed
or promoted. Runtime files and input collections remain unchanged.

## Focused verification

From the repository root, choose a fresh absolute path for the replay results.

```sh
moon test cmd/artifact_review internal/book_runtime --target native
moon run scripts/verify-artifact-review.mbtx -- "$PWD/_build/review-evidence"
```

The [offline suite](../testdata/artifact-review/README.md) runs 333 native commands
against synthetic packets. It checks successful output, refused operations and
input integrity. Export, runtime, provider and viewer checks are separate.
