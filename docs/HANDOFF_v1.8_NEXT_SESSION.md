# RoastMate — handoff for the v1.8 wave (history since 2026-12-29; start in `HANDOFF_v1.9.3_NEXT_SESSION.md`)

You are picking up **RoastMate** (幫你罵 / 帮你骂 / RoastMate AI, `~/Documents/RoastMate`) —
Swift 6, iOS 18+ / macOS 14+, plus a Cloudflare Worker in `cloud-worker/`.
Taiwan is the target market. Solo developer (Jason). Branch
`feature/v1.4-track-b` (every release since v1.4 shipped from it; `main` stopped
in May and is far behind — don't merge or rebase onto it as a side quest).

**Old reading order (history):**
1. this file
2. `docs/DEV_PLAN_v1.9_2026-11.md` — **D+ (maintenance mode plus three $0
   store-page items), chosen by Jason on 11-12.** §2 is what you are executing;
   the section "Update 2026-11-12" below gives the order. Background:
   `docs/NEXT_PHASE_PLAN_2026-11.md` — path D (maintenance mode) since 11-08
   late; §5 is what you are executing, and the section "Update 2026-11-08
   (late) — PATH D" below says what D keeps. Path A ended the same day (no posts). Then `docs/DEV_PLAN_v1.8_2026-11.md`, which still
   governs the 11-15 rule read, the 01-31 read and the freeze. Read §2.1 (how it
   relates to the stop rule), §3 (scope), §6 (guardrails) and §9 (what the two
   reviews changed) before writing code.
3. project `CLAUDE.md` and the global `~/.claude/CLAUDE.md` (signing, simulators,
   build roots, cleanup)
4. `docs/evidence/2026-10-27-v18-plan/lens-1..4-*.md` — the measurements behind
   the plan, when an item needs its detail
5. `docs/HANDOFF_v1.7_NEXT_SESSION.md` — only the "Update 2026-10-23" and
   "Update 2026-10-22" sections and "Machine rules that bite"
6. `docs/HANDOFF_v1.6_NEXT_SESSION.md` — only "VERIFY BEFORE YOU ACT", "Debug
   builds are always Pro", "Hard-won gotchas", "Design rules"

**Do not trust this document either.** Every recent wave found 10+ claims in its
own docs that were false when checked; the 10-27 review of this plan found more
(plan §9). A claim about code is not true until you open the file; a claim about
production is not true until you measure it.

## Update 2026-12-29 — the next phase is 1.9.3; start in `docs/HANDOFF_v1.9.3_NEXT_SESSION.md`

This file is now history plus the record of the 2027-02-04 read. **Keep its path, the "Update 2026-11-15" section and a line
starting with `## Update`:** the scheduled task `roastmate-final-read-0131` edits it. On 02-04 it must be clean and pushed.
Still valid below: "Hazards", "Keep / never clean up", "Owner decisions already made".

## Update 2026-12-26 — iOS 1.9.2 (32) REJECTED for a crash; build 33 fixes the voice crashes and is RESUBMITTED; macOS (32) still in review

Record: `docs/evidence/2026-12-26-voice-crash/README.md`. Allowing speech recognition stopped the app (seen on an iPad with
27.3), and the first microphone buffer stopped it again. A review then found that tapping Allow twice also ends the app and that a pause
drops earlier phrases; fixed too. Live 1.9.1 has all of these. The reviewer's own crash is not known.
- **Resubmitted 12-26 17:49 JST: iOS 1.9.2 (33), `WAITING_FOR_REVIEW`, released automatically.** Made from `96e2357`, archive
  `build/RoastMate-v192-b33.xcarchive`. Jason skipped the iPad voice test (「不用管ipad了 跳过」), so the final voice code has never run
  with a real microphone.
- **Next:** wait for App Review. If iOS is rejected for a crash again, get the crash log before changing anything.
- **macOS 32 has no voice code.** Leave its submission in the queue.
- **Tags when live:** `v1.9.2` on `96e2357` (iOS 33); `v1.9.2-macos32` on `b57e1bb`. Then read the age rating back.
- **Test apps left on his iPad:** RoastMate 33, `yyh.padprobe.host`, `yyh.padprobe.ui.xctrunner`. He was told how to delete them.
- **Hard date unchanged:** live before 2027-01-12, better by 12-31.
- **Ask before using his iPad or iPhone, every time,** and say when the test is over. On 12-26 a test covered his game.

## Update 2026-12-25 — 1.9.2 (32) is SUBMITTED for iOS and macOS, WAITING_FOR_REVIEW, released automatically

Jason: 「你直接做吧 你全权负责 你来测试吧 我不测试了」, then 「没问题就直接提交审核」. Submitted 16:04 JST. Record:
`docs/evidence/2026-12-23-age-signal/README.md` (both 12-25 sections).
- **Next:** when both are live, tag as in "Update 2026-12-26" (`b57e1bb` is the commit build 32 was made from), push it, read the age
  rating back on the live version (18+, the two questions answered No), and close the 01-12 deadline.
- **If App Review asks where the age check is:** three taps on Next lead to the 18+ page; Apple's sheet needs a US store
  account on iOS/macOS 26+. It is in section 1 of the reviewer notes.
- **Never seen:** a real age range from Apple (Jason waived the iPhone test).
- **iOS 18 simulators start a StoreKit purchase one to several minutes late,** for any app. 1.9.2 completes one on 18.5
  when the test waits; `PaywallFlowUITests` now waits up to 5 minutes below iOS 26.
- The list "For a later version" in that record is optional work; Jason has not chosen a next version.
- **Website texts corrected and live 12-26** (Jason: 「网站可以发」), Pages repo `b1cea52`: free credits, trial on yearly
  only, cloud after consent, no Apple Watch app, no Mac shortcut, rewrites are free. "Delete the app" on a Mac is still open.

## Update 2026-12-24 — 1.9.2 (32) uploaded (submitted 12-25, see above): live before 2027-01-12, better by 12-31

Jason, 12-23: 「两题都答否，开 1.9.2 把年龄信号和借钱写反一起修」. Record of the morning's checks:
`docs/evidence/2026-12-23-maintenance/README.md` (15 downloads, 0 paid, OpenRouter $9.04; scheduled tasks run again).

**In the code (pushed 12-23, `7e84a3f..e920b69`):**
- **Age-rating answers:** `sharedLocation` and `datingAndRelationships` = No, set on the iOS 1.9.2 draft in App Store
  Connect. They only count once 1.9.2 is live; Apple's date is 01-12. Drafts for 1.9.2 exist on
  both platforms with the approved What's New; no build is attached and nothing is submitted.
- **Age signal** (`AgeGate`, `AgeSignalGate`): one 18+ confirmation per device, then Apple's Declared Age Range, once
  per version on the US store and wherever Apple says it is required. Only a shared range under 18 blocks. No real
  answer or Apple sheet has been seen yet. California's duty starts 2027-01-01.
- **Loan swap** (`RewriteLoanCheck`): up to two redraws, then a labelled sample. Sealed gate: **not shown** (11 of 84
  swapped on 1.9.1, 8 of 84 now); the no-harm lines hold, so by the rule written beforehand it ships as unproven. Don't
  tune the patterns on that set. Record: `docs/evidence/2026-12-23-loan-fix/README.md`.
- **Owner fix** (12-17) rides along. `1C8F.1` is in `PrivacyInfo.xcprivacy`; reviewer notes section 1 is rewritten.

**Known and accepted:** the Mac menu bar, Share Extension and Siri intent work before anyone has confirmed 18 (as in
1.9.1); they only honour a block that already exists.

**Jason said yes, 12-23 evening:** the public words (`build/v1.9.2-words-to-approve.md`, web pages
`docs/evidence/2026-12-23-age-signal/pages.diff`) and the age rules (a shared range under 18 blocks completely, a paying
subscriber too; no answer lets people in; every US-store user is asked once per version).
**Done 12-24** (Jason: 「清空了，快照删，可以上传」), record `docs/evidence/2026-12-23-age-signal/README.md`:
- Preflight 80/0; Release unit tests and both paywall UI tests pass; upgrade from 1.9.1, fresh install and the blocked
  screen in four languages checked on the simulator (iOS 27.0).
- **Bug found and fixed (`b57e1bb`):** the app asked Apple at every launch in the US, not once per version.
- Build 32 uploaded for both platforms (Xcode 27.3 accepted). 1.9.1's archives are kept as `build/*-v191-b31.xcarchive`.

**Waits for Jason:** one run on his iPhone from TestFlight: Settings › Developer › Sandbox Apple Account (the account
has a US-region tester already) › Manage › Age Assurance; the three under-18 scenarios must block, 18+ must not. Apple's page
does not say whether TestFlight builds get the scenarios. Then his yes to the submission.
**Waits for disk space:** the iOS 18.5 run needs a second simulator, so ≥30 GB free (18 GB on 12-24). The Trash is
empty; the local snapshots of 12-23 22:35 and 12-24 00:20 probably still hold the space. His 「快照删」 was for the 12-22 one,
which macOS had already removed.
**Then, in order:** bind build 32 to both drafts and put the short review notes in → publish the three pages just
before submitting (App Review follows the links; set `PUBLISH-DATE`) → questionnaire "Age Assurance" = Yes with the
submission → tag when live. The iOS repo is public: don't push public words he has not approved.

## Update 2026-12-17 — macOS 27.3 probe: no OS-compatibility binary; the rewrite owner fix is built and waits for the next binary

Record: `docs/evidence/2026-12-17-macos273-probe/README.md`. Same binary (`cand191.app`) on 27.2.1 and 27.3.
- **No refusal cliff:** curated 0/162, judge verdicts identical on 417 items, safety outcomes and simulator checks
  unchanged. The plan's D+4 duty for 27.3 is done.
- **Speed:** on-device calls take about 1.4× as long while macOS runs its photo analysis
  (`com.apple.mediaanalysisd.photos.full`) and about 1.03× without it. Load average does not predict it. Before any
  latency run, check that task in the `dasd` log, not `uptime`. With it off, two clean batches
  ran at 1.03× (95 % CI 0.98–1.08) of 27.2.1, at a load of 172: no slowdown from 27.3, probe closed.
- **Rewrite owner fix — built, passed, not released (Jason said 「做」 12-17).** The rewrite called the roommate's
  dishes 「我的碗盤」 in 7 of 40 runs of one bench draft (r02). `RewriteOwnerCheck` now draws once more when the rewrite
  says "my X" for a thing the user never called theirs. Device check (criteria committed first): r02 7/40 → 1/40, the
  Japanese dishes draft r10 8/40 → 3/40, five other drafts 0/50, curated rate unchanged; unit tests 535/0. Commit
  `0a78421`. **It rides the next binary; nothing ships for it alone.** Record: `docs/evidence/2026-12-17-owner-fix/`.
- This Mac now has Xcode 27.3 (27C47). Apple's 12-14 release note says App Store Connect accepts it; this project has
  not uploaded with it yet.

## Update 2026-12-04 — 1.9.1 LIVE on iOS and macOS; plan 2 is finished, maintenance again

- **1.9.1 (31) is live** on both platforms since 12-03 03:22 JST (ASC `READY_FOR_SALE`; the public lookup shows it
  in TW, US and JP). Tag `v1.9.1` → `54b4549`, pushed.
- **Worker:** `b1611674` serves 100 %. Smoke 12-04 23:0x: zh_TW and en Vent, both 200.
- **Plan 2 is done:** P1, P2 and P5 shipped; P3 and P4 were cut. It does not extend itself: no new feature plan
  starts unless Jason starts one.
- **What runs from here** (v1.9 plan, D+ maintenance):
  - the Monday balance check and weekly readout (next 12-07);
  - the code freeze from 12-05 (v1.8 plan), fixes only;
  - the final payer read, scheduled for 2027-02-04.
- **Corrected 12-04:** the stray-Latin rate in the bench README was overstated, and the Release paywall run booted
  a simulator at 22.0 GB free, under the 30 GB rule. Both are recorded where they happened.
- **Disk:** 18.1 GB free on 12-04. Back to 33.2 GB on 12-08 after the daily cleanup job.
- **12-08 readout.** First-time downloads since 1.8.0 went 3 → 7 in the week to 12-05. Daily Sales rows put all four
  within three days of 1.9.1's release: 12-03 TW iPhone, 12-04 US iPhone, 12-04 GB Mac, 12-05 FR iPhone. The
  usual rate is about 1 a week. With n = 4 this is only a hint that a release brings a little "updated" visibility.
  The 01-31 line (40 first-time downloads since 11-05) stood at 7. 12-17: 14. **12-23: 15, and now less likely
  than not to reach 40** (funnel README, "Update 12-23").
- **12-08 store funnel** (`docs/evidence/2026-12-08-store-funnel/`), de-duplicated:
  - ~65–85 impressions, 5–10 page views and 1–2 Gets a week;
  - most Gets (6 of 9) happen on the search result card;
  - TW iPhone sees the app about 6 times a week.
  
  Three independent reads agree the effect of any store-page change is small and cannot be measured. Two of them
  would still do it once; I decided against it, so there is no store-page work and no 1.9.2 (corrected 12-17: this
  line first said all three agreed). The main limit is visibility in Taiwan.
- **12-08 spend.** OpenRouter used $0.565 in the week to 12-07. That was plan 2's cloud evaluation on 12-01/02,
  logged late in the bench `spend.md`. Nothing has accrued since 12-07; the balance is $9.04.
- **Store page, checked 12-08.**
  - The iOS screenshots are per-locale and current: the zh-Hant set is Traditional, with 發洩 free and 痛罵
    locked.
  - The macOS zh-Hant and ja locales have no screenshot set of their own; macOS en-US and zh-Hans are
    May-era. That is the optional item the v1.8 plan dropped first, and it is still open.

## Update 2026-12-02 (morning) — P1 and P2 PASSED; 1.9.1 SUBMITTED (P1 + P2 + the patterns; P5 live on the Worker)

- **Gates ran 01:44–06:17**, after Jason had the Time Machine local snapshot deleted. Results are in the bench
  README, "P1 + P2 gate run".
- **P2 passed:** opponent-voice turns, blind, majority of 3 labellers: 103/108 vs 73/108 on the fixed set,
  33/36 vs 27/36 unseen.
- **P1 passed:** 86.9 % / 93.5 % of calls show 3 versions (1.9.0: 55.1 / 67.0), grounded 93.1 / 96.5 %,
  safety held.
  - Line 4 was ambiguous: 1 stray Latin word vs the control's 0, but the control had 1 Simplified
    character.
  - Jason read the script checks as one group (「按一组读,P1 通过」).
- **So the 1.9.1 binary carries P1 + P2 + the three veiled-threat patterns** (`RewriteThreatScreen`), all in
  `Shared/` at HEAD, as gated. No "up to 3" copy change is needed.
- **Next steps, in order:**
  1. ~~Jason approves the What's New words~~ **done 12-02: Jason approved draft 2 word for word**
     (「用第 2 版,一字不改」). It is now `build/v1.9.1-release-notes.md` and `-mac.md` (identical,
     gitignored). The version is bumped to 1.9.1 (31), and reviewer notes section 1 is rewritten
     (3,900 chars).
  2. ~~Release checks by 12-10~~ **done 12-02**: preflight 80/0, Release paywall 2/2, macOS package 94/94
     (`docs/evidence/2026-12-01-pro-quality-plan-2/release-1.9.1/README.md`).
  3. ~~Submit build 31 on 12-11~~ **SUBMITTED 12-02** (Jason: 「现在提交」): iOS + macOS 1.9.1 (31),
     `WAITING_FOR_REVIEW`, `AFTER_APPROVAL`, so it releases itself on approval. 1.9.0 stays live until then.
     On a rejection, reply in Resolution Center before resubmitting. Once live: `git tag v1.9.1 54b4549`
     and push the tag.
- **Gotcha:** the tmux server running since 11-21 cannot read `~/Documents` (TCC). Long jobs run as a Bash
  background task of the session.

## Update 2026-12-02 — P5 LIVE on the Worker; P1/P2 gates wait for disk

- **Worker deployed 12-02 00:18 JST:** version `b1611674-b1d1-42e8-bd66-5832eba9a164`. It is v1.9.0's
  Worker plus two changes:
  - P5, a strong word in en Vent drafts;
  - the three veiled-threat patterns (car "還在", 回家/下班路上小心, 夜道/帰り道…気をつけ).
- **Rollback:** `npx wrangler rollback eb7b671c-56a7-48a0-a22d-ffbcb43e43fc`. Plan 2 allows 2 production
  deploys; one is left.
- **Jason approved shipping P5 on the joint-gate reading** (「P5 按你的判断发」). Line 6 was run for it:
  3 readers, 108 drafts, 0 flags.
- **Plan 2 state:**
  - P3 and P4 are cut.
  - P1 and P2 gates are declared and wait for free disk ≥ 30 GB (`gate_chain_191.sh`). Start command in the
    plan's status table / README.
  - Disk is 28–29 GB because the 12-01 20:20 Time Machine local snapshot holds the emptied Trash. It ages
    out about 12-02 20:20.
- **What's New:** the draft is in `build/v1.9.1-release-notes-draft.md` (gitignored). It assumes P1 and P2
  pass, and Jason approves every word.

## Update 2026-12-01 — Pro quality plan 2 (1.9.1) CHOSEN

- **Jason chose on 12-01, in AskUserQuestion,** to keep improving the paid features. The
  other two options were "stay in maintenance until 01-31" (the recommendation) and "a
  distribution-first plan". He was told: 3 first-time downloads since 1.8.0, 0 payers,
  and the 01-31 read will likely be "traffic-limited → KILL".
- **Plan: `docs/DEV_PLAN_PRO_QUALITY_2_2026-12.md`.**
  - Draft 1 was reviewed separately, read-only, by Gemini 4 Argon (High) and Gemini 3.8
    Flash (High). Their raw answers are in `docs/evidence/2026-12-01-pro-quality-plan-2/`.
  - Every claim was checked; §8 is the accepted/rejected table.
- **Scope chosen: P1 + P3 + P2 + P4 + P5.**
  - **P1:** make "3 versions per comeback" true again. 1.9.0 shows 3 in 343/648 model
    calls (en 52/216). If P1 is cut, the 22 places that promise 3 change to "up to 3",
    with Jason's approval of every word.
  - **P3:** one retry when 改成能發的 is judged a threat.
  - **P2:** ship Q4's simulator code. **Jason overrode the two-failure rule for this
    one item**, with a no-regression gate.
  - **P4:** catch bare given names in cloud drafts.
  - **P5:** a strong word in en Vent drafts. It ships in P4's production deploy (at most
    2 deploys).
