# 1.9.2 (32) rejected on iOS for a crash; two voice crashes found and fixed for build 33

2026-12-26. App Review's automated notice said "The app crashed after the initial launch". No log, device or
OS version was attached. **What the reviewer hit is not known.** Both crashes below are real, both are in code that has
not changed since 1.6.0, so the live 1.9.1 has them too.

## What crashed

| # | where | needs | seen on |
|---|---|---|---|
| 1 | the answer to Apple's speech-recognition prompt (`VoiceVentTranscriber.requestPermissions`) | tapping the microphone and allowing both prompts | iPad Pro 13 (M4), iPadOS 27.3; iOS 18.5 simulator, twice |
| 2 | the first microphone buffer given to `AnalyzerInput(buffer:)` (`ModernSpeechBackend`) | getting past 1 | the same iPad, with only 1 fixed |

1. The system answers on a background thread. The closure was written inside a `@MainActor` class without `@Sendable`,
   so Swift 6 checks for the main thread and ends the process. Crash log, build 32: `_dispatch_assert_queue_fail` ←
   `swift_task_isCurrentExecutor…` ← `closure #1 in closure #2 in static VoiceVentTranscriber.requestPermissions`.
   The microphone tap (both backends) and the `recognitionTask` handler had the same mistake.
2. The speech framework logs `Failed precondition: Audio sample data must be 16-bit signed integers` and stops the app.
   The microphone delivers 48 kHz floats. The code asked for the model's format and never converted to it. A ten-line
   program on macOS 27.3 reproduces it: 32-bit float buffers stop it, 16-bit ones do not.

So voice can't have worked on iOS 27 in any version since 1.6.0. Simulators did not show crash 2: with only crash 1 fixed, the
iOS 27.2 simulator passed the voice test twice.

## Fixes

- `5386eb5` closures the system calls on its own threads are `@Sendable`.
- `7541de6` `MicBufferConverter` turns each buffer into the model's format; unit test
  `MicBufferConverterTests`; UI test `test_voice_survivesPermissionPromptsAndRecording`.
- `fddb92e` build number 33.

## A review of the fixed code found more; also fixed in 33

Three reviewers and two refuters, each claim proved with the repo's own files on macOS 27.3. All are older than 1.9.2.

| what happened | fix |
|---|---|
| Tapping "Allow" twice started recording twice; the second microphone tap ends the app | one capture per sheet (`VoiceVentTranscriber`) |
| A pause of about 2 s, or about a minute of talking, dropped everything said before it | finished phrases are kept (`ModernSpeechBackend`) |
| Closing the sheet while the speech model downloads: the microphone opened afterwards, with no sheet | the start stops if the sheet has closed |
| iOS 18: `installTap` with a 0 Hz format ends the app (never seen on a device) | a check before it |

End to end on the Mac (final code, file audio in place of the microphone, three sentences with 2.6 s pauses): all three
come back, in English and Chinese. Without these fixes the same program returns only the last sentence, ends on a double start,
and leaves the microphone running after an early close.

The reviewers found no crash outside voice: 571 main-actor checks in the app were listed, and the only ones the system calls on
a background thread were the four fixed ones.

**For a later version:** a call, Siri or the screen locking ends the recording while the sheet still shows it as running; a USB
interface with 3 or more inputs gives silence; the iOS 18 recognizer may also restart its text after a pause (not checked).

## Checks

| check | result |
|---|---|
| iPad, build 32, voice | crash 1 |
| iPad, 33 with fix 1 only, voice | crash 2 |
| iPad, 33 with both fixes: onboarding, 18+, relaunch, four tabs | passed |
| iPad, 33 with all fixes (`96e2357`), voice with two spoken sentences | **not done**: the iPad was touched, then locked, then taken along; Jason, 12-26: 「不用管ipad了 跳过」 |
| iPad, 33 with fix 1 only, "blocked" planted so Apple's age request runs | no crash; Japan store, no sheet shown |
| iOS 18.5 simulator, voice: build 32 / fix 1 | crashed twice / passed twice |
| iOS 27.2 simulator, voice: build 32 / fix 1 | crashed when asked for permission, passed once allowed / passed twice |
| iOS 27.2 simulator, build 32: four launches with the age page in each state | no crash |
| unit tests on the Mac | 554, one skipped, one known failure (iPhone wording) |
| GitHub run 51921178343, all fixes (`96e2357`), iOS 18.5 and 26.2 | same tests, "Allow" now tapped twice: all passed, with the same single unit-test failure as 1.9.1 |
| GitHub run 51915025417, both fixes (`d75a31c`), iOS 18.5 and 26.2 | launch, first launch, voice, paywall passed on what they cover; unit tests on 18.5 fail only `testCatchesBareTwoCharChineseName`, as 1.9.1 does |

## Resubmitted

Build 33 (made from `96e2357`) uploaded 12-26 17:46 JST, attached to iOS 1.9.2, the rejected item marked resolved, the same
submission `64139c91` sent again at 17:49 JST: `WAITING_FOR_REVIEW`, `AFTER_APPROVAL`. What's New is
unchanged. No reply was written to App Review. macOS 32 was not touched.

**Never seen:** the final voice code with a real microphone. The conversion that fixes crash 2 passed a unit test and the
Mac end-to-end program; simulators can't show that crash. If App Review reports a crash again, ask for the log first.

The crash logs stay out of the repo: they carry device identifiers.
