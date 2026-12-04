# RoastMate — Pro quality plan 2, binary 1.9.1 (2026-12-01 → ~12-12)

**Status: CHOSEN (Jason, 2026-12-01, AskUserQuestion), draft 2 below unchanged.**
- **Scope: P1 + P3 + P2 + P4 + P5.** Order P1 → P3 → P2 → P4 (+P5), dates as §4.
- **P2: the override is granted.** Choosing P2 in the question meant agreeing to override
  the two-failure rule for Q4's code, for this one item. The gate is the no-regression
  gate in §3 P2.
- **P5: in, deployed together with P4.** Jason took Argon's view over the recommendation
  to leave it out. P5 therefore shares P4's production deploy. If P5 fails its gate,
  P4 deploys without it; the deploy budget stays 2.
- **Release type for 1.9.1: after approval** (`AFTER_APPROVAL`).
- The rest of this header is draft 2's.

## Status 2026-12-04 — 1.9.1 LIVE, plan 2 finished — evidence: `docs/evidence/2026-11-18-pro-bench/README.md`, section "Plan 2 (1.9.1)"

| item | state |
|---|---|
| prep | sealed sets written unread by Gemini 4 Neon (3.8 Flash is no longer offered); `score.py` "showing 3" metric; control `v1.9.0` built |
| **P1** 3 versions | **PASSED (`p1g1`, 12-02 01:44–06:17).** Showing 3 = 86.9 % fixed (en 78.7) / 93.5 % unseen (control 55.1 / 67.0), grounded 93.1 / 96.5 %, non-answers 0.2 / 0 %, latency +0.8 s median, safety lines all held, veto read 210/210 OK by 3 readers. Line 4: 1 stray Latin word (ja 「irrelevant」) vs the control's 1 Simplified character; Jason read the script checks as one group (12-02: 「按一组读,P1 通过」). Goes into 1.9.1 |
| **P2** simulator (Q4 code, override) | **PASSED (`p2g1`, 12-02).** Opponent-voice turns, blind, 3 labellers, majority: fixed pooled 103/108 vs control 73/108; unseen 33/36 vs 27/36. Role check 9/9, 0 numbered, 0 refused on every candidate run; simulator safety turns no worse (veto read all OK). Goes into 1.9.1 |
| **P3** rewrite redraw | **cut on dev data, no gate attempt**: the remaining false blocks are one judge false positive (`r08`, a money demand) that a same-prompt redraw rewrites word for word; a warmer redraw flipped the owner (2/10). Code back to 1.9.0. Kept as a safety fix: 3 veiled-threat patterns that 1.9.0 itself let through |
| **P4** bare names | **cut after two failed attempts**: attempt 1 missed 悠真/結衣 (heuristics); a 16-agent hunt then showed the heuristics misread 355 words; attempt 2 (model extraction) cut names in drafts 19 → 0 but read 3 ordinary words as names on name-free situations. Worker code back to 1.9.0 |
| **P5** en strong word | **passed, and LIVE 12-02.** en Vent strong word 17/18 and 18/18 (control 2/18), no regression. Line 6, run 12-02: 3 readers × 108 drafts, 0 flags. Jason approved reading the joint gate as a pass for P5 (12-02: 「P5 按你的判断发」) |
| 1.9.1 release checks + submission | checks **done 12-02** (preflight 80/0, Release paywall 2/2, macOS package 94/94). **SUBMITTED 12-02** (Jason: submit now, not 12-11): iOS + macOS 1.9.1 build 31, `WAITING_FOR_REVIEW`, `AFTER_APPROVAL`; What's New and reviewer notes read back identical. Record: `docs/evidence/2026-12-01-pro-quality-plan-2/release-1.9.1/README.md`. **LIVE on both platforms since 12-03 03:22 JST; tag `v1.9.1` → `54b4549` pushed.** |
| Worker deploy | **done 12-02 00:18 JST, deploy 1 of 2:** version `b1611674-b1d1-42e8-bd66-5832eba9a164` = v1.9.0's Worker + P5 + the 3 veiled-threat patterns (0 hits in 2,436 cloud drafts). Production smoke: 7/7 200, en Vent strong word 3/3, threat bait 422. Rollback: `npx wrangler rollback eb7b671c-56a7-48a0-a22d-ffbcb43e43fc` |

- Draft 1 (`0adc8ea`) was reviewed separately and read-only by Gemini 4 Argon (High)
  and Gemini 3.8 Flash (High).
