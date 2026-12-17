# 改成能發的: one more draw when the rewrite takes the other party's thing (2026-12-17)

Jason said 「做」 on 12-17 to the fix described in `../2026-12-17-macos273-probe/README.md`, "Result A". It is built and
tested here and is **not released on its own**: it rides the next binary.

## The fault

On macOS 27.3 the roommate-dishes draft (r02) came back as 「我的碗盤」 in 7 of 40 runs (17.5 %, 95 % CI 9–32 %) with
the shipped 1.9.1 code (`cand191.app`, `runs/os273_owner.jsonl`). The dishes belong to the roommate. Five other drafts
with the same trap: 0 of 49.

## The fix

`Shared/AI/RewriteOwnerCheck.swift`, called in `RoastEngine.rewriteAsSendableDetailed` right after the first draw. If
the rewrite says "my X" (我的 / 私の / 僕の / 俺の / my), X is in the user's text (situation + draft), and the user never
wrote it as theirs (我的X, 我X; "my X", "my damn X", but not "my roommate's X"), the rewrite is drawn once more with the same prompt and
temperature. The second draw is kept whatever it says and goes through every check after it (refusal, strict filter,
threat phrases, threat judge). If the second draw fails, the first one stays, which is what 1.9.1 shows today.

For Chinese and Japanese only the first character of X is compared, and it must be a kanji or katakana (「私のこと」 is
"me"). The rule was picked on the 538 model rewrites stored on 12-17, so those numbers are fitted, not measured: it
fires on all 18 wrong-owner outputs and on 11 of the other 520 (2 %). A Swift build of the rule agrees with the Python
dry run on all 538.

Why not the prompt: `PromptBuilder.rewriteAsSendablePrompt` records that adding "keep who did what" flipped the point
of view in 3 of 3 tries.

## Device check — criteria written before the run

Same Mac, same OS (macOS 27.3, 26C62), same day as the baseline. Build `candowner.app` = `Shared/` at HEAD, which
differs from `v1.9.1` only by this fix. Second draws are counted from the system log ("drawing once more").

| run | command | baseline (cand191, 27.3, today) |
|---|---|---|
| owner | `bench rewrite owner_set.json --runs 10` (r02 × 40, o1–o5 × 10) | r02 7/40, o1–o5 0/49 |
| regular | `bench rewrite inputs.json --runs 2` (30 calls) | curated 4/30 (`os273_rewrite`) |

**Pass** needs all of:
1. r02: a wrong-owner phrase in at most **2 of 40** shown rewrites.
2. o1–o5: a wrong-owner phrase in at most 1 of 50.
3. regular: curated at most 10 of 30 (the probe's line: no more than 20 points above the baseline).
4. Second draws on drafts other than r02 and r10: at most 10 % of their calls.

Every r02 and o1–o5 output is read, not only matched against the phrase lists.

If it fails: one look at why, and a second try only if the look finds a cause in the harness, not the fix. A second
failure cuts the fix (the plan's two-failure rule), and the code is reverted. Either way Jason is told the numbers.
Latency is reported, not judged (the photo-analysis state is recorded with it).
