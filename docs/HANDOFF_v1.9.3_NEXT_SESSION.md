# RoastMate — start here (written 2026-12-29)

RoastMate (幫你罵 / 帮你骂 / RoastMate AI): Swift 6, iOS 18+ and macOS 14+, plus a Cloudflare Worker in
`cloud-worker/`. Solo developer (Jason), main market Taiwan. Work stays in this checkout on
`feature/v1.4-track-b`; `main` is far behind, don't merge it. The plan: `docs/DEV_PLAN_v1.9.3_2027-01.md`.

## Progress, 2026-12-30
- Step A3 to A6 and Step B are written, tested, independently reviewed and pushed: `docs/evidence/2026-12-30-v193/README.md`.
- The daily watch `roastmate-192-review-watch` exists (read-only, log `review-192-log.tsv`).
- **Words: Jason said yes to the whole page on 12-30** ("文字可以"): website, README + GitHub description, the
  recommended names, the seven screenshot deletions. A1 and A2 are published and read back the same day (website commit
  `0417934`, README on both branches). Names, store texts and deletions go out with 1.9.3 (Step C).
- **macOS 1.9.2 (32) is live since 12-30**, tag `v1.9.2-macos32`. **iOS 1.9.2 (33) was REJECTED on 12-30**: not a
  crash, only Guideline 2.1 "Information Needed" ("Does the app include any widgets?"). Answer: no widgets, one Control
  Center control, Quick Vent; it was added and tapped on iOS 27.0 simulators, iPhone (warm and cold start) and iPad.
  **Notes saved and reply SENT 12-30 22:07 (Jason approved the text). Do not resubmit:** Apple's review-status page says a resubmission is not needed
  here, and it starts a new review and closes the conversation. The state stays REJECTED until Apple goes on; a new
  message from Apple shows only in the browser, not in the API. No answer by about 01-06: write again in the same
  conversation (text to Jason first). Texts: `build/v1.9.2-reply-to-apple.md` (gitignored). Apple wants the widget answer in the notes of EVERY later version.
- The live app info now carries both new age answers (Shared Location, Dating: No) and 18+, read from the API on 12-30.
  So the 01-12 date no longer hangs on the iPhone version.
- The iPhone 1.9.2 reviewer notes no longer say iCloud sync is active; the 1.9.3 notes on that page have the widget answer.

## State on 2026-12-29
| | |
|---|---|
| Live | 1.9.1 (31) on iOS and macOS, tag `v1.9.1` |
| In review | iOS 1.9.2 (33) since 12-26, macOS 1.9.2 (32) since 12-25; release themselves after approval |
| Hard date | 1.9.2 live before **2027-01-12** (Apple's new age questions, both answered No) |
| Business | 15 first downloads 11-05 to 12-26, 0 new paid starts; the 2027-02-04 read decides what follows |
| Disk | 38 GB free on 12-29 evening, 18 GB that morning. Run `df -h /System/Volumes/Data` before each simulator run; under 30 GB use the GitHub check |
| Not proven | the final voice code never ran with a real microphone; the reviewer's own 12-26 crash is unknown |

## First three steps
1. Read both 1.9.2 versions' state from App Store Connect. **Live on both:** do plan Step 0 (tags, age rating,
   cleanup). **Rejected:** read the reason in the browser and follow Step 0. **Waiting:** add the daily read-only
   watch from Step 0, then go on.
2. Do Step A. Put every public word on one page, gitignored `build/v1.9.3-words-to-approve.md`: website, README,
   GitHub description, app strings, names, What's New, and the seven screenshots to delete (B10). Send it to Jason once.
3. Write Step B in the plan's order. Build and test at any time; **submit nothing before 1.9.2 is live on both.**

## Tools that work
| what | how |
|---|---|
| All unit tests, no simulator | `scripts/mac-unit-tests.sh`, about 15 s; 561 tests, one known failure it accepts |
| Older iOS on GitHub's Macs | edit the "last run for" line in `.github/workflows/older-ios-check.yml` and push; it runs only when that file changes |
| App Store Connect | `scripts/asc_analytics.py` (`token()`, `get()`, `BASE`), `asc_bind_version.py`, `asc_submit_review.py`; app id 6769317103, always explicit |
| Build and upload | `scripts/build-upload-asc.sh`. Works outside `~/Documents`, keeps a named copy of the archive in `build/` and never overwrites one (A3, done) |
| Resubmit a rejected version (NOT when Apple only asked a question: reply instead). Notes limit: 4000 BYTES | PATCH the version's build → `reviewSubmissionItems/{id}` `resolved:true` → `reviewSubmissions/{id}` `submitted:true` |
| Voice on a real device | `docs/evidence/2026-12-26-voice-crash/device-test/voice.sh`; ask Jason every time |
| Push when SSH hangs | `git -c credential.helper= -c credential.helper='!gh auth git-credential' push https://github.com/JasonYeYuhe/RoastMate-iOS.git feature/v1.4-track-b` |
| Live website | separate repo `JasonYeYuhe/RoastMate`; `docs/site/` here is stale |

## Rules that bite
- Debug builds are always Pro: test the paywall in Release with `ENABLE_TESTABILITY=YES`, against `v1.9.2` (`96e2357` until tagged).
- `RoastMateTests` sees `Shared/` only. `Voice/` is frozen except the one guard in B7.
- Archives inside `~/Documents` fail `codesign --strict` (iCloud attributes): export and upload from outside it.
- Every new string in 4 languages, Traditional and Simplified in pairs.
- Never flip `cloud_sendable_enabled`. Never turn iCloud sync on by deploying the CloudKit schema.
- The repo is public: no crash logs, device ids or phone numbers. New app strings may be pushed to the work branch as
  drafts before Jason approves them; README, GitHub description, website and store text may not.
- Every public word and every message needs Jason's yes. Ask before each use of his iPad or iPhone.
- Add files to git by name; the `* 2.*` files are iCloud copies.
- More: "Hazards" in `docs/HANDOFF_v1.8_NEXT_SESSION.md`.

## Runs by itself
Monday balance and readout tasks (read-only). The daily 1.9.2 review watch, which switches itself off when both are live. The final payer read on 2027-02-04. It needs
`docs/HANDOFF_v1.8_NEXT_SESSION.md` clean and everything pushed.

## Jason's
Any new message from Apple about the iPhone version. Optional: say one sentence into the microphone of 1.9.2 once it is live; read the Apple
Developer renewal date. On his iPad three test apps can be deleted: RoastMate 33, `yyh.padprobe.host`, `yyh.padprobe.ui.xctrunner`.
