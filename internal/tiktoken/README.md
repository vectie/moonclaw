# Tiktoken

MoonClaw splits text into pieces and applies byte-pair encoding to each piece.
Run the lexer and encoding checks from the repository root.

```sh
moon test --target native --deny-warn internal/tiktoken
```

The original [snapshots](__snapshot__) cover 68 inputs for each of r50k,
cl100k_base and o200k_base. They date to commit
`52b39afed50eb48355992f3fa1dc08c38030395f` and remain unchanged.
The prior independent checker at that revision used fancy-regex 0.16.2
against the same snapshots. The snapshots are stored regression cases.
They do not claim independent generation by an upstream tokenizer.

[The scalar reference](reference_wbtest.mbt) independently applies the
splitting rules in MoonBit, with no calls to the production regexp engine.
It compares the 68 original inputs, seven targeted cases and 144 combinations
for each profile, then checks independently specified edge boundaries.
The test alphabet has explicit Unicode categories. Extend those categories
deliberately when adding new characters. The production lexer keeps its full
Unicode property support.

To repeat the historical external check, use the published r50k, cl100k_base
and o200k_base splitting patterns at the revision above. Apply fancy-regex
0.16.2 with non-overlapping matches to each snapshot row's `text`, preserving
all whitespace, and compare the ordered matched strings with `pieces`.
The current tests need only MoonBit. Review differences before changing
snapshots.
