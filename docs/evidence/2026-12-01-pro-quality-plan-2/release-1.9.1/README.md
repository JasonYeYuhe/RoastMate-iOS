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
