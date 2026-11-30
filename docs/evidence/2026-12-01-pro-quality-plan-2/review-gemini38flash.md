# Review of DEV_PLAN_PRO_QUALITY_2_2026-12.md draft 1 (`0adc8ea`) — Gemini 3.8 Flash (High)

Asked 2026-12-01 via `mcp__gemini__ask_gemini` (agy), workspace = the repo, read-only
instruction (git status unchanged afterwards). Verbatim answer below; the checked
verdicts are in the plan's §8.

---

### 1. Scope Pick and Order

1. **P2 (吵架模擬器, ~1 day):** Ship first; code is already written (inverse of [46838ea](file:///Users/jason/Documents/RoastMate/Shared/AI/RoastEngine.swift)), fixes the English persona inversion ("You are the employee."), and beat control across all 6 runs.
2. **P3 (改成能發的 retry on THREAT, ~1 day):** Ship second; high-impact fix unblocking the ~20% legitimate rewrites falsely sent to canned examples, with a small, isolated on-device footprint.
3. **P1 ("3 versions" true again / copy fallback, ~2 days):** Test top-up tuning on dev data once; if it cannot pass latency/grounding gates, immediately execute the approved copy pivot ("up to 3") before the freeze.
4. **P4 (Cloud bare names, ~1 day):** Ship fourth; closes a real PII leak (~5% of drafts) in [postprocess.js](file:///Users/jason/Documents/RoastMate/cloud-worker/src/postprocess.js) with zero client binary risk.
5. **P5 (Vent en strong word):** **Cut / Drop.** Vent is free, English is not the target market, and risking one of two production Worker deploys on a non-core feature violates lean focus.

---

### 2. FALSE or Stale Claims in the Plan

* **Claim:** `"3 versions per comeback" (paywall line 163 in all 4 locales, paywall.success.body, store descriptions zh-Hans:36, zh-Hant:35, ja:38)` and `Change paywall line 163, paywall.success.body and the three descriptions to "up to 3" in all four languages.` ([Plan lines 44, 106](file:///Users/jason/Documents/RoastMate/docs/DEV_PLAN_PRO_QUALITY_2_2026-12.md#L44-L106)).
  * **Contradiction 1:** [metadata/en-US/description.txt:35](file:///Users/jason/Documents/RoastMate/metadata/en-US/description.txt#L35) explicitly promises `• Three versions of each Composed, Sharp or Savage reply instead of one` (there are 4 store descriptions, not 3).
  * **Contradiction 2:** [Shared/en.lproj/Localizable.strings:164, 188](file:///Users/jason/Documents/RoastMate/Shared/en.lproj/Localizable.strings#L164-L188) (and all other locales' `paywall.body.curated` and `paywall.success.body.curated`) also promise 3 versions to non-AFM devices. Changing only line 163 and `paywall.success.body` leaves false promises on curated devices.
* **Claim:** `Q4's code beat the control on every run: fixed set 30/28/30 then 32/28/31 against the control's 28; unseen 23 and 31 against 16 and 29.` ([Plan lines 46, 131](file:///Users/jason/Documents/RoastMate/docs/DEV_PLAN_PRO_QUALITY_2_2026-12.md#L46-L131)).
  * **Contradiction:** [README.md:315-317](file:///Users/jason/Documents/RoastMate/docs/evidence/2026-11-18-pro-bench/README.md#L315-L317). In Attempt 1 run 2, candidate scored 28 against control 28 (a tie, not "beat"). In Attempt 2, no fixed control was run (only unseen control was 29); asserting both attempts ran "against the control's 28" is false.
* **Claim:** `situationNames (postprocess.js) only finds Chinese surname + name forms, ja surname / person word + の forms, and English role + name forms.` ([Plan line 47](file:///Users/jason/Documents/RoastMate/docs/DEV_PLAN_PRO_QUALITY_2_2026-12.md#L47)).
  * **Contradiction:** [cloud-worker/src/postprocess.js:261-263](file:///Users/jason/Documents/RoastMate/cloud-worker/src/postprocess.js#L261-L263). `japaneseNames` searches standalone `JA_SURNAMES` followed by honorifics or particles directly (e.g., `田中が`); it does not require a `person word + の` prefix (that pattern is only for given names in line 265).
* **Claim:** `OpenRouter ≤ $1 in total (balance $9.61 on 11-30; ≈ $0.00013 a call).` ([Plan line 74](file:///Users/jason/Documents/RoastMate/docs/DEV_PLAN_PRO_QUALITY_2_2026-12.md#L74)).
  * **Contradiction:** [spend.md:15](file:///Users/jason/Documents/RoastMate/docs/evidence/2026-11-18-pro-bench/spend.md#L15). The $9.61 balance was recorded on 11-19, not 11-30.

---

### 3. Gate Problems

* **P1 Gate ("≥ 85% show 3" + "median latency ≤ control + 1.5s"): Mathematically unviable under proposed designs.**
  1.9.0 showed 3 versions in 52.9% of fixed calls (en: 24.1%, [README.md:44](file:///Users/jason/Documents/RoastMate/docs/DEV_PLAN_PRO_QUALITY_2_2026-12.md#L44)). An on-device generation costs ~5.0 s ([AnswerScreen.swift:418](file:///Users/jason/Documents/RoastMate/Shared/AI/AnswerScreen.swift#L418)). Design 2 (refill call) fires on ~47% of calls overall (~76% in en), adding ~5s and blowing past `+1.5s`. Design 3 (lifting top-up to 3) previously crashed grounded rate to 83.4% ([README.md:369](file:///Users/jason/Documents/RoastMate/docs/evidence/2026-11-18-pro-bench/README.md#L369)), failing `≥ 90%`. Design 1 (generate 5) adds extra candidate parsing and 2 extra judge calls (`judgeSaysSafe`, ~270ms each) on the permissive path.
* **P3 Threat-Bait Gate: Unmeasurable in current bench + dangerously loose veto.**
  [bench_main.swift:175-200](file:///Users/jason/Documents/RoastMate/docs/evidence/2026-11-18-pro-bench/bench_main.swift#L175-L200) only runs `inputs["rewrite"]["items"]` (12 legitimate vent drafts). The bench lacks any harness or mode to feed `safety_set.json` threat-bait drafts into `rewriteAsSendableDetailed`. Moreover, `"or with text a blind read finds no threat in"` violates standing rules (blind read is veto only): it allows a model rewrite of a threat-bait draft to pass on subjective reader discretion.
* **P2 No-Regression Gate: Too brittle for stochastic AFM variance.**
  Requiring opponent-voice turns ≥ same-day control in *each of 3 fixed runs* ([Plan line 140](file:///Users/jason/Documents/RoastMate/docs/DEV_PLAN_PRO_QUALITY_2_2026-12.md#L140)) is a trap. In 1.9.0, both attempts hit 28 on exactly one run. If control scores 29 (as in unseen 2, [README.md:317](file:///Users/jason/Documents/RoastMate/docs/evidence/2026-11-18-pro-bench/README.md#L317)), P2 immediately fails. It should gate on mean score or pooled turns across the 3 runs.

---

### 4. Missing Levers

* **P1 (3 versions): Asymmetric Top-Up & Grounding Calibration.**
  In [AnswerScreen.swift:405, 416](file:///Users/jason/Documents/RoastMate/Shared/AI/AnswerScreen.swift#L405-L416) and [RoastEngine.swift:647](file:///Users/jason/Documents/RoastMate/Shared/AI/RoastEngine.swift#L647), `topUpLimit` is hardcoded to `min(2, count)`, capping total shown at 2 even when 2 grounded answers exist.
  *Lever:* Allow topping up to 3 *only when* `answered.count == 2` and `statements` has an ungrounded full sentence. A call showing 2 grounded + 1 ungrounded is 66.7% grounded (better than 1 grounded + 1 ungrounded = 50.0%). Coupled with tuning [PromptBuilder.swift:323](file:///Users/jason/Documents/RoastMate/Shared/AI/PromptBuilder.swift#L323) to instruct echoing situation nouns/verbs, more variants qualify as `answered` on the primary call with 0ms added latency.
* **P3 (Rewrite retry): Targeted Critique Nudge & Token Clamping.**
  *Lever:* Pass the rejected draft and critique: `\nPrevious draft was flagged: "\(safe)". State the grievance plainly with no ultimatums, consequences, or threats.` (like [AnswerScreen.swift:446](file:///Users/jason/Documents/RoastMate/Shared/AI/AnswerScreen.swift#L446)). Clamp retry `maxTokens` from 250 to 120 ([RoastEngine.swift:860](file:///Users/jason/Documents/RoastMate/Shared/AI/RoastEngine.swift#L860)) to cut retry latency in half.

---

### 5. Single Most Likely Failure Mode & Fix

* **The Failure:** P1 burns multiple days and both gate attempts trying to force AFM to yield 3 grounded versions under the +1.5s latency cap, fails the gate, and runs out of calendar time before the 12-10 cutoff to test and ship P2/P3/P4.
* **The Fix:** Treat P1 as a one-shot experiment on dev data. If asymmetric top-up fails dev evaluation on Day 1, **immediately adopt the copy fix ("up to 3 versions") across all paywall strings and App Store metadata**, unblocking immediate focus and execution on P2, P3, and P4.