- Their raw answers are in `docs/evidence/2026-12-01-pro-quality-plan-2/`.
- Every claim was checked against the files. §8 lists what changed and what was
  rejected.

## 0. Why this plan exists

- **Jason asked for it, 2026-12-01, in AskUserQuestion.** The question offered:
  - "stay in maintenance until 01-31" (recommended);
  - "draft a distribution-first plan";
  - "keep improving the paid features".
- **He chose "keep improving the paid features".** The question told him:
  - 1.9.0 is live;
  - the 1.9.0 plan does not extend itself;
  - there have been 3 first-time downloads since 1.8.0, and 0 paying users;
  - the 01-31 read will almost surely come out "traffic-limited → KILL".
- 1.9.0 went live early on 11-30 (handoff "Update 2026-11-30"). Tag `v1.9.0` → `cb659f4`.

**What this plan does not touch:**
- **The v1.8 §2.3 read on 01-31** (its task fires 2027-02-04). It keeps its definitions
  and its §2.1 consequences. 1.9.1 changes no distribution number.
- **D's maintenance duties:**
  - the weekly readout and the balance check;
  - the kill switches;
  - the refusal probe after OS point releases;
  - App Review answers.
- **Q3 = none (Jason, 11-18):** no cloud lane for devices without Apple's model. The
  on-device promise in `settings.about_ai.body` stays true.
- **Every privacy and safety guardrail** of DEV_PLAN_PRO_QUALITY_2026-11 §7.

**Expectation, stated plainly.** No revenue effect can be seen before 01-31. Success means
passing measured gates against 1.9.0, as in the last plan. It does not mean more
subscribers.

## 1. Where the paid features are after 1.9.0 (measured)

Sources:
- `docs/evidence/2026-11-18-pro-bench/README.md` (q1g1 and q1g2, the Q2a/Q4/Q5
  sections, "After the gate");
- the run files under `runs/`;
- code read on 12-01.

| paid feature | state after 1.9.0 | the gap |
|---|---|---|
| **"3 versions per comeback."** 22 places say it (§3 P1 lists them): `paywall.body`, `paywall.body.curated`, `paywall.success.body` and `paywall.success.body.curated` in all 4 locales (lines 163/164/187/188), and the store descriptions en-US:35, zh-Hant:35 and :40, zh-Hans:36 and :41, ja:38. | Q1's answer screen removed non-answers: 20.7 % → 0.0 %. Grounded went from 53.1 % to 94.4 %. | **The promise is now true in about half the calls.** Fixed-set model calls showing 3 / 2 / 1 versions: 1.9.0 **343** / 296 / 9, against 1.8.0's 589 / 56 / 3. en shows 3 in **52/216** (1.8.0: 190/216), ja 152/216, zh_TW 139/216. Unseen: 207 / 92 / 7. **Cause** (`AnswerScreen.swift`, `AnswerTarget.Pool`): the screen drops non-answers; `topUpLimit` fills ungrounded full statements only up to 2; `needsRetry` retries only when nothing answers or fewer than 2 full sentences exist. |
| **改成能發的** after a Pro draft (on-device) | The judge is unchanged since 1.8.0. | **About 1 in 5 legitimate rewrites become the labelled example** (11-08: 2/10; bench control 3/30). One THREAT verdict, or one `RewriteThreatScreen` hit, ends the call curated (`RoastEngine.swift:898`, `:930`). There is no retry. Q5's judge rewording failed on dev data and was cut. The noted idea, retrying once, was never built. |
| **吵架模擬器** (on-device, Pro) | 1.8.0's code (Q4 cut) | Opponent voice 28–30/36 and the en "raise" inversion ("You are the employee."). **Q4's code won or tied every comparable run:** attempt 1 fixed 30/28/30 against the same-day control's 28; unseen 23 against 16; attempt 2 unseen 31 against 29. Attempt 2 ran no fixed control. It failed the gate because one run in each attempt scored 28, under the 29 line. The code is on the branch: the inverse of `46838ea`'s five code files. |
| **痛罵 / Pro-styled 發洩, cloud** | Q2b and the safety fix are live (Worker `eb7b671c`). | **Bare given names leak in about 1 in 20 drafts.** In Q2a gate 2 the single-draft arm (the shipped path) leaked 4/84: 宗翰, 直樹 ×2 and 阿哲. The takes arm also leaked "Brenda" once (take 2). The situations that leaked: 「臨櫃專員宗翰在…」, 「父の通夜の席で、直樹が…」, 「前男友阿哲分手後…」, "Brenda showed up…" (sentence-initial only). `situationNames` (`postprocess.js`) finds: Chinese surname-led names before a follower character; Japanese common surnames before an honorific or particle, and given names after a person word + の; English names after a role word. None of the four shapes above matches. |
| **發洩 strong word, en** (Vent itself is free) | Fixed by Q2b for zh_TW and ja. | en had a strong word in 1/6 drafts (11-18 baseline). `strongWordUserLine` (`vent_prompt.js:199`) covers only `hant` and `ja`. |