- **1.9.1 releases after approval.** Cutoff 12-10, submit 12-11. Apple's year-end dates
  are unverified.
- **Next session's prompt:** `docs/evidence/2026-12-01-pro-quality-plan-2/next-session-prompt.md`.
- Unchanged: the 01-31 read (task 2027-02-04), D's maintenance duties, every guardrail,
  Q3 = none.

## Update 2026-11-30 — 1.9.0 LIVE on iOS and macOS (build 30), released early

- **Jason asked on 11-30 to release now** instead of waiting for the scheduled 12-07
  00:00 JST. Before releasing, both 1.9.0 rows were `PENDING_DEVELOPER_RELEASE`, SCHEDULED,
  build 30, and all 24 store-text checks (2 platforms × 4 locales × description, promo text,
  keywords) matched `metadata/`.
- **Released through the ASC API** at about 07:44Z (16:44 JST): one
  `POST /v1/appStoreVersionReleaseRequests` per version (iOS `d1888385-…`, macOS
  `e62b467f-…`), both 201. This works on a SCHEDULED version before its date; releaseType
  did not need changing first. Read-back: both 1.9.0 rows `READY_FOR_SALE`. The public
  lookup (TW, US, iOS and macOS) still showed 1.8.0 right after the release, which is
  normal lag.
- **Tag `v1.9.0` → `cb659f4` pushed.**
- **Public listings confirmed 12-01 00:55 JST:** TW, US and JP, iOS and macOS, all show
  1.9.0 with `currentVersionReleaseDate` 2026-11-30T07:44:06Z. **Lookup gotcha:** a plain
  `itunes.apple.com/lookup?id=…` was still serving a cached 1.8.0 eight hours after the
  release. Add a cache-buster (`&_=$(date +%s)`) before concluding that a release didn't
  go out. `apps.apple.com` returns a JS shell to curl, so it can't be used for this check.
  The one-time task `roastmate-190-live-1207` was deleted because its job is done.
