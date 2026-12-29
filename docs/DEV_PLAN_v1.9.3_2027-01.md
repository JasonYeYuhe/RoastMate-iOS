# RoastMate — plan for binary 1.9.3: a first session that works, and true words (2026-12-29 → ~2027-01-25)

**Status: final. Two outside reviews (section 7), then two fresh readers (section 8). Scope: the trimmed 1.9.3 below, chosen by Jason on 2026-12-29 (AskUserQuestion). He also chose: phone number out of the files, repo stays public.**
Research, both reviews word for word and the prompt: `docs/evidence/2026-12-29-next-phase/`.

## 1. Where things stand

- 1.9.1 (31) is live on iOS and macOS. 1.9.2 waits for review: iOS (33) since 12-26, macOS (32)
  since 12-25. It releases by itself after approval and must be live before **2027-01-12**.
- 15 first-time downloads from 11-05 to 12-26, 0 new paid starts, 0 paying now, 1 in billing retry, 0 reviews.
- The final read is 2027-02-04 (`DEV_PLAN_v1.8` §2.3): at most 1 new start means maintenance mode.

**What this plan can and cannot do.** Downloads are the limit, about 1 to 3 a week. Nothing
below will move revenue in a way we could measure, and none of it changes the 02-04 rule. It is
worth doing because these are defects that a new user meets in the first two minutes, and because
the app and the privacy page say something untrue.

## 2. Findings that decide the scope (each checked against the code or the live service on 12-29)

1. **iCloud sync has never worked in a store build.** The production CloudKit schema holds only
   `Users`; the app's record types exist in development only. Yet onboarding page 2, Settings › About AI
   (4 languages), the live privacy and support pages and the reviewer notes say history syncs.
   Someone who trusts that and deletes the app loses their history.
2. **Example tiles lead to dead ends.** All 10 scenarios are Sharp or Composed, so on a device without
   Apple's model a tap leaves working Vent for a canned line (`loadScenario`). Samples with a Pro style
   open the paywall on the free user's next tap: all 5 shown in zh-Hant, 2 of 5 in English (the first
   one too), 1 of 5 in zh-Hans and ja.
3. **Vent, the free main feature, is the last of five chips**, off-screen behind two locked ones.
4. **A bad rewrite cannot be redone**, and a canned fallback is saved as the user's own "sendable" reply,
   with Share, and unlabelled in History. After a bad draw the next is fine about half the time.
5. **The paywall is silent** between the tap and Apple's sheet, when products fail to load, and after
   Restore in Settings. The simulator's Start stays grey for a free user after closing the paywall.
6. **Voice replaces text the user typed first.**

## 3. Order of work

### Step 0. 1.9.2 goes live (nothing below may use the review slot before that)
- Check App Store Connect at the start of every session. No existing task watches 1.9.2: add a daily read-only one
  (state of both versions; notify Jason on a change, and on 01-08 if either is not live; switch itself off when both are).
- When live: tag `v1.9.2` → `96e2357` and `v1.9.2-macos32` → `b57e1bb`, push, read the age rating back
  (18+, both new questions No), close the 01-12 deadline. Then trash only `~/Library/Caches/RoastMate-build/dd-192rel` and `rel-192.xcresult`.
  Touch nothing in `build/`: its numbered archives are real shipped versions, not iCloud copies.
- Rejected: read the reason and attachments in App Store Connect in the browser (the API does not show them). A crash with
  a log: read it before changing code. A crash without one: draft a reply asking for it, Jason approves it before it
  goes. iOS background: `docs/evidence/2026-12-26-voice-crash/README.md`. macOS 32 has no voice code.
  Not live by 01-08: tell Jason and prepare an expedited-review request; he approves the text.