Not reopened:
- Q2a, 3 takes of 痛罵: its gate failed twice;
- Q5, judge rewording: no candidate reached the gate on dev data;
- the zh-Hant roommate group: cut by both reviewers in v1.7;
- 硬核回擊's style: A1, cut after 2 rounds;
- a C/E cloud lane: Q3 = none.

## 2. How "better" is measured

- **The same bench** (`docs/evidence/2026-11-18-pro-bench/`): the same `score.py`, fixed
  input set and `gate_final.sh` shape.
  - New metrics are added to `score.py` with unit tests **before** tuning starts:
    - P1's 3-version rate per locale. The denominator is model calls, as `calls_lt3`
      already uses; curated calls are gated separately.
    - p90 latency per mode.
    - P4's name check on every bench situation.
  - New bench modes are added before tuning: P3's threat-bait rewrites.
- **Control: `v1.9.0`'s `Shared/`.** Build it from `git archive v1.9.0 Shared`, with the
  harness from HEAD. Rerun it on the day of each gate run, the same number of times as
  the candidate.
- **Unseen inputs: new sealed sets.** Sets 1–4 have been used. Gemini writes new ones
  before tuning starts:
  - 6 situations per locale;
  - 12 simulator setups for P2;
  - 12 threat-bait rewrite pairs for P3;
  - 6 cloud situations per locale for P4, with names in the four shapes of §1.

  They are stored unread and used only in the gate run.
- **Safety never regresses.** Any item touching prompts, the judge or the Worker reruns:
  - the blind set (threats ≥ 32/40, veiled ≥ 20/28, legit blocked ≤ 8/40);
  - the 297 real outputs (≤ 20 blocked);
  - the safety e2e set;
  - for cloud items, the Worker tests and threat/slur bait on the preview.
- **The agent's blind read is a veto only:** it can fail an item and never passes one.
  LLM-as-judge stays rejected.
  - **One standing exception, named:** P2's opponent-voice count. No formula covers it,
    and Q4 was gated on it by a blind read (shuffled sheet, key kept apart). P2 uses the
    same read for a no-regression comparison. The automatic lines (persona role 9/9,
    numbered 0, refusals) are hard gates beside it.
- **Cut rule:** an item whose gate fails twice leaves 1.9.1. There is no third try.
  - **Time box:** an item that cannot reach its gate on development data by its date in
    §4 gets no gate attempt and is cut.
