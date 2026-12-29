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
| 2027-04 | iPhone Duo screenshots. Apple's [specification](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications) says apps built with SDK 27.1 or later, its [news post](https://developer.apple.com/news/?id=kkphp5qo) says any submitted app; both cover this one | none exist; matters only for an update from April on |
| 2027-05-13 | the Apple Distribution certificate in this Mac's keychain expires. The team has two more (05-09 and 2027-12-26) and two Mac Installer ones (05-22 and 2027-12-26), read from the API 12-29 | live apps are unaffected; check signing before the first build after that |

- **Year-end holidays:** Apple has announced no closure for 2026.
- **Xcode 27.3 (27C47)** is accepted ([release notes](https://developer.apple.com/help/app-store-connect/release-notes/), 12-14).
- **Group Purchases** (12-14): both Pro products are `multiSeatStatus: ENABLED` by default. No deadline; Jason's choice.
- **iOS / macOS 27.4** is in beta; the press expects late January to early February. Repeat the refusal probe then.
  macOS 27.3.1 (12-21) has not been probed; this Mac is still on 27.3.
- **Only Jason can see:** whether the latest developer agreement is accepted, and Small Business Program enrollment.

## 3. US age-signal laws: a decision for Jason, not legal advice

**Corrected 2026-12-29** from the statute texts and Apple's page of 12-23. 1.9.2 (in review) already asks for the signal.

- **California AB 1043, as amended by AB 1856** ([text](https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202520260AB1856),
  opens only in a real browser). From 2027-01-01 the developer requests a signal when the app is downloaded and launched;
  for copies downloaded earlier, before 2027-07-01. Not needed at every login, and the app must not prompt anyone to change
  their age. Up to $2,500 per affected child if negligent, $7,500 if intentional; only the Attorney General can sue.
  Apple names the Declared Age Range API for this and shares the category for accounts made from 2027-01-01 on
  iOS, iPadOS or macOS 27.3 and later ([Apple](https://developer.apple.com/support/age-assurance/)).
- **Texas SB 2420** has applied to new Apple Accounts since 2026-06-04
  ([Apple](https://developer.apple.com/news/?id=sg176nne)).
- **Utah:** developer duties begin **2027-05-06**, for phones and tablets, not Macs: request the category at download, and
  again at most once in 12 months ([13-76-202](https://le.utah.gov/xcode/Title13/Chapter76/13-76-S202.html)). 1.9.2 asks once per app version on
  the US store, which can be more often than that; check before 05-06.
- **Alabama** takes effect 2027-01-01, but Apple has paused its rollout there. **Louisiana:** 2027-07-01 (statute not read).
- **Here, on 12-23:** the app used none of Apple's age APIs; its own gate was a self-confirmation. An 18+ store rating does
  not remove the duty: Apple's page says an 18+ app must still ask where the law requires it.
- App Review does not check this today, so it does not block a submission.

## 4. Live checks

- Store lookup: 1.9.1 in TW, US, JP, HK and GB. Remote config and its mirror are identical. Privacy page 200.
- Cloud Vent on `b1611674`: zh_TW, en_US and ja_JP all 200 in 2.2–3.6 s.
- Downloads and pace: `../2026-12-08-store-funnel/README.md`, "Update 12-23".