### Step A. No binary needed (can start now)
| # | what | check | whose |
|---|---|---|---|
| A1 | Web: true iCloud words in privacy (short version, §1, 2, 3, 5, 7) and support, in the separate Pages repo; the same in `docs/PRIVACY_POLICY.md`. The old copies in `docs/site/` get a "not live" note | live pages read back | Jason approves the words |
| A2 | Public repo: true README and description; Jason's phone number out of `docs/SHIP_HANDOFF.md` and `docs/ASC_FINAL_SUBMISSION_CHECKLIST.md` | grep on `main` and the work branch | phone number: done 12-29 on `main` and the work branch, it stays in git history and old branches. his name and email stay (the public support page shows them). README and description: Jason approves the words, then the same one-file commit on the work branch and on `main` (the public front page) from a temporary worktree, no merge |
| A3 | `build-upload-asc.sh`: archive, export and upload in `~/Library/Caches/RoastMate-build/release-<version>-b<build>/`, then copy the archive to `build/<scheme>-v<version>-b<build>.xcarchive`. Stop if that name exists or tracked files are modified | run with a stub `xcodebuild` | agent |
| A4 | `openrouter-balance.sh`: one extra line per model id (OK, EXPIRES date, MISSING), also when the preview fails; existing line and exit codes unchanged. Step 3 of the `roastmate-openrouter-balance` task gets one line: report and notify on EXPIRES or MISSING | live list, and a fake id | agent |
| A5 | `older-ios-check.yml`: `XCTExpectFailure` below iOS 26 for `testCatchesBareTwoCharChineseName` (`ShareCardTests`), and delete the `unit-18.5-live` job (a tag can't get the mark, so it stays red). Paywall control: `v1.9.2`, or `96e2357` until tagged. Add iOS 27.2 on the `xcode-27` runner: launch job from `ios27-check-from-87608f1.yml`, voice job from `ios27-voice-check-from-96af5e2.yml` (both in the evidence folder; the voice job there reads an old run's products, point it at this build) | one green run | agent |
| A6 | California and Utah facts corrected in `docs/evidence/2026-12-23-maintenance/README.md` | read back | agent |

### Step B. Binary 1.9.3, iOS and macOS
**Two rules.** (1) `RoastMateTests` compiles `Shared/` only, so every rule that needs a test is a pure
function in `Shared/`; the view models only call it. (2) `RoastMate/Sources/Features/Voice/` is frozen,
except the one guard in B7. It can't be tested here without a device, and it is what got 1.9.2 rejected.

