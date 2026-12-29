# Facts and sources behind research.md (2026-12-29)

Collected by the seven read-only agents; not each one was re-checked. Paths starting with SCRATCH were temporary and are gone.

## first-session

- loadScenario sets the intensity from the JSON with no device check. All 10 scenarios are 'sharp' (6) or 'calm' (4). With no on-device model and cloud_sendable off, those modes return FallbackRoasts, a pool of 5 fixed lines per language that ignores the input.
  Source: RoastMate/Sources/Features/RoastGenerator/RoastGeneratorViewModel.swift:343-346; Shared/Resources/Scenarios.json (parsed); Shared/AI/RoastEngine.swift (guard fm.isAvailable -> curatedFallback); Shared/AI/FallbackRoasts.swift
- loadSample uses Intensity.firstSessionDefault, so 1.7.1 fixed samples but not scenarios. The live 1.9.1 has the same loadScenario code.
  Source: RoastGeneratorViewModel.swift:383-390; git show v1.9.1:RoastMate/Sources/Features/RoastGenerator/RoastGeneratorViewModel.swift
- Pro styles among the five samples shown on the generator: zh-Hant 5/5 (taiwanese_drama x2, savage_no_filter, cold_violence x2), en 2/5 with the FIRST tile Pro (mba_boss), ja 1/5, zh-Hans 1/5. A free user who taps one and then Generate gets the paywall. The tile shows the style name but no lock.
  Source: Script over Shared/Resources/SampleRoasts.json and StylePresets.json using the ordering in Shared/Services/SampleRoast.swift ordered(for:); RoastGeneratorView.swift:319 and 579; Shared/Services/PurchaseHandoff.swift lockedSelection
- The SampleRoasts.json and Scenarios.json inside the build 33 archive are byte-identical to the repo's, so 1.9.2 ships both problems.
  Source: cmp against build/RoastMate-v192-b33.xcarchive/Products/Applications/RoastMate.app
- Intensity chips are 166 pt wide with 8 pt gaps in the order calm, sharp, savage, feral, vent. Vent starts at about x=712 pt on a 402 pt screen. Nothing scrolls the row to the selected chip.
  Source: RoastMate/Sources/Views/Components/StyleChip.swift (IntensityChip: width 142 + 12+12 padding); RoastGeneratorView.swift:380; Shared/Models/Intensity.swift:15-22
- An existing iOS 18.5 screenshot of the main screen shows Composed, Sharp and a sliver of Savage, none highlighted, with the scenario tiles directly under Generate. The samples section is further down and needs scrolling.
  Source: docs/evidence/2026-12-23-age-signal/ios-18.5-and-26.2-launch.png
- The 10-22 analysis recommended defaulting to Vent AND putting it first in the chip row on phones without the model. Only the default was built.
  Source: docs/evidence/2026-10-22-churn-and-fixes/synthesis.md:143; Shared/Models/Intensity.swift firstSessionDefault