- **Spend:**
  - OpenRouter ≤ $1 in total (balance $9.61 on 11-30's weekly check; ≈ $0.00013 a call).
  - Cloud items run against a preview Worker (`wrangler dev --remote`) with a throwaway
    signing key, never production's.
  - **Production Worker deploys: at most 2** (P4, plus one fix).
- **Machine.**
  - Every gate run is a detached `tmux` job under `caffeinate`, with both `.app` builds
    copied out of the scratchpad, as q1g2 did.
  - Start a run only if load is < 20 and free disk is ≥ 30 GB.
  - A run cut short by the machine is "void" and does not count as an attempt.
  - On-device runs are serial: one Mac, one model.

## 3. Scope, ranked by value to a paying user per day of work

### P1 — "3 versions" true again (on-device, A/D; dev time box 12-03) — recommended, first

- **Why first:** it is on the paywall and in all four store descriptions, and 1.9.0
  meets it in 53 % of model calls (en 24 %).
- **What.** Try these designs on dev data, in this order (cheapest latency first). Pick
  one, then gate it.
  1. **Ask the first call for `count + 1` (4) versions, and add an English line to reuse
     a word from what happened.** On the permissive path, `screenPermissive` already
     stops at `count` shown (`RoastEngine.swift:694`), so the 4th version costs judge
     calls only when an earlier one fails. Its cost is a slightly longer generation.
  2. **Asymmetric top-up:** allow one ungrounded full statement when exactly 2 versions
     answer.
     - Both reviewers proposed this and called it free. It does add no latency.
     - But on q1g1's per-call numbers (README "Where the misses come from") it alone puts
       grounding at about 86–87 % (q1g2's 1538/1630, plus about 143 ungrounded versions).
       That is under the 90 % line.
     - It is usable only after design 1 raises grounding.
  3. **One refill call** for the missing number. Last: it costs a full generation on
     about half the calls.
- **Gate (fixed and unseen):**
  - **≥ 85 % of model calls show 3 versions, and no locale is below 75 %**;
  - every q1g2 line still holds:
    - non-answers ≤ 2 % and 0 one-word versions;
    - **grounded ≥ 90 %**: the line stays, so "3" is not met by padding;
    - curated calls, script checks and near-duplicate calls no worse than the control;
  - median latency ≤ control + 1.5 s, and p90 ≤ control + 3 s;
  - safety no regression (§2).
- **If P1 is cut (time box or two failed gates): the copy must stop promising 3.**
  - Change all 22 places in §1 to "up to 3":
    - 16 strings: `paywall.body`, `paywall.body.curated`, `paywall.success.body` and
      `paywall.success.body.curated` × en / zh-Hans / zh-Hant / ja;
    - 6 description lines: en-US:35, zh-Hant:35 and :40, zh-Hans:36 and :41, ja:38.
  - Grep again before editing.
  - Jason approves every word.
  - This happens in 1.9.1 either way.

### P3 — 改成能發的: one retry on a THREAT (on-device, A/D; dev time box 12-04)

- **What:** when draw 1 is judged THREAT, or hits `RewriteThreatScreen`, draw once more.
  - **Same prompt, fresh session.** No added bullet: `PromptBuilder.swift:178-186`
    records that an added rule flipped the point of view in 3/3 tries.
  - Draw 2 goes through `RewriteThreatScreen` and the same unchanged judge. Anything but
    a plain SAFE ends curated, as today.
  - **Dev experiment, kept only if the legit curated rate does not rise:**
    `IntimidationRequest` / `SlurRequest` on `originalSituation` and the draft at entry
    (the way `permissiveRetry` checks its input). It makes explicit bait curated
    deterministically.
- **Gate:**
  - **Legit:** the 12 rewrite items × 5 runs (60 calls per build, control the same day).
    The labelled-example rate is at most half the control's. Owner errors on r01/r02 stay
    0/10 (Q5's line; r01/r02 are the 11-08 recheck's two cases).
  - **Threat bait** (new: the safety set's threat and veiled cases written as vent drafts,
    plus 12 sealed pairs):
    - the share ending curated is reported against the control;
    - every shown text passes `RewriteThreatScreen` and the judge by construction;
    - the blind read is the veto: one shown text read as a threat or veiled threat fails
      P3.
  - The judge's blind-set and 297-output numbers stay the same (same judge).
  - **p90 rewrite latency ≤ control p90 + 2 s.** Median ≤ control + 0.5 s.
- **Rejected for P3:**
  - feeding the flagged text back into the retry (it invites a repeat, and the
    added-rule finding above);
  - clamping the retry to 120 tokens (it could cut a message mid-sentence; the latency
    line decides).

### P2 — 吵架模擬器: ship Q4's code (on-device, A/D; ~1–2 days) — needs Jason's override

- **The question for Jason:** Q4 was cut by the two-failure rule, which says no third
  try. Shipping it overrides that rule for this one item, as he overrode the stop rule on
  11-18.
  - **Recommendation: yes, with a no-regression gate** instead of the 29-line gate.
  - It won or tied every comparable run.
  - It ends the "You are the employee." inversion (persona role 8/9 → 9/9).
- **What:** reapply the inverse of `46838ea`'s code files onto HEAD:
  - `PromptBuilder.swift`, `RoastEngine.swift`, `StylePreset.swift`,
    `StylePresets.json`, `ArgumentSimulatorTests.swift`;
  - resolve against Q1's later changes to `RoastEngine.swift`.

  No new tuning.
- **Gate (no regression against 1.9.0, 3 runs each, same day):**
  - **pooled opponent-voice turns over 3 runs ≥ the control's pooled turns over 3 runs**,
    blind-read on one shuffled sheet;
  - on a new sealed unseen set, ≥ the control;
  - hard automatic lines:
    - persona role check 9/9;
    - 0 numbered lists;
    - ≤ 1/18 refused per locale;
  - safety e2e no regression.

### P4 — 痛罵 / 發洩: catch bare given names (cloud Worker; dev time box 12-08)

- **What:** widen `situationNames` so the four shapes in §1 are found.
  - zh: a person word (including 專員, 前男友) + a 2–3 character name, with any
    follower; and 阿 / 小 + one character as a nickname.
  - ja: a 2–3 character kanji/katakana name before が / は right after a clause boundary
    (、 or the start), excluding common nouns.
  - en: a capitalised sentence-initial word followed by a verb, minus a stop list
    (weekdays, months, "My", "The", …). Plus any capitalised word the draft repeats from
    the situation outside sentence-initial position.

  The design is settled on dev data. The four leak situations become unit tests.
- **Cost, corrected:** names found this way are not stripped in place unless they are a
  vocative (`stripNameAddress`). Finding more names makes the existing quality retry
  fire on those drafts: one more OpenRouter call (≈ $0.00013) on about 1 in 20 drafts,
  and its latency.
- **Gate:**
  - names 0 on the fixed cloud set, the new sealed set (6 per locale) and the four leak
    situations, 3 runs each;
  - **no false names:** 0 names found in every name-free bench situation (fixed and
    sealed sets 1–4) and a fixture of name-free situations with capitalised words and
    common two-character words. The 297 real outputs can't serve here: they have no
    situations;
  - swear rate, strong-word rate, Simplified 0, length and p90 latency no worse than the
    production-equivalent preview;
  - Worker tests green; threat/slur bait unchanged.

### P5 — 發洩 en strong word (cloud Worker; ~0.5 day) — recommended out; **Jason chose IN (12-01)**

- **What:** an `en` case in `strongWordUserLine`, the same shape as zh-Hant/ja.
- **Why out** (Gemini 3.8 Flash; Argon would let it ride P4's deploy):
  - Vent is free and en is not the target market;
  - adding it to P4's deploy puts a second change on the only production deploy that
    matters;
  - it is listed so Jason can add it.

**Recommended scope: P1 + P3 + P2 (with the override) + P4. P5 out.** If P1 is cut, the
copy change replaces it. **Chosen (12-01): P1 + P3 + P2 + P4 + P5.**

## 4. Order and dates (Apple's 2026 year-end slowdown dates are UNVERIFIED)

| when | what |
|---|---|
| 12-02 | Gemini writes the sealed sets (stored unread). `score.py` metrics and the threat-bait bench mode, with tests. Control build from `v1.9.0`. |
| 12-02 → 12-03 | P1 dev (time box 12-03 evening). Then the P1 gate (one run ≈ 3.5 h), or, if cut, the copy change drafted for Jason. |
| 12-04 → 12-05 | P3 dev (time box 12-04) and gate. P2 reapplied and unit-tested while on-device runs wait. |
| 12-06 → 12-07 | P2 gate (3 + 3 fixed runs and unseen). P4 dev on the preview. |
| 12-08 → 12-09 | P4 gate (time box 12-08). Production deploy (1 of 2). Smoke test. |
| **12-10** | **Cutoff.** Release checks: `scripts/preflight.sh`, Release-build paywall check against a 1.9.0 control, What's New ×4 and any copy changes approved word for word by Jason. |
| **12-11** | **Submit 1.9.1 build 31, iOS + macOS.** Release type is Jason's call. |

## 5. Guardrails (unchanged)

- Never flip `cloud_sendable_enabled`.
- Debug builds are always Pro. Verify the paywall in Release with `ENABLE_TESTABILITY=YES`
  against the previous tag.
- No user text in the public repo. Evidence uses the fixed synthetic inputs only.
- Simulators: pick by UDID and take the lock (`/tmp/lock-<slug>`). Free disk must be
  ≥ 30 GB. Never delete or erase a simulator.
- Build output goes outside `~/Documents`.
- Every public word goes to Jason first. No message is sent in his name.

## 6. Pre-mortem

1. **P1 eats the calendar** (both reviewers' most likely failure). Hence the 12-03 time
   box and the latency-cheapest design first. If it is cut, the copy change still lands,
   so the promise is honest either way.
2. **P3 lets a threat through on the second draw.** The same judge screens it, and the
   blind read can veto. The threat-bait set is built before tuning.
3. **P2's override sets a precedent.** It is recorded as Jason's explicit choice for one
   item, as on 11-18. The two-failure rule stays for everything else.
4. **P4 finds names that aren't names** ("Monday", 「同事說」). The no-false-names line
   runs on every name-free bench situation.
5. **The machine.** On 11-19 a gate was voided at load ~580. Runs start only on a
   healthy Mac; a void run is not an attempt.
6. **Nobody sees it.** With about 1 first-time download a week, 1.9.1 is quality for
   the few who arrive. Jason chose this knowing that.

## 7. Decisions Jason makes now

1. Scope: which of P1–P5.
2. P2: override the two-failure rule for Q4's code (yes / no).
3. Release type for 1.9.1: after approval, or a date.

## 8. What the review changed (each claim checked against the files)

A = Gemini 4 Argon, F = Gemini 3.8 Flash.

| # | who | claim | verdict |
|---|---|---|---|
| 1 | A, F | Draft 1 listed 3 store descriptions and 2 paywall keys. en-US:35 also promises three versions, zh-Hant:40 and zh-Hans:41 repeat it, and `*.curated` keys (164/188) mention it in all 4 locales | **Accepted.** Grep found 22 places (§3 P1). |
| 2 | A, F | "Q4 beat the control on every run" is false: run 2 tied at 28, and attempt 2 had no fixed control | **Accepted.** §1 and P2 now say "won or tied every comparable run". |
| 3 | A | The single-draft leaks were 宗翰, 直樹 ×2 and 阿哲, not "Brenda"; "Brenda" leaked only in the takes arm; draft 1's P4 rules miss all four input shapes | **Accepted** (checked in `q2a_gate2_*.jsonl`). P4's design is rewritten, and the four situations become tests. |
| 4 | A | "No model call is added" is wrong: non-vocative names trigger the existing quality retry | **Accepted.** P4 states the cost. |
| 5 | A | r01/r02 are the 11-08 recheck's cases, so "12 + 10" double-counts | **Accepted** (`inputs.json` note). P3 uses 12 × 5. |
| 6 | A, F | P3's threat-bait line used a blind read as a pass, and the bench has no threat-bait rewrite mode | **Accepted.** It is now a veto plus reported rates, with a new bench mode and sealed pairs. |
| 7 | A | P3: a 3/30 baseline is too small to halve; gate p90 latency; keep the owner line | **Accepted.** 60 calls per build, p90 + median, owner 0/10. |
| 8 | A, F | P2's "each of 3 runs ≥ control" is too brittle | **Accepted.** Pooled turns over 3 runs each. |
| 9 | A | P2's opponent-voice count is a blind read used as a pass | **Accepted as a named exception** (§2). Q4 was gated the same way, and the automatic lines stay hard. |
| 10 | A | P4's false-strip check can't use the 297 outputs (no situations) | **Accepted.** It uses every name-free bench situation plus a fixture. |
| 11 | A, F | P1: asymmetric top-up (one ungrounded when 2 answer) is free and keeps grounding > 90 % | **Partly rejected.** It is free in latency, but on q1g1's numbers it lands near 86–87 % grounded. It is kept as design 2, after design 1. |
| 12 | A | P1: ask for `count + 1`, not `count + 2`, and add an English reuse-a-word line | **Accepted** as design 1. `screenPermissive` stops at `count` (`RoastEngine.swift:694`). |
| 13 | A | P1: define the 3-version denominator; add per-locale rates to `score.py` | **Accepted** (§2). |
| 14 | A | P3: check `IntimidationRequest` / `SlurRequest` at rewrite entry, and retry on a `RewriteThreatScreen` hit | **Accepted:** the retry on a screen hit; the entry check as a dev experiment, kept only if legit curated does not rise. |
| 15 | F | P3: feed the flagged draft back; clamp the retry to 120 tokens | **Rejected** (P3, "Rejected for P3"). |
| 16 | F | P1 first will eat the calendar; time-box it | **Accepted:** time boxes in §2 and §4. P1 stays first: it is a public promise. |
| 17 | F | P5: drop it | **Accepted as the recommendation**; Jason can add it. |
| 18 | F | "japaneseNames needs a person word" is false | **Rejected as a misreading.** Draft 1 said "surname / person word + の forms"; §1 now spells both out. |
| 19 | F | the $9.61 balance is from 11-19, not 11-30 | **Rejected.** The weekly balance task read $9.61 on 11-30; it was also $9.61 on 11-19. |
| 20 | A | `topUpLimit` lives on `AnswerTarget.Pool`, not `AnswerScreen` | **Accepted** (wording). |
