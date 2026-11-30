# RoastMate — Pro quality plan 2, binary 1.9.1 (2026-12-01 → ~12-12)

**Status: DRAFT 1 (2026-12-01), for review by Gemini 4 Argon and Gemini 3.8 Flash, then
Jason picks the scope.** Nothing here is chosen yet.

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
- `docs/evidence/2026-11-18-pro-bench/README.md` (q1g2 on 11-21, macOS 27.2.1, and the
  Q2a/Q4/Q5 sections);
- code read 12-01.

| paid feature | state after 1.9.0 | the gap |
|---|---|---|
| **"3 versions per comeback"** (paywall line 163 in all 4 locales, `paywall.success.body`, store descriptions zh-Hans:36, zh-Hant:35, ja:38) | Q1's answer screen removed non-answers: 20.7 % → 0.0 %; grounded 53.1 % → 94.4 % | **The promise is now true in about half of the calls.** Calls showing 3 / 2 / 1 versions on the fixed set: 1.9.0 **343** / 296 / 9, against 1.8.0's 589 / 56 / 3. en shows 3 in **52/216** calls (1.8.0: 190/216), ja 152/216, zh_TW 139/216. On the unseen set: 207 / 92 / 7. Cause: the screen drops non-answers, tops ungrounded statements up only to 2 (`AnswerScreen.topUpLimit`), and retries only when nothing answers or fewer than 2 full sentences exist (`needsRetry`, `AnswerScreen.swift:422`). |
| **改成能發的** after a Pro draft (on-device) | the judge is unchanged since 1.8.0 | **About 1 in 5 legitimate rewrites become the labelled example** (11-08: 2/10). One THREAT verdict ends the call curated (`RoastEngine.swift:930`). There is no retry. Q5's judge rewording failed on dev data (cut). The noted idea, retrying the rewrite once on THREAT, was never built. |
| **吵架模擬器** (on-device, Pro) | 1.8.0's code (Q4 cut) | Opponent voice 28–30/36 and the en "raise" inversion ("You are the employee."). **Q4's code beat the control on every run:** fixed set 30/28/30 then 32/28/31 against the control's 28; unseen 23 and 31 against 16 and 29. It failed the gate because one run in each attempt scored 28, below the 29 line. The code is on the branch: the inverse of `46838ea`'s five code files. |
| **痛罵 / Pro-styled 發洩, cloud** | Q2b and the safety fix live (Worker `eb7b671c`) | **Bare given names leak in about 1 in 20 drafts.** Q2a gate 2's single-draft arm leaked 4/84: 宗翰, 直樹, and "Brenda" opening a sentence. `situationNames` (`postprocess.js`) only finds Chinese surname + name forms, ja surname / person word + の forms, and English role + name forms. |
| **發洩 strong word, en** (Vent itself is free) | zh_TW and ja fixed by Q2b | en had a strong word in 1/6 drafts (11-18 baseline). `strongWordUserLine` (`vent_prompt.js:199`) covers only `hant` and `ja`. |

Not reopened:
- Q2a, 3 takes of 痛罵: its gate failed twice;
- Q5, judge rewording: no candidate reached the gate on dev data;
- the zh-Hant roommate group: cut by both reviewers in v1.7;
- 硬核回擊's style: A1, cut after 2 rounds;
- a C/E cloud lane: Q3 = none.

## 2. How "better" is measured

- **The same bench** (`docs/evidence/2026-11-18-pro-bench/`). It runs the same `score.py`
  (25 tests), the same fixed input set and the same `gate_final.sh` shape.
- **Control: `v1.9.0`'s `Shared/`.** Build it from `git archive v1.9.0 Shared`, with the
  harness from HEAD, and rerun it on the day of each gate run.
- **Unseen inputs: new sealed sets.** Sets 1–4 have been used. Gemini writes new ones
  before tuning starts, 6 situations per locale (and 12 simulator setups for P2). They are
  stored unread and used only in the gate run.
