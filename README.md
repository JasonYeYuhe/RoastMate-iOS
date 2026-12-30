# RoastMate AI (帮你骂 / 幫你罵)

An app for iPhone and Mac. Write down what made you angry, and it writes
a private draft to let it out, or a reply you can send.

[App Store](https://apps.apple.com/app/id6769317103) ·
[Website](https://jasonyeyuhe.github.io/RoastMate/) ·
[Privacy](https://jasonyeyuhe.github.io/RoastMate/privacy.html) ·
[Support](https://jasonyeyuhe.github.io/RoastMate/support.html)

**Which branch to read:** the current code is on
[`feature/v1.4-track-b`](https://github.com/JasonYeYuhe/RoastMate-iOS/tree/feature/v1.4-track-b).
`main` holds this page and old code from May 2026. Everything below is
about the current code.

## Platforms

- iPhone: iOS 18 or later. On an iPad it runs as an iPhone app.
- Mac: macOS 14 or later.
- Languages: English, Simplified Chinese, Traditional Chinese, Japanese.
- For adults (18+). There is no Apple Watch app on the App Store.

## What runs where

| In the app | What writes the text |
|---|---|
| Composed, Sharp, Savage, "Make it sendable", Argument Simulator | Apple's Foundation Models, on the device |
| Vent, Feral | a cloud model, only after you allow it |
| Roommate group (only in Simplified Chinese) | a cloud model, after a separate permission |

- Apple's model needs iOS 26 or macOS 26 with Apple Intelligence turned on.
  Without it, Composed, Sharp and Savage show examples written in advance,
  labelled as examples.
- Cloud requests go to our Cloudflare Worker (`cloud-worker/`) and from there
  to OpenRouter. If you don't allow the cloud, nothing you type is sent, and
  Vent and Feral show labelled examples.
- Voice input on iPhone is turned into text on the device.

## Your data

- History, settings and credits are stored on the device. They are not sent to
  us, and the App Store app does not sync them between devices.
- A cloud request carries what you typed, the mode, the style, the language and
  a random ID used for the daily limit. For Pro subscribers the app also sends
  the receipt signed by Apple, to get the higher limit.
- The Worker does not store the text. It keeps short-lived counters for the
  daily limits. Its logs go to Datadog and hold facts like result, time, model
  and language, not the text or the ID. OpenRouter and the company that runs
  the model handle the request under their own rules.
- At launch the app downloads a small settings file from the website, which can
  switch features off. The app puts no user data in that request.
- The app contains no analytics, advertising or other third-party SDK. The usage
  counts in Settings are off by default and leave the device only if you export them.

## What is in this repo

| Folder | What it is |
|---|---|
| `RoastMate/`, `RoastMateMac/` | the iPhone app, whose screens the Mac app also uses; the Mac menu bar item |
| `RoastMateShare/`, `RoastMateControls/` | the iPhone share extension; the Quick Vent button |
| `RoastMateWatch/` | a watch app that is not part of the App Store app |
| `Shared/` | models, prompts, safety filter, services, app texts |
| `RoastMateTests/`, `RoastMateUITests/` | unit tests (for `Shared/`); UI tests |
| `cloud-worker/` | the Cloudflare Worker for the cloud modes |
| `research/`, `evals/` | the settings file read at launch and an old user survey; text quality checks |
| `metadata/`, `marketing/` | App Store texts, screenshots, images |
| `docs/` | plans and test records; the older ones are out of date, and `docs/site/` is not the live website |

## Build and test

You need Xcode (the app is built with Xcode 27) and XcodeGen.

```bash
git clone -b feature/v1.4-track-b https://github.com/JasonYeYuhe/RoastMate-iOS.git
cd RoastMate-iOS
xcodegen generate            # writes RoastMate.xcodeproj from project.yml
open RoastMate.xcodeproj     # schemes: RoastMate (iPhone), RoastMateMac

scripts/mac-unit-tests.sh    # unit tests on the Mac, no simulator
scripts/preflight.sh         # before a release: files, all builds, unit and UI tests
(cd cloud-worker && npm install && npm test)   # Worker tests
```

- Change `project.yml`, not the Xcode project: `xcodegen generate` overwrites it.
- `mac-unit-tests.sh` expects one test to fail on a Mac and still says "passed".
- `preflight.sh` needs the iOS and watchOS simulators. It uses "iPhone 17 Pro";
  set `ROASTMATE_TEST_DEVICE` to use another one.
- Debug builds always act as Pro and call the live Worker.

## License

Personal project, all rights reserved.