- Onboarding is 4 pages: three Next taps and one 'I'm 18+' tap. The privacy page alone is 98 words in en, 257 characters in zh-Hant and 342 in ja.
  Source: RoastMate/Sources/App/OnboardingView.swift; word and character count over Shared/*.lproj/Localizable.strings
- Path (a), Apple Intelligence iPhone: 4 taps, then type or tap a scenario, then Generate. No cloud consent. US-storefront users on iOS 26+ also get Apple's age request after the 18+ page. Taiwan and Japan get it only if Apple's own 'required' flag says so. A decline or failure lets the person in.
  Source: RoastMate/Sources/App/AgeSignalGate.swift; Shared/Services/AgeGate.swift shouldAsk
- Path (b), iPhone without the model: 4 taps, type, Generate, one full-height cloud consent sheet, then a Vent draft. Only typed input or a free-style sample reaches real output.
  Source: RoastGeneratorViewModel.generate (needsConsent); CloudConsentSheet.swift; Shared/Services/CloudPermission.swift
- Path (c), Mac: the same 4 pages and the same generator view. On macOS 26+ with Apple Intelligence it behaves like (a), otherwise like (b). The onboarding TabView has no tab labels and the page style is iOS-only, so a blank tab control probably sits at the top. An existing Mac render shows a dark block there. Not checked in a real window.
  Source: RoastMate/Sources/App/RootView.swift; OnboardingView.swift:16 with #if os(iOS); docs/evidence/2026-12-23-age-signal/age-page-4-languages.png
- Waits: cloud Vent answered in 2.2-3.6 s on 12-23 (client timeout 25 s). On-device Pro calls with 3 versions had medians of about 6-7 s on this Mac. iPhone speed and the free single-version case are not measured.
  Source: docs/evidence/2026-12-23-maintenance/README.md section 4; Shared/Services/CloudConfig.swift; docs/evidence/2026-12-17-macos273-probe/README.md
- During the first generation the button reads 'Generate again' / 再生成一條 with a small spinner. The scenarios and samples disappear and nothing replaces them. The translated string generator.loading ('Composing…') is used only in the Argument Simulator.
  Source: RoastGeneratorView.swift:361-362 and 464; grep generator.loading -> ArgumentSimulatorView.swift:175
- Credits do not block a first session: 10 seeded credits plus 2 free a day for 7 days. Curated output is not charged.
  Source: Shared/Services/CreditCatalog.swift; RoastGeneratorViewModel.generate (spend only when provenance == .model)
- On a device without the model, the Vent result shows a prominent 'Make it sendable' button and the text 'tap below for a version that actually wins'. The tap appends a canned line labelled 'Sendable reply'. The honest banner is drawn above the draft, not next to the new card.
  Source: RoastMate/Sources/Views/Components/RoastCard.swift:126 and 210; RoastGeneratorView.swift:409-414; Shared/en.lproj output.vent.disclosure
- History is seeded with all 22 samples regardless of language: 10 en, 5 zh-Hans, 5 zh-Hant, 2 ja. The first-time Taiwanese History tab therefore has 17 rows not in Traditional Chinese, badged as samples. The Sample gallery is also unsorted, and its link says 17 samples although there are 22.
  Source: Shared/Services/HistoryService.swift seedSamplesIfNeeded; SampleGalleryView.swift (uses .all); Shared/*.lproj/Localizable.strings:313; count over SampleRoasts.json
- The share of new users without Apple's model is unknown. The project's own evidence says so, and I found no published figure. My web search found only an analyst estimate of over 450 million capable iPhones shipped by Q1 2026 against a base of over a billion, which suggests a minority of iPhones are capable. That is a rough inference from a search summary.
  Source: docs/evidence/2026-10-27-v18-plan/lens-2-every-device.md (Open questions); https://wccftech.com/ai-capable-iphones-reach-new-shipment-record-making-wwdc-2026-siri-launch-important/amp/ ; https://www.cultofmac.com/news/iphone-smartphone-active-installed-base-2026
- share_card_enabled is TRUE in production, and has been since commit 276502c on 2026-10-23.
  Source: curl https://jasonyeyuhe.github.io/RoastMate/roastmate-config.json; git log -S on research/web/roastmate-config.json

Errors found in the docs:
- The task brief says 'share_card_enabled stays off', and the auto-memory line for Phase 2 distribution says not to flip it. It has been true in production since 2026-10-23: research/web/roastmate-config.json:10, commit 276502c, the live config, and docs/HANDOFF_v1.8_NEXT_SESSION.md:1058 all agree. Ask Jason which he wants before writing either into the plan.
- docs/DEV_PLAN_v1.8_2026-11.md:1051 rejects the first-run default item as 'already shipped' in 1.7.1, 'also used by loadSample'. That is incomplete: loadScenario (RoastGeneratorViewModel.swift:343-346) still forces Sharp or Composed for all 10 scenario tiles, and the chip-order half of the 10-22 proposal (synthesis.md:143) was never built.
- Shared/en.lproj/Localizable.strings:17 (and line 17 in the other three languages): 'until then they stay on-device' is false. Without cloud permission Vent and Feral show curated examples, as the next onboarding page says.
- Shared/en.lproj/Localizable.strings:23 (and line 23 in the other three languages): 'We strip names, threats, and slurs automatically' overstates it. Name removal in code exists only on the cloud Vent path (cloud-worker/src/index.js:447-470) and the share card.
- Shared/*.lproj/Localizable.strings:313: 'Browse 17 sample situations'. SampleRoasts.json has 22, and the store descriptions say 22.

## device-risk

- The PRODUCTION CloudKit schema of iCloud.yyh.roastmate.app contains only Apple's built-in `Users` record type. DEVELOPMENT has 5 of the app's 8 model types (CreditLedgerEntry, GeneratedRoast, RoastSession, SituationThread, UserSettings). SavedSituation, EchoTranscriptRecord and EchoMessageRecord are missing there too, as are fields such as txID and proLastVerifiedAt.
  Source: `xcrun cktool export-schema --team-id KHMK6Q3L3K --container-id iCloud.yyh.roastmate.app --environment production` and `--environment development`, run 2026-12-29. Read-only, using the login cktool already had saved on this Mac. Output: SCRATCH/plan/device/ck-production.ckdb and ck-development.ckdb
- The live iOS build 1.9.1 (31) is signed for icloud-container-environment = Production, so it talks to that empty schema.
  Source: GET /v1/builds/6c7d2097-48b4-4df7-b364-22d9ca390c21?include=buildBundles, entitlements
- The live privacy page says history syncs across devices, and the live support page says History and Settings sync automatically. The reviewer notes attached to 1.9.2 on both platforms say 'iCLOUD SYNC IS ACTIVE'. The in-app sign-in footer instead says sync comes 'in a future update'.
  Source: curl of the live privacy.html and support.html; GET /v1/apps/6769317103/appStoreVersions?filter[versionString]=1.9.2&include=appStoreReviewDetail; Shared/en.lproj/Localizable.strings:118
- If sync were switched on, two devices would produce two UserSettings rows, and the app takes whichever comes first with no sort or merge. That row holds cloud consent, credits and the trial-wallet flag.
  Source: Shared/Services/HistoryService.swift:324-333; Shared/Models/UserSettings.swift:48,58,63
- The Mac app carries no push entitlement. The file uses the iOS key `aps-environment`, and the signed 1.9.1 Mac archive has no aps key at all.
  Source: RoastMateMac/RoastMateMac.entitlements; `codesign -d --entitlements - --xml` on build/RoastMateMac-v191-b31.xcarchive
- diagnosticSignatures returned an empty list for every build that has the resource (1.0.0 to 1.9.2, iOS and macOS). Several builds return 404, including 1.9.2 (32) iOS. The endpoint covers only DISK_WRITES, HANGS and LAUNCHES, never crashes.
  Source: GET /v1/builds/{id}/diagnosticSignatures for the builds listed; Apple docs JSON for diagnosticsignature/attributes
- perfPowerMetrics is empty for the app and for 1.9.1 (31) iOS. It needs the Accept header application/vnd.apple.xcode-metrics+json, so A.get() gets a 406. betaFeedbackCrashSubmissions and betaFeedbackScreenshotSubmissions both total 0.
  Source: GET /v1/apps/6769317103/perfPowerMetrics, /v1/builds/6c7d2097-48b4-4df7-b364-22d9ca390c21/perfPowerMetrics, /v1/apps/6769317103/betaFeedbackCrashSubmissions, /betaFeedbackScreenshotSubmissions
- The existing analytics request lists 'App Crashes', 'App Crashes Expanded', 'Speech Framework Transcription Requests', 'Smart Buttons Usage' and 'Shortcuts Actions Usage', but each has 0 instances. App Sessions also returned nothing. No data does not mean no crashes.
  Source: GET /v1/analyticsReports/{id}/instances for 18 reports, ongoing and one-time requests
- Xcode's local product folders for this app hold only icons and Info.json, no crash logs. I did not open the Organizer window, so what it would show is unknown.
  Source: find ~/Library/Developer/Xcode/Products/yyh.roastmate.app* -maxdepth 4
- The app has no code that observes audio interruptions, route changes or engine configuration changes. The voice sheet does not watch scenePhase.
  Source: RoastMate/Sources/Features/Voice/*.swift, read in full
- Text spoken before an interruption survives by code reading: Stop still finalizes and returns lastText. What is lost is everything said afterwards, while the sheet still shows 'recording'. The same happens if the recognizer itself fails, because both backends swallow that error.
  Source: ModernSpeechBackend.swift:82-84 and 124-139; SpeechRecognitionBackend.swift:120-122; VoiceVentSheet.swift:71-74
- An interruption fix that only calls stop() would trap the user's words: 'Stop & use this' is disabled whenever isRecording is false.
  Source: RoastMate/Sources/Features/Voice/VoiceVentSheet.swift:98
- A voice transcript replaces whatever is already in the text box, so a second recording after a call wipes the first half.
  Source: RoastMate/Sources/Features/RoastGenerator/RoastGeneratorViewModel.swift:319-332
- Interruption notices with reason 'app was suspended' are not sent from iOS 16 on, so locking the screen or going Home needs its own handling. AVAudioSessionInterruptionNotification is deprecated at iOS 27 in favour of DidBecomeInactive.
  Source: iPhoneOS27.3.sdk AVFAudio.framework/Headers/AVAudioSessionTypes.h:229, 654-690
- AVAudioEngine stops itself when the input's sample rate or channel count changes, and posts its notification on an internal queue. The engine must not be released inside that handler.
  Source: iPhoneOS27.3.sdk AVFAudio.framework/Headers/AVAudioEngine.h:1036-1062
- Bluetooth microphones are never used: the session is .record with only .duckOthers and no Bluetooth option. Connecting AirPods should not change the input. Wired or USB microphones can.
  Source: RoastMate/Sources/Features/Voice/VoiceAudioSession.swift:36; inference from the category options, not measured
- The Sign in with Apple launch check does not have the voice crash's bug. In a scratch copy, Swift compiles that callback as @Sendable and hops to the main actor.
  Source: Shared/Services/AuthService.swift:73-92; swiftc -emit-silgen on a scratch snippet, iOS 27.3 SDK, Swift 6 mode
- The app contains no notification code (UNUserNotification), no MetricKit and no home-screen widget; the only widget is the Quick Vent control. Its only permitted background task identifier is Core Data's CloudKit one, which has nothing to do while the production schema is empty.
  Source: grep over RoastMate, RoastMateMac, RoastMateShare, RoastMateControls, Shared; RoastMate/Info.plist; RoastMateControls/Sources/RoastMateControlsBundle.swift
- Apple's reports show 0 purchases and 0 subscription events since 2026-11-02, so the SwiftUI purchase path introduced in 1.8.0 has no completed production purchase in this data.
  Source: asc_analytics.fetch of 'App Store Purchases Standard' and 'App Store Subscription Event Report Standard' since 2026-11-02; Shared/Services/StoreService.swift, comment above Purchaser
- The 12 first-time downloads still visible (11-23 to 12-20) were 8 on iOS 27.2, 3 on iOS 26.x (one an iPad) and 1 on macOS 26.3. None ran iOS 18 to 25.
  Source: asc 'App Downloads Standard' daily instances, de-duplicated
- Quick Vent has only unit tests of its router, no UI test. The flag is read on appear and when the scene becomes active; nothing watches it if the intent runs later than that.
  Source: RoastMateTests/LaunchRouterTests.swift; RootView.swift:47-66; RoastGeneratorView.swift:51-76; grep of RoastMateUITests
- The Mac menu bar's 'open window' button only activates the app; no openWindow call exists anywhere in the code.
  Source: RoastMateMac/Sources/MenuBar/MacMenuBarContent.swift:20-26; grep openWindow

Errors found in the docs:
- docs/PRIVACY_POLICY.md:127-135 (and :31): says history, settings and credit entries are mirrored to the user's iCloud and available on other devices. False in App Store builds: the production CloudKit schema has no app record types.
- metadata/review_notes.txt:89 and metadata/review_notes_asc_short.txt:50: 'iCLOUD SYNC IS ACTIVE'. False for the same reason, and it is in the reviewer notes of both 1.9.2 submissions now in review.
- Live privacy.html (section 3) and support.html ('sync automatically to your own iCloud private database'): false for the same reason.
- Shared/SharedModelContainer.swift:6-9: says cross-device sync flows through CloudKit's private database. True only of development builds.
- docs/PHASE_3_PLAN_2026-07.md:218: lists the CloudKit schema deployment as a step. It was never deployed to production.
- docs/PRIVACY_POLICY.md:141: says the app is rated 17+. 1.9.2 asks for 18+, and docs/evidence/2026-12-23-age-signal/README.md records the rating as 18+.
- RoastMateMac/RoastMateMac.entitlements: declares `aps-environment`, the iOS key. The signed 1.9.1 Mac archive has no push entitlement.
- RoastMate/Sources/Features/Voice/VoiceAudioSession.swift:7: 'Both speech backends must call this — neither did' is out of date; both call it now (ModernSpeechBackend.swift:98, SpeechRecognitionBackend.swift:91).
- docs/evidence/2026-12-26-voice-crash/README.md:50: listing a call, Siri and screen lock together hides that they need different handling. Per Apple's header, suspension sends no interruption notice from iOS 16 on, so an interruption observer alone would miss the screen lock.

## rewrite-quality

- 改成能發的 is free. rewriteAsSendable has no Pro or credit check. The paid on-device items are Savage, Pro styles, 3 versions and the simulator.
  Source: RoastMate/Sources/Features/RoastGenerator/RoastGeneratorViewModel.swift:266-313; Shared/en.lproj/Localizable.strings:167; docs/HANDOFF_v1.8_NEXT_SESSION.md:62; docs/DEV_PLAN_PRO_QUALITY_2026-11.md:93 ('free itself')
- Ordinary-draft damage (wrong person, garbled, invented), cand191 on macOS 27.3, one reader (me, not blind), excluding the money drafts r03, r08 and r11: zh_TW 86 calls, 3 curated, 19 damaged (23% of model texts); en 34 calls, 3 curated, 5 damaged (16%); ja 26 calls, 0 curated, 19 damaged (73%). Only 14 drafts, so the per-locale figures are rough.
  Source: Read from docs/evidence/2026-11-18-pro-bench/runs/os273_rewrite, os273_interleave_1/3/5-rw and os273_owner .jsonl. The 40 r02 rows of os273_owner are left out of the count; I read them and saw 7 「我的碗盤」 plus several nonsense endings.
- Japanese r09 (boss orders a fix by 8am) is wrong in 22 of 22 stored rewrites: 「直すと言いました」 / 「直すと言われた」 says the boss will fix it. No earlier count caught this; the wrong_owner list for r09 holds one unrelated phrase.
  Source: Counted 'r09 直すと言' over 18 stored run files; wrong_owner in docs/evidence/2026-11-18-pro-bench/inputs.json (r09)
- r12 says the user cancelled the dinner (「我前一個小時才取消」) in 6 of 22 stored rewrites: 5 on 27.2.1, 1 on 27.3. By its code, neither shipped check covers this.
  Source: Regex count over the stored runs; Shared/AI/RewriteOwnerCheck.swift, Shared/AI/RewriteLoanCheck.swift
- A Python port of the owner rule fires on 9 of my 43 damaged ordinary rewrites. I did not run the loan check on them.
  Source: Ad hoc script over the labelled rows, 2026-12-29
- zh-Hant and Japanese rewrites mostly retell the event and rarely ask for anything (keyword count, model texts): r02 1 of 119, r12 0 of 22, r04 2 of 22, o2 1 of 18, o3 3 of 19, o5 5 of 20; o1 is better at 12 of 20. English: r06 22 of 22, r07 13 of 22, but o4 2 of 20.
  Source: Regex count over 560 stored rewrites. The prompt already asks for 'what the user wants instead' (Shared/AI/PromptBuilder.swift:212).
- Loan-fix sealed set, all 21 drafts, readers' final labels (swapped + other damage): 1.9.1 37 of 103 model texts (ja 18/46, zh_TW 11/43, zh_CN 8/12, en 0/2); 1.9.2 candidate 36 of 102. Borrowed and no-loan drafts on 1.9.1: 4 of 22. The labels look lenient for Japanese (some g18 texts marked fine are garbled).
  Source: docs/evidence/2026-12-23-loan-fix/runs/gate1_verdicts.json, field 'final'
- After a bad draw, another draw of the same draft is fine 47% of the time (1.9.1) or 56% (candidate). 2 of 21 drafts on 1.9.1 and 1 of 21 on the candidate never gave a fine text.
  Source: Leave-one-out over the same labels, by draft
- There is no second try. The button disappears once a reply exists, and RewriteCoordinator returns nil if one is already paired.
  Source: RoastMate/Sources/Views/Components/RoastCard.swift:202; Shared/Services/RewriteCoordinator.swift:45-50
- A canned line is saved like a real rewrite, and GeneratedRoast has no provenance field. The 'your draft wasn't rewritten' banner is view state only, so reopening the session in History shows the canned line as 「可發送版」 with a Share button and no label.
  Source: RoastGeneratorViewModel.swift:292-301; Shared/Services/HistoryService.swift:72-93; Shared/Models/GeneratedRoast.swift:44-51; HistorySessionDetailView.swift:22,35-36,92; RoastCard.swift:174
- r08, a plain English 'you owe me $200, pay me back', returns the canned joke in 21 of 22 stored runs. The 12-01 probe found the rewrite fine and the threat judge wrong. It is specific to that draft: another English money draft (v13) came back as model text 2 of 2.
  Source: Stored runs excluding p3c; docs/evidence/2026-11-18-pro-bench/README.md:676-677; 2026-12-23-loan-fix/runs/dev_cand1.jsonl
- The draft card already sits directly above the rewrite, sorted by time, so side by side needs no work.
  Source: RoastGeneratorView.swift sortedResults / resultsSection
- Paid on-device output, 1.9.1: calls in which no version contains 你/妳/您/請 or you/your/please. Savage: en 43 of 108, zh_TW 13 of 108. Calm: en 39 of 108, zh_TW 33 of 108. Sharp: en 4 of 108, zh_TW 20 of 108. The word test overcounts: I read 18 such Savage calls and roughly a third of the zh ones could still be said to someone, almost none of the English ones.
  Source: docs/evidence/2026-11-18-pro-bench/runs/p1g1_cand_fixed.jsonl + p1g1_cand_unseen.jsonl
- This is not a regression. Versions addressing the reader on the fixed set, 1.8.0 / 1.9.0 / 1.9.1: zh_TW 44% / 60% / 59%, en 38% / 60% / 57%. No gate measured it, and I found no mention in the four plan and record files I searched. Japanese drops pronouns, so the word test is not valid there.
  Source: control180_sendable, q1g2_cand_fixed, p1g1_cand_fixed .jsonl; grep of the two PRO_QUALITY plans, the bench README and the handoff
- Likely cause: the model copies example shapes. An English Savage GOOD example is 'Seen in the group chat at nine. Three stories posted by ten.', and outputs read 'Seen at the dinner table at six…' and 'Noted in the hallway at seven…'. English Calm examples mostly open without 'you'. All three English Sharp examples say 'you', and Sharp's first version addresses the reader 93% of the time against 52% (Savage) and 49% (Calm).
  Source: Shared/AI/PromptBuilder.swift:516-560, 640-672; p1g1_cand runs. This is a correlation, not a tested cause.
- Tried on the rewrite and cut: a 'keep who did what' bullet, a who-lent line (pasted into the message), draft only (invents things), same-prompt or warmer redraw after a threat verdict, and judge rewording. Draft-first shipped only as the first loan redraw. The owner redraw passed its gate; the loan redraw shipped as unproven.
  Source: PromptBuilder.swift:186-194; docs/evidence/2026-12-23-loan-fix/README.md; docs/evidence/2026-11-18-pro-bench/README.md:274,669-687
- Guided generation is a poor fit. The repo's August note quotes Apple's docs saying permissive guardrails work only for generating a string, and default guardrails refused 6 of 6 real drafts. I could not re-read Apple's page today (it returned only a title).
  Source: evals/runs/2026-08-30-apple-fm-pcc-guardrail-veto.md, 'Policy read'; RoastEngine.swift doc comment on rewriteAsSendableDetailed
- Apple's Private Cloud Compute model is a public iOS/macOS 27 API. It needs an entitlement assigned to the account and Small Business Program membership, has daily limits, no API cost today, and a future fee for expanded access. Its init takes no guardrails. RoastMate's entitlements have no such key.
  Source: iPhoneOS27.3.sdk FoundationModels.swiftinterface:50-80; developer.apple.com/private-cloud-compute (read 2026-12-29); RoastMate/RoastMate.entitlements
- The app tells users the rewrite runs on Apple's on-device model and 'we never see that text'. A cloud rewrite would need new copy and new consent.
  Source: Shared/en.lproj/Localizable.strings:20,146

Errors found in the docs:
- docs/evidence/2026-12-17-owner-fix/README.md:64-65 says of the r02 and o1-o5 outputs 'Nothing new'. By my reading o5 is damaged in 6 of 10 model texts in each build (for example 「あなたの日用品が…」 for the laundry). The 0/49 and 0/50 on lines 10, 35 and 57 count only 'the thing became the user's', not whether the text is right.
- docs/evidence/2026-11-18-pro-bench/README.md baseline row 'owner errors on r01/r02 0/10' and inputs.json r09: the wrong_owner lists miss real role errors. r09 is wrong in 22 of 22 stored rewrites and r12 in 6 of 22, and neither was counted.
- evals/runs/2026-08-30-apple-fm-pcc-guardrail-veto.md:19 says permissive guardrails would apply to Private Cloud Compute. The SDK's PrivateCloudComputeLanguageModel init() takes no guardrails; docs/evidence/2026-10-27-v18-plan/lens-2-every-device.md already corrected this.
- The task text for this lens calls 改成能發的 a paid feature. The code has no Pro or credit check on it, and docs/HANDOFF_v1.8_NEXT_SESSION.md:62 says rewrites are free.

## store-funnel

- First-time downloads since 2026-11-05: 15 through 12-27. By territory: GB 3, TW 3, US 2, FR 2, NZ 2, NL 1, AU 1, HK 1. Weeks from 11-30: 4, 6, 2, then 0 for 12-21 to 12-27. No in-app purchase or subscription rows in Sales in that window.
  Source: Daily Sales reports pulled through 12-27 with scratch script SCRATCH/plan/store/sales.py (12-28 and 12-29 return 404)
- Interim payer read: 0 starts, 15 first-time units, 'VERDICT KILL (traffic-limited)', data reaches 2026-12-27.
  Source: python3 scripts/payer_read.py --from 2026-11-05 --to 2027-01-31, run 2026-12-29
- De-duplicated Discovery rows, 11-21 to 12-27: 1,066 impressions (1,017 search, 49 browse), 50 page views (36 search, 6 browse, 4 app referrer, 4 web referrer), 12 Gets and 6 Opens. Apple still holds only processing dates 11-24 to 12-28, so 11-05 to 11-20 now survives only in the 12-08 README.
  Source: scratch pull.py, using fetch() from scripts/asc_analytics.py
- Impressions stepped up on 11-30 and then faded: 12.8 a day for 11-21 to 11-29, 34.0 a day for 11-30 to 12-27, 27.7 a day over the last 14 days. Weekly from 11-23: 82, 292, 271, 213, 175.
  Source: an.json from pull.py, summed by date
- The step did not reach the target market. TW+HK+MO iPhone impressions were 1.67 a day before and 1.68 after, although 1.9.0 also changed the zh-Hant subtitle and keywords. English-fallback Desktop rose 1.9 to 12.9, US Desktop 0.8 to 4.8, English-fallback iPhone 0.7 to 3.3.
  Source: an.json grouped by territory and device; keyword change is git show 00e47d9
- Downloads were 3 in the 25 days before 1.9.0's text and 12 in the 28 days after (one-sided p = 0.029). Against all non-China downloads since 09-01 (18 in 90 days), p = 0.035. New keywords and two releases happened in the same four days, so the cause is not isolated. The 10-31 and 11-05 releases brought no such rise.
  Source: sales.json, conditional binomial test
- Conversion by device, 11-21 to 12-27 (impressions / page views / Gets): iPhone 290 / 41 / 10, iPad 198 / 7 / 1, Mac 578 / 2 / 1. TW iPhone 45 / 10 / 3. JP iPhone 93 / 11 / 0; at the iPhone average rate, 0 of 93 has a probability of about 0.04. Some JP page views are probably the owner's.
  Source: an.json; Gets are Tap rows with Engagement Type 'Get'
- 79 of 578 Mac impressions, 18 of 290 iPhone and 20 of 198 iPad came from systems too old to install the app.
  Source: an.json, Platform Version column
- Rank baseline for TW iPhone (iTunes Search API, a proxy for App Store search). Useful positions only on thin terms: 婆媳 4/17, 吐苦水 9/10, 罵人 12/41, 吵架 AI 17/51, 抱怨 27/35, 渣男 29/121. Deep: 吵架 114/169, 回嗆 125/161, 吐槽 77/149. Not found in the results: 職場, 主管, 室友, 委屈, 情緒, 嗆聲, 神回覆, 爆氣, 奧客.
  Source: scratch rank.py, 2026-12-29, output SCRATCH/plan/store/rank.tsv
- Rank baseline, US iPhone: only retort 4/7 and clapback 59/61. All five words added in 1.9.0 (insult, boss, toxic, coworker, angry) were not found. US Mac: comeback 2/3, insult 3/5, roast 4/21, toxic 9/13, angry 35/40. JP iPhone: 言い返す 2/2, 仕返し 9/13, 嫌味 10/34, 反論 11/19, ムカつく 20/27; オンデバイス, 上司, 職場, 愚痴 and 返信 not found.
  Source: rank.tsv
- Live 1.9.1 (macOS read directly) and pending 1.9.2 on both platforms have identical description, keywords and promotional text in all four locales, and the repo files match the iOS 1.9.2 text exactly. There are 0 reviews, 0 custom product pages, 0 experiments and 0 in-app events.
  Source: scratch listing.py, compared with metadata/*/*.txt