| # | what | done when |
|---|---|---|
| B1 | **True iCloud words** in `onboarding.privacy.body`, `settings.about_ai.body`, `account.sign_in.footer` (4 languages) and the reviewer notes. The first two strings and the reviewer notes also promise an example rewrite without Apple's model; B5 removes it, so say it isn't offered there. Old mode names, only in `settings.about_ai.body`: en Calm → Composed, zh-Hant 體面 → 得體, ja 冷静 / 鋭利 → 穏やか / 鋭い (zh-Hans 体面 is current) | a `StoreCopyTests` check bans the sync claim |
| B2 | **Tiles lead to a real answer.** Scenario: its own intensity only with Apple's model, else Vent. Sample with a Pro style, free user: keep the user's current free style, else the default, and don't print the Pro style's name on that tile. This takes back the 1.8.0 paywall hand-off for samples only; locked chips keep it. The three tools stay on Sharp: the Worker gets no tool name, so Vent there would write a rant instead of a translation | tests over every scenario and sample × tier × model; both `PaywallFlowUITests` open the paywall from a locked chip that is on screen (Savage). The purchase test then checks that the chip is selected and drops its "generation ran" check: a chip tap never sets `runAfterPurchase`, and that is right |
| B3 | **Chip order** Sharp, Vent, Composed, Savage, Feral: one `Intensity.displayOrder`, `allCases` untouched | screenshot at 375 pt (340 of 343 pt used); `DeviceHonestyUITests` drags the row by coordinates, as `ScreenshotTests.selectVent` does: Sharp now leaves the screen before Feral appears |
| B4 | "Composing…" (`generator.loading`) while loading instead of "Generate again" | UI test accepts it |
| B5 | **Rewrite, in all three code paths** (`RoastGeneratorViewModel`, `FeatureGenerator`, `RewriteCoordinator`). Curated result: save nothing, show `rewrite.fallback.unavailable`, never the "curated" banner. No model: no button, one true line instead of "tap below". With the model: the button stays and adds one more reply; a second tap while one runs is ignored in the coordinator; `ThreadService` takes the newest reply. The button is hidden in the views, so drop `hasSendableReply` in `RoastCard`, `HistorySessionDetailView` and `ThreadDetailView`. Reword `rewrite.fallback.unavailable`: it says "vent draft" and also shows under Feral. Date the seeded sample's second round in the past, or its own reply stays the newest for a day | `rewriteAsSendable` gets an `engine:` parameter (default `.shared`), so the three rewritten `RewriteCoordinatorTests` use a fake model, plus one without a model; `ScreenshotTests` no longer wait for the button |
| B6 | **Paywall.** While buying or restoring: spinner, plan, credit and Restore rows disabled, close stays enabled. Products missing or failed, per section: Retry, which also re-reads trial eligibility. Load state and busy flag live in `StoreService`, so closing and reopening the sheet keeps rows disabled. Restore in Settings reports success, nothing found and failure; `PurchaseNotice.forRestore` stays as it is (nil on success is pinned by a test), Settings shows the existing success text itself. Simulator: Start is enabled; the Pro check moves into `startArgument`, after its crisis guard, because the grey button is the only gate today; no paywall on open | Release build with StoreKit (`ENABLE_TESTABILITY=YES`), `v1.9.2` as control (`96e2357` until tagged) |
| B7 | **Voice text is added after text the user typed and has not had answered.** If the editor holds the last answered text, the text being answered or an untouched tile, voice replaces it as today. `VoiceVentSheet.finish` runs once, or a double tap would add the text twice | unit tests for those four cases; cloud UI run |
| B8 | Cloud consent sheet scrolls, buttons pinned. On a small iPhone its disclosure lines are cut today. macOS needs its own frame or the sheet collapses | SE-size shots in en and ja; one Mac window |
| B9 | Small: no number in "17 samples"; gallery in the user's language first; the tools' and the Mac menu bar's canned banner says why; onboarding page 3 no longer says names are stripped automatically; `-uitest` clears the under-18 block only in Debug | string tests |
| B10 | Store, with this version only: descriptive tail on the zh-Hant and ja names (a phrase, not a word list); six false or risky screenshots deleted (zh-Hans Mac Feral; both Mac Settings; iPhone shot 04 in en, zh-Hant, ja) by hand or one-off API call, never `asc_product_page.py screenshots --apply` | Jason approves names and deletions |

**Try, then decide in the first hour:** `cloudKitDatabase: .none` in `SharedModelContainer`, so the app stops
attempting a sync it doesn't have. Only if a copy of a real 1.9.1 store (with its `-wal` and `-shm`
files) opens with every row, takes a write and shows it after a reopen, on this Mac and on the iOS 18.5 runner. The
fallback container needs it too. Otherwise leave it: a store that opens read-only would be far worse than a failed sync.

**Done 2026-12-30** (evidence: `docs/evidence/2026-12-30-v193/`). `.none` passed the store test on this Mac and on iOS 18.5
and 26.2, so it is in. Two differences from the table: `hasSendableReply` stays, because the button says "Rewrite again"
once a reply exists; B10 deletes seven screenshots, not six (iPhone shot 04 in zh-Hans makes the iCloud claim too).

**Cut order if it grows:** B8, the "one more reply" part of B5, B9, the name part of B10. B1, B2, B3 and the
first half of B5 are the reason for the release.

### Step C. Release
- `scripts/mac-unit-tests.sh`, the GitHub check on iOS 18.5, 26.2 and 27.2, the Release paywall test, the
  signed macOS build by hand. `preflight.sh` needs 30 GB free; without that the GitHub check replaces its
  simulator part, and the record says so.