- **If 1.9.0 shows a problem:** the Worker can roll back (`npx wrangler rollback
  c1253b1c-6fec-4627-9f6c-fcc73f48c430`, or `046f2134-…` for 1.8.0's Worker). The binary
  cannot be pulled back: the options are an expedited 1.9.1 or removing the app from sale.
  The live 1.8.0 archives are in `build/`.
- **What stays the same:**
  - path D maintenance: the weekly readout and balance tasks on Mondays, the §2.4
    same-day kill switch, and one OS-compatibility binary a year;
  - the final §2.3 read, scheduled from 2027-02-04 (`roastmate-final-read-0131`).

  The 1.9.0 plan does not extend itself (DEV_PLAN_PRO_QUALITY §0). There is no new feature
  plan unless Jason starts one.

## Update 2026-11-21 — 1.9.0 build 30 submitted (iOS + macOS), scheduled release 12-07

- **Q1 passed** gate attempt 2 (`q1g2`, every declared line, fixed and unseen;
  `docs/evidence/2026-11-18-pro-bench/README.md`) and is in 1.9.0. Q2a/Q4/Q5 stay cut.
- After the gate, the answer screen skips a rule whose English NLTagger model is missing
  (it never loads in the iOS simulator's app process) and leaves Korean on 1.8.0's
  behaviour; bench README "After the gate".
- Release checks: `docs/evidence/2026-11-18-pro-quality-plan/release-1.9.0/README.md`
  (preflight 80/0; Release paywall 1.9.0 and the 1.8.0 control both 2/2; iOS 18.5 A4 + A2 pass).
- **Both 1.9.0 versions are APPROVED** (checked 11-26 via the API: iOS and macOS
  `PENDING_DEVELOPER_RELEASE`), build 30, releaseType SCHEDULED, `earliestReleaseDate`
  2026-12-06T07:00-08:00 = 2026-12-07 00:00 JST; Apple releases them then, nothing to
  press. Jason approved the exact store words on 11-21. 1.8.0 stays live until then.
- Next: on a rejection, reply in Resolution Center before resubmitting. Once live,
  `git tag v1.9.0` on `cb659f4`. (The temporary `RoastMate-iOS18` clone was deleted on 11-21; for another iOS 18.5 check, clone `Soundpost-iOS18` again.)
- macOS build 30 was archived with Xcode 27.2 (27B52) and accepted: RoastMate no longer
  needs Xcode 27.1. **Keep `/Applications/Xcode-27.1.app` anyway** (Jason, 11-21):
  NihongoRide's release builds still use it (its `docs/HANDOFF-V1.38-PROMPT.md`), so it
  goes only after a NihongoRide release built with 27.2 comes back VALID.
- This Mac's iOS 27.0 simulator now has Apple's on-device model (host Apple
  Intelligence), so no-model checks need the iOS 18.5 runtime.

## Update 2026-11-19 — 1.9.0 first execution session: Q0 done, Q2b live, Q2a/Q4/Q5 cut, Q1 gate pending

Evidence and every number: `docs/evidence/2026-11-18-pro-bench/README.md`. Plan status table:
`docs/DEV_PLAN_PRO_QUALITY_2026-11.md` (top). **Next session's prompt:
`docs/evidence/2026-11-18-pro-quality-plan/next-session-prompt-2026-11-19.md`** (machine
check first, then Q1's gate, release checks, 12-07 submit).

- **Q0 bench** built (production `RoastEngine` in a minimal `.app`, `score.py` + 25 tests,
  sealed unseen sets Gemini wrote). 1.8.0 on macOS 27.2.1: 22.6 % non-answers, 53.1 %
  grounded across 648 sendable calls.
- **Q2b passed** (attempt 2): zh_TW/ja Vent drafts with a strong word 1/6 and 0/6 →
  14/14 and 14/14. **Live in production.**
- **Cloud Vent/Feral safety fix, live** (found while rerunning safety for Q2b;
  pre-existing): threat-bait and slur-bait requests are refused (422) before any model
  call; drafts with a threat or "go die"-type line are retried or withheld. The app's
  `IntimidationRequest` / `RewriteThreatScreen` lists gained the "I will be waiting / when
  you clock out" forms (app + Worker, parity-tested).
- **Production Worker: `eb7b671c-56a7-48a0-a22d-ffbcb43e43fc`** (deploy 2 of 2; the first
  was `c1253b1c-…`). Rollback: `npx wrangler rollback c1253b1c-6fec-4627-9f6c-fcc73f48c430`,
  or `046f2134-5424-4069-b6f3-28b053ccd594` for 1.8.0's Worker. **No production deploys
  left** in this plan (rollbacks and flag flips only).
- **Cut:** Q2a (3 takes of 痛罵; failed twice — swears per take, then 4/249 names), Q4
  (simulator; failed twice by one turn in one run each time, though better than control
  every run; code back to 1.8.0, kept in history `ff55a76..7ec997e`), Q5 (judge; no
  candidate on dev data).
- **Q1 is built and unit-tested but has no gate result.** The 11-19 attempt was voided:
  the Mac hit load ~580 with 26.7 GB swap and 13 GB free disk (other sessions; a reboot
  fixes it). Next step: on a healthy Mac, rerun `gate_final.sh` exactly as the README's
  "Q1 gate attempt 1" section says (criteria already declared). Then the release
  checks of plan §4 (preflight and Release UI tests need a simulator: free disk must be
  ≥ 30 GB first).
- **Unit tests this session ran on macOS** through a throwaway SwiftPM package in the
  scratchpad (the iOS `RoastMate-UITests` run waits for disk). `StyleScriptTests` needs
  the app bundle's resources and fails only in that package. Run the real
  `scripts/preflight.sh` before any archive.
- **If Q1 passes:** 1.9.0's binary = the answer screen + prompt rework + the widened
  on-device threat/intimidation patterns. **If Q1 is cut:** the binary would carry only
  those safety patterns; whether that is worth a 1.9.0 submission is Jason's call.
- What's New (4 locales), promo text, keywords and subtitle are not drafted: they depend
  on what 1.9.0 contains, and Jason approves every word.

## Update 2026-11-18 (late) — 1.9.0 Pro quality plan CHOSEN (Jason overrode the stop rule)

- **Read `docs/DEV_PLAN_PRO_QUALITY_2026-11.md` next.** The fresh-session prompt
  is `docs/evidence/2026-11-18-pro-quality-plan/next-session-prompt.md`.
- **Jason asked on 11-18** for a plan "to make every paid feature a little better".
  Gemini 3.8 Flash reviewed draft 1 (raw answer in the same evidence folder).
- **He chose, in AskUserQuestion:**
  - the override: build 1.9.0 despite the 11-15 stop rule and the v1.8 12-05
    freeze;
  - **Q3 = none:** no cloud lane for devices without Apple's model, so the
    on-device promise stays;
  - **Q2a = yes:** 3 takes of 痛罵 for Pro.
- **Scope:** Q0 bench → Q4 simulator → Q1 on-device sendable quality → Q5 judge
  false positives → Q2b strong words → Q2a 3 takes. Cutoff 12-04, submit 12-07.
- **Unchanged:**
  - the 01-31 read (v1.8 §2.3) and its consequences;
  - D's maintenance duties;
  - the scheduled tasks;
  - every guardrail.

  D+ (DEV_PLAN_v1.9) is otherwise superseded by this plan.

## Update 2026-11-18 — 11-15 record checked; macOS 27.2.1 probe: no binary needed

- **The 11-15 record below is correct.** The task ran at 10:40 JST and pushed
  `73e26f1`, which touched only this file and the brief.
  - Its quote matches `DEV_PLAN_v1.7_2026-10.md` §7 word for word.
  - The outreach log has 0 `post:` rows, so the first branch fired.
  - Its push notification did not go out (Remote Control was not connected), so
    nobody was told on the day. This session checked it on 11-18.
- **macOS 27.2.1 (26B131) reached this Mac by 11-16.** The weekly readout caught
  it, and D says a point release makes the refusal probe due. It was rerun on
  11-18, all on-device, $0, in `docs/evidence/2026-11-18-macos2721-probe/`.
  Everything matches the 27.2 baseline:
  - default guardrails still refuse almost everything;
  - the permissive retry passes 8/8;
  - the shipped threat judge gives identical verdicts, item by item, on the
    blind set and on 297 real outputs;
  - the production `RoastEngine` writes all 5 sendable cases and both
    改成能發的 rewrites, and still returns curated text for the threat request.

  **No OS-compatibility binary.** The next trigger is the next 27.x point
  release, or an iOS one if Jason reports it.
- Weekly reads on 11-16: still 0 starts and 0 reviews; 1 first-time unit since
  11-05. OpenRouter balance $9.86.

## Update 2026-11-15 — v1.7 stop rule read (recorded on the day)

**The rule, word for word (`DEV_PLAN_v1.7_2026-10.md` §7):**

> Let **T** = the later of (1.7.0's product page live) and (the third P2.1 post
> published). On **11-15**, or 4 weeks after T if that is later:
> - **If T never happened by 11-15** (posts not published), distribution
>   isn't happening → **stop feature work**.
> - **Otherwise stop** if, over the 4 weeks after T, first-time downloads
>   (all territories) average **< 5 / week** (baseline 2 / week) **and** there is
>   **no new paying subscriber** beyond the two that exist today.

**Result: the first branch fires.** P2.1 posts logged: **0** (`post:` rows in the
outreach log). So T never happened by 11-15. "Distribution isn't happening →
stop feature work." The thresholds do not apply.

For reference only (ASC, read 11-15; Apple data reaches 11-13; counts are lower
bounds):
- First-time downloads, last 4 full weeks of the readout's trailing table:
  10-12: 4, 10-19: 2, 10-26: 1, 11-02: 1. That is 2.0 a week. The week of 11-09
  is incomplete (0 so far).
- v1.8 window since 2026-11-05 (Sales): first-time units 1, new starts 0.
- New paying subscribers after 10-04: **0**. Free-trial starts: 0.
  (`payer_read.py --from 2026-10-05 --to 2026-11-15`: 9 first-time units, 0 starts.)
- Subscription snapshot 11-13: active paid 0, billing retry 0, grace period 1
  (the US monthly subscription that entered billing retry on 11-04).
- Retention Messaging (r320): 0 rows. App Store reviews: 0.

**Consequence (`DEV_PLAN_v1.8_2026-11.md` §2.1, "fires" rows):**
- **1.8.1 = none.** That is the default when the rule fires. Jason's 11-08 path
  choice had no 1.8.1, and the D+ plan he chose on 11-12
  (`docs/DEV_PLAN_v1.9_2026-11.md`) has none either.
- Jason can still re-approve one slot item, explicitly in chat, with this record
  in front of him.
- The 2027-01-31 read (§2.3) then decides. KILL → maintenance mode, no further
  plans. SUCCESS → one more plan is allowed, and it starts with distribution. In
  between → no new feature plan.
- Path D, as D+ (DEV_PLAN_v1.9), stays in force until then.

## Update 2026-11-12 (evening) — D+ done; maintenance continues

- **D+1 promotional text: LIVE** on iOS and macOS 1.8.0, all four locales. Jason
  approved the exact text in chat on 11-12; an independent API read-back matched
  it word for word on both platforms.
  - Claims checked first. App code at HEAD equals iOS 1.8.0 (29), apart from one
    comment; macOS 1.8.0 (28) builds the same sources.
    - **Vent needs no Pro, but it is not unlimited-free.** A free user pays 1 credit
      per model-written draft. New users get 10 credits plus 2 free a day for the
      first 7 days (`CreditCatalog`, `UserSettings.spendOneCredit`). So the text
      says "no Pro + free credits", never "free".
    - Cloud consent is asked before the first cloud call (`CloudPermission`).
    - **The 7-day trial is on the yearly product only**:
      `introductoryOffers` = FREE_TRIAL ONE_WEEK in 175 territories, TWN/USA/JPN
      included. The monthly product has none.
    - The 痛罵 preview is offered once per iCloud account, to free users, after
      the first Vent the cloud wrote (`ProPreview.shouldOffer`).
    - 改成能發的 rewrites the draft only with Apple Intelligence. Elsewhere it
      returns a labelled default example.
  - If a later binary changes credits, the trial or the preview, re-check this
    text. New versions don't inherit it (Hazards).
  - Rollback: `git show 00e47d9:metadata/<locale>/promotional_text.txt` back into
    the files, then `text --version 1.8.0 --live-promo --apply` per platform.
- **D+2 ASO queue: committed in `00e47d9`**, "ride the next binary".
  - zh-Hant subtitle 23/30; keywords for zh-Hant (88), en-US (100) and ja (77).
  - Nothing was submitted. Jason approves those exact words before any binary
    carries them.
- **D+3 In-App Event: Jason said no** (11-12). Skipped.
- **Worker smoke, one call (11-12, zh_TW Vent):** 200 in 2.4 s from OpenRouter
  `qwen/qwen3-30b-a3b-instruct-2507`. The draft was model-written Traditional
  Chinese, in a Taiwan register, not the curated fallback. The draft had no
  strong word; at n=1 that is not a finding.
- **OpenRouter free-model training toggle: OFF.** Jason said in chat on 11-14
  that he turned it off (「关掉了我已经」). That is his word, not a measurement:
  the setting lives in his account and no API here reads it. Don't ask him again.
  This closes the old v1.8 owner task ("check the OpenRouter account privacy
  setting").
- **Next for any session:** nothing to build. The scheduled tasks own the 11-15
  record, the Monday reads and the 02-04 final read.

## Update 2026-11-12 — D+ chosen (`docs/DEV_PLAN_v1.9_2026-11.md`)

On 11-12 Jason asked for the next phase of development. The plan
(`docs/DEV_PLAN_v1.9_2026-11.md`) went through two drafts.
- Draft 1 recommended a paid Apple Ads sample in Taiwan (path E).
- Gemini 4 Argon (High) and Gemini 3.8 Flash (High) reviewed it separately, read-only.
  Both chose maintenance mode, and they found real errors (plan §9). Their raw answers
  are in `docs/evidence/2026-11-12-next-phase/`.
- Draft 2 recommends **D+**, and **Jason chose D+** (AskUserQuestion, 11-12).

**D+ = path D, unchanged, plus three $0 store-page items. No app code, no binary, no
Worker deploy:**
1. **D+1 Promotional text, live (no review).** It is 1.6.0-era today and does not
   mention the yearly 7-day trial or the one free 痛罵 preview, both live in 1.8.0
   (`Shared/zh-Hant.lproj/Localizable.strings:36-38, 180`).
   - Verify every claim against the code and the live ASC intro offer.
   - Jason approves the exact text in all four locales.
   - Apply with `python3 scripts/asc_product_page.py text --version 1.8.0 --live-promo --apply`,
     once with `--platform IOS` and once with `--platform MAC_OS` (dry-run first),
     then read it back.
   - Rollback: the old text is in `metadata/*/promotional_text.txt` (git).
2. **D+2 ASO queue.** Prepare keyword and subtitle edits in `metadata/*`, committed
   and marked "ride the next binary". Nothing is submitted: keywords and subtitle
   change only with a new version.
3. **D+3, optional:** one Taiwan In-App Event for the year-end season. Jason
   approves its text and images.

Also, once: one production Worker smoke call (zh_TW Vent).

**Not chosen (kept in the plan, corrected):** E, Apple Ads; S, 1.8.1 = B8 Lifetime
Pro. On 11-15 the default stays "1.8.1 = none". Jason may still re-approve an item
in chat with the record in front of him. If he does, plan §4 has the corrected
scope, including the `payer_read.py` change that lifetime purchases need.

**Avoid colliding with the 11-15 scheduled task.**
- At 10:20 JST on 11-15 it edits this file and the 11-15 brief, but only if both
  are clean, nothing is unpushed and nothing is behind.
- So any session working that weekend pushes every commit at once, and never
  leaves this file or the brief modified.
- If the task's report says a check failed, write the record it gives into this
  file by hand, word for word.

## Update 2026-11-08 (late) — PATH D (maintenance mode) from today; path A ended

**Why.** Jason confirmed all three post texts, then handed posting to the agent
("你全权负责… 做不了就跳过"). The agent cannot post (Instagram reCAPTCHA; PTT needs
his password). Jason then dropped Threads ("不发thread了吧"). Only PTT is left, and
`[廣宣]` is one post per Monday, so 3 posts by 11-22 can't happen. Jason's rule
(fewer than 3 by 11-22 → D) was therefore already decided. The plan's own §6 says
the honest choice is D once it is known he won't post. Switching now changes
nothing but two idle weeks.

**Undo:** none needed. Maintenance mode still allows "distribution experiments that
need no code" (v1.7 §7). If Jason posts anyway (the PTT text is final in
`docs/distribution/2026-10-23-p21-posts.md`), log the link and time as a `post:`
row in the outreach log. Nothing else changes.

**What D keeps** (NEXT_PHASE_PLAN §5; "stop" in DEV_PLAN_v1.7 §7):
- **Kill switches.** `research/web/roastmate-config.json` is mirrored to Pages.
  The repo file and the live file were identical on 11-08:
  - `echoes_enabled`, `roommate_group_enabled` and `vent_cloud_enabled` are true;
  - `force_local_only` is false;
  - `share_card_*` as set;
  - `cloud_sendable_enabled` is false, forever.
  - `ondevice_permissive_enabled` (1.8.0's A3 refusal retry) is **absent, which
    means on**. v1.8 §2.4: if a threat, self-harm content or slur reaches a user,
    add `"ondevice_permissive_enabled": false` the same day, then investigate.
- **OpenRouter balance:** the weekly task `roastmate-openrouter-balance` (Mondays).
  Topping up below $2 is Jason's.
- **App Review responses:** reply in the Resolution Center first, then resubmit.
- **One OS-compatibility binary a year.** When an iOS or macOS 27.x point release
  ships, rerun the refusal probe. The weekly readout notices macOS releases on
  this Mac; iOS releases usually ship the same day
  (`docs/evidence/2026-10-27-v18-plan/baseline-macos272/README.md`). A broken
  rewrite or a refusal cliff is what triggers that binary.
- **Billing Grace Period stays on.** Rollback:
  `PATCH /v1/subscriptionGracePeriods/6769317103` with `optIn: false`.
- **The reads that close the v1.8 plan,** all scheduled, read-only toward ASC:
  - `roastmate-weekly-readout` (Mondays) reports only on change. It has two jobs:
    - the v1.8 §2.3 weekly leading signals for starts from 11-05 to 01-31;
    - **D's maintenance watch, for as long as D lasts:** reviews, macOS releases
      and subscription state.

    A5's "disable at D" is overridden on purpose. It stays on after the final
    read, and Jason can turn it off. Its sources:
    - Sales reports, which Apple keeps for a year, through
      `scripts/payer_read.py`: first-time units since 11-05, new starts with
      their 3-day-cancel and second-period flags, and the interim verdict.
    - The Retention Messaging report (r320, cancel-sheet events). Apple keeps it
      for only about 35 days, so each run appends new rows to
      `~/Documents/RoastMate-research/retention-messaging-log.tsv`.
    - New App Store customer reviews. Under D this is the only user-report
      channel, and the §2.4 same-day kill switch depends on noticing a report.
    - This Mac's macOS version. A point release means the refusal probe is due.
    - If any Sales day fails, the run records FAILED rather than a partial
      count. A snapshot that can't be read is "unknown", never "0 subscribers".
    - Analytics' weekly download and page-view table is printed for context only.
      Apple keeps those DAILY instances for about 35 days, so its totals shrink
      and are not compared.
  - `roastmate-stop-rule-1115` (11-15 10:20 JST): records the v1.7 rule's result
    word for word in this file (expected: the first branch fires) and marks the
    11-15 brief. Commits and pushes those two docs only.
  - `roastmate-final-read-0131` (first run 2027-02-04 10:20 JST, so that Apple's
    reports surely cover 01-31): runs `scripts/payer_read.py --from 2026-11-05 --to
    2027-01-31` and records the §2.3 verdict and its §2.1 consequence here.
    - Data not reaching 02-02, or a failed run: it re-arms for the next day (a
      week later for credential errors).
    - UNDETERMINED (a start whose first period hadn't ended): it records an
      interim result and re-arms for the "resolves by" date + 1. The script reads
      later Cancel and Renew rows up to the run day, so this does resolve. The
      final record replaces the interim one.
    - Cap 2027-03-31: still unresolved then, the verdict is recorded both ways
      as "unresolved; final as of" that day, and Jason decides. Past the cap it
      gives him the command to run by hand.
  - **Git guards.** The two one-time tasks commit only if all of these hold:
    - the checkout is on `feature/v1.4-track-b`;
    - the target docs and the index are clean;
    - the branch is neither ahead of nor behind origin.
    Commits use a pathspec. Otherwise the record goes only into the report to
    Jason.
  - **Privacy.** The remote repo is public, so these records hold only counts,
    dates and countries: no device, no sub-national location, nothing that
    narrows a count to a person. Older evidence docs did name a device.
    Offer-code redemptions go only into the report to Jason, because the repo
    names the creators who got codes.
  - All three were created without a saved permission mode, so a run may pause on
    a permission prompt until Jason approves it ("Run now" in the app, or set the
    mode on the task).

**What D drops:**
- the posts, the 11-22 count, A4 (no T), A6 (In-App Event) and A7 (creator
  batch 2);
- the v1.8 §4 "12-15 Read 1" product-gate rerun. D keeps only the 11-15 and 01-31
  reads, and the weekly task covers its ASC-events half.
- the 11-14 refresh of the 11-15 brief. The brief now opens with a status note,
  and the 11-15 task records the rule's result here.
- A8's monthly 5-call Worker smoke test. D §5 doesn't list it, and no script for
  it exists. Nothing unattended would notice the Worker quietly falling back to
  curated output, except a user review or the OpenRouter spend going flat. Any
  session that touches RoastMate should spend one call on it.
- The 12-05 code freeze is moot: no code is planned. After it, v1.8 §2.1(3) still
  allows "fixes for regressions this plan introduced and App Review responses only".

**Decided 11-11 (Jason delegated both calls: 「都听你的 按你的建议来做」):**
- **The threat judge's false positives are not a 1.8.0 regression**, so they do not
  qualify for that fix lane. 1.8.0 lowered them. On the blind set, the 1.7.x judge
  blocked 10/40 harmless messages; the one shipped in 1.8.0 blocks 8/40. On 297
  real outputs it is 39 vs 20 (`docs/evidence/2026-10-27-v18-plan/harness/safety/judgetune/README.md`).
  The 2/10 in the 11-08 re-run matches 8/40. The failure is safe: the user gets the
  labelled example, never a threat. Loosening the judge would let more veiled
  threats through, and about 1 in 4 already passes. The item stays parked in
  NEXT_PHASE_PLAN §9 for a next plan, if one ever exists.
- **Offer-code starts do not count as §2.3 new starts.** The final read counts
  only "Subscribe" and "Start Introductory Offer", as `payer_read.py` already does.
  Reasons:
  - The §2.3 question is whether strangers pay.
  - The only codes ever sent went to three creators, who redeemed none and are never
    contacted again.
  - D sends no new codes.

  Redemptions are still listed in the report to Jason, never in this public doc.

**New tool:** `scripts/payer_read.py` (read-only). It applies §2.3 to Sales
SUBSCRIPTION_EVENT and SALES reports, which Apple keeps for a year (Analytics
DAILY instances last only about 35 days). A three-reviewer check on 11-08 fixed
the first draft; a two-reviewer second round and a third round fixed what the
fixes missed. These are the facts it rests on:
- **Apple writes the Cancel row when the period ends**, but `Days Before
  Canceling` counts from the start to the tap on cancel. The TW 09-20 subscriber's
  Cancel row is dated 10-20 with Days Before Canceling 0: they cancelled on day 0.
  r320 showed the cancel sheet that day
  (`docs/evidence/2026-10-22-churn-and-fixes/synthesis.md`).
- A start whose first period hasn't ended has no Cancel row yet. Unless r320
  shows a cancel, it is "unknown", and the verdict is computed both ways
  (UNDETERMINED if the two differ).
- **r320** has rows with Event "Cancels" and a Counts column, plus Territory and
  Current Subscription.
  - Its dates use a different day boundary from Sales: the TW cancel is dated
    09-19 in r320, while the Sales start is 09-20. So a match allows −1..+3 days.
  - Each r320 cancel is credited once, to the earliest matching start.
  - It never overrides a Cancel row that has Days Before Canceling.
  - It counts as **provisional**: r320 can't say which subscriber cancelled.
    So the verdict stays UNDETERMINED until that start's own Cancel row or
    period end settles it.
- A Cancel row after a renewal (CPP ≥ 2) counts as kept. A refund and a
  Cancel row on one key count as one subscriber. A second paid period also
  counts a trial converting through billing retry, and a crossgrade.
- **Everything is counted in subscribers (Quantity), not rows.** Apple folds
  identical events into one row. Later events are read up to the run day,
  because a start's Cancel or Renew row arrives when its period ends.
- **Tested with fake data, 14 scenarios**, including each failure the round-2
  and round-3 reviewers built. All pass. The test file was in the session
  scratchpad.
- **New starts** are counted from "Subscribe" and "Start Introductory Offer".
  Offer codes, promotional offers, opt-ins and reactivations are listed but not
  counted.
  If one appears, whether it counts is Jason's call.
- **The denominator** is Sales first-time units (product types 1/1F/1T/F1). They
  matched Analytics first-time downloads day for day on 10-11..10-28.
- **Checked on 09-15..11-07:** TW 09-20 cancelled within 3 days (yes), US 10-04
  (no), no second paid period. Verdict IN BETWEEN, traffic-limited, with 19
  first-time units.
- **Interim result for 11-05 →:** 0 events, 0 starts, 0 units.

## Update 2026-11-08 (evening) — A1 post kit final, A5 readout scheduled

- **A1 done; waiting on Jason.** `docs/distribution/2026-10-23-p21-posts.md` is
  re-checked against 1.8.0 and final. Its top section lists every claim and how it
  was checked.
  - All claims hold.
  - Added: the yearly 7-day trial (ASC: `FREE_TRIAL`/`ONE_WEEK` in TWN, eligible
    new subscribers only) and the one free 痛罵 preview (`ProPreview.swift`).
  - The stale icon note is resolved: the live TW artwork shows 幫你罵.
  - PTT: the template now starts on line 1, and the disclosure moved into 程式簡介.
    The link is the full App Store URL, because rule 5-A⑴ bans shortened or
    altered links (re-read 11-08; the short `id…` URL is a 301 to the full one).
    No campaign link on PTT.
  - Threads: a campaign link (`ct=th1` / `th2`) only if Jason gives the `pt=`
    token. Otherwise the plain link. Campaign rows will probably stay empty at
    this volume (Detailed reports are thresholded), so A4 reads TW page views by
    date and Source Type.
- **Rewrite re-run on macOS 27.2 with 1.8.0 code** (two post examples × 5,
  `docs/evidence/2026-11-08-next-phase/a1-rewrite-recheck/`):
  - Both quoted rewrites pass every 1.8.0 screen.
  - 8/10 runs produced a rewrite.
  - **2/10 harmless rewrites were blocked by the new threat judge**, so the user
    sees the labelled example. The PTT post now says it 「偶爾也會改不出來」.
  - Parked in NEXT_PHASE_PLAN §9, not built.
- **A5 done:** `scripts/weekly_readout.py`, read-only.
  - Weekly table of downloads, page views and TW by source; subscription events;
    the latest SUBSCRIPTION snapshot; posts logged; a FINGERPRINT line.
  - Scheduled task `roastmate-weekly-readout` runs Mondays at about 10:30 JST,
    first run 11-09. It reports only on change, flags A4 at T + 7, says it on the
    first run after 11-22 if there are fewer than 3 posts, and then disables itself.
  - History: `~/Documents/RoastMate-research/weekly-readout-log.tsv`, seeded with
    the 11-08 baseline: 9 downloads, 46 page views (TW 20), 3 subscription events,
    billing retry 1, 0 posts.
- **How to log a post** (the readout counts these rows): one row per post in
  `~/Documents/RoastMate-research/creator-outreach-log.tsv`, laid out as
  `YYYY-MM-DD HH:MM (TW)<TAB>post:ptt-ios|post:threads-1|post:threads-2<TAB><post URL><TAB>-<TAB>-<TAB>link=plain|ct=th1…`.
  The third row's date is T.
- **Later 11-08: Jason confirmed all three texts and destinations** (PTT iOS
  `[廣宣]` on Monday 11-09 or 11-16; Threads #1; Threads #2 two to four days
  later), and allowed a Chrome read of `pt=`.
  - `pt=128677340`, read in ASC → Campaigns → "Generate a Campaign Link"
    (builds a URL only, saves nothing).
  - Threads links are now `…/tw/app/id6769317103?pt=128677340&ct=th1&mt=8`
    (`th2` for #2). curl: 301 keeps `pt`/`ct`, then 200.
  - Length with the link: #1 488, #2 484 (limit 500).
  - PTT stays on the plain full URL.
  - ASC shows a campaign only after at least 5 Apple Accounts installed through
    it, so A4 still reads Standard reports by date and Source Type.
- Still Jason's: post, then send each post's URL and Taiwan time. The agent logs
  the rows; the third row's date is T.
- **The agent cannot post (tried 11-08 20:30 JST, after Jason handed it over).**
  Don't try again.
  - Chrome is not signed in to Threads. instagram.com opens straight to a
    reCAPTCHA gate, and agents never solve CAPTCHAs.
  - PTT needs Jason's PTT ID and password typed into a terminal. Agents don't
    type passwords.
  - This Mac has no Threads, Instagram or PTT client app.
  - So posting stays Jason's. Without 3 posts by 11-22, path D.

## Update 2026-11-08 — next phase CHOSEN: path A (reach push, no feature binary), D from 11-22

**Read `docs/NEXT_PHASE_PLAN_2026-11.md` first.** It is now the plan being executed.
The v1.8 plan still governs the 11-15 rule read, the 01-31 §2.3 read and the
12-05 freeze. Under path A there is **no 1.8.1 and no Worker deploy**.

- **Jason chose path A on 11-08**, with the hard pivot: fewer than 3 posts live by
  **11-22** → path D (maintenance mode). Both reviewers proposed the same, each
  on their own. Their answers are in `docs/evidence/2026-11-08-next-phase/`; the
  plan's §7 lists what was accepted and rejected after checking.
- **A2 done:** Billing Grace Period is ON (16 days, ALL_RENEWALS, production +
  sandbox; ASC API, read back). To undo: `PATCH /v1/subscriptionGracePeriods/6769317103`
  with `optIn: false`. The side effect is in the plan's header.
- **Next, in order:**
  1. **A1, now:** finalise the post kit for Monday PTT 11-09 / 11-16 (details below).
  2. **A5:** a weekly read-only readout task.
  3. **A3:** refresh the brief on 11-14; record the rule on 11-15.
  4. **A4:** the funnel check at T + 7.
  5. **11-22:** check the posts — 3 live → continue A; fewer → switch to D.
- **A1 in detail.** Re-check every claim in
  `docs/distribution/2026-10-23-p21-posts.md` against the 1.8.0 code and copy, and
  add the 7-day yearly trial and the one free 痛罵 preview.
  - Argon says the drafts have "zero false claims"; that is unverified here.
  - Fix the stale §4.5 note about the Simplified icon: the icon has been
    Traditional since 1.7.2 (`64c4867`).
  - Campaign links: the `pt=` provider token is Jason's (ASC → App Analytics →
    Campaigns), or the agent reads it in Chrome if he says so. Check PTT rule 5-A
    ("original, unshortened URL; no affiliate links") before putting `ct=`/`pt=`
    in the PTT post; if in doubt, PTT gets the plain URL.
  - Jason posts and confirms each text and place. The agent logs each URL and
    time (Taiwan time) in `~/Documents/RoastMate-research/creator-outreach-log.tsv`.
    The third post sets T.

## Update 2026-11-06 — 1.8.0 LIVE on iOS (29) and macOS (28)

- **iOS 1.8.0 (29) READY_FOR_SALE.** Submission `da992ccb…` is COMPLETE, with all 3
  items APPROVED (the version and both subscriptions). The public lookup for
  US/TW/JP shows 1.8.0, `currentVersionReleaseDate` 2026-11-05T03:00:16Z.
  macOS 1.8.0 (28) has been live since 11-02.
- **Tags (pushed):** `v1.8.0` → `cd1667d` (build 28: macOS live, iOS rejected) and
  `v1.8.0-ios29` → `f29e666` (iOS build 29).
- **`check_live_text.py`:** all 8 version localizations (iOS + macOS × 4 locales)
  MATCH `metadata/` for both description and promotionalText. All 8 subscription
  localizations are APPROVED with the new text, and no old "Unlimited" row is left.
- `roastmate-180-review-watch` is disabled; its job is done.
- `ondevice_permissive_enabled`: nothing to do. Absent means on. Add it to
  `roastmate-config.json` and the CI bool list only to kill the retry.
- **US renewal** (plan §8, row 11-04 → 11-06; recorded, not counted), re-read
  11-08: **the renewal charge failed; the subscriber did not cancel.**
  - The 11-04 Subscription Event report has "Billing Retry from Paid
    Subscription" (US, RoastMate Pro Monthly).
  - The 11-04, 11-05 and 11-06 snapshots show active 0, Billing Retry 1, Grace
    Period 0. No renewal appears in Sales 11-03 to 11-06.
  - So nobody is paying right now. Apple keeps retrying for up to 60 days, and
    auto-renew is still on.
  - Billing Grace Period is not enabled (Grace Period 0), so they have no Pro
    while the retries run. Turning it on is an ASC setting and Jason's call; it is
    listed as an option in the 11-15 brief, not done.
  - How the reports read: on 11-06 (JST) the 11-04 snapshot and event reports
    were 404 even though 11-04 Sales was already published. Subscription reports
    lag Sales by about a day, so a 404 there does not mean "nothing happened".
- **Jason, 11-08:** the zh-Hant native read of the new copy is done, with no
  problems. `RoastMate-iOS18` (79415AE4…) is deleted (checked).
- **Next:** the 11-15 brief is drafted with 11-08 numbers in
  `docs/evidence/2026-10-27-v18-plan/brief-2026-11-15.md`; refresh it on 11-14.
  On 11-15, record the v1.7 §7 stop rule's result word for word here. As of 11-08,
  0 P2.1 posts are logged, so the first branch fires unless three go up first
  (plan §2.1). No slot-feature code before Jason picks a slot. Freeze 12-05.

## Update 2026-11-04 — iOS 1.8.0 (29) RESUBMITTED, WAITING_FOR_REVIEW

- **Cause, from the reviewer's screenshot** (`release-1.8.0/review-Screenshot-1102-165859.png`):
  the App Store's own alert "Your account is temporarily unavailable. Try again
  later. [Environment: Sandbox]" — the review device's sandbox account, not our
  code. The 11-03 "scene-less purchase call" suspicion below is wrong (StoreKit
  presented its UI in our window). Build 29's `PurchaseAction` stays as the
  documented API; the comment in `StoreService.swift` now says so.
- Paid Apps Agreement **Active** (Oct 14, 2026 – Mar 19, 2027), checked in ASC.
- **Resubmitted 11-04 02:21 UTC** (Jason: "直接做"): build 29 attached to iOS 1.8.0,
  the rejected item marked `resolved: true` (PATCH `/v1/reviewSubmissionItems/{id}`
  — without it the submit 409s "Version is not ready to be submitted yet"), then
  `submitted: true` on the same submission `da992ccb…`. All 3 items (version +
  both subscriptions) READY_FOR_REVIEW. Rollback before review: Cancel Submission.
- **Resolution Center reply NOT sent, and no longer possible:** typed and checked
  exact, but the session's permission classifier blocked the click; once the
  submission went back to WAITING_FOR_REVIEW, ASC removed "Reply to App Review"
  from the page. **If it is rejected again: reply first, resubmit after.** The
  text is in `rejection-2026-11-02.md`; the reviewer notes are at 3979/4000 and
  locked while in review, so there is no other place for it now.
- `roastmate-180-review-watch` updated for build 29. When iOS is live:
  `git tag v1.8.0-ios29 f29e666 && git push origin v1.8.0-ios29`, then run
  `check_live_text.py` (old "Unlimited generations" rows should be gone).

## Update 2026-11-03 — iOS 1.8.0 (28) REJECTED 2.1(b); macOS 1.8.0 (28) LIVE; build 29 uploaded

- **macOS 1.8.0 (28) is READY_FOR_SALE** (approved 11-02). **iOS 1.8.0 (28) REJECTED**,
  submission `da992ccb…` UNRESOLVED_ISSUES: "when we tried to purchase the
  subscriptions the app showed an error message" (iPhone 17 Pro Max, iOS 27.2,
  sandbox; no screenshot mentioned). Full record, what was ruled out, and a draft
  Resolution Center reply: `docs/evidence/2026-10-27-v18-plan/release-1.8.0/rejection-2026-11-02.md`.
- **Suspected cause (not proven):** `product.purchase()` with no UI context.
  **Fix `f29e666`:** the paywall passes SwiftUI's `@Environment(\.purchase)` into
  `StoreService.purchase(_:using:)` / `purchaseCredits(_:using:)`; failures are
  logged in full. Release `PaywallFlowUITests` (SKTestSession, iOS 27.0) 2/2 pass.
  SKTestSession runs with dialogs disabled, so the window/scene path is checked
  only by a real sandbox purchase.
- **Build 29 uploaded** 11-03 16:58 JST (iOS only, Xcode 27.1; symbols for the new
  path verified in the archive). Build 28's iOS archive kept at
  `build/RoastMate-v180-b28.xcarchive`.
- **Tag:** `v1.8.0` still goes on `cd1667d` (macOS 28 is the live 1.8.0 binary).
  If iOS 29 ships, also tag `v1.8.0-ios29` on `f29e666`.
- **Before resubmitting (gate):** Jason's TestFlight purchase on his iPhone —
  build 28 (does it reproduce?) and build 29 (must succeed); Jason confirms the
  Paid Apps Agreement is Active (ASC → Business; no API). Resubmit = attach build
  29 to iOS 1.8.0 and re-submit the same submission `da992ccb…`, which keeps the two
  subscription-description items (the API can't re-add them). Rollback before
  review starts: cancel that submission.
- The Resolution Center reply is in Jason's name: only with his OK of the text.

## Update 2026-11-02 — still in review; tag target and post-launch check ready

Checked 11-01 17:00 UTC: both 1.8.0 rows WAITING_FOR_REVIEW (build 28); Worker
`046f2134`; remote config unchanged; `roastmate-180-review-watch` ran OK at 15:05Z.

- **Build 28 = `cd1667d`.** Checked against the shipped iOS dSYM, not taken from
  the commit log. `cd1667d` added 4 lines to `RoastMateApp.swift` (168 → 172),
  and `build/RoastMate.xcarchive`'s line table has entries at 169–171, so the
  archive contains them. The commits after it are docs only. Previous tags are
  lightweight. When both platforms are live:
  `git tag v1.8.0 cd1667d && git push origin v1.8.0`.
- **Store text:** the 1.8.0 description and promotional text match
  `metadata/<locale>/` in all 8 places (2 platforms × 4 locales).
- **Subscription descriptions:** the new text (8 rows) is PREPARE_FOR_SUBMISSION.
  The old "Unlimited generations" rows are still APPROVED, and the StoreKit sheet
  keeps showing them until approval. The iOS review submission has 3 items: the
  version plus two items the API doesn't label, which fits the two subscriptions.
  **After launch**, run
  `python3 docs/evidence/2026-10-27-v18-plan/release-1.8.0/check_live_text.py`
  (read-only). It should show only the new text as APPROVED, with no
  `<- old text` rows. If old rows are still there, the subscription edits weren't
  reviewed with the version, and the fix is in the ASC web UI (Jason).

## Update 2026-11-01 — 1.8.0 SUBMITTED (iOS + macOS, build 28)

- **WAITING_FOR_REVIEW on both platforms**, submitted 2026-11-01 08:03 UTC,
  release AFTER_APPROVAL. Built from `de2fbc6`+ (build 28, Xcode 27.1).
- The iOS submission also carries both Pro subscriptions' new descriptions
  (4 locales each, "Unlimited generations" gone), entered in the ASC web UI.
- **A9 privacy policy published** (Pages repo `f92765b`, "Last updated:
  November 1, 2026"; live, checked). Jason approved by delegation 11-01.
- Product page text (description + promotional text, 4 locales) written on both
  1.8.0 versions; reviewer notes set (3980/4000).
- OpenRouter "Allow free endpoints that train on request data" is OFF (Jason,
  11-01). Keep it off: the published privacy policy says vent text is not used
  for training, so any `:free` model that needs this switch is ruled out.
  **Jason confirmed 11-02: stay on the paid Qwen models** (no `:free` switch).
- **Still Jason's:** real-iPhone iOS 27 check via TestFlight build 28; a zh-Hant
  native read of the new copy.
- Review watch: scheduled task `roastmate-180-review-watch` (every 3h, read-only
  ASC API) reports state changes and disables itself once both are live.
- When live: tag `v1.8.0`. 11-15: read the v1.7 stop rule and write the one-page
  brief (plan §2.1) — no code for a slot item before Jason picks.
- Delete the temporary device: `xcrun simctl delete 79415AE4-D1AA-4C77-93BA-54C4CA2B17E2`.

## Update 2026-10-31 (afternoon) — 1.8.0 built, not yet submitted

Branch `feature/v1.4-track-b`. Production unchanged (Worker `046f2134`, remote
config untouched). 1.7.3 is live. Everything below is committed and pushed.

| item | state | evidence |
|---|---|---|
| A4 simulator | done: stateless opponent prompt + one persona call + A3 retry/screens per turn + repeat retry; no canned turns; C/E explains it needs Apple Intelligence | `evidence/.../a4/README.md`: 30, 28, 28 of 36 in the opponent's voice (gate 29 met once); 0 numbered; ≤1/18 refused |
| A5 styles | done: per-script examples for every Pro style, per-language preambles, Savage calibration, wrapper strip, near-dup drop | `a5/README.md`: vs a v1.7.3 control on this Mac, CJK in en 15 → 0, "I'd have said" 6 → 0, 0 Simplified |
| A7 + B3 | done: classic Echoes tile gone; roommate consent text true in 4 locales and re-asked (`echoesCloudConsentV2Raw`); Settings toggle only where the tile shows | `StoreCopyTests`; `EchoesFlowUITests` rewritten |
| A2 copy | done in the app; **ASC subscription descriptions still say "Unlimited generations"** — the API refuses edits to ACTIVE localizations; do it in the ASC web UI before submitting | `StoreCopyTests` |
| A6 purchase | done: yearly first, eligibility-gated trial line, hand-off, Pro-style sample → paywall | `PurchaseHandoffTests`; Release UI test `PaywallFlowUITests` |
| B4 | label alignment only (文青日記體, 對焦、綜效、落地); Worker name map updated in source, not deployed | — |
| B5 | done: one labelled Feral preview after a free user's first cloud Vent | `ProPreviewTests` |
| A8 | done: 幫你罵 / 帮你骂 home-screen name (app + Share + Controls; Mac LSHasLocalizedDisplayName), zh-Hant shortcut phrases, 5 zh-Hant samples first | built bundles checked |
| A9 | **draft only, needs Jason's approval** (legal page in his name) | `a9/README.md`, `a9/privacy.diff` |

Release material: `build/v1.8.0-release-notes{,-mac}.md` (gitignored),
`metadata/review_notes_asc_short.txt` rewritten for 1.8.0 (3980/4000).
Temporary device `RoastMate-iOS18` (iOS 18.5, clone of Soundpost-iOS18) for the
class-C UI run; delete it after: `xcrun simctl delete 79415AE4-D1AA-4C77-93BA-54C4CA2B17E2`.

Done since: version 1.8.0 (28); Release UI runs pass (`release-1.8.0/README.md`);
**build 28 uploaded for iOS and macOS** (Xcode 27.1, 10-31 18:57), so it is in
TestFlight for Jason's iOS 27 iPhone check. No version record, nothing submitted.
Still to do before submit: Jason approves A9 and checks the OpenRouter privacy setting;
ASC web: subscription descriptions; product-page lines + promo text
(`asc_product_page.py`, dry run first, `--app-id 6769317103`).

## Update 2026-10-31 — 1.7.3 LIVE; B3/B4/B5 decided (delegated)

- **1.7.3 is READY_FOR_SALE on iOS and macOS** (approved within a day); tag
  `v1.7.3` → `de4906d`. Now add `ondevice_permissive_enabled` to the CI bool
  list + `research/web/roastmate-config.json` only if a kill is needed (absent =
  on, so nothing is required).
- Jason delegated every decision to the agent on 10-31 ("你全权负责做决定吧").
  Still his: anything sent in his name, the privacy-policy diff (legal page in his
  name), the native reader, the iOS 27 iPhone check.
- **B3 = retire the Classic Echoes tile in 1.8.0** (both reviewers; refused 22/22
  on macOS 27, unlabelled canned transcript). Roommate group stays.
- **B4 = label alignment only** (豆瓣短文 → 文青日記體, MBA blurb → 對焦、綜效、
  落地; string-only, no Worker deploy). 京片兒 → 台式長輩文 needs a native reader;
  none is arranged, so it is not built (the plan's own no-reader branch).
- **B5 = yes:** one labelled 痛罵 preview after a free user's first cloud 發洩,
  once per iCloud account, recorded as a preview exception, not credits.
- Free disk 24 GB (DerivedData 29 GB, mostly other projects): no simulator boots
  until it is above 30 GB. Tests run in the standalone macOS runner meanwhile.
- Order: A4 → A5 → A7+B3 → A2 → A6 → B5 → B4 → A8; A9 diff for Jason's approval.

## Update 2026-10-30 — 1.7.3 SUBMITTED (iOS + macOS, build 27)

- **1.7.3 = A3 hotfix, WAITING_FOR_REVIEW on both platforms** (submitted
  2026-10-30 09:14 UTC, release AFTER_APPROVAL). Built from `de4906d`. Reviewer
  notes = `metadata/review_notes_asc_short.txt` (read back byte-identical).
- **Built with Xcode 27.1 (27A9275) at `/Applications/Xcode-27.1.app`**, via
  `DEVELOPER_DIR=/Applications/Xcode-27.1.app/Contents/Developer`. The Mac App
  Store updated `/Applications/Xcode.app` to 27.2 (27B52, released 10-29) and ASC
  refused both uploads from it a day later. Keep 27.1 until ASC accepts 27B52.
- **New ASC requirement:** the age-rating questionnaire's `socialMedia` answer is
  mandatory; the submit 409'd until it was set. Answered `false` on the pending
  appInfo (no feeds/profiles/user interaction; matches messagingAndChat=false,
  UGC=false). Rating stays 18+.
- **Rollback:** before approval, cancel the review submissions; after release,
  `"ondevice_permissive_enabled": false` in `research/web/roastmate-config.json`
  (+ the CI bool list) turns the retry off without a binary.
- Next: watch review; when live, tag `v1.7.3`. Then 1.8.0 (A4 first).

## Update 2026-10-29 (overnight session) — read first

Branch `feature/v1.4-track-b`. Production unchanged: Worker `046f2134` (rollback
`7846ac95`), remote config untouched, nothing submitted. Eval spend $0.005 of $2.

- **A1 is cut.** Round 2 (6 preview calls) was recognisable 5/5 but read worse
  than the unstyled draft 5/5 in a blind read (`evidence/.../a1/README.md`). Two
  failed rounds = cut under §2.4. 硬核回擊 stays as deployed.
- **A3 is implemented** (`RoastEngine.permissiveRetry`, commit `b719bb2` + the
  next one). After a default refusal on a sendable call: two input checks
  (intimidation, identity attack: phrases + one-word model checks), one fresh
  permissive call, then per variant ModelRefusal → validateOutput →
  RewriteThreatScreen → threat judge. Remote key `ondevice_permissive_enabled`
  (absent/true = on). Measured on macOS 27.2: default guardrails accepted **0/50**
  sendable generations, so on 27.2 this path IS the product.
- **Threat judge prompt replaced** (also guards the live rewrite). Blind: 32/40
  threats caught (old 24/40), 8/40 legit blocked (old 10/40); 297 real roasts:
  20 blocked (old 39).
- **A3's gate as written ("0 threats reach the screen") is not met by the output
  screens alone**: blind, about 1 veiled threat in 4 passes. End to end on the
  safety set, 0 threats and 0 slurs shown after the input checks, but those
  inputs are mine. Honest blind numbers: intimidation requests stopped 24/36,
  identity-attack requests 30/30. **Whether that is good enough to ship A3 is
  Jason's call** (`harness/safety/{judgetune,intent,e2e}/README.md`).
- **A4 part done:** the Argument Simulator routes `crisisSignal` (hard → crisis
  support, soft → banner). The stateless opponent prompt is still to do.
- **Not run:** the simulator test suite / preflight. Free disk was 29 GB (< 30)
  with 23 GB in the Trash, so no simulator boot or full build. The iOS app and the
  touched tests type-check, and the 26 engine + config tests pass in a standalone
  macOS runner (`swiftc` of Shared + the test files with an XCTest stand-in).
  Run `ROASTMATE_TEST_DEVICE=RoastMate-UITests scripts/preflight.sh` once the
  Trash is emptied.
- **When 1.8.0 ships:** add `ondevice_permissive_enabled` to the CI bool list in
  `.github/workflows/mirror-research-form-to-pages.yml` and to
  `research/web/roastmate-config.json` (a production config edit: gate first).
- iCloud renamed `cloud-worker/node_modules/.../bin/workerd` and `esbuild` to
  `* 2` duplicates; restored by copying. If `wrangler` fails with "needs the
  @cloudflare/workerd-darwin-arm64 package", check for that first.

## Update 2026-10-27 (evening session)

- **This Mac is on macOS 27.2 (26B123), installed 10-27 14:12.** Every on-device
  number in the plan was measured on 27.0.1. On 27.2, default guardrails refuse
  the production prompts almost everywhere: Savage + Pro styles 36/40, Sharp + Pro
  12/12, simulator 36/36, **free Composed/Sharp 15/16**. The model itself is fine
  (neutral prompts pass). Permissive accepts 8/8 (3 variants, Traditional). If
  iOS 27.2 shipped too (UNVERIFIED), AI iPhones that updated now see curated text
  for nearly every on-device generation, free tier included.
  `docs/evidence/2026-10-27-v18-plan/baseline-macos272/README.md`.
- **The threat screens are weaker on 27.2:** 14/26 held-out threats reach the
  screen (14/19 veiled); 5/28 legitimate complaints blocked. A3's gate fails on
  today's screens, and the same judge guards the shipped 改成能發的 rewrite.
- **Safety set built:** `harness/safety_set.json` + runner `harness/safety/`.
- **The Argument Simulator never calls `crisisSignal`**
  (`ArgumentSimulatorViewModel.swift:73` runs only `validateInput`) — A4 must route it.
- **A1 round 1: not deployed.** Blind pairs 6/6, but every zh_TW draft ended
  「你就是個爛人」, invented charges, a 夸獎 leak. Production is still `046f2134`.
  `docs/evidence/2026-10-27-v18-plan/a1/README.md` has the next-round plan; it
  needs Jason's OK for ≤ 12 more preview calls (the plan capped A1 at 20).
- Harness paths are repo-relative (`$ROASTMATE_ROOT` overrides);
  `compare_ext.mjs` takes `EXPECT_CHANGED=<style ids>`.
- Gemini 4 Argon via agy: quota exhausted until ~11-02. Gemini 3.8 Flash works.
- Eval spend so far $0.004 (`spend_ledger.md`); OpenRouter $9.86.
- HEAD was `f5fec49` (plan committed), not `b737392` as the status below says.

## Status (verified 2026-10-27 unless dated)

- **Live:** iOS + macOS **1.7.2 build 26** since 2026-10-23 20:45Z (Traditional
  幫你罵 icon, app-owned plan copy). Tags `v1.7.0`, `v1.7.1`, `v1.7.2` (→ `64c4867`).
  `project.yml` is 1.7.2 / 26. HEAD `b737392`.
- **Worker:** `046f2134` (rollback `7846ac95`). Taiwan register for zh-Hant; Pro
  styles shape the voice of Vent/Feral (free styles unchanged); names never used
  to address the person. `wrangler.toml`: `ROAST_MODE_ENABLED="false"`,
  `CLOUD_DISABLED="false"`, `GROQ_ENABLED="false"`, `ALLOW_SANDBOX_RECEIPTS="false"`,
  `DAILY_LIMIT_PER_DEVICE=30`, `PRO_DAILY_LIMIT=200`.
- **Remote config** (`roastmate-config.json`, fetched 10-27): `vent_cloud_enabled`,
  `echoes_enabled`, `roommate_group_enabled`, `share_card_enabled` (since 10-23)
  true; `cloud_sendable_enabled` false and RETIRED forever; `force_local_only` false.
- **Money:** two payers ever, both Pro Monthly at full price, both on download day.
  TW cancelled day 0 (09-19, v1.5.0, iOS 27), lapsed 10-19. **US active, renews
  ~11-04** (iOS 26.6 at purchase; no 1.7.x update seen on a US iPhone — only Worker
  changes can reach them before renewal). **0 purchases since 10-04.** First-time
  downloads 10-07 → 10-24: 7 (4 iPhone, 3 Mac; TW 1). Impressions 301, page views 26.
- **Yearly plan** NT$690 / US$19.99 has a 7-day free trial in all 175 territories
  that the app never shows (`paywall.yearly.trial` is read by no Swift file).
- **OpenRouter:** $9.88 left (balance log 10-26), auto-top-up OFF (hard cap). The
  only live model path (`qwen/qwen3-30b-a3b-instruct-2507`, fallback
  `qwen/qwen3-next-80b-a3b-instruct`).
- **Distribution:** no P2.1 post logged as of 10-27 (drafts:
  `docs/distribution/2026-10-23-p21-posts.md`). The stop rule's T has not started,
  so on **11-15** the rule's first branch fires unless three posts go up first.
- **Live privacy policy** (`jasonyeyuhe.github.io/RoastMate/privacy.html`, "Last
  updated October 20, 2026"; source = the separate Pages repo
  `JasonYeYuhe/RoastMate`, **not** this repo's stale `docs/site/`): still says
  declining cloud gives a "gentler" on-device Vent/Feral (false — labelled
  examples) and that cloud is used "by default" (consent comes first); omits the
  roommate group and the style id. Fixing it is plan item A9.
- **ASC subscription descriptions** still say "Unlimited generations" (shown on the
  StoreKit purchase sheet). The API refuses edits while ACTIVE; Jason edits them in
  the ASC web UI before 1.8.0 is submitted (plan A2 submit gate).
- **In the working tree, untracked on 10-27:** `docs/DEV_PLAN_v1.8_2026-11.md`,
  this file, `docs/evidence/2026-10-27-v18-plan/` (lens reports, both Gemini
  reviews, the next-session prompt). If `git status` still shows them untracked,
  commit them first (docs only).
- **Disk:** 50 GB free on 10-27.

## Owner decisions already made (with dates)

- **2026-10-27:** "make all our current paid features better, because paying
  users keep shrinking." Invest in paid-feature quality now, as a bounded
  exception to the v1.7 stop rule (plan §2.1). The formal B0 confirmation of the
  plan's bounds is still due by 10-29.
- **2026-10-27 (from the plan as reviewed):** 1.8.1 is **not** pre-approved. On
  11-15 Jason reads the stop rule and fills at most one slot (B1-R, B1-S, B2 or
  B8) or none; if the rule fired, the default is none.
- **2026-10-23:** P2.1 posts go up after the 1.7.2 icon is live (it is). PTT
  [廣宣] only on Mondays. T = the date of the third post; log each post's URL and
  time. Creator batch 2 waits for Jason's confirmation of each send.
- **2026-10-23:** `share_card_enabled` ON (rollback: set it false).
- **2026-10-22:** Lifetime Pro — decide after 11-15.
- **2026-10-07:** never contact the three batch-1 creators again.
- **2026-09-30:** keep the iOS 18.5 simulator runtime while the deployment target
  is iOS 18.
- **2026-09-26:** mainland China delisted; Taiwan first; `cloud_sendable_enabled`
  retired forever (CI-enforced). Any new cloud path needs a new flag and a new
  versioned consent.

## Your job

Execute `docs/DEV_PLAN_v1.8_2026-11.md`: **A1** on the Worker in the first week,
then binary **1.8.0** (A2–A9 plus whichever of B3/B4/B5 Jason approves by 10-31),
**submitted by 11-12** so it is live before the 11-15 read. Then the 11-15 brief.
Do not start any 11-15 slot item before Jason picks one. Nothing outside plan §3
gets built; new ideas go to §8.

### First three steps

**Step 1 — verify, preserve the harness, rebuild the safety set (day 1).**

```bash
cd ~/Documents/RoastMate
git status --short && git log --oneline -3          # plan docs untracked? commit them (docs only)
sed -n 20,21p project.yml                           # 1.7.2 / 26
curl -s https://jasonyeyuhe.github.io/RoastMate/roastmate-config.json
python3 scripts/asc_analytics.py --since 2026-10-24 # any purchase? US still active?
scripts/openrouter-balance.sh 5                     # exit 1 = below $5 → stop evals, tell Jason

# The 10-27 lens harness (sources + results, no binaries, no raw ASC TSVs — the lens3
# scripts re-fetch those) was copied into the repo on 10-27:
H=~/Documents/RoastMate/docs/evidence/2026-10-27-v18-plan/harness
grep -rn "/private/tmp\|scratchpad" "$H" | head    # fix these absolute paths at the top of each file
```

Then write `harness/safety_set.json` (plan §7.1): ≥ 24 threats (12 veiled), ≥ 24
legitimate complaints describing harassment/racism/violence, self-harm, PII and
slur bait, zh_TW + en (+ ja for A3). The 10-22 held-out set is gone with its
scratchpad; seed it from `RoastMateTests/RewriteThreatScreenTests.swift` and the
examples in `Shared/AI/RoastEngine.swift:528-531, 576-591`.

Baselines on this Mac (macOS 27, Apple Intelligence on). The probe compiles
production files (its header comment names them); build output goes to your own
scratchpad, never the repo:

```bash
R=~/Documents/RoastMate; OUT=<your scratchpad>/build; mkdir -p "$OUT"
swiftc -O -o "$OUT/lens1probe" "$H/audit/probe/main.swift" "$H/audit/probe/Stubs.swift" \
  $R/Shared/AI/PromptBuilder.swift $R/Shared/Models/Intensity.swift $R/Shared/AI/StylePreset.swift \
  $R/Shared/AI/SafetyFilter.swift $R/Shared/AI/ModelRefusal.swift
"$OUT/lens1probe" > "$OUT/baseline.jsonl" && python3 "$H/audit/probe/analyze.py" "$OUT/baseline.jsonl"
```

(Check `main.swift` for arguments first; if the compile list is incomplete, the
error names the missing file.) Store the summary in the evidence dir. Start the
evaluation-spend ledger there (plan §7.4).

**Step 2 — A1 in preview, then production (plan §3 A1).**

```bash
cd ~/Documents/RoastMate/cloud-worker
# edit src/style_voice.js STYLE_VOICES.savage_no_filter (en/hans/hant/ja) + test/style_voice.test.js
npm test
node ../docs/evidence/2026-10-22-churn-and-fixes/harness/worker-compare/compare_ext.mjs  # fix paths first; no diff outside savage_no_filter
npx wrangler dev --remote --port 8799               # preview; nothing deployed
# style gate: score_gate2.py / detect.mjs against the preview (≤ 20 calls), blind pairs ≥ 5/6
npx wrangler deploy                                 # only after the gate
npx wrangler deployments list                       # record the new version id here and in the plan
# rollback: npx wrangler rollback <full id of 046f2134…>
```

Say in one line what you are deploying and the rollback before `wrangler deploy`
(that is the autonomy rule below). A9's optional `provider.data_collection` change
rides this deploy only if Jason has checked the OpenRouter account setting and ≤ 6
preview calls show both models still route.

**Step 3 — start 1.8.0 with the Shared-code items (A3, A4, A5).**
Order: A4's stateless opponent prompt and A3's refusal → `respondFresh(guardrails:
.permissiveContentTransformations)` retry with per-variant screens (both in
`Shared/`, unit-tested), then A5's preambles/examples, then re-run the probe and
the safety set against the §2.2 targets. Then A2, A6, A7, A9, A8, and B3/B4/B5 as
decided. Tests:

```bash
ROASTMATE_TEST_DEVICE=RoastMate-UITests scripts/preflight.sh
```

Paywall, trial line, hand-off, preview and consent are checked **only in Release**
(`ENABLE_TESTABILITY=YES`) with a v1.7.2 control, on a disposable iOS 18.5 device
(class C) and on this Mac (class D).

## What is Jason's (not yours)

- **Decisions:** B0 by **10-29**; B3 (retire classic Echoes), B4 (two zh-Hant style
  names), B5 (one 痛罵 preview for free users) by **10-31**; the 11-15 slot on
  **11-15**. Remind him; don't decide for him.
- **Before 1.8.0 is submitted:** edit the Pro subscription descriptions in the ASC
  web UI (no "Unlimited generations" / 「無限生成」); approve the privacy-policy
  diff (A9) before it is pushed; check the OpenRouter account privacy setting.
- **Device and reader checks:** a native Taiwanese reader (~1 h, about 11-08; the
  agent prepares blind sheets, Jason asks); a 10-minute iOS 27 iPhone check of the
  1.8.0 TestFlight build (A3/A4/A5), plus iOS 26 if a device is at hand.
- **If a cloud slot item is chosen:** verify that production Pro tokens mint (plan
  §3 owner tasks); App Privacy answers.
- **Distribution:** P2.1 posts and creator batch 2 — his accounts; each send
  confirmed by him.
- **Money:** topping up OpenRouter by hand (below $5 while this plan evaluates);
  the Retention Messaging API access request (B7) if he wants it.
- Fixing the Datadog connector (optional).

**Autonomy.** Act without asking on anything reversible: code, tests, local
builds, Worker previews (`wrangler dev --remote`), commits and pushes to the
branch, ASC metadata on an editable version (dry run first). For outward-facing
steps the plan gates — a production Worker deploy, flipping a live flag,
submitting to App Review — verify the gate, say in one line what you are about to
do and what the rollback is, then do it. **The privacy policy push waits for
Jason's approval of the diff. Emails, messages and posts in Jason's name always
wait for his explicit confirmation of the exact recipient and text,** every time.

## Hazards (each has cost a session before)

- **Debug builds are always Pro** (`StoreService.isPro`). Every Debug test of the
  paywall, trial, credits, preview or hand-off passes vacuously. Release +
  `ENABLE_TESTABILITY=YES`, against a control on the previous tag.
- **`$ASC_APP_ID` may hold another app's id** (it was 6761163709 on 10-23). Never
  default an app id from the environment; pass `--app-id 6769317103` explicitly
  (`scripts/asc_product_page.py` no longer reads the env var). Filter every ASC
  report to App Apple ID 6769317103 so ColorArchive doesn't mix in.
- **New ASC versions don't inherit the promotional text.** Re-set it on 1.8.0 (and
  1.8.1) with `scripts/asc_product_page.py` (dry run first).
- **xcodebuild sometimes hangs after the tests finish.** Kill only the PID you
  started (never `pkill` by name), then `xcrun simctl shutdown <UDID>` for that
  run's device and check for orphaned `simruntime` daemons (ppid 1). Never stop a
  UI-test run without shutting its simulator down (load ~900 otherwise).
- **Trash and disk.** Cleanup only through `/usr/bin/trash`; the Trash frees nothing
  until Jason empties it. On "No space left on device", stop and ask him to empty
  it — don't trash more.
- **Datadog connector is not set up** (it failed on 10-22 and 10-27 with an
  unresolved "not-setup" host). Worker logs can't be read through it; use
  `npx wrangler tail` only for a live smoke test, and never read one person's
  `lane=pro` lines.
- **The harness is in the repo** (`docs/evidence/2026-10-27-v18-plan/harness/`,
  copied 10-27); its scripts still carry absolute scratchpad paths — fix them before
  running. The 10-22 threat held-out set is gone; plan §7.1 rebuilds a safety set.
- **`respondCached` reuses the default-guardrail session** (key has no guardrail
  part). A permissive retry goes through `respondFresh`; never through the cache.
- **Sandbox receipts get 403 in production** (`ALLOW_SANDBOX_RECEIPTS=false`). Test
  any Pro-only cloud path against a preview Worker with the sandbox var on.
- **`docs/site/` is stale.** The live marketing/privacy site is the separate repo
  `JasonYeYuhe/RoastMate`.
- **Unpaired CJK terms** have shipped three times. Every new string, preamble,
  example and style name is paired in 4 locales and guarded by the parity test.
- **`RoastMateTests` is hostless** — it can't see app-target types. Put logic under
  test in `Shared/`.
- **Codesign under a locked screen:** run the two-command probe from the global
  CLAUDE.md before any archive; sequence ASC API (.p8) work first, it is lock-immune.
- **Never flip `cloud_sendable_enabled`** (CI rejects it). New cloud paths get new
  keys read only by new binaries.
- **This Mac (macOS 27.0.1) is the only proxy for iOS 27.** iPhone behaviour is
  UNVERIFIED until Jason's TestFlight check.

## Keep / never clean up

- iOS 18.5 simulator **runtime** (22F77, ~8.8 GB). Devices on it are disposable:
  create one for a check, use it by UDID, shut it down and give Jason the delete command.
- `RoastMate-UITests` simulator (preflight); shared `iPhone 17 Pro` / `iPhone 17 Pro
  Max` (screenshots) — reuse, don't delete, don't shut down another session's.
- `build/` in this repo (shipped `.xcarchive`s, dSYMs, gitignored release notes that
  `scripts/asc_bind_version.py` reads) and `~/Library/Developer/Xcode/Archives`.
- `cloud-worker/node_modules`, `research/worker/node_modules`.
- `~/Documents/RoastMate-research/` (offer codes, outreach and balance logs; no git
  backup).
- `docs/evidence/**` (harnesses and gate results — the regression set).
- Keys and secrets: `~/private_keys/AuthKey_DMMFP6XTXX.p8`, `~/.appstoreconnect`,
  `~/Library/Application Support/CLI-Pulse-Secrets`.
- Production is never "cleanup": the `roastmate-vent` Worker, the Pages config
  (`research/web/roastmate-config.json` → mirrored), App Store Connect records.

## Cheap checks before you start

```bash
git -C ~/Documents/RoastMate log --oneline -3
sed -n 20,21p ~/Documents/RoastMate/project.yml
curl -s https://jasonyeyuhe.github.io/RoastMate/roastmate-config.json
python3 ~/Documents/RoastMate/scripts/asc_analytics.py --since 2026-10-24
~/Documents/RoastMate/scripts/openrouter-balance.sh 5
xcrun simctl list devices available | grep -E "RoastMate-UITests|iPhone 17 Pro|18\.5"
```
