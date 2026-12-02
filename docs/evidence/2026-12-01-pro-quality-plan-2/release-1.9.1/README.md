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
| preflight (Debug, `RoastMate-UITests`, iOS 27.0) | waits for free disk ≥ 30 GB (29.8 GB at 10:40) |
| `PaywallFlowUITests`, Release (`ENABLE_TESTABILITY=YES`), SKTestSession | waits for free disk ≥ 30 GB (needs the simulator) |

**What's New.** Jason approved draft 2 word for word on 12-02: `build/v1.9.1-release-notes{,-mac}.md`, identical
for iOS and macOS. Draft 1's overclaims were fixed: no en threat bullet, no ja 車, and the threat bullet names
「改成能發的」, because the patterns are zh/ja only and cover the rewrite and the permissive path.

**Reviewer notes.** Section 1 was rewritten for 1.9.1: `metadata/review_notes_asc_short.txt`, 3,900/4,000
characters.