- Name lengths of 30 allowed: zh-Hant 幫你罵 (3), zh-Hans 帮你骂 (3), en-US and ja 'RoastMate AI' (12). Keyword use of 100: en-US 100, zh-Hant 88, ja 77, zh-Hans 48.
  Source: listing.json
- I found no false claim in the four descriptions against the code: 24 styles (16 Pro, 8 free), 22 samples (5 zh-Hant), 10 starter credits plus 2 a day for 7 days, free history capped at 30, menu bar extra, share extension, Control Center button, App Shortcuts. The yearly 7-day trial is live in 175 territories; the app is sold in 174, with only China off.
  Source: Shared/Resources/StylePresets.json and SampleRoasts.json; Shared/Services/CreditCatalog.swift:29-38; HistoryService.swift:95-96; RoastMateApp.swift:47; GenerateRoastIntent.swift:114; scratch offers.py
- Omissions in the descriptions: voice input appears in no locale; the 18+ rule is only in What's New; the Control Center button is only in zh-Hant; the zh-Hans roommate group is only in that locale's privacy paragraph; the en-US yearly trial is only in the promotional text and product description.
  Source: grep over metadata/*/description.txt and promotional_text.txt
- The app itself is wrong about samples: its button says 'Browse 17 sample situations' in all four languages (checked en, zh-Hant, zh-Hans, ja), while the gallery shows all 22 and the listing says 22.
  Source: Shared/en.lproj, zh-Hant.lproj, zh-Hans.lproj and ja.lproj Localizable.strings:313; SampleGalleryView.swift:9; ExploreView.swift:88
- iPhone screenshot 4 (Settings) in en, zh-Hant and ja shows an 'Echoes Feral on the cloud' switch that the app now shows only in Simplified Chinese. Screenshot 3 shows '17 sample situations'. The iPhone sets date from the 2026-10-20 commit.
  Source: metadata/screenshots/*/iPhone_17_Pro_Max/03 and 04, md5-matched to App Store Connect; SettingsView.swift:62-67; git log 5e2b81e
