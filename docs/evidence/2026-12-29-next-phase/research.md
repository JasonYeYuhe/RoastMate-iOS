# Research for the 1.9.3 plan (2026-12-29)

Seven read-only agents, then two that tried to refute them (`>>` lines). Machine output, shortened. Where it disagrees with the plan, the plan is right.


######### first-session 18 facts
The most helpful single change is to make every example tile on the first screen lead to a real answer, with the free Vent chip visible. Today the example tiles, the easy way in without typing, mostly fail:
- On a phone without Apple's model, all 10 scenario tiles switch the user from Vent to Sharp or Composed. The result is one of five canned lines. 1.7.1 fixed this for samples but missed scenarios.
- For a free Taiwanese user, all five "試試範例" samples use Pro styles, so Generate opens the paywall. In English the first sample does the same.
- Vent, which the store page tells people to start with, is chip 5 of 5, off-screen behind two locked Pro chips. Without the model it is the default, so no chip looks selected.

Steps to the first output:
- Every platform: 4 onboarding pages (4 taps), then input and Generate.
- US store on iOS/macOS 26+: Apple's age request is added.
- No model: the cloud consent sheet is added.
- A new user has 2 free uses today plus 10 credits, so credits never block.

This is one small binary (items 1-3, plus 4-6 as riders), not a wave. At 1-2 downloads a week no number will show an effect. I'd ship it because these are defects. I would not build a tutorial, animated onboarding or first-run tests, or touch the 18+ page. This is code reading plus existing screenshots; I ran no build.

