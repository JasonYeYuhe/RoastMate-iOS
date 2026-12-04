# 1.9.1 release checks (from 2026-12-02)

Build 31, `MARKETING_VERSION` 1.9.1 (commit `478d4a4`).

**What is in the binary.** P1 (3 versions), P2 (Q4's simulator code) and the three veiled-threat patterns in
`RewriteThreatScreen`, all as gated (`p1g1`, `p2g1`; bench README "P1 + P2 gate run"). P3 and P4 were cut.

**The server half is live.** P5 (en Vent strong word) and the same patterns run in Worker `b1611674` (12-02).

**What changed since `v1.9.0`.** Outside docs, the Worker and research, only these:
- `Shared/AI/{AnswerScreen,PromptBuilder,RewriteThreatScreen,RoastEngine,StylePreset}.swift`;
- one line of `StylePresets.json`;
- their tests;
- the version and the reviewer notes.

No paywall, StoreKit, consent or other UI code changed.

| check | result |
|---|---|
| macOS package of `Shared/` + `AnswerScreenTests`, `ArgumentSimulatorTests`, `RewriteThreatScreenTests`, `FMBackendErrorMappingTests`, `CloudVentEngineTests` (English tagger models present) | **94 / 94 pass, 0 skipped** (12-02 10:39; throwaway package in `~/Library/Caches/RoastMate-build/macpkg-191`) |
| preflight (Debug, `RoastMate-UITests`, iOS 27.0), 12-02 11:10, at 30.2 GB free | **80 pass, 0 fail.** Unit 527, 0 failures, 7 skipped: the same 7 as 1.9.0 (English-tagger cases that run on macOS above, and `RoommateEvalTests`, which needs a real device). UI 11, 0 failures, 5 skipped, as 1.9.0: `PaywallFlowUITests` ×2 and A2 (Release only), A4 (this simulator has the on-device model), `ScreenshotTests`. Log: `~/Library/Caches/RoastMate-build/preflight-1.9.1.log` |
| `PaywallFlowUITests`, **Release** (`ENABLE_TESTABILITY=YES`), iOS 27.0, SKTestSession | **1.9.1: 2/2 pass** (58.8 s, 38.2 s). Control: 1.9.0 on the same device with the same flags, 11-21: 2/2 (35.9 s, 28.3 s). |

**What's New.** Jason approved draft 2 word for word on 12-02: `build/v1.9.1-release-notes{,-mac}.md`, identical
for iOS and macOS. Draft 1's overclaims were fixed: no en threat bullet, no ja 車, and the threat bullet names
「改成能發的」, because the patterns are zh/ja only and cover the rewrite and the permissive path.

**Reviewer notes.** Section 1 was rewritten for 1.9.1: `metadata/review_notes_asc_short.txt`, 3,900/4,000
characters.

**Why the paywall control is 1.9.0's 11-21 run, not a new build.**
- The plan says "against a 1.9.0 control". No paywall, StoreKit, consent or UI code changed since `v1.9.0` (see
  above), so a 1.9.0 control would test the same paywall code.
- A second checkout's Release build costs about 3 GB, and free disk was at the 30 GB line.
- Had 1.9.1 failed, a fresh 1.9.0 control would have been built to tell an environment fault from a code
  fault.
- The slower times: the Mac's load rose to about 65 during this run, from macOS's own `deleted` (purgeable-space
  cleanup at low disk) and other apps. Nothing from this session was left running: the simulator is shut down,
  and no orphaned simulator daemons remain.

**Not checked here** (as in 1.9.0):
- **iOS 18.5 (class C).** Free disk was under 30 GB after preflight (22–24 GB), so no temporary iOS 18.5
  device was cloned. 1.9.1's changes are in the on-device AI path, which does not run on a device without
  Apple's model. That path's behaviour on iOS 18.5 (labelled curated examples) is unchanged since 1.9.0,
  where A2 and A4 passed on iOS 18.5.
- **A real iPhone on iOS 27**: an owner task, via TestFlight.
- **The macOS Release paywall.**

**Disk for 12-11.** Free space is 23.8 GB after these runs. Archiving does not boot a simulator, so the 30 GB
rule does not apply to it, but two Release archives need a few GB.

## Upload and submission (12-02)

Jason chose on 12-02 to submit now instead of on the plan's 12-11 date (「现在提交」). Nothing in plan 2 was left
to change before then: P3 and P4 were cut.

**Signing checks before archiving.** The console was unlocked, the login keychain is `no-timeout`, and a test
`codesign` with Apple Distribution succeeded.

**Archives.** The live 1.9.0 archives were kept as `build/RoastMate-v190-b30.xcarchive` and
`build/RoastMateMac-v190-b30.xcarchive`, because the script deletes `build/<scheme>.xcarchive` before
archiving.

**Upload.** `scripts/build-upload-asc.sh`, Xcode 27.2, from `54b4549`:
- iOS 1.9.1 (31) uploaded 11:31 JST and was `VALID` 8 minutes later;
- macOS 1.9.1 (31) uploaded 11:33 and was `VALID` about a minute later;
- the two "command failed with exit code 0 but produced no further output" lines in the macOS log are also in
  1.9.0's.

**Version records.** `asc_bind_version.py` (app id 6769317103, passed explicitly) created both versions with
`AFTER_APPROVAL`, attached build 31 and wrote the four approved What's New texts.

**Read-back before submitting** (scratchpad `asc_readback.py`):
- build 31 and `AFTER_APPROVAL` on both platforms;
- What's New: all 4 locales match `build/v1.9.1-release-notes{,-mac}.md`;
- reviewer notes match `metadata/review_notes_asc_short.txt` (3,899 characters). They were set by a scratchpad
  script that patches the review detail ASC copied from 1.9.0, keeping its contact fields;
- description, keywords, promo text and URLs are unchanged from 1.9.0 in all 4 locales. ASC had also copied
  1.9.0's What's New into the new versions, until the bind overwrote it.

**Submitted** with `asc_submit_review.py`:
- macOS at 02:35:37Z;
- iOS at 02:40:58Z.

**Read-back after submitting:** both 1.9.1 versions are `WAITING_FOR_REVIEW`, `AFTER_APPROVAL`, build 31. Both
1.9.0 versions are still `READY_FOR_SALE`.

**Next:**
- On a rejection, reply in Resolution Center before resubmitting.
- Once live on both platforms, `git tag v1.9.1` on `54b4549`, the commit both builds were archived from.
- Keep `build/RoastMate.xcarchive` and `build/RoastMateMac.xcarchive` (1.9.1, dSYMs) until a newer version is
  live.

## Live (checked 12-04 23:00 JST)

- ASC: iOS and macOS 1.9.1 (31) are both `READY_FOR_SALE`.
- The public store lookup shows 1.9.1 in TW, US and JP, released 2026-12-02T18:22:40Z (12-03 03:22 JST).
- Tag `v1.9.1` → `54b4549`, pushed.

**Rule broken on 12-02, recorded 12-04.** The Release paywall run booted `RoastMate-UITests` with 22.0 GB free. The
machine rule is: don't boot a simulator under 30 GB, tell Jason instead. Preflight had started at 30.2 GB; the
paywall command printed the free space and then ran without checking it. The 2/2 result stands, and the disk did
not fill up. The next run must test the number before booting.
