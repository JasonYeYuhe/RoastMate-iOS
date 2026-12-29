# Review of draft 1 by gemini-4-neon-high (2026-12-29)

Verbatim answer; only local paths were shortened. What was accepted or rejected is in the plan, section 7.

---

### 1. Path: 1.9.3 vs. Step A only and stop

**Pick: Do Step A only and stop until the 2027-02-04 read decides.** (`OPINION`, backed by `CHECKED` facts below)

- **`CHECKED`**: At 1–3 downloads/week, a binary submitted ~01-22 and live ~01-25 will reach only ~2–4 downloads before the 2027-02-04 maintenance cutoff. The plan itself concedes ([DEV_PLAN_v1.9.3_2027-01.md](docs/DEV_PLAN_v1.9.3_2027-01.md#L12-L14)) it cannot move revenue or the 02-04 outcome.
- **`CHECKED`**: Step A fixes the urgent risks with zero App Review exposure: removes Jason's personal phone number ([ASC_FINAL_SUBMISSION_CHECKLIST.md](docs/ASC_FINAL_SUBMISSION_CHECKLIST.md#L122)), replaces the false public [README.md](README.md#L3-L6), corrects the privacy/support pages, fixes archive overwriting in [build-upload-asc.sh](scripts/build-upload-asc.sh#L23-L46), and adds OpenRouter expiry checks.
- **`CHECKED`**: As drafted, 1.9.3 bundles untested `#if os(iOS)` voice changes (`B7`), breaks at least 5 existing tests (`B2`, `B5`), introduces a silent mode-drop bug in `FeatureGenerator` (`B2`), and risks metadata review friction on a store rename (`B10`) — right after 1.9.2 was rejected for voice crashes.
- **`OPINION`**: The only real argument for a binary is reconciling the in-app iCloud sync claim (`B1`) with the corrected privacy policy so the last shipped version isn't contradicting itself. If Jason wants that cleaned up, wait until after 02-04 (and before the 03-31 iPhone Duo screenshot deadline) and ship a tiny final binary containing only `B1 + B2 (scenarios/samples only) + B3 + B5 (hide rewrite without model + don't save curated)`, skipping `B6–B10`.

---

### 2. FALSE or contradicted claims in the plan

1. **`CHECKED` — B7 "Mac end-to-end run" and "cloud voice run"** ([DEV_PLAN_v1.9.3_2027-01.md](docs/DEV_PLAN_v1.9.3_2027-01.md#L57)):
   - Quote: `unit tests; cloud voice run; Mac end-to-end run`
   - Contradiction (Mac): All five voice files ([VoiceVentSheet.swift](RoastMate/Sources/Features/Voice/VoiceVentSheet.swift#L1), [VoiceVentTranscriber.swift](RoastMate/Sources/Features/Voice/VoiceVentTranscriber.swift#L1), [SpeechRecognitionBackend.swift](RoastMate/Sources/Features/Voice/SpeechRecognitionBackend.swift#L1), [ModernSpeechBackend.swift](RoastMate/Sources/Features/Voice/ModernSpeechBackend.swift#L1), [VoiceAudioSession.swift](RoastMate/Sources/Features/Voice/VoiceAudioSession.swift#L1)) and the mic UI in [RoastGeneratorView.swift](RoastMate/Sources/Features/RoastGenerator/RoastGeneratorView.swift#L17-L20) are `#if os(iOS)`, and [project.yml](project.yml#L57-L58) sets `SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD: NO` and `SUPPORTS_MACCATALYST: NO`. `RoastMateMac` has no voice code, and running the iOS target on Mac requires an uncommitted build-setting override that still doesn't exercise iOS `AVAudioSession`.
   - Contradiction (cloud): [VoiceVent.swift](Shared/Services/VoiceVent.swift#L9-L11) enforces `100% on-device ... NEVER a silent cloud fallback`. If "cloud voice run" means GitHub Actions' `voice-26.2` job ([older-ios-check.yml](.github/workflows/older-ios-check.yml#L62)), [DeviceHonestyUITests.swift](RoastMateUITests/DeviceHonestyUITests.swift#L66-L88) runs on a simulator with no speech input — it cannot verify append, interruption, or iOS 18 pause retention.

2. **`CHECKED` — B2 & B7 promise unit tests for app-target ViewModels / Voice classes** ([DEV_PLAN_v1.9.3_2027-01.md](docs/DEV_PLAN_v1.9.3_2027-01.md#L52), [L57](docs/DEV_PLAN_v1.9.3_2027-01.md#L57)):
   - Quote: `unit tests with both device states and both tiers, for every scenario and sample` (B2); `unit tests` (B7).
   - Contradiction: [project.yml](project.yml#L229-L256) explicitly configures `RoastMateTests` as a hostless bundle (`TEST_HOST: ""`, `BUNDLE_LOADER: ""`) that compiles only `Shared/`: `"App-target types are NOT reachable... view models, views... cannot be tested here at all."` `RoastGeneratorViewModel`, `FeatureGeneratorViewModel`, `VoiceVentSheet`, `VoiceVentTranscriber`, and `LegacySpeechBackend` all live in `RoastMate/Sources/`, so none of them can be unit-tested unless new pure helpers are extracted into `Shared/`.

3. **`CHECKED` — Understated Pro-sample count in §2 #2** ([DEV_PLAN_v1.9.3_2027-01.md](docs/DEV_PLAN_v1.9.3_2027-01.md#L21-L22)):
   - Quote: `All 5 zh-Hant samples, and the first English one, use Pro styles, so a free user's next tap opens the paywall.`
   - Contradiction: By [SampleRoasts.json](Shared/Resources/SampleRoasts.json#L19-L125), [StylePresets.json](Shared/Resources/StylePresets.json#L189-L255), and `SampleRoastsCatalog.ordered(for:)` ([SampleRoast.swift](Shared/Services/SampleRoast.swift#L59-L62)), `prefix(5)` ([RoastGeneratorView.swift](RoastMate/Sources/Features/RoastGenerator/RoastGeneratorView.swift#L577)) also puts Pro styles in slot #4 for **English** (`sample_07` / `shakespeare`), slot #4 for **zh-Hans** (`sample_11` / `ancient_chinese`), and slot #4 for **ja** (`sample_02` / `mba_boss`, since `ja` has only 2 native samples before falling back to `sample_01`, `sample_02`, `sample_03`).

4. **`CHECKED` — B10 screenshot deletion count** ([DEV_PLAN_v1.9.3_2027-01.md](docs/DEV_PLAN_v1.9.3_2027-01.md#L60)):
   - Quote: `delete five false or risky screenshots`
   - Contradiction: [research.md](docs/evidence/2026-12-29-next-phase/research.md#L208) (`store-funnel#1`) lists **six** screenshots: 1 zh-Hans Mac Feral + 2 Mac Settings + 3 iPhone shot 04 (`en`, `zh-Hant`, `ja`).

5. **`CHECKED` — Local `docs/site/` vs. §2 #1 and A1** ([DEV_PLAN_v1.9.3_2027-01.md](docs/DEV_PLAN_v1.9.3_2027-01.md#L17-L18), [L40](docs/DEV_PLAN_v1.9.3_2027-01.md#L40)):
   - Quote: `the live privacy and support pages ... say history syncs` / `privacy (§1, 2, 3, 6) and support`
   - Note against local repo files (the live site appears to be hosted in a separate `RoastMate` repo): in *this* repo, [docs/site/support.html](docs/site/support.html#L45) says `"Cross-device history sync is not part of the current 1.0 release... full CloudKit sync is planned for a later update"`, and [docs/site/privacy.html](docs/site/privacy.html#L29-L67) has unnumbered headings (claiming iCloud sync on lines 29 and 67) and is omitted from A1.

---

### 3. Per-item review of B1–B10

- **B1 (iCloud copy)** — `CHECKED`:
  - **Works?** Yes for `onboarding.privacy.body` ([Localizable.strings](Shared/en.lproj/Localizable.strings#L20)) and `settings.about_ai.body` ([L146](Shared/en.lproj/Localizable.strings#L146)) in all 4 locales.
  - **Overlooked**: (1) `account.sign_in.footer` ([Localizable.strings](Shared/en.lproj/Localizable.strings#L118), shown in [AccountSection.swift](RoastMate/Sources/Features/Settings/AccountSection.swift#L38)) also mentions future iCloud sync — a blanket test banning `"iCloud"` will fail on it unless scoped or edited. (2) [SharedModelContainer.swift](Shared/SharedModelContainer.swift#L32) still enables SwiftData CloudKit mirroring by default (`ModelConfiguration("RoastMate", schema: schema)` without `cloudKitDatabase: .none`), so the app keeps attempting CloudKit sync after the UI says local-only.
  - **Tests broken**: None (keep `onboarding.privacy.body` clear of banned terms in `StoreCopyTests.test_declinedCloudCopy_saysExamplesNotGentlerOnDeviceOutput`, [StoreCopyTests.swift](RoastMateTests/StoreCopyTests.swift#L197-L212)).

- **B2 (Scenarios, samples, 3 tools)** — `CHECKED`:
  - **Scenarios & samples across tier × locale × device**:
    - Scenarios: all 10 in [Scenarios.json](Shared/Resources/Scenarios.json) use free styles and `.sharp`/`.calm`. Switching `loadScenario` ([RoastGeneratorViewModel.swift](RoastMate/Sources/Features/RoastGenerator/RoastGeneratorViewModel.swift#L343-L352)) to `onDeviceModelAvailable ? scenario.intensity : .vent` works across all 4 locales and both tiers (noting that if a no-FM user previously *denied* cloud consent, Vent still falls back to a curated example).
    - Samples: `loadSample` ([RoastGeneratorViewModel.swift](RoastMate/Sources/Features/RoastGenerator/RoastGeneratorViewModel.swift#L383-L396)) keeping `defaultStyleId` (`high_eq`) when `!isPro && style.tier == .pro` works for all 4 locales × both device states (Pro users keep the sample's Pro style and get its cloud voice on no-FM devices too, since none of the samples use zh-Hans-only `bjing_taunt`).
    - **Overlooked UI lie**: [RoastGeneratorView.swift](RoastMate/Sources/Features/RoastGenerator/RoastGeneratorView.swift#L592-L596) still renders `style.displayName` on every sample tile. Unless you hide it for free users on Pro-style samples (which `research.md` noted and the plan dropped), a free `zh-Hant` user taps a tile labelled `台劇腔` / `硬核回擊` and silently gets `高 EQ`.
  - **CRITICAL BUG in the "three tools start on `firstSessionDefault`" part**:
    - Changing `FeatureGeneratorViewModel.selectedIntensity` ([FeatureGenerator.swift](RoastMate/Sources/Features/Shared/FeatureGenerator.swift#L35)) to `.firstSessionDefault(...)` makes Reply Helper (`.reply`), Emotion Translator (`.translate`), and Social Roast (`.social`) default to `.vent` on no-FM devices.
    - **In [RoastEngine.swift](Shared/AI/RoastEngine.swift#L250-L258) and `runCloudVent` ([L1098-L1122](Shared/AI/RoastEngine.swift#L1098-L1122)), `intensity.isPrivateDraft` NEVER passes `mode` to the Worker!** So on a no-FM device, Emotion Translator ("Translate honesty into politeness") and Social Roast ("Reply-ready reactions") will generate a raw, unsendable private Vent rant — and with B5 hiding the rewrite button on no-FM devices, the user cannot even turn it into a reply.
  - **Tests that WILL BREAK**:
    - [PaywallFlowUITests.swift](RoastMateUITests/PaywallFlowUITests.swift#L56-L127): **`test_proSample_opensPaywall_yearlyFirst_trialShown_purchaseHandsOff`** and **`test_trialLine_hiddenOnceTheIntroIsUsed`** both call `tapProSampleAndGenerate` on `sample.sample_02` (`mba_boss`) expecting the paywall to open. Under B2, `sample_02` selects free `high_eq`, so the paywall never opens and both tests break/skip.
    - Pure helpers must be added to `Shared/` for `RoastMateTests` to cover this ([project.yml](project.yml#L229-L242)).

- **B3 (Chip order: Sharp, Vent, Composed, Savage, Feral)** — `CHECKED`:
  - **Works?** Yes. `Intensity.allCases` is used in only [RoastGeneratorView.swift](RoastMate/Sources/Features/RoastGenerator/RoastGeneratorView.swift#L380) and [FeatureGenerator.swift](RoastMate/Sources/Features/Shared/FeatureGenerator.swift#L435). Leaving `allCases` alone and adding a static `displayOrder` array in [Intensity.swift](Shared/Models/Intensity.swift) is safe.
  - **375 pt width check**: Outer `VStack` has `.padding()` (32 pt total → 343 pt viewport). Two chips at `142 + 24 = 166 pt` ([StyleChip.swift](RoastMate/Sources/Views/Components/StyleChip.swift#L61-L62)) + 8 pt spacing = `340 pt <= 343 pt` — fits with 3 pt to spare at default text size.
  - **Test fragility**: [DeviceHonestyUITests.swift](RoastMateUITests/DeviceHonestyUITests.swift#L127-L140) (`test_curatedPaywall_claimsWhatWorksHere`) swipes left on `Sharp` to reach `Feral`. Moving `Feral` from slot 4 to slot 5 (and `Sharp` to slot 1) means `sharp` scrolls off-screen sooner during the swipe loop and may flake.

- **B4 ("Composing…" while loading)** — `CHECKED`:
  - **Works?** Yes, in [RoastGeneratorView.swift](RoastMate/Sources/Features/RoastGenerator/RoastGeneratorView.swift#L360-L362) and [FeatureGenerator.swift](RoastMate/Sources/Features/Shared/FeatureGenerator.swift#L419). `"generator.loading"` exists in all 4 locales.
  - **Test impact**: [PaywallFlowUITests.swift](RoastMateUITests/PaywallFlowUITests.swift#L110-L115) (`test_proSample_opensPaywall_yearlyFirst_trialShown_purchaseHandsOff`) checks `generate.label.contains("Generate again") || consent.exists`; accept `"Composing…"` too so it doesn't have to wait out on-device generation.

- **B5 (Rewrite: repeat appends, no canned save, hide without model)** — `CHECKED`:
  - **Works?** Partially — multiple overlooked side effects and guaranteed test breaks:
    1. **Three separate code paths**: Must update [RoastGeneratorViewModel.swift](RoastMate/Sources/Features/RoastGenerator/RoastGeneratorViewModel.swift#L265-L310), [FeatureGenerator.swift](RoastMate/Sources/Features/Shared/FeatureGenerator.swift#L204-L247), AND [RewriteCoordinator.swift](Shared/Services/RewriteCoordinator.swift#L37-L76), plus all four views passing `onRewrite` to [GeneratedRoastCard](RoastMate/Sources/Views/Components/RoastCard.swift#L201).
    2. **Saved history & draft/reply pairing**: `GeneratedRoast.sourceVentDraftId` is already many-to-one ([HistoryService.swift](Shared/Services/HistoryService.swift#L71-L93)), and all 4 views sort `session.results` by `generatedAt` ascending. **Side effect**: Every bad/reversed draw stays persisted in `session.results` **above** the newer good reply, with a green `"Sendable reply"` badge, Share, Share Card, and Star — and neither [HistorySessionDetailView.swift](RoastMate/Sources/Features/History/HistorySessionDetailView.swift) nor [ThreadDetailView.swift](RoastMate/Sources/Features/History/ThreadDetailView.swift) lets the user delete an individual reply row. A user returning to History can easily copy/share the bad draw by mistake.
    3. **Share & stale banner copy**: Not saving `.curated` cleanly prevents canned lines from becoming shareable (`isShareable == true`), though already-saved 1.9.1/1.9.2 canned replies in History have no provenance flag and stay as-is. **Overlooked**: when the on-device model *is* present and a rewrite still returns `.curated` (refusal / loan-swap / threat judge), showing `rewrite.notice.curated` ([Localizable.strings](Shared/en.lproj/Localizable.strings#L240): `"The 'make it sendable' result is a curated example"`) is now false if no curated card was saved/shown; you must switch to `rewriteError` (e.g. `rewrite.fallback.unavailable`) instead of `CuratedNoticeBanner`. And in [ThreadDetailView.swift](RoastMate/Sources/Features/History/ThreadDetailView.swift#L66-L70), `rewriteError` renders at the bottom of the whole thread, off-screen from earlier rounds.
    4. **Without the model**: Hiding the button in [RoastCard.swift](RoastMate/Sources/Views/Components/RoastCard.swift#L201) also requires replacing `output.vent.disclosure` and `output.feral.disclosure` ([Localizable.strings](Shared/en.lproj/Localizable.strings#L443-L444)) — both currently say `"tap below"` — with 2 new localized strings (approved by Jason).
  - **Tests that WILL BREAK**:
    - [RewriteCoordinatorTests.swift](RoastMateTests/RewriteCoordinatorTests.swift):
      - **`testRewriteAppendsToExistingSessionInsteadOfCreatingNew`** ([L17-L55](RoastMateTests/RewriteCoordinatorTests.swift#L17-L55)) — expects `.curated` fallback to append on no-FM simulators.
      - **`testRewriteWorksForFeralDraftToo`** ([L83-L112](RoastMateTests/RewriteCoordinatorTests.swift#L83-L112)) — same.
      - **`testRewriteIsIdempotentWhenPairAlreadyExists`** ([L114-L147](RoastMateTests/RewriteCoordinatorTests.swift#L114-L147)) — directly asserts `alreadyPaired` returns `nil`.
    - [ScreenshotTests.swift](RoastMateUITests/ScreenshotTests.swift): **`test_screenshots`** ([L130-L135](RoastMateUITests/ScreenshotTests.swift#L130-L135)) and **`test_screenshots_xiaohongshu`** ([L409-L413](RoastMateUITests/ScreenshotTests.swift#L409-L413)) wait for the `"Make it sendable"` button to prove the Vent card appeared — fails on every simulator without Apple Intelligence.

- **B6 (Paywall, Settings restore, Argument Simulator)** — `CHECKED`:
  - **Works?** Mostly, with **four StoreKit-state gaps** the plan overlooks:
    1. **Settings Restore is STILL silent on success**: [SettingsView.swift](RoastMate/Sources/Features/Settings/SettingsView.swift#L170-L172) discards `restorePurchases()`. Wiring `PurchaseNotice.forRestore(...)` ([StoreService.swift](Shared/Services/StoreService.swift#L357-L368)) handles `.nothingToRestore` and `.failed`, **but `.restoredPro` returns `nil`** (because `PaywallView` relies on `.onChange(of: store.isPro)`). `SettingsView` has no success alert — and for an already-Pro user tapping Restore, `isPro` doesn't even transition `false → true`.
    2. **Restore busy state & credit pack rows**: `PaywallView` must disable plan rows, credit pack rows, *and* the Restore button ([PaywallView.swift](RoastMate/Sources/Features/Paywall/PaywallView.swift#L56-L62)) during both `buy()` and `restorePurchases()`, clearing with `defer` on `.purchased`, `.cancelled`, `.pending`, `.unverified`, and thrown errors.
    3. **Product load failure / empty + Retry**: [StoreService.loadProducts()](Shared/Services/StoreService.swift#L72-L86) swallows errors and runs concurrently from both [RoastMateApp.swift](RoastMate/Sources/App/RoastMateApp.swift#L165) and [PaywallView.swift](RoastMate/Sources/Features/Paywall/PaywallView.swift#L111). You need explicit loading vs. failed/empty state per section (`products` and `creditProducts` can partially load), Retry must re-run the `trialEligible` loop ([PaywallView.swift](RoastMate/Sources/Features/Paywall/PaywallView.swift#L112-L116)) or the 7-day trial line disappears after Retry, and there is no `"Retry"` string in `Localizable.strings` (only `"generator.regenerate"` = `"Try again"`).
    4. **Argument Simulator guard**: [ArgumentSimulatorViewModel.startArgument](RoastMate/Sources/Features/ArgumentSimulator/ArgumentSimulatorViewModel.swift#L48-L71) has **no `isPro` guard**. Removing `|| !isPro` from `.disabled` ([ArgumentSimulatorView.swift](RoastMate/Sources/Features/ArgumentSimulator/ArgumentSimulatorView.swift#L131)) must gate inside the button action before calling `startArgument`, and remove the `onAppear` auto-paywall ([L39-L46](RoastMate/Sources/Features/ArgumentSimulator/ArgumentSimulatorView.swift#L39-L46)).
  - **Tests broken**: None from B6 itself (only B2 breaks `PaywallFlowUITests`).

- **B7 (Voice: append, interruption/backgrounding, iOS 18 pause)** — `CHECKED`:
  - **Will it work as described? NO — it introduces concurrency and double-stop bugs unless hardened:**
    1. **Double-`finish(send: true)` duplicates appended text**: In [VoiceVentSheet.swift](RoastMate/Sources/Features/Voice/VoiceVentSheet.swift#L127-L133), `finish(send:)` has no `isFinishing` guard, and `VoiceVentTranscriber.stop()` ([VoiceVentTranscriber.swift](RoastMate/Sources/Features/Voice/VoiceVentTranscriber.swift#L97-L106)) only sets `isRecording = false` *after* `await backend.stop()`. A phone call or screen lock commonly fires **both** `AVAudioSession.interruptionNotification` and `scenePhase == .background` (or races a user Stop tap) while `isRecording` is still `true` → `finish(send: true)` runs twice → `onComplete(text)` runs twice → B7's new **append** duplicates the entire transcript.
    2. **`ModernSpeechBackend.stop()` is NOT re-entrancy-safe**: Unlike `LegacySpeechBackend.stop()` ([SpeechRecognitionBackend.swift](RoastMate/Sources/Features/Voice/SpeechRecognitionBackend.swift#L172) which has `isStopping`), [ModernSpeechBackend.stop()](RoastMate/Sources/Features/Voice/ModernSpeechBackend.swift#L120-L137) has **no `isStopping` guard**. Two overlapping `stop()` calls (e.g., interruption + backgrounding, or Stop + swipe-down `onDisappear`) both pass `guard analyzer != nil` and concurrently call `VoiceAudioSession.deactivate()` and `analyzer?.finalizeAndFinishThroughEndOfInput()` while the first call is still suspended on it (and `stop()` during `AssetInventory` download / `prepareToAnalyze` hits `analyzer` before it is prepared!).
    3. **Legacy 1.5s timeout on backgrounding**: [LegacySpeechBackend.stop()](RoastMate/Sources/Features/Voice/SpeechRecognitionBackend.swift#L179-L185) waits up to 1500 ms for `isFinal`; if triggered by `scenePhase == .background` after an interruption, iOS may suspend the process mid-wait before `onComplete` / `dismiss()` runs.
    4. **Interruption filtering & route changes**: Must filter `AVAudioSession.interruptionNotification` to `.began` only (and keep `userInfo` extraction Swift-6-safe under `SWIFT_STRICT_CONCURRENCY: complete`, [project.yml](project.yml#L22)). Route changes (unplugging headphones / `AVAudioEngineConfigurationChange`) are still unhandled.
    5. **iOS 18 pause heuristic risk**: `LegacySpeechBackend` ([SpeechRecognitionBackend.swift](RoastMate/Sources/Features/Voice/SpeechRecognitionBackend.swift#L118-L120)) sets `self.lastText = text`. A length/prefix heuristic can falsely concatenate normal ASR partial revisions (especially CJK homophone re-segmentation) and corrupt transcripts; checking `SFTranscription.segments` timestamp resets is safer, and `research.md` already `DROPPED` this because 0/12 recent downloads ran iOS 18–25.
    6. **Append formatting**: `applyVoiceTranscript` ([RoastGeneratorViewModel.swift](RoastMate/Sources/Features/RoastGenerator/RoastGeneratorViewModel.swift#L322-L339)) needs clean joining (handling empty/whitespace existing text and separator between typed text and transcript) in both the `state == .loading` and normal branches, extracted to `Shared/` if unit-tested.
  - **Tests broken**: None directly, but none of the voice backends are testable in hostless `RoastMateTests` without extraction.

- **B8 (Scrollable CloudConsentSheet)** — `CHECKED`:
  - **Works?** Yes on iOS, **with a macOS regression risk**: [CloudConsentSheet.swift](RoastMate/Sources/Features/RoastGenerator/CloudConsentSheet.swift#L13-L75) is shared with `RoastMateMac` and currently relies on its non-scrolling `VStack` for intrinsic height (no `.frame(minWidth:minHeight:)`). Wrapping its body in `ScrollView` without setting a macOS min/ideal frame (like [OnboardingView.swift](RoastMate/Sources/App/OnboardingView.swift#L48) and [PaywallView.swift](RoastMate/Sources/Features/Paywall/PaywallView.swift#L89) do) will collapse the sheet on macOS.
  - **Tests broken**: None.

- **B9 (Small strings, gallery order, tools banner)** — `CHECKED`:
  - **Works?** Yes: removing `"17"` from `explore.samples.cta` ([Localizable.strings](Shared/en.lproj/Localizable.strings#L313)), switching [SampleGalleryView.swift](RoastMate/Sources/Features/StyleLibrary/SampleGalleryView.swift#L9) to `.ordered(for: locale)`, updating `onboarding.safety.body` ([Localizable.strings](Shared/en.lproj/Localizable.strings#L23)), and adding `curatedReason` to [FeatureGenerator.swift](RoastMate/Sources/Features/Shared/FeatureGenerator.swift#L465).
  - **Overlooked**: (1) If B5 stops saving/showing curated rewrites, remove `rewriteCurated` banner from `FeatureGenerator` rather than adding `rewriteCuratedReason` to it. (2) `settings.about_ai.body` ([Localizable.strings](Shared/zh-Hant.lproj/Localizable.strings#L146), [en](Shared/en.lproj/Localizable.strings#L146), [ja](Shared/ja.lproj/Localizable.strings#L146)) still uses old chip names (`Calm` vs `Composed`, `體面` vs `得體`, `冷静/鋭利` vs `穏やか/鋭い`) — easy to fix in the same B1 edit.
  - **Tests broken**: None (keep `HistoryService.seedSamplesIfNeeded` untouched, or `HistoryServiceSeedingTests.testSeededVentDemoPairsLandAsLinkedDraftAndSendable` breaks).

- **B10 (Store names + delete screenshots)** — `CHECKED` + `OPINION`:
  - **Works?** Operationally yes on an editable ASC version, but the screenshot count is **6**, not 5 ([research.md](docs/evidence/2026-12-29-next-phase/research.md#L208)). Keep `metadata/{zh-Hant,ja}/name.txt` synced for [preflight.sh](scripts/preflight.sh#L139-L147); `StoreCopyTests.test_shareCardWordmark_isTheSearchableStoreName` ([StoreCopyTests.swift](RoastMateTests/StoreCopyTests.swift#L241-L251)) stays green if `sharecard.wordmark` keeps the short prefix.

---

### 4. What is missing (that matters more) and what should be cut

**Missing and higher priority:**
1. **`CHECKED` — Automated 1.9.2 review watch before 2027-01-12**: `research.md` (`MISSED`) notes `roastmate-180-review-watch` is disabled and nobody is watching 1.9.2, yet 01-12 is the only hard compliance deadline. Step 0 relies on manual checking.
2. **`CHECKED` — Disabling CloudKit in [SharedModelContainer.swift](Shared/SharedModelContainer.swift#L32) (`cloudKitDatabase: .none`)** and cleaning [docs/site/privacy.html](docs/site/privacy.html) in this repo: otherwise the app still attempts CloudKit sync after B1/A1 promise it doesn't.
3. **`CHECKED` — Re-entrancy hardening in [ModernSpeechBackend.swift](RoastMate/Sources/Features/Voice/ModernSpeechBackend.swift#L120-L137) and [VoiceVentSheet.swift](RoastMate/Sources/Features/Voice/VoiceVentSheet.swift#L127-L133)** (only if B7 stays), plus test-plan updates for the 5 broken tests in `PaywallFlowUITests`, `RewriteCoordinatorTests`, and `ScreenshotTests`.

**Cut (if 1.9.3 ships):**
1. **Cut all of B7 (Voice)** (`OPINION` + `CHECKED`): highest crash/regression risk, untestable on real iOS hardware under Jason's rules, and the iOS 18 pause part was already dropped in `research.md` (0/12 recent downloads).
2. **Cut the `FeatureGenerator` `.vent` default in B2** (`CHECKED`): `runCloudVent` drops `mode`, turning Translator/Reply/Social into raw private rants.
3. **Cut "append multiple replies" in B5** (`OPINION` + `CHECKED`): leaves bad/reversed drafts permanently saved above good ones in History with Share buttons and no per-row delete; keep only "hide rewrite button without model" + "never save `.curated`".
4. **Cut B10's app rename** (`OPINION`): adds Guideline 2.3.7 rejection risk for unmeasurable traffic; keep only the 6 screenshot deletions.
5. **Cut B8 and the non-string parts of B9** (`OPINION`): low user impact; B8 adds macOS sheet-sizing risk.

---

### 5. Most likely way this plan fails, and the one change that lowers that risk most

- **Most likely failure** (`OPINION`, backed by `CHECKED` code): **Shipping an unverified crash or behavioral regression in `B7` (voice) or `B2`/`B5`/`B6` integration — or burning 15–25 hours and Jason's review cycles fixing broken tests/edge cases — only to land 1.9.3 days before the 2027-02-04 cutoff with zero measurable effect and fresh App Review risk** (specifically, `B7` modifies `#if os(iOS)` `AVAudioSession` / `SpeechAnalyzer` teardown without a real-device mic check, where `ModernSpeechBackend.stop()` has no `isStopping` guard and `VoiceVentSheet.finish()` can double-append on interruption + backgrounding — repeating the exact pattern behind 1.9.2's rejection).
- **The one change that lowers that risk most** (`OPINION`): **Stop after Step A until the 2027-02-04 read** (or, if Jason insists on shipping 1.9.3 anyway, **cut `B7` completely** so the release touches zero untestable audio/microphone/concurrency code).
