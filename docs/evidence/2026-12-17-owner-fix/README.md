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

## Result (21:34–21:40 JST): pass on all four

`score.py` prints these. Runs: `runs/ownerfix_owner.jsonl`, `runs/ownerfix_rewrite.jsonl`; times in `run_log.txt`.

| criterion | line | result | baseline (cand191, 27.3) |
|---|---|---|---|
| 1. r02 wrong owner | ≤ 2/40 | **1/40** | 7/40 |
| 2. o1–o5 wrong owner | ≤ 1/50 | **0/50** (48 model, 2 curated) | 0/49 |
| 3. regular set curated | ≤ 10/30 | **3/30** | 4/30 |
| 4. second draws, drafts other than r02/r10 | ≤ 10 % | **2/73** (both o4) | — |

- Second draws: 14 in the log, all matched to a call: r02 12 of 45 calls (40 in the owner run, 5 in the regular run),
  o4 2 of 10. The first draws are not saved, so which of the two o4 draws said "my bike" and which "my shins" is unknown.
- The one r02 flip left (owner run, first block, run 2) took 4.9 s, so it was a second draw: both draws flipped.
- Every r02 and o1–o5 output was read. Nothing new: o2 still sometimes says 「樓梯間是你家的空間」 (the opposite of the
  draft), and o5 run 7 only quotes the draft back. Both were noted in the probe's Result A.
- Latency, not judged: median 2.5 s (owner run) and 2.3 s (regular) against 2.8 s and 2.2 s for cand191 this morning.
  Apple's photo analysis launched at 20:17 and its state during the run was not pinned down.
- Unit tests: 535, 0 failures (`RewriteOwnerCheckTests` 4, `FMBackendErrorMappingTests` 4 new). The first full run
  had two failures: my own test caught "My roommate's bike" counting as the user's bike (fixed before the commit), and
  `EventLedgerTests.test_concurrentBumps_doNotLoseUpdates` timed out at a load of 371; it passed on both reruns.

## The Japanese dishes draft (r10), measured after the gate (21:42–21:46)

Reading the regular set found 「私の食器は自分で洗ってください」 for r10 ("wash my tableware yourself"; the dishes are
the roommate's). 食器 is not in the user's text, so the rule cannot see it, and the old phrase list (私の皿, 私の洗い物) did
not count it either: across the stored runs on 27.3 it had appeared three times uncounted. The list was widened
(`r10_set.json`, committed before the run) and r10 was run 40 times on each build, alternating in blocks of 10.
Descriptive, not a gate.

| build | wrong owner | which |
|---|---|---|
| cand191 (1.9.1) | **8/40** (20 %) | 私の皿 3, 私の食器 2, 私の洗い物 2, 私の汚れ 1 |
| candowner (fix) | **3/40** (7.5 %) | 私の食器 3 |

- By this list r10 went from 20 % to 7.5 %, which is not statistically settled (corrected 12-23, see the end). No
  further rule.
- Calls over 4 s, a sign of a second draw: 1 → 6. Median 2.3 s → 2.4 s.
- Correction to the probe's Result A, which said r10 flipped only on 27.2.1 (「私の皿」): with the wider list r10 also
  flips on 27.3, 20 % with the shipped code.

**Status:** the fix passed its gate and helps r02; r10 points the same way. It is committed (`0a78421`, small change on
12-23 below) and rides the next binary; nothing is released for it alone.

## Independent review, 12-23 (three reviewers and a refuter, read-only)

The gate numbers for r02, o1–o5, curated and second draws all reproduce. What changed:

- **Code.** Under permissive guardrails a refusal arrives as text, not as an error, so a refused or empty second draw
  replaced a good first one. Now the first one stays. New test: fails on `0a78421`, passes after. The "same prompt" test
  now also checks the user prompt and the guardrails of the second draw.
  Checked on macOS only, in a temporary SwiftPM package: 109 tests from nine files (rewrite, refusal, threat, safety,
  cloud Vent), 0 failures. **The full suite has not run on this change** (23 GB free, under the 30 GB simulator rule):
  run it before the next binary. No new device check: the path only differs when the second draw is empty or a refusal.
- **r10 was overstated.** 8/40 → 3/40 is Fisher p = 0.19 two-sided, and the interval for 3/40 is 2.6–20 %, so "under the
  10 % line" was only the point estimate. The list also misses texts that give the washing-up to the user
  (「私は自分で洗い物をすることを選びました」). Counting the clear ones: 12/40 → 8/40.
- **"Fires on 2 % of the others" is a figure for the bench mix.** The check also fires when the user names their own thing
  without "my" (「我做的專案」 → 「我的專案」, "the report I wrote" → "my report"). That is ordinary wording in
  stolen-credit drafts. The cost is one more draw (about 2 s here), no wrong text. Accepted.
- **"All 18 wrong-owner outputs" uses the phrase list of 12-17.** With the wider list there are 21, and the rule sees 19.
- **Known blind spots, same result as 1.9.1:** "My roommate leaves dishes" counts as the user's dishes (0 of 27 stored
  English rewrites flip); 「俺のプリン」 → 「私のプリン」 costs a needless second draw.
- **Not covered by this fix: who owes whom.** See `../2026-12-23-maintenance/README.md`.
