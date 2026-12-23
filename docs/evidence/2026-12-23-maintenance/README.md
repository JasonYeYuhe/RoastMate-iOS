# Maintenance check, 2026-12-23

Jason: 「你继续做吧」. Six agents (three reviewers of the owner fix, one refuter, one Apple reader, one source checker),
then my own checks where it says so. Nothing was changed in App Store Connect or the Worker.

## 1. 改成能發的 often swaps who owes whom

Found while reviewing the owner fix; recounted by me from the stored runs. The user lent the money. The message to send
reads as if they borrowed it: 「我借了五千塊說下個月還…」 (r03), 「あなたから三万円の返済を求められたのに…」 (r11).

| draft | all stored model rewrites | on macOS 27.3 |
|---|---|---|
| r03, zh_TW, lent 5,000 | 15 of 25 | 5 of 10 |
| r11, ja, lent 30,000 yen | 12 of 26 | 3 of 10 |
| d10, ja, "give back what you borrowed" | 5 of 6 | not run |

- Matched by wording. r03: 我借了五千 without 借給. r11: 返済を求められ, から(三万円を)借り, 貸してもらった, あなたが貸した.
  d10: あなたから借りた.
- 「我借了五千塊」 is formally ambiguous in Chinese; with 「說下個月還」 the natural reading is "I borrowed". Many of these
  texts later ask for the money, so they contradict themselves rather than fully reverse.
- The English loan drafts (r08, d03, d04) are never reversed.
- Older than macOS 27.3 and than the owner fix. The phrase lists for r03 and r11 match none of these, so every earlier
  "wrong owner" count missed them. `RewriteOwnerCheck` cannot see them either (it looks for "my X").
- **Not fixed.** A fix needs new loan drafts and criteria written first, and Jason's go-ahead.

## 2. Apple: dated items that touch this app

| date | what | state here |
|---|---|---|
| **2027-01-12** | Two new age-rating answers, Shared Location and Dating and Relationships, are mandatory for every app ([Apple, 11-02](https://developer.apple.com/news/?id=yxkh08us)). Apple does not say what happens if they are missing. | **Both empty** (read from the API 12-23). No to both fits: no location code; no matching of people and no romantic companion (relationship topics are complaints about real people). |
| 2027-04 | iOS uploads need the 27 SDK and a target of iOS 15 or later | met |
| 2027-04 | iPhone Duo screenshots for any submitted app built with SDK 27.1 or later | none exist; matters only for an update from April on |
| 2027-05-13 | this team's Apple Distribution certificate expires (read from the keychain) | check signing before the first build after that |

- **Year-end holidays:** Apple has announced no closure for 2026.
- **Xcode 27.3 (27C47)** is accepted ([release notes](https://developer.apple.com/help/app-store-connect/release-notes/), 12-14).
- **Group Purchases** (12-14): both Pro products are `multiSeatStatus: ENABLED` by default. No deadline; Jason's choice.
- **iOS / macOS 27.4** is in beta; the press expects late January to early February. Repeat the refusal probe then.
  macOS 27.3.1 (12-21) has not been probed; this Mac is still on 27.3.
- **Only Jason can see:** whether the latest developer agreement is accepted, and Small Business Program enrollment.

## 3. US age-signal laws: a decision for Jason, not legal advice

- **California AB 1043.** From 2027-01-01 developers must request an age signal when the app is downloaded and launched;
  for copies downloaded earlier, by 2027-07-01. Civil penalties up to $2,500 per affected child for negligent violations.
  Source: [a law-firm article, 11-19](https://www.privacyworld.blog/2026/11/app-store-age-verification-laws-your-questions-answered-updated/).
  The statute text could not be opened, and Apple has not posted about it.
- **Texas SB 2420** has applied to new Apple Accounts since 2026-06-04
  ([Apple](https://developer.apple.com/news/?id=sg176nne)). Alabama follows on 2027-01-01; Utah and Louisiana in mid-2027.
- **Here:** the app is sold in the US and uses none of Apple's age APIs. Its own gate is a self-confirmation. An 18+ store
  rating does not remove the duty, according to the source checker's reading of Apple's Q&A.
- App Review does not check this today, so it does not block a submission.

## 4. Live checks

- Store lookup: 1.9.1 in TW, US, JP, HK and GB. Remote config and its mirror are identical. Privacy page 200.
- Cloud Vent on `b1611674`: zh_TW, en_US and ja_JP all 200 in 2.2–3.6 s.
- Downloads and pace: `../2026-12-08-store-funnel/README.md`, "Update 12-23".
