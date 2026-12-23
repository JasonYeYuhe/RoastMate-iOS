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

**Not covered here:** a real age answer and Apple's sheet (needs a signed-in iPhone, sandbox scenarios), iOS 18.5, the signed Mac app.