- Independent review of the diff before the build.
- All words on one page (web, README, GitHub description, app strings, names, What's New, the seven deletions), so
  Jason approves once. Set the promotional text again on both versions, copied from 1.9.2: it is not inherited.
- **Submit by 01-22** on both platforms, release after approval. If 1.9.2 is not live by 01-15, this date
  moves with it. If it can't be submitted by 01-29, stop and wait for the 02-04 read. Last sensible iOS
  upload is 03-31: from April Apple requires iPhone Duo screenshots.

## 4. After that
- 02-04: the payer read runs by itself and its rule decides. At most 1 new start: maintenance only.
  On that day the handoff file must be clean and everything pushed, or the task records nothing.
- macOS 27.4 on this Mac: repeat the refusal probe (`docs/evidence/2026-12-17-macos273-probe/`).
- First version built after April: age question at most once per 12 months (Utah, from 2027-05-06).

## 5. Not in this plan, and why
- **Turning sync on:** the merge code for settings, consent and credits isn't ready.
- **Voice: interruptions and the iOS 18 pause.** Not testable without a device; the text rule for the pause could
  damage normal dictation; none of the last 12 first downloads ran iOS 18.
- **More prompt work** on the rewrite or on Savage: every attempt at the rewrite failed; Savage's missing "you" is a proxy.
- **Lifetime Pro, a monthly trial, a second free Feral preview:** not measurable at this traffic.
- **Paid ads, posts, outreach, analytics SDK, cloud for devices without the model:** Jason's decisions stand.
- **Removing Watch, Echoes or the share card; crash reporting; new Mac screenshots.**

## 6. Jason's part
1. Approve one page of words.
2. Optional, after 1.9.2 is live: tap the microphone once in the App Store version and say a sentence.
   No answer means "unproven" stays in the record.
3. Optional: read the Apple Developer renewal date and any waiting agreement.

## 7. What the two reviews changed
`gemini-4-neon-high` and `gemini-4-carbon-high`, separately, same prompt, draft 1. I checked every claim used here.

| point | who | decision |
|---|---|---|
| Do Step A only, wait for 02-04 | Neon | not chosen (Jason, 12-29). Its argument counts again if 1.9.3 slips past 01-29 |
| Ship a trimmed 1.9.3 | Carbon | chosen (Jason, 12-29) |
| Leave the audio and recognizer code alone; keep only the text joining | both | accepted: B7 cut to that |
| `finish` has no guard, so added text could appear twice | both | accepted; true in the code |
| Tools on Vent would write a rant, the Worker gets no tool name | both | accepted; `runCloudVent` sends none |
| App-target code can't be unit-tested | both | accepted: rule 1 |
| Tests that break: 2 `PaywallFlowUITests`, 3 `RewriteCoordinatorTests`, 2 `ScreenshotTests` | both | accepted, named in B2 and B5 |
| More Pro samples than draft 1 said; six screenshots, not five; the sign-in footer; more privacy sections | both | accepted, corrected |
| Restore in Settings would stay silent on success; Retry must re-read the trial; crisis check before the paywall | both / Carbon | accepted in B6 |
| Turn CloudKit off in code | both | only after the store test. Carbon says TestFlight syncs to the development database; TestFlight uses production |
| Cut "one more reply": bad drafts stay above good ones | Neon | rejected: today the bad one is the only one. It is second in the cut order |
| Cut the store name change | Neon | kept, but late in the cut order: only with a version that ships anyway, and Jason decides |
| Cut the consent sheet fix | both, if short of time | first in the cut order. It stays because the lines that get cut off are the disclosure |
| No iOS 27.2 runner in the workflow | Carbon | rejected: its build job already runs on `xcode-27` |
| Remove `-uitest` from Release | Carbon | reduced to one line in B9; the Release UI tests need the argument |

## 8. What the two fresh readers changed
One started from the prompt as a new session, one tried to prove Step B wrong against the code. All 29 findings were
accepted, most as wording. The ones that would have hurt: B1 and B5 together would have shipped a new false sentence;
the paywall test could not pass the way draft 2 moved it; joined voice text would have dragged along text already
answered; removing the grey button would have given the simulator away; nobody was watching the 1.9.2 review.
