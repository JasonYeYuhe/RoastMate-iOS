# 1.9.2 age signal: simulator run, 2026-12-24

Device: `RoastMate-UITests` (iPhone 17 Pro, iOS 27.0), no Apple Account signed in. StoreKit reports the US storefront
there, and Apple's `requiredRegulatoryFeatures` contains `declaredAgeRangeRequired`, so the app really asks Apple.
App: Release, ad-hoc signed with the entitlements.

| check | result |
|---|---|
| `scripts/preflight.sh` (Debug, before the fix below) | 80 pass, 0 fail; 553 unit tests, 11 UI tests, 0 failures, 12 skipped |
| after the fix, Release build: all unit tests + `PaywallFlowUITests` | 0 failures; both paywall tests really ran (they skip on Debug) |
| upgrade: 1.9.1 (31), 17+ confirmed, then 1.9.2 installed over it | only the age page shows, and it says 18 |
| fresh install (ja) | the four onboarding pages show on the first launch, last one says 18 |
| after "I'm 18+" | Apple's request runs (`has required entitlement : true`), comes back with no age, the person is let in |
| blocked screen, four languages | complete, nothing cut off (`sim-blocked-4-languages.png`) |
| blocked, relaunched / "Check again" tapped | stays blocked; each asks Apple again |

**Found and fixed: it asked at every launch.** The rule Jason approved is once per app version. The US flag above
also triggered a request at each cold launch, and each one covers the app for a moment (1.5–4 s here, on a busy Mac).
Now the flag counts only if this version has not asked yet. Checked by counting `requestAgeRange` in the log: relaunch
0 (was 1), last asked by an older version 1, blocked 1.

**Differs from the code comment:** with no Apple Account, Apple did not answer `invalidAccount`, so the app counts it as
asked and tries again with the next version, not at the next launch. The person is let in either way.

**Not covered here:** a real age answer and Apple's sheet (needs a signed-in iPhone, sandbox scenarios).

## 2026-12-25: older iOS, and the signed Mac app

Jason handed the device test over (「你来测试吧 我不测试了」). This Mac had 18 GB free, so the older systems ran on
GitHub's Macs (`.github/workflows/older-ios-check.yml`, Release build of the same sources).

| check | result |
|---|---|
| iOS 18.5 and 26.2: fresh launch, launch after the 18+ confirmation, blocked launch | all run, no crash (`ios-18.5-and-26.2-launch.png`); `DeclaredAgeRange` is weak-linked |
| iOS 18.5 UI test `test_firstLaunch_confirms18Once` (real first launch, no `-uitest`) | passes: four pages, "I'm 18+", the app opens, not asked again |
| iOS 26.2, US storefront | the request reaches Apple (`requestAgeRange`) on the confirmed and the blocked launch |

Mac: the uploaded archive (32), exported again with the development certificate, on macOS 27.3 with Jason's signed-in
Apple Account. TestFlight on this Mac did not list the app.

| state | requests to Apple | what the app did |
|---|---|---|
| 18+ confirmed, store not US | 0 | opens normally |
| blocked, relaunched | 1 | Apple's service accepts the entitlement, answers in under a second without a sheet and without a range; stays blocked, "asked in 1.9.2" saved |
| blocked, "Check again" | 1 more | stays blocked |

**Still not seen:** a shared range (under 18 or 18+) coming back from Apple. That mapping is covered by unit tests only.
Reading the system log needs `/usr/bin/log`: in zsh, `log` is a builtin and prints nothing useful.

## 2026-12-25: purchases on iOS 18 work; the simulator only starts them minutes late

On iOS 18.5 `PaywallFlowUITests` tapped Yearly and nothing happened for the 20 s it waits. Everything ran on GitHub's
`macos-15`.

| what ran | iOS 18.5 | iOS 18.6 | iOS 26.2 |
|---|---|---|---|
| 1.9.2 (32), as shipped | stalls | stalls | passes 2/2 |
| 1.9.1, the live version | stalls | not run | not run |
| 1.9.2 with `product.purchase()` instead of SwiftUI's purchase action | stalls | stalls | not run |
| **a one-button app with none of our code** (`ios18-purchase-control/`), Xcode 26.3 | **stalls** | not run | **passes** |
| the same app built and run with Xcode 16 | **stalls** | **stalls** | not run |
| **1.9.2 (32) again, waiting up to 4 minutes** | **passes**: payment, "Got it", Pro style, Generate runs | **passes** | not run |
| the one-button app, waiting up to 4 minutes | passes, the purchase starts after 3 min 51 s | passes | not run |

So the stall is Apple's simulator, not the app, and not new. In the logs StoreKit's service (`storekitd`) takes the
app's transaction query at launch and answers it only one to several minutes later; the purchase waits behind it, then
completes in half a second.

- One RoastMate run on 26.2 also failed, in the control run only: the job had removed the one-button app and put
  RoastMate in its place, so StoreKit used the sandbox store and stopped at its sign-in. My harness, not the app.
- **Not checked:** a purchase on a real iOS 18 device. Of the 11 first-time iPhone downloads in Apple's
  reports for the last ~35 days, none was on iOS 18.
- iOS 18.5 unit tests: 553 run, 1 fails, `testCatchesBareTwoCharChineseName` (the share card doesn't mask 「张伟」);
  the same test fails on 1.9.1.
- `test_firstLaunch_confirms18Once` needs a device that never had the app: any `-uitest` launch confirms 18+ first.

**Submitted 2026-12-25 16:04 JST**, iOS and macOS, released automatically after approval. Set just before: build 32 on
both drafts, the 1.9.2 reviewer notes, "Age Assurance" = Yes (rating still 18+), the three web pages live.

**For a later version** (from the pre-submission review, none blocks 1.9.2):
- The paywall shows nothing between the tap and Apple's sheet; a slow App Store looks like a dead button.
- US users whose Apple Account can't share an age range (work or school accounts) are asked at every launch on iOS 27.
- On a Mac, launching once with `-uitest` clears the under-18 block; keep that switch out of Release builds.
- On iOS 18.5 the share card doesn't mask a two-character name like 「张伟」 (same on 1.9.1).
- Web texts: the home page still says "5 generations per day" and that cloud AI is on by default; Terms §4 says credits
  buy rewrites (they are free); "delete the app" doesn't remove the data on a Mac.

The restored cloud check (run 51745316601) agrees: first launch, UI and paywall tests pass on iOS 18.5 and the paywall
on 26.2, without swapping apps; the only failure is the name-masking unit test, on 1.9.1 as well.
