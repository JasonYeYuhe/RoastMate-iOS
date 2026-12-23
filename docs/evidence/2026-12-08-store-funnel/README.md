# Store funnel read, 2026-12-08: no store-page work; the limit is visibility in Taiwan

> **Corrected 12-17.** The 12-08 version, and my message to Jason that day, misstated four things:
> - **The analysts did not agree on doing nothing.** Two of the three recommended store-page work: a custom
>   product page, and a version-only release with new screenshots. Only the skeptic said to do almost nothing. All
>   three did agree that the effect is small and hard to measure.
> - **The size of the effect.** "At most 1 download a month" was the skeptic's figure. The others estimated one
>   every 2–3 weeks, and 0.1–0.3 a week.
> - **Product pages do convert a little.** 2 of the 9 Gets were on a product page, reached by browsing. What had no
>   Gets was the 25 page views that came from *search*. "~7" was a wrong number.
> - **The 01-31 line is within reach.** See "Update 12-17" at the end.

Jason: 「你继续做吧 你全权负责」, then 「好的 你继续做吧」. So the question was what, if anything, is worth doing
on RoastMate during the code freeze. The read here is App Analytics' ongoing "Discovery and Engagement Standard"
report (r14, DAILY instances 10-31 → 12-06), all read-only.

## The numbers (de-duplicated)

**My first summary was wrong.** It went into the brief sent to the three analysts and into my 12-08 message to
Jason, and it overstated every count about 3×. Each daily instance re-delivers the previous days: 489 of 574
distinct rows appear 3 times. `scripts/asc_analytics.py` already de-duplicates; my scratchpad script did not.
All three analysts caught it independently, and I re-checked it before writing this.

| week | impressions | product page views | taps (Get + Open) |
|---|---|---|---|
| 10-26 (partial) | 22 | 1 | 0 |
| 11-02 | 83 | 5 | 2 |
| 11-09 | 75 | 10 | 2 |
| 11-16 | 80 | 7 | 1 |
| 11-23 | 64 | 5 | 2 |
| 11-30 (1.9.0 and 1.9.1 released) | 239, mostly Mac search worldwide | 8 | 6 |

- **Gets** (10-31 → 12-06):
  - 6 tapped straight from the search result card;
  - 2 from a product page reached by browse;
  - 1 from a store sheet.
- **Product page views from search:** 25, and **none became a Get**. Most Gets (6 of 9) happen on the search result
  card.
- **TW iPhone** (the target market): 30 impressions in 5 weeks, about 6 a week. 11 page views and 4 taps.
- **Who installs:** most Gets came from outside TW (FR, NL, AU, GB, US).
- **Noise:** some impressions come from devices that cannot install the app (Mac on macOS 13 or older, iPhone on
  iOS 17 or older). JP page views cluster on the release days, consistent with the owner checking the listing.

## The question put to three independent analysts

The prompt is in `brief-as-sent.md`, with the inflated numbers. Their answers are in `three-lenses.json`:
- **search-result tap-through:** a keyword-assigned custom product page with captioned screenshots, no binary;
- **product-page conversion:** a Taiwan-first rebuild of screenshots 1–3 in a version-only release;
- **skeptic:** do almost nothing; fix the numbers; take a keyword-rank baseline.

**What all three say:**
- The effect of any store-page change is small: from about +1 download a month (skeptic) to one every 2–3 weeks
  (search-result lens).
- It can't be measured at this traffic. A Product Page Optimization test would not reach significance.
- What limits growth most is how few people in Taiwan see the app.

**Where they differ:** whether to do it anyway.
- Search-result lens: yes, once, as a custom product page without a binary.
- Product-page lens: yes, once, in a release that changes only the version number.
- Skeptic: no; let captions and keywords ride a binary that ships for another reason.

## Decision (agent, under Jason's delegation)

- **No store-page work, and no 1.9.2.** This follows the skeptic, against the other two, because the gain is small,
  cannot be measured, and costs Jason review time on every public word. RoastMate stays in maintenance.
- **The one lever that could move the number costs money:** Apple Search Ads, keyword-targeted in TW. Spending is
  Jason's decision and is not set up. Nothing has been verified about its prices here.
- **If a binary ships for another reason later,** the cheap riders are already listed in `three-lenses.json`:
  captioned iPhone frames 1–3 in zh-Hant first, a ja name descriptor, and a zh-Hant Mac screenshot set.

## Update 12-17: downloads picked up after 1.9.1

First-time downloads (Sales reports, through 12-15): **14 since 11-05, 11 of them in the 13 days from 12-03 to
12-15.** By week: 1, 1, 0, 1, then 4 (week of 11-30), 6 (week of 12-07) and 1 so far (12-14, two days).
- By territory since 12-03: GB 3, TW 2, US 2, NZ 2, FR 1, HK 1.
- By source (Analytics, 10 of the 11 so far): 8 from App Store search, 1 browse, 1 app referrer.
- The cause is not known. Two things fit the dates, and this data can't separate them:
  - **1.9.0's store text**, live 11-30: new keywords in en-US, zh-Hant and ja, and a new zh-Hant subtitle. Most of
    the new downloads come from search. The 12-08 read missed this change.
  - two releases in four days (11-30 and 12-03).
- Purchases and trial starts in the window: 0.

**The 01-31 line.** 26 more are needed in the 47 days from 12-16, or 0.55 a day. The last 13 days ran at 0.85 a
day, so 40 is reachable if the pace holds. Reaching it only removes the "traffic-limited" label from the read. The
consequences in the v1.8 plan stay the same, and they turn on paid starts, which are still 0.

## Update 12-23: 15 downloads; the line is now less likely than not

Sales reports through 12-21, run by hand (the 12-21 scheduled readout failed: the Claude subscription had a payment
problem that day; scheduled tasks have run again since 12-22).

- **15 since 11-05.** Only one since 12-16 (12-20, TW iPhone). By week from 11-30: 4, 6, 2. The last three TW
  downloads were 12-03, 12-15 and 12-20.
- **40 by 01-31** needs 25 more in 41 days, 0.61 a day. The 22 days since 1.9.0 ran at 0.55 a day, which would end
  near 37; the last nine days ran at 0.22, which would end near 24. The 12-17 line "reachable if the pace holds" used
  a 13-day window that started on a release day.
- The slowdown is not proven: 2 in nine days against 4.9 expected has p = 0.13.
- The cause of the early-December rise is still unknown. The releases of 10-31 and 11-05 were followed by weeks of 1, 1
  and 0, so "a release brings downloads" does not hold on its own either.
- Purchases and trial starts: 0. Reviews: 0.