[first-session#0] do 2h binary — 1. Every example tile on the first screen leads to a real answer (the single change I'd pick)
  who: Scenarios: any iPhone below 15 Pro, any iOS 18-25, Apple Intelligence off, and Macs without the model, in every language. The tiles are visible without scrolling. Samples: every free user in zh-Hant, and en users who tap the first or fourth tile, on every devi
  problem: The example tiles are the way in for someone who does not want to type, and many of them fail. Without Apple's model, all 10 scenario tiles silently switch Vent to Sharp or Composed and return a canned line. For a free Taiwanese user, all 5 samples open the paywall. For English users the first sample does.
  >> true / only-with-a-release-that-ships-anyway / 3h: Checked on HEAD. loadScenario (RoastGeneratorViewModel.swift:343-346) always applies the scenario's intensity, and all 10 scenarios are sharp or calm with free styles, so a phone without the model moves from Vent to a curated line. loadSample (:383-391) sets a Pro style with no tier check. In zh-Hant the first five samples are all Pro; in en the first and fourth of five are. The 1.9.x screenshot shows a scenario tile without scrolling. Two weak points. 'Fail' is too strong for samples: that paywall was the delibera
  >> fix: In loadScenario, use scenario.intensity only when RoastEngine.isOnDeviceModelAvailable, otherwise .vent. In loadSample, keep StyleCatalog.defaultStyleId when the user is not Pro and the sample's style is Pro. Hide the style name on that tile for free users. Pass both conditions in as parameters so they can be unit-tested. Move both PaywallFlowUITests to a locked style chip with typed text, keeping one test for 'Gener

[first-session#1] do 1.5h binary — 2. Put the free Vent chip where people can see it
  who: Every iPhone user in every language, at first launch. Worst on phones without the model.
  problem: The store page tells people to start with Vent, but Vent is the last of five chips, off-screen behind two locked Pro chips. On a phone without the model it is the default, so no chip looks selected and the user taps Sharp, which can only return canned text.
  >> true / only-with-a-release-that-ships-anyway / 1h: Confirmed. Both chip rows use Intensity.allCases, whose order is calm, sharp, savage, feral, vent (Intensity.swift:14-24; RoastGeneratorView.swift:380 area; FeatureGenerator intensityRow). A chip is 142+24 pt wide with 8 pt spacing (StyleChip.swift), so Vent starts at about x=712 on a 402 pt phone. The 18.5/26.2 launch image shows no selected chip. Two limits: a no-model user who just types and taps Generate already gets Vent, and 'the user taps Sharp' is a guess. The proposed fix is too big: it has two orders that
  >> fix: Use ONE fixed display order everywhere: Sharp, Vent, Composed, Savage, Feral. The first two chips fill x=16..356, so both possible defaults (Sharp with the model, Vent without) and both main free modes are visible even on a 375 pt phone. No model check, no scroll code, no narrower chips. Add a static array next to the enum and use it in the two ForEach calls; leave allCases alone. UI tests find chips by label, so the

[first-session#2] do 0.5h binary — 3. Say 'Composing…' during the first wait
  who: Everyone, on every device, at the first generation and every later one. Mild, but certain.
  problem: On the very first Generate the button changes to 'Generate again', the scenarios and samples vanish, and the area below stays blank for several seconds. It can look as if nothing happened.
  >> partly / only-with-a-release-that-ships-anyway / 0.3h: The label is wrong: any state except idle shows result.regenerate (RoastGeneratorView.swift:360-362, FeatureGenerator.swift:419), so the first wait says 'Generate again', and the results area is EmptyView. But 'as if nothing happened' is overstated: the button is disabled and shows a spinner in place of the flame (:354-357). 'UI tests find the button by identifier, not by label' is false: PaywallFlowUITests.swift:111-115 waits for the label to contain 'Generate again'. That still works, but then waits for the gener
  >> fix: Use generator.loading as the label while state is .loading in the two files. Let the UI test accept the loading label as proof that the generation started. No separate helper and no new UI test.

[first-session#3] do 1h binary — 4. Cloud consent sheet: make it scroll and keep the buttons in view
  who: iPhone SE and mini owners, and anyone with large text. SE and mini have no Apple model, so this sheet is their only way to real output. Probably few people.
  problem: The sheet is a fixed stack that cannot scroll and cannot be swiped away. On small iPhones, and at large text sizes on any iPhone, the content is taller than the sheet. The likely result is cut-off disclosure lines or, at the largest sizes, buttons out of reach. Onboarding had this problem and was fixed; this sheet was not.
  >> true / only-with-a-release-that-ships-anyway / 1h: I rebuilt the sheet's layout in a scratch SwiftUI render on macOS, with iOS font sizes and the real strings. This is an approximation, not a simulator. In the SE-size frame, English and Japanese cut the disclosure bullets with '…' ('go to a third-party LL…', 'We don't store it or use it for traini…'). In the mini-size frame, bullets in both languages are cut too. An iPhone 17 Pro frame is fine at normal text size, but at about 1.35x text all four bullets are cut. The buttons stayed visible in every case I rendered;
  >> fix: As proposed: put the icon, title, body and bullets in a ScrollView and pin the two buttons and footnote below. About 8 lines in CloudConsentSheet.swift, wording unchanged. Take one before/after screenshot on an SE simulator in en and ja. EchoesFeralConsentSheet has the same fixed stack, but it is zh-Hans only and few people see it; change it only if it is the same few-line edit.

[first-session#4] do 2h binary — 5. No fake rewrite on phones without Apple's model
  who: Every user without the model who follows the main path, on iPhone or Mac, in any language. This is likely the second thing they do.
  problem: Right after a user's first good Vent draft, the app offers 'Make it sendable' as the main button. Without the model it can only append one of five canned lines under the label 'Sendable reply'. The banner saying so appears above the draft.
  >> partly / only-with-a-release-that-ships-anyway / 2h: The problem is real: RoastCard.swift:201-218 shows a prominent rewrite button on every device, and without the model it returns a curated line. It is already disclosed after the tap ('your draft wasn't rewritten') and the store text says so. The proposed replacement text is wrong in this place. roast.notice.reason.apple_intelligence says 'Writing from what you type needs Apple Intelligence' (en:242, zh-Hant:242), and it would sit under a cloud Vent that was just written from what the user typed. The card is also us
  >> fix: Inside GeneratedRoastCard, when the model is unavailable, hide the rewrite button and swap the disclosure for one new line per intensity, for example: 'Private draft. Don't send it. Rewriting it needs Apple Intelligence.' That is 2 new strings in 4 languages, approved by Jason. Do not reuse the existing reason string. Because the change is in the card, all four screens get it.

[first-session#5] do 1h binary — 6. Correct the untrue onboarding sentences
  who: Everyone sees pages 1 and 3 once, and most tap through. This is about truth and App Review more than about people leaving.
  problem: Page 1 says Vent and Feral 'stay on-device' until cloud is allowed. Page 2 says they show examples instead, which is what the code does. Page 3 says names are stripped automatically. Only the cloud Vent path has a name check, and on-device modes rely on a prompt instruction.
  >> partly / only-with-a-release-that-ships-anyway / 0.7h: 'We strip names, threats, and slurs automatically' is an overclaim. Names are only a prompt instruction on device (PromptBuilder.swift:9), the Worker's name check covers Vent only, and SafetyFilter rejects text rather than stripping it. The other sentence is weaker evidence. 'Until then they stay on-device' is true about data, since nothing is sent before consent. It misleads only because the result is a canned example, which the next page says correctly. No user will notice; this is about truth, not retention.
  >> fix: Edit the two strings in 4 languages, with Jason's approval. Page 1: drop the clause after 'explicitly allow it'. Page 3: say the app is told to leave out names and blocks threats and slurs, or drop the names claim. In the same edit fix settings.about_ai.body in zh-Hant, which says 「體面」 while the chip says 「得體」. Skip the new forbidden-phrase tests and the page screenshots.

[first-session#6] maybe 1h binary — 7. Seed History and sort the gallery in the user's own language
  who: Every new non-English user who opens History or the gallery. Rows carry a sample badge. Most relevant in Taiwan, where an outreach contact objected to Simplified text according to the project notes.
  problem: A new Taiwanese user who opens 紀錄 finds 22 sample sessions they never wrote, 17 of them not in Traditional Chinese. The gallery opens with a Simplified Chinese answer and its link says 17 samples when there are 22.
  >> true / only-with-a-release-that-ships-anyway / 1h: seedSamplesIfNeeded loops over SampleRoastsCatalog.shared.all (HistoryService.swift:133-155) and 17 of the 22 samples are not zh-Hant. SampleGalleryView.swift:9 uses .all, while the generator uses ordered(for:). Rows carry a sample badge, so this is clutter, not a trap. Seeding by language breaks testSeededVentDemoPairsLandAsLinkedDraftAndSendable, which requires exactly 2 demo pairs, and leaves zh-Hant and ja with none. The gallery half is one line with no such cost.
  >> fix: Gallery: use ordered(for: locale). Seeding: keep only samples whose responseLocale equals AppLanguage.contentBucket(for: the app language), plus the localized sample thread, and rewrite the pair test per language. Take the count fix from store-funnel#2 and do not list it twice.

[first-session#7] maybe 0.5h binary — 8. Tools tab: explain canned answers on phones without the model
  who: Users without the model who explore the second tab. Probably few in the first two minutes.
  problem: Reply Helper, Emotion Translator and Social Roast always start on Sharp. Without the model they return a canned line, and the banner does not say why, unlike the main screen.
  >> true / only-with-a-release-that-ships-anyway / 0.5h: FeatureGenerator.swift shows CuratedNoticeBanner() and CuratedNoticeBanner(messageKey: "rewrite.notice.curated") with no reason, while the main screen passes one. But the banner already says 'Curated example — not generated from what you typed' and 'No credit used', so the user is not deceived, only not told why. It affects no-model users who open the second tab, which is close to nobody.
  >> fix: As proposed: store curatedReason and rewriteCuratedReason in FeatureGeneratorViewModel with the same .forGeneration/.forRewrite calls as RoastGeneratorViewModel, and pass them to the two banners. About 10 lines, existing strings. No dedicated UI test; the reason mapping is already unit-tested in FirstSessionTests. First to drop if the release needs trimming.

######### device-risk 22 facts
The largest silent failure I found is iCloud sync, not voice. The production CloudKit schema is empty, so sync cannot have worked in any App Store build. The live privacy page, the support page and the reviewer notes now in review all say it is active. Fix the words. Don't switch sync on: the merge code for settings, consent and credits is not ready.

Crash data: Apple has none for this app on any build, which is not proof of no crashes. The API's diagnosticSignatures never lists crashes, only hangs, disk writes and launches. Build no crash reporting.

Voice: a call, Siri, a lock or a route change stops capture while the sheet still says it is recording. Words spoken before it survive in code; words after are lost. The fix is about 40 lines. It must handle backgrounding separately, because Apple's header says suspension has sent no interruption notice since iOS 16. It should ride the next binary, not cause one. The final voice code still needs one real-microphone check, which needs a device and Jason's permission.

I found no hardware proof on record for the Quick Vent control, Siri intent, Share extension or US age sheet. No production purchase has gone through the 1.8.0 purchase path. The app has no notifications or home-screen widgets. iOS 18 work isn't worth it: none of 12 recent first downloads ran it.

[device-risk#0] do 1h web — Stop claiming that iCloud sync works
  who: Every user on every OS is told this. It hurts only people with two devices or a reinstall, which is rare at 1-2 downloads a week.
  problem: The privacy page, support page, reviewer notes and repo policy say history, settings and credits sync through iCloud. They do not, and by the schema they never have in an App Store build. Someone who trusts this and deletes the app loses their history.
  >> true / yes / 2h: I re-ran cktool export-schema for production: only the built-in Users type exists, so nothing can sync in a store build. The live privacy page section 3, the live support page and the reviewer notes all say it is active. The candidate misses the most visible place: the app says it too. onboarding.privacy.body (Localizable.strings:20) says 'Your history syncs through your own iCloud account', and settings.about_ai.body (:146) says 'your saved history syncs ... so it is on all your devices'. Both are in all four lang
  >> fix: Now, with Jason's yes on the words: correct privacy.html (sections 1, 2, 3 and 6), support.html (two answers), docs/PRIVACY_POLICY.md and both reviewer-note files. In the next binary: correct onboarding.privacy.body and settings.about_ai.body in 4 languages, with a StoreCopyTests ban on the sync claim. Send the new reviewer notes with that version. Do not fix it by deploying the CloudKit schema: that would start mirr

[device-risk#1] dont 12h binary — Actually turn iCloud sync on
  who: People with two devices or a reinstall on any OS. Likely nobody this quarter.
  problem: Sync could be enabled from the server side by completing the development schema and deploying it to production, without a new binary.

[device-risk#2] do 4h binary — Voice: end the capture honestly when the system stops the microphone
  who: iPhone and iPad users of voice on any iOS and locale who are interrupted mid-recording. Uncommon; how many people use voice is unknown.
  problem: After a call, Siri, an alarm, a screen lock, leaving the app or plugging in a wired mic, the sheet still says it is recording. Everything said afterwards is lost. The same happens if the recognizer fails. A second recording then replaces the first text.
  >> partly / only-with-a-release-that-ships-anyway / 1.5h: There are no observers in Voice/*.swift, and ModernSpeechBackend only logs a stream error. applyVoiceTranscript sets situation = trimmed, so it also wipes text the user TYPED before tapping the mic; that is commoner than an interruption. The loss is smaller than claimed: isRecording stays true, so Stop still works and returns everything said before the interruption. The six-part fix adds new states to voice code that has never run with a real microphone, and a real interruption cannot be tested without a device.
  >> fix: Do two things. (1) applyVoiceTranscript appends to existing text instead of replacing it, in both branches (2-3 lines and a unit test). (2) In VoiceVentSheet, when scenePhase becomes .background or an AVAudioSession interruption begins while isRecording, call the existing finish(send: true), exactly as if the user tapped Stop. That closes the sheet and keeps the text, with no new button state, no onEnded callback and

[device-risk#3] do 0.5h nothing — Prove the shipped voice code once with a real microphone
  who: Everyone who taps the microphone. 11 of the last 12 first-time downloads were iPhone or iPad on iOS 26 or 27.
  problem: The final voice code in 1.9.2 has never run with a real microphone. Two of its crashes were invisible to simulators, and voice cannot have worked on iOS 27 before.
  >> partly / yes / 1h: The gap is real: the crash record marks the final code's iPad voice test 'not done', and each of the two earlier device runs found a new crash. 'Impossible without a device' is not fully right. Crash 2 was reproduced on macOS 27.3 because the Mac runs the real speech framework, and the iPhone build could be run on this Mac by overriding SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD (NO at project.yml:57), with the Mac's own microphone. I have not tried that, and it does not prove iOS audio-session behaviour. Jason said ski
  >> fix: First try one local iPhone-on-Mac run with the setting overridden on the command line and nothing committed; stop after an hour if signing or permissions block it. Then put one optional line in the plan for Jason: after 1.9.2 is live, tap the microphone once in the App Store version and say a sentence. No answer or no means record 'unproven' and go on.

[device-risk#4] maybe 4h binary — Smoke-test the four side entrances and fix Quick Vent if it misses
  who: Users who add the control or use Shortcuts or Share, iOS 18 and later. Probably close to zero today.
  problem: I found no record that the Quick Vent control, the Siri/Shortcuts intents or the Share extension were ever run end to end. Quick Vent may open the app without selecting Vent if the intent runs after the screen became active. That ordering is a hypothesis, not measured.
  >> unproven / no / 1h: The mechanism is plausible. QuickVentIntent.perform only sets a UserDefaults flag, and the views read it on appear and on becoming active, so a later perform would be missed. LaunchRouter is @Observable, but the flag is not an observed property. Nobody has seen it fail, and my docs search found no test record either. On no-model phones the default is already Vent, so a miss only loses keyboard focus. There is no sign anyone uses these entrances. Four hours of brittle system-app UI tests for them is poor value.
  >> fix: Skip the four-entrance smoke test. If someone already has a simulator up for the next release, run the Quick Vent shortcut once warm and once cold. Only if Vent is not selected, add an observed counter bumped in flagQuickVent() and an onChange in RootView and RoastGeneratorView (about 6 lines).

[device-risk#5] maybe 1h binary — Mac menu bar: the 'open window' button does nothing when the window is closed
  who: Mac users who close the window and use the menu bar item. 1 of the last 12 first-time downloads was a Mac.
  problem: The button only brings the app to the front. With the main window closed, it should show nothing. This is from code reading; I did not run it.
  >> partly / only-with-a-release-that-ships-anyway / 1h: By reading, true: MacMenuBarContent.swift:20-22 only calls NSApp.activate, and no openWindow exists in the repo. Nobody ran it, and neither did I. The user is not stuck: File > New Window and the Dock icon reopen the window (comment at RoastMateApp.swift:37-43). The proposed fix has the flaw it worries about: calling openWindow(id:) on a plain WindowGroup is documented to open another window, so it would add one on each press while a window is already open. Very few Mac users, but it is close to an earlier 1.0.1 re
  >> fix: Give the WindowGroup an id. In the button, activate the app, then call openWindow(id:) only if no visible or minimised window that can become main exists; otherwise bring that window to the front. First reproduce the dead button on the current build, then check both cases on this Mac.

[device-risk#6] dont 4h binary — Fix the iOS 18 recognizer losing text after a pause
  who: Voice users on iOS 18 to 25. None of the last 12 first-time downloads.
  problem: Developers report that on iOS 18 the older recognizer drops earlier words after a pause of about 2 seconds. LegacySpeechBackend keeps only the newest text, so it would lose them too.

[device-risk#7] dont 0h nothing — Add crash reporting or a weekly crash query
  who: Nobody directly; it affects only how fast we would learn of a crash.
  problem: Crashes in the field are invisible to us. Voice was broken for months without a signal.

######### rewrite-quality 19 facts
Stop tuning the on-device rewrite. It is free, not a paid feature. On ordinary (non-money) drafts, macOS 27.3 with the 1.9.1 prompt, my own reading finds these damaged: zh-Hant 19 of 83 model texts (23%), English 5 of 31 (16%), Japanese 19 of 26 (73%, only 3 drafts). The two shipped checks target only two kinds of swap; the owner rule fires on about 9 of those 43. Every prompt change tried so far failed. The remaining cheap fix is the UI: today a bad rewrite cannot be redone, and a canned line is saved as 「可發送版」 with its label lost in History. In the stored runs a second draw is fine about half the time after a bad one.

The better target is the paid on-device feature itself. In Savage, 43 of 108 English calls and 13 of 108 zh-Hant calls contain no version that says "you". Most of the ones I read are notes about the event, not something to send. No gate measured this. Likely cause: Savage and Calm examples without "you", which the model copies; English Sharp, whose examples all say "you", fails in only 4 of 108.

If Jason wants one quality attempt, do that one: change the examples, one gate, about 60% odds. At 1-2 downloads a week, neither change will move revenue.

[rewrite-quality#0] do 6h binary — Rewrite: a 'write it again' button, and stop saving canned lines as the user's rewrite
  who: Anyone who taps 改成能發的. On devices with Apple's model: about 1 in 4 zh-Hant and most Japanese rewrites. On devices without it: every tap returns a canned line. Vent is free, so free users hit it too.
  problem: A user who sees 「我的碗盤」 or a reversed sentence cannot ask for another draw. When the app falls back to a canned joke, it is saved as 「可發送版」, the button disappears, and in History the label is gone.
  >> true / only-with-a-release-that-ships-anyway / 3h: RoastCard hides the button once a reply exists and RewriteCoordinator returns nil if already paired. A curated line is saved through appendSendableReply as a normal .sendableReply with Share and no provenance, so History shows it unlabelled. I recomputed the redraw odds from runs/gate1_verdicts.json: after a bad draw the next is fine 47% of the time (1.9.1) and 56% (candidate). That set is mostly loan drafts, where zh_TW is bad 26-32% and ja_JP 32-39%; I could not reproduce 'most Japanese rewrites'. The fix is over
  >> fix: Append, don't replace. (1) Drop the !hasSendableReply condition in RoastCard, HistorySessionDetailView and ThreadDetailView, and the alreadyPaired guard, so the same button with its existing label stays and each tap adds another reply for the user to choose from. No new string. (2) When provenance is .curated, save nothing and show the existing rewrite.fallback.unavailable text plus the existing reason line; the butt

[rewrite-quality#1] do 12h binary — Paid Savage (and Calm): make the lines speak to the person
  who: Pro users on Savage, and free users on Calm, on devices with Apple Intelligence, in English and zh-Hant. Common enough to see in the first few tries. Today that is 0 paying users.
  problem: The paywall sells 'the sharpest sendable comebacks'. In 4 of 10 English and about 1 in 8 zh-Hant Savage calls, no version says 'you'; most read as notes ('Seen at the dinner table at six. The comparison was unnecessary.').
  >> partly / no / 8h: I recounted the stored 1.9.1 runs with a simple you/你/您 match. No version says 'you' in en Savage 43/108 (their number), en Calm 55/108 (they say 39), zh_TW Savage 16/108 (13) and zh_TW Calm 52/108 (33). So the English problem is real and the rest depends on the definition. The missing 'you' is a proxy, not the main fault: 'Dragging the objects disrupts nocturnal zoning protocols' is bad for other reasons, and 'Seen in the group chat at nine. Three stories posted by ten.' is fine without it. 23 of the 43 en Savage 
  >> fix: If Jason overrides: English only, one attempt. Change the English Savage and Calm GOOD examples (PromptBuilder.swift, English cases of savageCalibration and sharpCalmCalibration) to speak to 'you', as the English Sharp examples already do; Sharp misses only 4/108. Leave zh, ja and answerRule alone. Main criterion: blind readers judge 'could be sent as is', at least 10 points up. No-harm lines: grounding, three versio

[rewrite-quality#2] dont 3h nothing — Another prompt or check aimed at rewrite accuracy
  who: zh and ja users with Apple Intelligence who tap 改成能發的.
  problem: About 1 in 4 ordinary zh-Hant and most Japanese rewrites are wrong somewhere, and money drafts are worse.

[rewrite-quality#3] dont 35h binary — Cloud rewrite for users who already allowed cloud Vent
  who: Every zh and ja user of the rewrite who has allowed cloud.
  problem: The on-device model is the limit. A larger model is the only lever I expect to fix who-did-what in zh and ja.

[rewrite-quality#4] dont 6h nothing — Apple's Private Cloud Compute model for the rewrite
  who: Only iOS and macOS 27 devices with Apple Intelligence.
  problem: The same model limit, but with Apple as the recipient and no API cost.

[rewrite-quality#5] maybe 1h binary — A plain warning under each rewrite
  who: Everyone who uses the on-device rewrite; most useful in Japanese and for money drafts.
  problem: Users may send a reversed sentence without noticing.
  >> partly / no / 0.7h: Damage is real: on the loan gate set 26-32% of zh_TW and 32-39% of ja_JP model rewrites were labelled swapped or damaged. I found no written record for '16-23% on ordinary drafts and 73% in Japanese'; the only related figures in the docs are for loan drafts, so treat those numbers as the proposer's own reading. A permanent caption on every rewrite is seen once and then ignored. It adds a public string in 4 languages and weakens the feature the store page sells. The user reads the text before sending it anyway.
  >> fix: Don't add it. The redo button does more for the same user. If Jason wants a warning, show it only for Japanese or money drafts, not on every card.

######### store-funnel 22 facts
The store text is accurate; the pictures and the names are the weak parts. No version should ship for the store alone.

**Funnel, 11-21 to 12-27:** 1,066 impressions, 50 page views, 12 Gets. Sales reports show 15 first-time downloads since 11-05 and 0 paid starts.

**What moved numbers:** impressions went from 12.8 to 34 a day on 11-30, the day 1.9.0's new keywords went live. Downloads went from 3 in 25 days to 12 in 28 (p about 0.03, confounded with two releases). The rise came from Mac and English-fallback countries. Taiwan, Hong Kong and Macau iPhone impressions did not move (1.67 to 1.68 a day).

**Where it leaks:**
- **Mac:** 54% of impressions, 1 Get from 578. It ranks high for thin searches, but its pictures are May-era empty forms on black.
- **Japan iPhone:** 0 Gets from 93 impressions, under a Latin-only name.
- **Taiwan:** converts, but is buried for most of its keywords. The name uses 3 of 30 characters.

**Worth doing, only with a binary that ships anyway:** a descriptive tail on the zh-Hant and ja names, corrected screenshots, a real Mac set, and the "17 samples" label.

**Honest size:** perhaps 1-3 extra downloads a month. Impressions and rank can show it; downloads and revenue cannot. Two of the briefing's claims are wrong; see docErrors.

[store-funnel#0] do 1h store-text — Give the zh-Hant and ja names a descriptive tail
  who: Everyone searching in TW, HK, MO and JP: about 2 iPhone impressions a day in TW/HK/MO and about 2.5 in JP.
  problem: The name uses 3 of 30 characters in Traditional Chinese, and in Japanese it is a Latin word that says nothing about the app. TW is limited by rank, JP by an unclear result.
  >> partly / only-with-a-release-that-ships-anyway / 0.7h: True: the zh-Hant name uses 3 of 30 characters, the ja name is Latin only, and the drafts measure 17 and 22. That the name is what limits rank is belief, as the candidate admits. Shipping as 'store-text' is misleading: Apple lets the name change only on an editable version, so it needs a new build. The zh-Hant draft is a list of search words joined by 、, which is the shape the metadata rule on packed keywords targets. At about 47 TW/HK/MO impressions in 28 days, only a large change would be readable. It is still th
  >> fix: Attach it to the next version, never to 1.9.2 and never to one with a deadline. Use a phrase a person would say, not a list, for example 「幫你罵：AI 幫你回嗆的嘴替」 and 「RoastMate AI：言い返し文メーカー」. Jason approves the words. Record the rank baseline the same day and read it once after 4 weeks. If Apple objects, go back to the old name.

[store-funnel#1] do 3h store-text — Remove the false and risky screenshots
  who: Few shoppers: the zh-Hans Mac page is almost never seen. The more likely reader is App Review, on every Mac submission.
  problem: One live Mac picture shows strong profanity, two describe cloud behaviour that is no longer true, and three iPhone sets show a switch those users do not have.
  >> true / only-with-a-release-that-ships-anyway / 1h: Checked on the downloaded live images and listing.json. The zh-Hans Mac Feral shot shows 「你他妈…」 and 「你妈生你出来…」, plus a Share button on a private draft that was removed in 1.3.1. Both Mac Settings shots say cloud off gives 'much gentler' output, which is no longer true. iPhone shot 04 in zh-Hant shows the Echoes switch that SettingsView limits to zh-Hans. 'Browse 17 sample situations' is a stale app string; SampleRoasts.json has 22. Few shoppers see these. The real exposure is App Review looking at the Mac page.
  >> fix: Delete only, no recapture, on the next editable version: the zh-Hans Mac Feral shot, both Mac Settings shots, and iPhone shot 04 in en, zh-Hant and ja. The Mac sets keep 2 images each and the iPhone sets keep 3, so nothing needs a simulator or replacement. Change the app string to a version without a number. Leave shot 03 alone. Do NOT pull macOS 1.9.2 out of review for this.

[store-funnel#2] do 0.3h binary — Fix the '17 sample situations' button
  who: Everyone who opens the Styles tab on any device, in every language. Harmless, but visible, and it contradicts the store text.
  problem: The app says 17 samples; the gallery and the store listing have 22.
  >> true / only-with-a-release-that-ships-anyway / 0.2h: Localizable.strings:313 says 17 in all four languages. SampleRoasts.json holds 22, the gallery shows all of them, and the en, zh-Hans and zh-Hant store descriptions say 22. Harmless, and trivial to fix.
  >> fix: Remove the number from the four strings. No formatting code is needed. One assertion that the string has no digits is enough. Merge with first-session#6.

[store-funnel#3] maybe 4h store-text — Replace the Mac screenshot set, with real output in it
  who: Mac shoppers worldwide, mostly on the English fallback: about 75-190 impressions a week and falling. 14% are on a macOS too old to install. Many probably searched for something else, such as 'angry' or 'boss'.
  problem: Mac is over half of all impressions and almost nobody taps. The pictures show an empty form in a small window on black, with no comeback in the English set.
  >> partly / no / 4h: The numbers hold: an.json gives Desktop 578 impressions, 2 page views and 3 taps, against iPhone 290, 41 and 14. The pictures are an empty form in a small window on black. That better pictures would bring downloads is unproven. Many Mac impressions come from thin worldwide searches or Macs that cannot install the app. The 12-08 funnel read already concluded that no store-page change can be measured at this traffic. The proposed test (6 downloads against 2) cannot tell the pictures from chance or a release effect.
  >> fix: Don't do it as its own item. If the Mac sets are being edited anyway for store-funnel#1, one real result image per existing set (en-US first, since other languages fall back to it) is enough: about 1.5 h, only with Jason's OK to open windows on his Mac.

[store-funnel#4] maybe 1.5h store-text — Re-spend keywords on terms where the app can rank
  who: Searchers in TW, HK and JP. Thin terms have few searches, so gains are small by nature.
  problem: Many keyword slots go to broad words where the app does not appear at all.
  >> partly / only-with-a-release-that-ships-anyway / 0.5h: The field lengths are right: 88 and 77 of 100 characters are used. The ranks come from the iTunes Search API, which is a proxy, and I did not re-run them. The candidate's own evidence argues against it: the 1.9.0 zh-Hant keyword change moved impressions from 1.67 to 1.68 a day. Testing 30-40 terms to re-spend slots nobody can measure at this volume is not worth a separate task.
  >> fix: When the name changes, spend 30 minutes once: drop words already in the new name or subtitle, fill the 12 and 23 unused characters, and swap at most five terms that do not appear at all. Do it together with the name, because at this traffic separating the two effects is impossible anyway.

[store-funnel#5] dont 6h store-text — Custom product page or captioned iPhone screenshots
  who: iPhone searchers, about 55-70 impressions a week worldwide and 8-17 in TW/HK.
  problem: The iPhone search card shows raw interface text that is hard to read at thumbnail size.

[store-funnel#6] dont 0.5h store-text — Advertise voice input in the listing
  who: iPhone shoppers only; the Mac app has no voice code.
  problem: Voice input is missing from every description, though the microphone is visible in screenshots 1 and 2.

[store-funnel#7] dont 0h nothing — A version, or paid ads, just to improve the store page
  who: Nobody who already has the app.
  problem: It is tempting to make the store page the next phase, since visibility is the limit.

######### calendar 29 facts
Nothing dated January to June 2027 needs a new binary, provided 1.9.2 goes live. On 12-29 both 1.9.2 submissions were still WAITING_FOR_REVIEW with the two new age answers set to No.

California starts 01-01. I read the chaptered law (AB 1856, ch. 184). A developer must request the age signal when the app is downloaded and launched; asking again periodically is allowed. 1.9.2's once-per-version request fits. I found no delay or court order. The repo is out of date: Apple's 12-23 page names California and this API.

Two small mismatches in 1.9.2, both ride-along fixes only:
- Utah, from 2027-05-06, limits accuracy re-checks to once per 12 months. The app asks every version.
- California bars prompting a user to change age information. The blocked screen tells under-18s how to re-share theirs.

April raises the cost of any iOS upload because iPhone Duo screenshots become required. If another iOS version is wanted, upload it by 03-31.

05-13 is not a cliff: live apps are unaffected, and the team has a second distribution certificate valid to 2027-12-26.

Neither cloud model has a retirement date. If the primary id disappears, the Worker retries the fallback. If both go, it returns 502.

27.4 is in beta; its notes list only a certificate change, which both our servers already pass. Repeat the refusal probe at release.

This is a reading of the laws, not legal advice.

[calendar#0] do 0.3h docs-or-scripts — Record the corrected legal and Apple facts in the repo docs
  who: No user. Only the next planning session.
  problem: The newest records say Apple has published nothing about California and that the statute could not be opened. Both are now false. The next session would plan from a law-firm summary and miss the Utah and California clauses.
  >> true / yes / 0.3h: The maintenance README still says the California statute 'could not be opened, and Apple has not posted about it', and AgeGate.swift:38 says Apple has published nothing about California. Apple's age-assurance page text saved by the calendar agent now covers California from 2027-01-01 and says the API needs OS 27.3 or later. I opened Utah 13-76-202 myself and the 6 May 2027 developer duties are there. It is cheap and stops the next session planning from wrong facts.
  >> fix: As proposed: a short dated correction in docs/evidence/2026-12-23-maintenance/README.md with the links and quoted sections. Put one line about it in the new handoff too, since that is the file the next session reads. Leave the code comment until AgeGate.swift changes for another reason.

[calendar#1] do 0.5h docs-or-scripts — Add a model-retirement line to the weekly OpenRouter check
  who: Everyone using Vent or Feral, but only if both models go. If only the primary goes, users get the fallback model's text after one failed call.
  problem: Cloud Vent depends on two model ids with two providers each. The earlier Groq retirement had no notice, and nothing in the repo reads OpenRouter's published expiry date.
  >> true / yes / 0.5h: Checked live. The public models list needs no key, holds 491 models, and 21 have an expiration_date, so the field is used. Both our ids are present with null. The primary has two providers (SiliconFlow, Chutes) and the fallback two (DeepInfra, Parasail). openrouter-balance.sh reads only /credits. Vent is the main feature and OpenRouter is its only path, so a cheap warning is justified.
  >> fix: Add the GET as its own small step in scripts/openrouter-balance.sh and run it even if the wrangler preview fails. Print a separate line per model: OK, EXPIRES <date>, or MISSING. Keep the existing balance line and exit codes unchanged, because the scheduled task parses them, and add one line to that task to report the new flag.

[calendar#2] maybe 1.5h binary — Ask for the age range at most once every 12 months, not every version
  who: US-store users on iOS/macOS 26 or later who update. The Utah limit matters only if two or more versions ship within a year after May. At 1-2 downloads a week that is close to nobody.
  problem: From 2027-05-06 Utah lets a developer re-request age category for accuracy checks no more than once per 12 months. The app asks every US-store user on every new version, and a blocked person at every launch. Each request also covers the app for a moment.
  >> partly / no / 1h: The statute quote is right: 13-76-202(2)(a) allows an accuracy re-check at most once per 12 months from 2027-05-06. But (1)(c) separately requires a request at download, at a significant change, or to comply with other law, so a per-version request is not clearly a breach. It bites only if two versions ship within a year after May, which maintenance mode makes unlikely. The one case without a new version is a blocked under-18 user asked at each launch, and today that user is hypothetical. It also reopens a rule Jas
  >> fix: Write one line in the dated duties: before the first version built after 2027-04, change 'once per version' to 'once per 12 months'. Decide then, with the law's final form and Apple's Utah guidance, which its page still lists as 'Coming soon'.

[calendar#3] maybe 0.5h binary — Remove the 'Share Age Range Again' advice from the blocked screen
  who: Only a person already blocked as under 18. Re-sharing is arguably not changing, so this is a cautious reading rather than a clear breach.
  problem: California bars an entity from prompting a user to change age information. The blocked screen tells someone Apple reports as under 18 how to re-share their range, and the support page mentions correcting the birthdate.
  >> partly / no / 0.2h: The rule seems to exist, but not in the original law: the AB 1043 chapter text I could read has no such clause. A 2026 Assembly analysis of the amending bill AB 1856 proposes 'An entity subject to this title shall not prompt the user to change the user's age information'. I could not open the final text, so the cited subsection is unconfirmed. The fix does harm. Apple repeats its last answer until the person re-shares it, so this line (AgeSignalGate.swift:44-46) is the only way out for an adult blocked by a stale a
  >> fix: Leave the app alone. If the web pages are edited anyway for the iCloud words, drop the single support-page sentence 'If you corrected your birthdate, turn Age Range for Apps on again there first' and keep the re-share steps. Not legal advice; Jason decides.

[calendar#4] do 2h nothing — Repeat the refusal probe when macOS 27.4 is released, not on the beta or 27.3.1
  who: Every user with Apple's on-device model, if a cliff returns. Chance unknown.
  problem: The on-device model or its guardrails can change in a point release; 27.2 broke nearly all sendable prompts. 27.4's notes say nothing about the model, which proves nothing.
  >> true / yes / 1.5h: This repeats an existing maintenance duty and needs no code. weekly_readout already reports a macOS version change. Waiting for the final release instead of the beta or 27.3.1 is sensible. One correction: the 27.3 baseline already exists (os273_*.jsonl and the 2026-12-17-macos273-probe README), so nothing has to be run before updating. It can only happen after Jason installs 27.4.
  >> fix: One line in the handoff's dated duties: when the weekly readout says this Mac is on 27.4, rerun the macos273-probe recipe against the stored 27.3 runs. Reuse the same bench binary, and record it if it has to be rebuilt.

[calendar#5] dont 6h store-text — Prepare iPhone Duo screenshots now
  who: Nobody unless an iOS version is submitted from April on. macOS is unaffected and the live version stays up.
  problem: From April any iOS submission needs them, and none exist.

[calendar#6] dont 0h nothing — Renew the signing certificate before 2027-05-13
  who: No user. It matters only for the first upload after 05-13.
  problem: The distribution certificate in this Mac's keychain expires on 05-13 and the docs treat that as a deadline.

[calendar#7] do 0.1h docs-or-scripts — Two account facts only Jason can read
  who: All users of all his apps, if the membership lapsed. Unlikely with automatic renewal, but whether that is on is not recorded.
  problem: The Developer Program renewal date is not written down, and live apps depend on that membership. Acceptance of the October license agreement also cannot be seen from the API.
  >> true / yes / 0.1h: credits.md:60 gives $99 a year and no renewal date, and agreement status is not readable without his sign-in. Cheap, and a lapse would take down every app he has. It is not RoastMate development, so it belongs in the 'for Jason' list and not in the plan's scope. Drop the tax-category part.
  >> fix: One line for Jason: open developer.apple.com/account, read the renewal date, whether auto-renew is on and whether an agreement is waiting, and tell the session, which writes the date into ~/.claude/shared/credits.md.

######### money-path 20 facts
The paid path is honest and mostly complete. No change is likely to turn one of the next 20 downloaders into a payer in a way anyone could see. Two of roughly 50 lifetime downloaders subscribed (about 4%). At that rate, 0 of 15 happens about 54% of the time, and 20 more downloads bring a payer about 56% of the time with nothing changed.

If one change must be named: let the existing one-time free 痛罵 preview fire when a free user taps the locked 痛罵 chip. Today it appears only after a cloud Vent, so users who stay on the Apple Intelligence default (Sharp) never see it. My guess is +0 to 1 payer in 20.

Worth doing in the next binary, never alone:
- **Paywall states:** waiting, load failure and Settings restore show nothing today.
- **Simulator:** after closing the paywall, a free user is left with a permanently grey Start button.

Do not build Lifetime Pro. Its scope is partly wrong: no Worker deploy is needed to ship it and plan ordering already works. The payoff is still negligible.

Trap: never add a monthly trial in App Store Connect alone. The app would show "then NT$90 a year".

Live prices, monthly / yearly:
- TW: NT$90 / 690
- US: $2.99 / 19.99
- JP: ¥500 / 3,000

No real purchase start has been recorded since the current purchase call shipped (iOS 11-05).

[money-path#0] do 4h binary — Paywall: show waiting, failure and restore results
  who: Anyone who tries to buy, on every device and language, when the App Store is slow or offline. That is perhaps one person a quarter at today's traffic, but it is the person with money in hand.
  problem: A buyer who taps a plan sees nothing until Apple's sheet appears and can tap again. Offline, the paywall says 'Loading…' forever. Restore in Settings says nothing.
  >> true / only-with-a-release-that-ships-anyway / 2.5h: buy() starts a Task with no busy state and the rows are never disabled. loadProducts() only logs an error and the paywall shows 'Loading…' for as long as it stays open; reopening it does retry, so not literally forever. An empty product list looks the same. Settings throws away the restore outcome although PurchaseNotice.forRestore exists. Double taps are mostly harmless, because Apple confirms each purchase. The 'set isPro if entitlements lag' part has no evidence, and both real buyers got Pro. There have been 0 s
  >> fix: Three small edits. (1) A buyingID state in PaywallView: spinner in that row, all buy and restore buttons disabled, cleared with defer. (2) A loadFailed flag, also set when the product list comes back empty, that turns the loading row into a Retry button. (3) The existing PurchaseNotice alert on the Settings restore button. Drop the isPro override. The Manage subscription link is optional; the string exists.

[money-path#1] do 2h binary — Argument simulator: Start opens the paywall instead of staying grey
  who: Free users on devices with Apple Intelligence who open that tile. Devices without the model see an explanation screen instead. Probably a few people a quarter.
  problem: A free user who opens the simulator gets a paywall before seeing the feature. After closing it, Start never works and nothing says why.
  >> partly / only-with-a-release-that-ships-anyway / 1h: True in code: the paywall opens in onAppear (ArgumentSimulatorView.swift:39-45), and Start is disabled with '|| !isPro' (:131), so typing a setup leads to a grey button. 'Nothing says why' is overstated: the setup screen has a Pro badge (:84) and the user has just closed a paywall. The view model has no Pro guard of its own, so removing the condition without a check in the button would give the feature away. Few people reach it.
  >> fix: Drop '|| !isPro' from the disabled condition. In the button, if the user is not Pro, record the impression and show the paywall; otherwise start. Remove the automatic paywall from onAppear. Skip starting by itself after a purchase: Start is then enabled and one tap away.

[money-path#2] maybe 6h binary — Offer the one free 痛罵 preview when the locked 痛罵 chip is tapped
  who: Free users with text typed who tap 痛罵 and have not used the preview, all four languages. Mainly Apple Intelligence phones and Macs. At most a handful in the next 20 downloads.
  problem: The strongest moment of interest is a tap on 痛罵. It leads to a page of text and prices with no example of what 痛罵 writes. The free preview that would show it appears only after a Vent.
  >> partly / no / 6h: The code is as described: a locked Feral tap opens the paywall with no sample, and ProPreview.shouldOffer requires a cloud-written Vent. That showing the preview at that moment would sell is a guess that cannot be tested at 1-2 downloads a week. It adds a second consent path to the most delicate code in the app and a step in front of someone ready to pay. It is also a new paid-feature experiment weeks before a final read that will probably end those. Putting Vent in the second chip slot already leads more users to 
  >> fix: Don't build it. Let first-session#1 do the work: with Vent visible, more free users run one and see the existing preview card. Revisit only if a later plan has real traffic.

[money-path#3] maybe 0.5h nothing — Take the 160 and 380 credit packs off sale
  who: Everyone who scrolls the paywall, but nobody has ever bought these two packs.
  problem: The paywall marks 380 credits at NT$390 as 'Best value' on the same screen that sells Pro, with no credits needed, for NT$90 a month. A buyer of the big packs gets a worse deal and still has no 痛罵.
  >> partly / no / 0.5h: The code part is true: 380 carries the badge (CreditCatalog.swift:71) and the paywall lists whatever StoreKit returns (StoreService.swift:80). I did not re-read the prices. The badge compares packs per credit, where it is correct, and the same screen already marks Pro as recommended and says packs do not unlock 痛罵. By its own account nobody has bought these packs and there is no measurable gain. It would also put the reviewer notes (review_notes.txt section 6) and the four-pack catalogue out of step.
  >> fix: Leave the products on sale. If a binary ships anyway and Jason wants it, make isBestValue return false for all packs so the badge disappears. No App Store Connect change.

[money-path#4] dont 14h binary — Lifetime Pro (B8), re-scoped
  who: Every downloader who sees the paywall, about 1 to 2 a week. My estimate is 0 to 1 extra sale in 20 downloads.
  problem: The idea is that a one-time price suits people who are angry once and dislike subscriptions.

[money-path#5] dont 3h binary — Free trial on Pro Monthly
  who: Every free user who reads the plan rows.
  problem: Both real buyers chose Monthly, which has no trial.

######### housekeeping 18 facts
Yes, a fresh session can work here. The code and branch are healthy; the docs are what slow it down, plus a few traps. None of this is visible in the app, so cap it at about one agent session.

- **Branch:** main is 334 commits behind with no divergence, so it can fast-forward without conflicts. Do not rename the working branch: the 2027-02-04 payer-read task commits only from feature/v1.4-track-b and edits the current handoff file by name.
- **Tests:** the lost Mac test package was replaced tonight by scripts/mac-unit-tests.sh (410b5ab, not pushed yet). No simulator is needed. GitHub's Macs cover iOS 18.5, 26.2 and 27.2, and the last two runs billed 0 ms. A local preflight stays blocked at 18 GB free; the Trash holds 19.3 GB, and only Jason empties it.
- **Docs:** CLAUDE.md sends a session to five files, about 228 KB. Trim the handoff in place to 150 lines or fewer.
- **Duplicates:** the source copies are safe to trash. The numbered archives in build/ are not duplicates: several are the only copies in build/ of shipped versions.
- **Public repo:** the README says the app uses no third-party AI and no network, which is false, and SHIP_HANDOFF.md shows Jason's phone number. Fix both.
- **Dead code:** leave Watch, Echoes and the share card alone. Nobody has had to touch them since 11-05.

One premise in the brief is wrong: share_card_enabled is on in production, by Jason's 10-23 decision.

[housekeeping#0] do 1.5h docs-or-scripts — Trim the handoff in place and correct CLAUDE.md
  who: No app user. Every new agent session, including the one Jason is about to start.
  problem: A fresh session is told to read about 228 KB. The handoff's own Status, Your job and First three steps sections describe 1.7.2 and the 1.8.0 build, and CLAUDE.md still says 1.9.1 is the plan being executed.
  >> true / yes / 1.5h: Checked: the handoff is 1,245 lines and 82 KB with 29 '## Update' sections (not 30). The five files CLAUDE.md lists add up to 227,598 bytes, and its line about 1.9.1 being the plan is stale. The 02-04 task does need this exact path, a line starting '## Update' and the 'Update 2026-11-15' section; I read its SKILL.md. This is what Jason asked for: a clean start for a new session.
  >> fix: As proposed, moving text rather than deleting it. Keep the path, the 11-15 section and at least one '## Update' line. Add to the new file: work stays on feature/v1.4-track-b in this checkout, and on 02-04 the index and the handoff must be clean and nothing unpushed, or the task only reports and records nothing. A short self-check is enough; the ten-question second agent is optional.

[housekeeping#1] do 0.5h docs-or-scripts — Correct the public README and remove the phone number
  who: Anyone who opens the repo. Few people do (0 stars), but this is a wrong privacy statement and personal data.
  problem: The public repo's front page makes a false privacy claim, and a tracked doc shows Jason's phone number.
  >> true / yes / 0.75h: Confirmed. The repo is public, and README.md:3-6 says 'No third-party AI service, no network requests' while Vent goes through OpenRouter. The number is in two tracked files, not one: docs/SHIP_HANDOFF.md:26 and docs/ASC_FINAL_SUBMISSION_CHECKLIST.md ('Contact for review'), on both main and the work branch. The proposed file list would have left it public. Removing personal data is worth doing whatever happens to the app.
  >> fix: Remove the number from both files. Replace README.md with about 15 true lines and fix the GitHub description (it says 'on-device' and watchOS). Commit on the work branch, and make the same small commit on main, which is the default branch, without merging the two. Check with git grep for the number on every remote branch. Tell Jason the number stays in history and old branches unless he makes the repo private or r

[housekeeping#2] do 1.5h docs-or-scripts — Make a release check possible without a local simulator, and make green mean green
  who: The agent preparing the next binary. Indirectly, users of any OS version that was not tested. The known failure is itself a small real gap: on iOS 18.5 the share card does not mask a two-character Chinese name.
  problem: preflight.sh cannot finish with 18 GB free, and the GitHub check that replaced it fails on every run because of one known test, so a new failure is easy to miss.
  >> true / only-with-a-release-that-ships-anyway / 1h: I opened three Older iOS check runs (51745316601, 51915025417, 51921178343). In each, only unit-18.5 and its v1.9.1 control fail, so the overall result is red every time. preflight always ends with the simulator tests, and the disk has 16 GB free now. The iOS 27.2 job on ci/launch-ios27 did work: 'age' and 'voice (fixed)' passed and only the deliberate 'submitted' control failed. It only pays off if another binary ships.
  >> fix: Do the parts that make green mean green: XCTExpectFailure below iOS 26 for testCatchesBareTwoCharChineseName, delete the live-control unit job (the expected failure replaces it), and add one iOS 27.2 row for launch and voice copied from ci/launch-ios27. Skip a preflight mode switch: scripts/mac-unit-tests.sh exists, so document 'Mac script + GitHub check' as the route when disk is short. Fix the FirstSessionTests wor

[housekeeping#3] do 0.5h docs-or-scripts — Fix the two traps in build-upload-asc.sh
  who: Whoever builds the next binary. A wrong-checkout upload is unlikely but would ship the wrong code; a missing archive means a crash report for that version cannot be read.
  problem: The upload script always archives the main checkout, whatever checkout it is run from, and it overwrites a fixed archive name.
  >> true / yes / 0.5h: Confirmed: PROJECT_DIR is hard-coded, ARCHIVE_PATH is build/<scheme>.xcarchive, and rm -rf runs on it every time. It matters more than stated. build/RoastMateMac.xcarchive is macOS 1.9.2 (32), the build in review now, and there is no -v192-b32 copy for the Mac, so the next Mac run deletes the only copy in build/ with its crash symbols. iOS 32 and 33 do have named copies.
  >> fix: Today: copy build/RoastMateMac.xcarchive to build/RoastMateMac-v192-b32.xcarchive. Then, in the script, derive PROJECT_DIR from the script's location, name the archive <scheme>-v<version>-b<build>, refuse if it exists or tracked files are modified, and print the commit. Test with a stub xcodebuild. Skip the script part if no further binary is planned, but make the copy anyway.

[housekeeping#4] do 0.3h docs-or-scripts — Fast-forward main to the released commit and allow manual runs of the iOS check
  who: Agents and anyone looking at the repo; no app user.
  problem: The default branch is seven months old, so fresh clones and cloud sessions start from May's code, and GitHub offers no manual start for any workflow.
  >> partly / yes / 0.3h: origin/main is 0 ahead and 335 behind, last commit 2026-05-16, with no .github, so GitHub offers no manual start. But fast-forwarding main has to be repeated at every release and goes against the scheduled tasks' 'never touch main'. A smaller fix does the same job. The repo is PUBLIC, so whichever branch is the default shows README.md, which is false today (see missed).
  >> fix: Change the default branch instead of pushing main: gh repo edit --default-branch feature/v1.4-track-b, plus workflow_dispatch in older-ios-check.yml. It is one setting, needs no repeated pushes and leaves main alone. It is a repo setting, so ask Jason first. Correct README.md before that. Delete ci/launch-ios27 after its 27.2 job is copied over.

[housekeeping#5] do 0.3h docs-or-scripts — Trash the iCloud duplicates by exact name, and rename the numbered archives
  who: Agents only.
  problem: Untracked duplicates clutter every git status, and two of them were once committed by mistake. The archives that look like duplicates are not.
  >> true / yes / 0.2h: All five source duplicates match blobs in reachable commits, checked with git log --find-object. The .err file is empty. The 13 numbered archives hold 1.2.0 to 1.7.3, each with dSYMs, as stated. The duplicates are harmless today: project.yml excludes '* 2.*', and npm test runs test/*.test.js, which does not match 'style_voice.test 2.js'. So this is tidying for agents, worth ten minutes, not a plan item.
  >> fix: With Jason's yes, trash by exact path the five source files, the '* 2.pyc', the empty .err and the 12 'RoastMate N.xcodeproj' folders. Add __pycache__/ to .gitignore and untrack the one .pyc. Rename the archives only in the same step as housekeeping#3; otherwise leave them and note in the handoff that they are real archives.

[housekeeping#6] dont 3h binary — Remove the Watch target, Echoes and roommate code, or the share card
  who: Removal would be noticed by Simplified-Chinese Pro users and by anyone sharing a card; keeping them costs nobody anything.
  problem: They look like dead weight: Watch never shipped, Echoes and roommate are Simplified-Chinese only, and the share card is little used.

[housekeeping#7] dont 1.5h nothing — Move the repo out of iCloud, or rename the working branch
  who: Nobody at the moment.
  problem: iCloud has made conflict copies inside the repo and inside .git, and the branch name says v1.4.

MISSED
- The false iCloud sync claim is inside the app, not only on the web. onboarding.privacy.body (Shared/*.lproj/Localizable.strings:20) and settings.about_ai.body (:146) say in all four languages that history syncs through the user's iCloud account and 'is on all your devices'. A fresh production CloudKit export has no app record types. Every new user reads the first one. If one more binary ships, this is its strongest reason.
- The only copy in build/ of the macOS 1.9.2 (32) archive now in review is build/RoastMateMac.xcarchive (Info.plist: 1.9.2, 32; dated 12-24). scripts/build-upload-asc.sh deletes that path at the start of every Mac run. Copy it to a versioned name before anyone builds again.
- Reply Helper, Emotion Translator and Social Roast have the same dead start as the scenario tiles. FeatureGeneratorViewModel.selectedIntensity is fixed to .sharp (FeatureGenerator.swift:35), so on a device without Apple's model these tools return a canned line by default, although the screen has its own cloud-consent sheet and Vent would work. Their banner also gives no reason: CuratedNoticeBanner() at :465 has no reason argument, unlike the main generator. Fix it together with first-session#0 by using Intensity.firstSessionDefault. I read the code and did not run it.
- The paywall shows nothing between the tap and Apple's sheet, and it does not block a second tap. buy() in PaywallView.swift:374-382 starts a Task with no in-progress state, and the plan rows are never disabled. The project's own age-signal record lists this under 'For a later version', but no candidate here picked it up. It is about an hour of work on the only screen that earns money. Only with a release that ships anyway.
- Bundling matters more than any single item. None of the binary candidates justifies a release alone. Together, the in-app iCloud words, the dead starts, the fake rewrite button, the loading label, the sample count and the paywall feedback make one small 1.9.3 of roughly 10-12 hours, with the store name riding along. It should not start until 1.9.2 is live on both platforms, and should be submitted before April 2027, when by the maintenance record iPhone Duo screenshots become mandatory for builds made with SDK 27.1 or later. If Jason does not want another binary, the honest plan is only the web words, the README and phone number, the archive copy and the model-expiry check.
- The public README is false. gh reports JasonYeYuhe/RoastMate-iOS as PUBLIC, and README.md on both main and the working branch says 'No third-party AI service, no network requests, no data collection' while Vent and Feral send text to a third-party LLM through the Worker. It also gives May's status. Fix the top paragraph now; no release is needed, but the wording needs Jason's approval.
- Jason's personal phone number and iCloud email are in that public repo, on main and on the working branch: docs/ASC_FINAL_SUBMISSION_CHECKLIST.md:122-123 and docs/SHIP_HANDOFF.md:26-27. Removing the lines does not remove them from git history. Making the repo private would hide them, but check first what that does to GitHub's Mac runner minutes, which the older-iOS check depends on. This is Jason's decision; tell him.
- Nobody is watching the 1.9.2 review. roastmate-180-review-watch is disabled, and the weekly readout has no version-state check. 1.9.2 releases automatically, must be live before 2027-01-12, and iOS was already rejected once. This matters more than any candidate here: the new session should check App Store Connect daily, or ask Jason to approve a small read-only watch, and must not start anything that needs the review slot before both platforms are live.
- iOS 18-25 voice very likely loses everything said before a pause. LegacySpeechBackend (SpeechRecognitionBackend.swift, recognitionTask handler) sets lastText = text on every result and never keeps earlier phrases. Several Apple Developer Forums threads (for example 762952, 770278, 731761) report that on-device recognition on iOS 18 restarts its text after a 1-2 s pause. 1.9.2 fixed the same symptom only in the iOS 26 backend, and its record lists this one as 'not checked'. Not reproduced here. It would hit ordinary voice use, so it matters more than the interruption handling in device-risk#2. Fix: when a new partial is much shorter than, and does not continue, the previous one, keep the prev
- No binary candidate justifies a release alone. If Jason wants a 1.9.3, a sensible small bundle is first-session#1, first-session#3, rewrite-quality#0 (append version), money-path#0, the two-part device-risk#2 with the iOS 18 pause fix, the onboarding strings, and the screenshot deletions: about 12 hours by these estimates. Submit it only after 1.9.2 is live on both platforms. It should not be sold as something that will change the 02-04 payer read.

DROPPED ['device-risk#1 Actually turn iCloud sync on', 'device-risk#6 Fix the iOS 18 recognizer losing text after a pause', 'device-risk#7 Add crash reporting or a weekly crash query', 'rewrite-quality#2 Another prompt or check aimed at rewrite accuracy', 'rewrite-quality#3 Cloud rewrite for users who already allowed cloud Vent', "rewrite-quality#4 Apple's Private Cloud Compute model for the rewrite", 'store-funnel#5 Custom product page or captioned iPhone screenshots', 'store-funnel#6 Advertise voice input in the listing', 'store-funnel#7 A version, or paid ads, just to improve the store page', 'calendar#5 Prepare iPhone Duo screenshots now', 'calendar#6 Renew the signing certificate before 2027-05-13', 'money-path#4 Lifetime Pro (B8), re-scoped', 'money-path#5 Free trial on Pro Monthly', 'housekeeping#6 Remove the Watch target, Echoes and roommate code, or the share card', 'housekeeping#7 Move the repo out of iCloud, or rename the working branch']