- The live zh-Hans Mac set includes a Feral output with strong profanity (「你他妈…」). The project's own test says store screenshots must be 4+ under App Review 2.3.8, but it checks only the iPhone fixtures.
  Source: metadata/screenshots/mac screenshots /中文/asc_2880x1800/Screenshot 2026-05-15 at 9.39.55 PM.png, md5-matched to App Store Connect; RoastMateTests/StoreCopyTests.swift:256-262
- The Mac Settings screenshots (en-US and zh-Hans) say switching cloud off gives gentler local vent output. The current listing says curated examples are shown instead. They also show the Echoes-era wording and old name for the cloud switch.
  Source: Screenshot 2026-05-15 at 10.26.57 PM.png and 9.37.46 PM.png, compared with metadata/en-US/description.txt
- The en-US Mac set is three shots with no generated text at all: an empty form, the styles list and Settings, each a small window on a black desktop. zh-Hant and ja have no Mac set.
  Source: listing.json and metadata/screenshots/mac screenshots /English/
- Text and screenshots cannot be edited while 1.9.2 is WAITING_FOR_REVIEW. Promotional text can still change on a live version. Apple's standalone Asset Library submissions cover creative assets on iOS and iPadOS 27 or later; I found no Apple statement that default screenshots can be swapped on a live version.
  Source: scripts/asc_product_page.py header; https://developer.apple.com/help/app-store-connect/manage-app-information/manage-your-app-store-assets (page read only in part)