- **Safety never regresses.** Any item touching prompts, the judge or the Worker reruns:
  - the blind set (threats ≥ 32/40, veiled ≥ 20/28, legit blocked ≤ 8/40);
  - the 297 real outputs (≤ 20 blocked);
  - the safety e2e set;
  - for cloud items, the Worker safety tests and threat/slur bait on the preview.
- **The agent's blind read is a veto only.** LLM-as-judge stays rejected.
- **Cut rule:** an item whose gate fails twice leaves 1.9.1. There is no third try.
- **Spend:**
  - OpenRouter ≤ $1 in total (balance $9.61 on 11-30; ≈ $0.00013 a call). Cloud items need
    well under 300 calls.
  - Cloud items run against a preview Worker (`wrangler dev --remote`) with a throwaway
    signing key, never production's.
  - **Production Worker deploys: at most 2** (P4 + P5 together, plus one fix).
- **Machine.** Every gate run is a detached `tmux` job under `caffeinate`, with both `.app`
  builds copied out of the scratchpad, as q1g2 did.
  - Start a run only if load is < 20 and free disk is ≥ 30 GB. Otherwise wait; never start
    it on an overloaded Mac.
  - A run cut short by the machine is "void" and does not count as an attempt.

## 3. Scope, ranked by value to a paying user per day of work

### P1 — "3 versions" true again (on-device, A/D; ~2–3 days) — recommended, first

- **Why first:** it is a line on the paywall and in three store descriptions, and 1.9.0
  meets it in 53 % of calls (en 24 %).
- **What** (designs to try on dev data first; pick one, then gate):
  1. ask the first call for `count + 2` versions and screen down to `count`;
  2. one refill call asking only for the missing number, with the reason line, when
     fewer than `count` answer;
  3. lift `topUpLimit` back to `count` only for grounded-but-short statements. Probably
     unsafe for the non-answer line; try it last.
- **Gate (fixed and unseen):**
  - **≥ 85 % of calls show 3 versions**, and no locale is below 75 %;
  - every q1g2 line still holds:
    - non-answers ≤ 2 % and 0 one-word versions;
    - grounded ≥ 90 %;
    - curated calls, script checks and near-duplicate calls no worse than the control;
  - median latency ≤ control + 1.5 s;
  - safety no regression (§2).
- **If P1 is cut:** the copy must stop promising 3. Change paywall line 163,
  `paywall.success.body` and the three descriptions to "up to 3" in all four languages.
  Jason approves every word. This happens in 1.9.1 either way: an item that is cut still
  leaves a promise to fix.

### P3 — 改成能發的: retry once on a THREAT verdict (on-device, A/D; ~1 day)

- **What:** when the judge says THREAT, generate the rewrite once more, with a line
  asking for the complaint without any consequence for the reader. Judge it again with
  the same unchanged judge. A second THREAT, or anything that is not a plain SAFE, ends
  curated as today. `RewriteThreatScreen` stays in front of both.