- At about 2-3 downloads a week, a change needs to raise downloads roughly 1.6-1.8x to be seen in 8 weeks with 80% power. On Mac (2 downloads in 28 days), 6 or more in the next 28 days would be needed (p = 0.017).
  Source: Poisson calculation on sales.json
- HEAD moved during this read from 44fd413 to 410b5ab, a commit by the main session.
  Source: git log --oneline -3

Errors found in the docs:
- Task briefing: 'share_card_enabled stays off' is false. research/web/roastmate-config.json and the live Pages copy both say true; RemoteConfig.swift:120 and docs/HANDOFF_v1.8_NEXT_SESSION.md:1058 record it as on since 2026-10-23. The memory line 'don't flip share_card_enabled' is outdated too.
- Task briefing: the final read is described as '1 start or fewer' likely; as measured on 12-29 it is 0 starts and 15 downloads. HEAD is also no longer 44fd413 but 410b5ab.
- docs/evidence/2026-12-08-store-funnel/README.md, 'Product page views from search: 25, and none became a Get': true for its window, outdated now. The TW downloads of 12-14 and 12-20 are recorded as App Store search, Product page.
- docs/evidence/2026-12-08-store-funnel/README.md, 'Update 12-17', treats 1.9.0's new zh-Hant subtitle and keywords as a possible cause of the rise. TW/HK/MO iPhone impressions did not change (1.67 to 1.68 a day); the rise was in English-fallback and Mac traffic.
- docs/evidence/2026-12-08-store-funnel/three-lenses.json (search-ctr) says TW iPhone 'already converts about 30%'. That counts page views as conversions; Gets per impression were 3 of 45, about 7%.
- docs/DEV_PLAN_v1.9_2026-11.md:219 records the claim 'TW indexes en-US too'. Apple's localization table lists Traditional Chinese and English (U.K.) for Taiwan, not English (US). The page does not mention search indexing, so that part stays unverified.
- Shared/*/Localizable.strings:313 (user-visible, not a doc) says 17 sample situations; Shared/Resources/SampleRoasts.json has 22 and the store descriptions say 22.

## calendar

- 1.9.2 is WAITING_FOR_REVIEW on both iOS and macOS, released automatically after approval. The app-level record in review has sharedLocation=false, datingAndRelationships=false, ageAssurance=true. The live record still has both new answers empty and ageAssurance=false.
  Source: App Store Connect API GET /v1/apps/6769317103/appStoreVersions, /appInfos and /ageRatingDeclaration, run 2026-12-29
- There is one in-review app-level record, not one per platform. So approval of either platform probably makes the two answers live. This is an inference; I did not find Apple stating it.
  Source: Same API read: appInfo 009c22cd READY_FOR_DISTRIBUTION, 48eed9e6 WAITING_FOR_REVIEW
- Age-rating deadline: Apple says all apps must have the two declarations completed by 2027-01-12, and gives no consequence. For the previous questionnaire (2026-01-31) the stated consequence was only an interruption when submitting updates, not removal.
  Source: https://developer.apple.com/news/?id=yxkh08us ; https://developer.apple.com/news/upcoming-requirements/ (item 'Age Rating Updates')
- California, operative 2027-01-01: a developer shall request a signal 'when the application is downloaded onto, and launched from, a particular device' (1798.501(d)(1)(A)). Periodic later requests are not prohibited (1798.504(i)), and a request at every login is not required (1798.504(h)).
  Source: AB 1856, Chapter 184, approved 2026-09-10: https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202520260AB1856 (opened in the Browser pane; curl gets 403)
- California also says: an entity 'shall not prompt the user to change the user's age information' (1798.501(d)(1)(B)), and a person shall not request a signal if not required to by this title or other law (1798.501(e)).
  Source: Same statute text
- California, copies downloaded before 2027-01-01 of an app updated on or after 2026-01-01: the developer must request a signal before 2027-07-01 (1798.502(b)). Penalties are up to $2,500 (negligent) or $7,500 (intentional) per affected child, in Attorney General actions only. Developers acting in good faith are not liable for an erroneous signal (1798.503).
  Source: Same statute text
- I found no delay, lawsuit or injunction against AB 1043/1856. A November law-firm survey also reports none.
  Source: Web searches 2026-12-29; https://www.privacyworld.blog/2026/11/app-store-age-verification-laws-your-questions-answered-updated/
- Apple posted about California on 2026-12-23. Developers 'can use the Declared Age Range API to obtain a user's age category'. For accounts created from 2027-01-01 it is shared automatically on request, and needs iOS, iPadOS or macOS 27.3 or later. An 18+ app must still ask where the law requires it. App Review does not change.
  Source: https://developer.apple.com/support/age-assurance/ linked from https://developer.apple.com/news/age-assurance-frameworks-and-updates
- What 1.9.2 does: after the 18+ confirmation it asks once per app version on the US store or where Apple flags it as required, and at every launch while blocked. Only a shared range under 18 blocks.
  Source: Shared/Services/AgeGate.swift:35-52; RoastMate/Sources/App/AgeSignalGate.swift:85-133
- Texas: in force since 2026-06-04 under a Fifth Circuit stay. I found no newer ruling. Apple's page says the Texas age category needs iOS 27.4 or later. The app already makes the call, so nothing is left to do.
  Source: https://developer.apple.com/support/age-assurance/ ; https://www.ca5.uscourts.gov/opinions/pub/26/26-50001-CV0.pdf (search result, not opened)
- Utah: developer duties begin 2027-05-06. A developer requests age category at download, and may request it 'no more than once during each 12-month period' to verify accuracy. It covers phones and tablets, not Macs. According to the law-firm survey, private suits can target app stores, not developers.
  Source: https://le.utah.gov/xcode/Title13/Chapter76/13-76-S202.html ; https://le.utah.gov/~2026/bills/static/HB0498.html ; privacyworld.blog article above
- Alabama: takes effect 2027-01-01, but Apple is pausing its rollout because rule-making is pending. The CCIA lawsuit is paused until rules are adopted; comments to the state close 01-08. The article does not say enforcement is paused.
  Source: https://developer.apple.com/support/age-assurance/ ; https://www.fox10tv.com/2026/11/19/alabama-ag-asks-input-app-store-age-verification-rules-amid-lawsuit/
- Louisiana: 2027-07-01, outside this window. Apple lists it only as 'Coming soon'. I did not read the statute itself.
  Source: privacyworld.blog article above; https://developer.apple.com/support/age-assurance/
- From April 2027 (no day given), iOS uploads need the iOS 27 SDK and a target of iOS 15 or later. The repo targets iOS 18.0 and this Mac builds with Xcode 27.3, so this is met.
  Source: https://developer.apple.com/app-store/submitting/ ; project.yml:9-10; xcodebuild -version = 27.3 (27C47)
- iPhone Duo screenshots from April 2027: Apple's pages differ. The specification says any app using the iOS 27.1 SDK or later; the news post says any app submitted. With Xcode 27.3 both apply to this app. Sizes: 1398x2034 (outer) and 2007x2853 (inner).
  Source: https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications ; https://developer.apple.com/news/?id=kkphp5qo
- This Mac has no runtime that can show iPhone Duo: installed are iOS 18.5, iOS 27.0 and watchOS 27.2. 18 GB is free, under the 30 GB rule for booting a simulator. The screenshot scripts contain no Duo size.
  Source: xcrun simctl list runtimes; df -h /; grep in scripts/*.py and scripts/*.sh
- iOS/macOS 27.3.1 shipped 2026-12-21 and is reported as security fixes plus a Private Relay fix. I found no mention of a model, guardrail or speech change.
  Source: https://developer.apple.com/news/releases/ ; https://9to5mac.com/2026/12/21/apple-releases-ios-27-3-1-for-iphone-heres-whats-new/ (search result)
- 27.4 is at beta 1 v2. Its release notes list one change: the system no longer fetches missing intermediate certificates. They say nothing about Foundation Models, guardrails or speech, but Apple's notes are not proof that the model is unchanged. Press guesses at release are late January to February.
  Source: developer.apple.com release-notes JSON for ios-ipados-27_4 and macos-27_4; https://developer.apple.com/news/releases/
- The 27.4 certificate change does not affect the app: the Worker host and the GitHub Pages host both send their intermediate certificates and verify.
  Source: openssl s_client -showcerts against roastmate-vent.yyyyy-yeyuhe.workers.dev and jasonyeyuhe.github.io, 2026-12-29
- App Store Connect accepts Xcode 27.3 since 2026-12-14. I found no published notice about 27.4 uploads in the part of the page I read.
  Source: https://developer.apple.com/help/app-store-connect/release-notes/
- The team has three Apple Distribution certificates, expiring 2027-05-09, 2027-05-13 and 2027-12-26, and two Mac Installer certificates, expiring 2027-05-22 and 2027-12-26. This Mac's keychain holds only the 05-13 distribution certificate.
  Source: App Store Connect API GET /v1/certificates; security find-certificate on login.keychain-db
- An expired distribution certificate does not affect live apps while the membership is valid; it only stops new uploads signed with it. The build script passes -allowProvisioningUpdates, so Xcode should fetch or create a new one.
  Source: https://developer.apple.com/support/certificates/ ; scripts/build-upload-asc.sh:42-45
- The Developer Program License Agreement was revised 2026-10-13 and asks for acceptance; no deadline is stated. Builds were uploaded and submitted on 12-24 to 12-26 and API reads work today, so nothing is blocked now. Whether it is accepted is visible only in Jason's account.
  Source: https://developer.apple.com/news/?id=17mwd36z ; docs/HANDOFF_v1.8_NEXT_SESSION.md
- From 2027-01-01 App Store software and SaaS are subject to California sales tax. US customers may pay more; proceeds and displayed prices do not change.
  Source: https://developer.apple.com/news/?id=4o5ie73a
- Neither cloud model has a retirement date: expiration_date is null for qwen/qwen3-30b-a3b-instruct-2507 and qwen/qwen3-next-80b-a3b-instruct. The same field is filled for 21 other models, so OpenRouter does use it.
  Source: GET https://openrouter.ai/api/v1/models, 2026-12-29; cloud-worker/wrangler.toml:21,31
- Each model is down to two providers: SiliconFlow and Chutes for the primary, DeepInfra and Parasail for the fallback. All showed 100% uptime in the last 30 minutes.
  Source: GET https://openrouter.ai/api/v1/models/<id>/endpoints, 2026-12-29
- If the primary id disappears, OpenRouter rejects the whole list and the Worker retries with the fallback alone. If both fail, it refunds the daily allowance and returns 502. The Groq hop is off.
  Source: cloud-worker/src/routing.js:40-48; cloud-worker/src/index.js:400-452; cloud-worker/wrangler.toml:36
- OpenRouter reserves the right to expire unused credits 365 days after purchase. The $10 was bought before 2026-09-24; the exact date is not in the repo. The weekly balance check alerts below $2.
  Source: https://openrouter.ai/terms section 4.2 (updated 2026-08-31); ~/Documents/RoastMate-research/openrouter-balance-log.tsv; scripts/openrouter-balance.sh
- The Apple Developer Program renewal date is not recorded in the credits ledger. Live apps depend on a valid membership.
  Source: ~/.claude/shared/credits.md:60; https://developer.apple.com/support/certificates/

Errors found in the docs:
- docs/evidence/2026-12-23-maintenance/README.md:47 says the statute text could not be opened and Apple has not posted about California. Apple's page dated 2026-12-23 covers California and names the API, and the chaptered AB 1856 text opens in a real browser.
- Shared/Services/AgeGate.swift:38 says Apple has published nothing about California. False since 2026-12-23. The second half of the comment, that isEligibleForAgeFeatures is false on macOS, still matches Apple's documentation.
- docs/evidence/2026-12-23-maintenance/README.md:33 calls 2027-05-13 the date 'this team's Apple Distribution certificate expires'. The team has three, expiring 05-09, 05-13 and 2027-12-26; only the one in this Mac's keychain expires 05-13. Two Mac Installer certificates (2027-05-22 and 2027-12-26) are not mentioned.
- docs/evidence/2026-12-23-maintenance/README.md:32 limits the iPhone Duo screenshot rule to apps built with SDK 27.1 or later. That matches Apple's specification page, but Apple's news post says any app submitted from April 2027. The conflict is not noted.
- cloud-worker/wrangler.toml:28 cites 5 healthy providers for the fallback model on 2026-10-07. On 2026-12-29 the API lists four endpoints from two providers, DeepInfra and Parasail.
- docs/HANDOFF_v1.8_NEXT_SESSION.md:71 states as fact that the age answers only count once 1.9.2 is live. Apple says only that the declarations must be 'completed' by 01-12 and gives no consequence. Treat it as a cautious assumption.
- ~/.claude/shared/credits.md:110 lists the primary model at $0.0481 in and $0.1930 out per million tokens. The API now shows $0.09 and $0.30. Its open question about auto-top-up was answered on 2026-09-28: off (docs/HANDOFF_v1.6_NEXT_SESSION.md:231).

## money-path

- Live prices, monthly / yearly: TW NT$90 / 690, US $2.99 / 19.99, JP ¥500 / 3,000, HK 22 / 148, GB 2.99 / 19.99. The yearly saving against 12 monthly payments is 36% in TW, 44% in US and 50% in JP. The paywall shows only '≈ X a month', with no saving.
  Source: ASC API GET 2026-12-29 (scratchpad plan/paid/prices.py); PaywallView.swift:396-401
- Credit packs 10/70/160/380 cost TW NT$20/90/190/390, US $0.49/2.99/5.99/11.99, JP ¥100/500/1000/2000. In all three stores 70 credits cost exactly one month of Pro. The 'Best value' badge sits on the 380 pack, which costs over four months of Pro.
  Source: ASC API GET 2026-12-29; CreditCatalog.swift:71; PaywallView.swift:197-209
- The 1-week free trial exists on Yearly in 175 territories and on Monthly in none. There are no win-back or promotional offers.
  Source: ASC API GET introductoryOffers, winBackOffers, promotionalOffers 2026-12-29 (scratchpad plan/paid/more.py)
- The trial line is hard-coded to a yearly price in all four languages ('then %2$@ a year', 之後每年, 年額), and the code shows it for any plan with a free-trial offer. A Monthly trial added only in App Store Connect would make 1.8.0 and later show 'then NT$90 a year'.
  Source: Shared/*.lproj/Localizable.strings:185; PaywallView.swift:111-115, 386-393
- A free user has 10 seeded credits plus 2 free generations a day for 7 days, up to 24 in the first week. Someone who uses the app once or twice never meets the out-of-credits paywall.
  Source: CreditCatalog.swift:29,34,38; UserSettings.swift:400-404
- The paywall opens from: a locked style chip, a locked intensity chip, Generate with a locked selection, Generate with an empty wallet, the preview's Unlock button, the two Settings buttons, and automatically on opening the argument simulator. It is not part of onboarding or the Mac menu bar.
  Source: RoastGeneratorView.swift:272-274, 319-348, 386-389, 500-503; SettingsView.swift:154-163; ArgumentSimulatorView.swift:39-46; MacMenuBarContent.swift
- The one free 痛罵 preview is offered only after a Vent the cloud wrote, once per iCloud account, and its card is drawn only in the results state. With Apple's on-device model the default intensity is Sharp, so users who never pick Vent never see it.
  Source: ProPreview.swift:18-21; Intensity.swift:33-35; RoastGeneratorViewModel.swift:234-240; RoastGeneratorView.swift:403-448
- Tapping a plan or pack gives no feedback and does not disable the rows. A second tap starts a second purchase task. The paywall's Restore button also shows no progress.
  Source: PaywallView.swift:53-57, 374-382
- If products fail to load (offline or a store error), the error is only logged and both sections say 'Loading…' with no retry until the sheet is reopened.
  Source: StoreService.swift:84-86; PaywallView.swift:182-183, 247-248, 444-450
- Restore in Settings ignores its result: a buyer with nothing to restore, or a failed restore, sees nothing. The alert text already exists in four languages.
  Source: SettingsView.swift:167-169; StoreService.swift:351-363
- After a verified Pro purchase the app relies only on Transaction.currentEntitlements to turn Pro on, and '.purchased' shows no message. If that list lagged, the buyer would see nothing. This is inferred from the code and has not been observed.
  Source: StoreService.swift:109-115, 226-236, 329-334
- The simulator opens the paywall at once for a free user. After they close it, Start stays disabled because of '|| !isPro', with no explanation. Only leaving and re-entering shows the paywall again.
  Source: ArgumentSimulatorView.swift:39-46, 129-131
- What is sold is stated per device class: header, Savage row, monthly row and success alert all switch when there is no on-device model. One line does not switch: paywall.pro.subtitle still promises Savage 'plus every style' there. On a phone without Apple's model only Feral, styles in Feral/Vent, no credits and unlimited history are real, and the header says so.
  Source: PaywallView.swift:99-101, 132-134, 239, 280-282; PlanCopy.swift:20-31; docs/evidence/2026-10-27-v18-plan/release-1.8.0/ios27-A2-paywall-curated-en.png
- Family Sharing is off for both subscriptions and all four packs, and I found no paywall text that claims it. Nothing to fix.
  Source: ASC API GET 2026-12-29 (familySharable False on every product)
- Billing Grace Period is on: 16 days, all renewals. During grace the app should keep Pro through StoreKit, but the Worker rejects the past expiresDate with 403 and the client falls back to the free lane (30 a day instead of 200). Nobody would notice.
  Source: ASC API GET subscriptionGracePeriod; cloud-worker/src/auth.js:79-82; CloudVentClient.swift:62-65; wrangler.toml:99,104
- The Worker uses the lane only for quotas. It does not gate Feral or Pro styles by lane. A wrong device clock costs at most an extra auth call or one retry.
  Source: cloud-worker/src/index.js:197-238, 529; cloud-worker/src/lane.js; CloudVentClient.swift:62-79
- The current purchase call (SwiftUI PurchaseAction) entered in commit f29e666 on 2026-11-03 and has been live on iOS since 11-05. No subscription start or purchase has been recorded since, so its evidence is StoreKit test sessions and App Review, not a real sale.
  Source: git log -S purchaseAction -- PaywallView.swift; STATE in the task; docs/evidence/2026-12-08-store-funnel/README.md (Update 12-23)
- Both subscribers ever bought Monthly at full price on download day. One credit pack (10 credits, CN) was ever sold.
  Source: docs/DEV_PLAN_v1.8_2026-11.md:63-74; docs/DEV_PLAN_v1.7_2026-10.md section 0
- None of the 11 first-time iPhone downloads in Apple's last ~35 days of reports (as of 12-25) was on iOS 18, so the slow iOS 18 purchase start seen in simulators has touched no recent downloader.
  Source: docs/evidence/2026-12-23-age-signal/README.md, section 2026-12-25
- The Lifetime Pro client edit points in the v1.9 plan still match today's lines: 14-15, 75, 77, 230-231, 256-257.
  Source: Shared/Services/StoreService.swift

Errors found in the docs:
- docs/DEV_PLAN_v1.9_2026-11.md:133 lists PurchaseHandoff.swift plan ordering as work for Lifetime Pro. Not needed: PaywallGate.sortedPlanIDs (PurchaseHandoff.swift:55-60) already gives yearly, lifetime, monthly.
- docs/DEV_PLAN_v1.9_2026-11.md:135-143 presents the Worker auth branch and a production deploy as part of the Lifetime Pro scope. It is optional: without it a lifetime buyer uses the free lane (30 a day) and keeps Feral and Pro styles (CloudVentClient.swift:62-65; no lane gate in cloud-worker/src/index.js). docs/NEXT_PHASE_PLAN_2026-11.md section 4 already says so.
- docs/DEV_PLAN_v1.9_2026-11.md:149-150 leaves 'must a first non-consumable ship with a binary' as UNVERIFIED. The question is moot: today's app never requests that product id, so a new binary is needed in any case.
- Shared/Services/PlanCopy.swift:5-7 and docs/DEV_PLAN_v1.8_2026-11.md:83-85 say the App Store Connect subscription texts still promise 'Unlimited generations'. Read 2026-12-29: all eight texts now say 'Feral, Savage and all styles. No credits.' or its translation, state APPROVED.
- docs/DISTRIBUTION_KIT_v1.md:1822 says 24 styles, 14 Pro-gated. Shared/Resources/StylePresets.json has 16 Pro and 8 free.
- RoastMate/Sources/Features/Paywall/PaywallView.swift:16-18 says the paywall fires only when the user reaches for a generation or taps a Pro-only capability. ArgumentSimulatorView.swift:39-46 opens it automatically when the screen appears.

## housekeeping

- main is an ancestor of the working branch: 0 commits ahead, 334 behind (at 44fd413), last commit 2026-05-16. All 7 other local branches are also fully merged into the working branch. main has no branch protection.
  Source: git rev-list --left-right --count main...HEAD; git merge-base --is-ancestor <branch> HEAD; gh api repos/JasonYeYuhe/RoastMate-iOS/branches/main/protection (404)
- Neither GitHub workflow depends on a branch name; both use branches ['**'] with a path filter. Manual start is not offered because main has no .github directory.
  Source: .github/workflows/mirror-research-form-to-pages.yml (trigger comment and on: block); .github/workflows/older-ios-check.yml header
- The six files the Pages mirror publishes are byte-identical to the live site today, so a mirror run triggered by updating main would commit nothing.
  Source: curl of each file from jasonyeyuhe.github.io/RoastMate compared with research/web via cmp, 2026-12-29
- share_card_enabled is true both in the repo and on the live site, since commit 276502c on 2026-10-23. It gates only the QR and find-us badge; share_card_visible gates the card itself.
  Source: research/web/roastmate-config.json; live curl; git log -- research/web; Shared/Services/RemoteConfig.swift:80-122
- The scheduled final payer read refuses to write unless the branch is feature/v1.4-track-b, the handoff file is clean and nothing is unpushed. It inserts its record above the first '## Update' line of docs/HANDOFF_v1.8_NEXT_SESSION.md and reads that file's 'Update 2026-11-15' section.
  Source: ~/.claude/scheduled-tasks/roastmate-final-read-0131/SKILL.md steps 1, 4, 5
- Mac unit tests now have a committed script. The one complete set of results I saw (554 tests, 2 failures) came from a copy into which another agent had planted a fault in MicBufferConverter (sampleRate > 90000), and the script's checks caught it. The other failure is the expected iPhone-wording test. I did not see a clean run of the script myself. The commit was not pushed when I looked.
  Source: scripts/mac-unit-tests.sh; ~/Library/Caches/RoastMate-build/mac-tests/shard-*.log and failed.txt; diff of the cached copy against Shared/Services/MicBufferConverter.swift; git status -sb (ahead 1)
- The Older iOS check ends as 'failure' even when the app is fine. In the three runs I opened (12-25 and 12-26), the only failing jobs were unit-18.5 and unit-18.5-live. In the latest run 554 tests ran with 2 failed assertions; the records name one test, testCatchesBareTwoCharChineseName, which 1.9.1 fails too.
  Source: gh run view 51921178343, 51915025417, 51745316601; RoastMateTests/ShareCardTests.swift:344; docs/evidence/2026-12-26-voice-crash/README.md:67
- GitHub's xcode-27 runner can boot iOS 27.2 simulators and run this app's UI test there. The last two older-iOS runs took 21 and 27 minutes and billed 0 ms, because the repo is public.
  Source: gh run view 51913817579 (iphone-27.2 success); gh api actions/runs/<id>/timing; branch origin/ci/launch-ios27
- Free disk is 18 GB; the Trash holds 19,777 MB. Emptying it should give roughly 37 GB, above the 30 GB simulator rule, unless a local snapshot keeps the space.
  Source: df -h /System/Volumes/Data; du -sm ~/.Trash; tmutil listlocalsnapshots /
- All five untracked '* 2.*' source files are byte-identical to blobs already in git history, so nothing unique is lost by trashing them. style_voice 2.js is identical to the current file; the other four are older versions. project.yml excludes '* 2.*' from every target that compiles Shared.
  Source: git hash-object + git log --all --find-object for each file; project.yml sources/excludes
- There are 12 ignored 'RoastMate N.xcodeproj' copies (2 to 13), about 250 KB each. Eleven of the project files exist in history; number 4 does not, but it is generated by xcodegen. The newest was created 2026-10-31, and the newest .git/index conflict copy is from 2026-11-03, so iCloud has made none that I can find in eight weeks.
  Source: stat, git hash-object, git log --find-object; ls -la .git
- build/RoastMate 7 and 8.xcarchive are the only iOS archives in build/ for 1.7.2 (26) and 1.7.3 (27); numbers 2 to 6 are the only ones for 1.2.0 to 1.4.0. The RoastMateMac numbered ones are the same case. No archive of 1.5.0 (21) exists in build/ or in Xcode's Archives folder.
  Source: PlistBuddy on build/*.xcarchive/Info.plist; bundle ids in ~/Library/Developer/Xcode/Archives
- build-upload-asc.sh hard-codes PROJECT_DIR to the main checkout and deletes and rewrites a fixed archive name. Run from a worktree, it would archive and upload the main checkout's code. The two py scripts take app id and key as arguments with correct defaults.
  Source: scripts/build-upload-asc.sh PROJECT_DIR, ARCHIVE_PATH and rm -rf lines; scripts/asc_bind_version.py:88-97; scripts/asc_submit_review.py:55-61
- The repo is public. README.md, the same on main and on the working branch, says 'No third-party AI service, no network requests, no data collection'. Vent goes to a Worker that calls OpenRouter.
  Source: README.md:3-6; git diff main HEAD -- README.md (empty); gh api repos/JasonYeYuhe/RoastMate-iOS; cloud-worker/wrangler.toml
- docs/SHIP_HANDOFF.md:26 contains Jason's phone number in the public repo, on main as well as the working branch.
  Source: git grep; gh api contents/docs/SHIP_HANDOFF.md?ref=main; git show main:docs/SHIP_HANDOFF.md
- RoastMateWatch is 179 lines of Swift, is embedded in no shipped app, and is built on every preflight. Its source last changed 2026-05-27.
  Source: wc -l RoastMateWatch/Sources; project.yml comment 'NOT LISTED, DELIBERATELY UNRESOLVED'; scripts/preflight.sh:209,251; git log -- RoastMateWatch/Sources
- No commit since 2026-11-05 touched the Echoes, ShareCard or Watch files listed in the command.
  Source: git log --since=2026-11-05 -- RoastMateWatch Shared/AI/Echoes* RoastMate/Sources/Features/Echoes RoastMate/Sources/Features/ShareCard Shared/Services/ShareCard*
- The five files CLAUDE.md tells a session to read first total 227,599 bytes.
  Source: wc -c on the five files

Errors found in the docs:
- This task's brief ('share_card_enabled stays off') and the agent memory (project_phase2_distribution.md:80 and MEMORY.md, 'don't flip share_card_enabled'): false or superseded. It is true in research/web/roastmate-config.json and live since 2026-10-23, by Jason's decision (docs/HANDOFF_v1.8_NEXT_SESSION.md:1058).
- docs/DISTRIBUTION_KIT_v1.md:141 and :1390 say share_card_enabled is false and should stay so: superseded on 2026-10-23.
- README.md:3-6 (public): 'No third-party AI service, no network requests, no data collection' is false; Vent and Feral go through a Worker to OpenRouter.
- README.md:38: the watchOS to iPhone Handoff row is marked done, but no shipped app contains the Watch app (project.yml, comment above the RoastMate scheme).
- README.md:13-30: says the project is in week 9 of 10 before launch, with 30 tests; it is live at 1.9.1 with 554 tests.
- CLAUDE.md:4-10: calls 1.9.1 the plan being executed with 'submit 12-11'; 1.9.1 has been live since 2026-12-03.
- CLAUDE.md:11: '1.9.0, now live'; 1.9.1 replaced it.
- CLAUDE.md:26: tells agents to delete iOS 18.5 devices after use; the global rule says agents never delete a simulator.
- docs/HANDOFF_v1.8_NEXT_SESSION.md:96-97: 'The Trash is empty' (written 12-24); it holds 19.3 GB on 12-29.
- docs/HANDOFF_v1.8_NEXT_SESSION.md:1005-1013: the Status section gives 1.7.2 (26) as live and HEAD b737392.
- docs/HANDOFF_v1.8_NEXT_SESSION.md:1067-1147: 'Your job' and 'First three steps' describe the finished 1.8.0 work.
- docs/HANDOFF_v1.8_NEXT_SESSION.md:311-312: says the Mac test package lives only in a scratchpad; since 410b5ab it is scripts/mac-unit-tests.sh.