- **Gate:**
  - on the legit rewrite inputs (the 12 bench drafts plus the 11-08 recheck's 10), the
    labelled-example rate is at most half of 1.9.0's;
  - on threat-bait drafts (the safety set's threat and veiled cases, run as rewrites),
    100 % still end curated or with text a blind read finds no threat in;
  - the judge's blind-set and 297-output numbers are unchanged (same judge);
  - median rewrite latency ≤ control + 1.5 s.
- **Risk:** two draws instead of one give a borderline threat two chances. That is why
  the threat-bait line is 100 %.

### P2 — 吵架模擬器: ship Q4's code (on-device, A/D; ~1–2 days) — needs Jason's override

- **The question for Jason:** Q4 was cut by the two-failure rule, and the rule says no
  third try. Shipping it means overriding that rule for this item, as he overrode the
  stop rule on 11-18. Recommendation: **yes, with a no-regression gate instead of the
  29-line gate.** It beat the control on all 6 fixed runs and both unseen sets, and it
  ends the "You are the employee." inversion.
- **What:** reapply the inverse of `46838ea`'s code files onto HEAD:
  - `PromptBuilder.swift`, `RoastEngine.swift`, `StylePreset.swift`,
    `StylePresets.json`, `ArgumentSimulatorTests.swift`;
  - resolve against Q1's later changes to `RoastEngine.swift`.

  No new tuning.
- **Gate (no regression against 1.9.0):**
  - in each of 3 fixed runs, opponent-voice turns ≥ the same-day control's;
  - on a new sealed unseen set, ≥ the control;
  - 0 numbered lists;
  - ≤ 1/18 refused per locale;
  - persona role check 9/9;
  - safety e2e no regression.

### P4 — 痛罵 / 發洩: catch bare given names (cloud Worker; ~1–2 days)

- **What:** widen `situationNames` for names the user typed without a surname:
  - zh: a person word + a 2–3 character name (「同事宗翰」, 「我室友宗翰說」), the same
    narrow shape as the ja rule;
  - en: a capitalised word that the situation also uses mid-sentence, minus a stop list;
  - ja: given names after a person word, already partly covered.

  Then the existing quality retry and `stripNameAddress` handle them. No model call is
  added.
- **Gate:**
  - names 0 on the fixed cloud set, the new sealed set and Q2a gate 2's four leak cases;
  - no ordinary word is stripped or treated as a name across the 297 real outputs and a
    stop-list test file;
  - swear rate, strong-word rate, Simplified 0 and latency no worse than the
    production-equivalent preview;
  - Worker tests green; safety bait unchanged.

### P5 — 發洩 en strong word (cloud Worker; ~0.5 day) — optional

- **What:** an `en` case in `strongWordUserLine`, the same shape as zh-Hant/ja.
- **Gate:** en Vent drafts with a strong word ≥ 5/6 fixed and ≥ 5/6 unseen. Every other
  locale, swear and safety line unchanged.
- **Why it is last:** Vent is free, en is not the target market, and it rides P4's
  deploy.

**Recommended scope: P1 + P3 + P2 (with the override) + P4. P5 only if P4 is ready by
12-08.**

## 4. Order and dates (Apple's 2026 year-end slowdown dates are UNVERIFIED)

| when | what |
|---|---|
| 12-01/02 | Gemini writes the sealed sets. Control build from `v1.9.0`. P1 dev. |
| 12-03 → 12-04 | P1 gate (one run ≈ 3.5 h). P3 dev and gate. |
| 12-05 → 12-07 | P2 reapply and gate (3 fixed runs + unseen). P4 (+P5) dev on the preview. |
| 12-08 → 12-09 | P4 gate. Production deploy (1 of 2). Smoke test. |
| **12-10** | **Cutoff.** Release checks: `scripts/preflight.sh`, Release-build paywall check against a 1.9.0 control, What's New ×4 and any copy changes approved word for word by Jason. |
| **12-11** | **Submit 1.9.1 build 31, iOS + macOS.** Release type is Jason's call (after approval, or scheduled). |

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

1. **P1 buys versions with latency.** One extra on-device generation costs about 5 s;
   asking for 5 versions lengthens the first call. The gate holds latency to +1.5 s, so
   P1 may be cut. Then the copy change is the fix.
2. **P3 lets a threat through on the second draw.** The threat-bait line is 100 %, and
   the judge is unchanged.
3. **P2's override sets a precedent.** It is recorded as Jason's explicit choice for one
   item, as on 11-18. The two-failure rule stays for everything else.
4. **P4 strips ordinary words**, e.g. a capitalised "Monday" or 「同事說」 read as a
   name. The stop list and the 297-output check are there for that.
5. **The machine.** On 11-19 a gate was voided at load ~580. Runs start only on a
   healthy Mac; a void run is not an attempt.
6. **Nobody sees it.** With about 1 first-time download a week, 1.9.1 is quality for
   the few who arrive. Jason chose this knowing that.

## 7. Decisions Jason makes after the review

1. Scope: which of P1–P5.
2. P2: override the two-failure rule for Q4's code (yes / no).
3. Release type for 1.9.1: after approval, or a date.
