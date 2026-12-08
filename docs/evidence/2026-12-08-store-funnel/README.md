# Store funnel read, 2026-12-08: no store-page work; the limit is visibility in Taiwan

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
- **Product page views from search:** 25 (de-duplicated: ~7), and **none became a Get**. The search result card,
  not the product page, is where people decide.
- **TW iPhone** (the target market): 30 impressions in 5 weeks, about 6 a week. 11 page views and 4 taps.
- **Who installs:** most Gets came from outside TW (FR, NL, AU, GB, US).
- **Noise:** some impressions come from devices that cannot install the app (Mac on macOS 13 or older, iPhone on
  iOS 17 or older). JP page views cluster on the release days, consistent with the owner checking the listing.

## The question put to three independent analysts

The prompt is in `brief-as-sent.md`, with the inflated numbers. Their answers are in `three-lenses.json`:
- **search-result tap-through:** a keyword-assigned custom product page with captioned screenshots, no binary;
- **product-page conversion:** a Taiwan-first rebuild of screenshots 1–3 in a version-only release;
- **skeptic:** do almost nothing; fix the numbers; take a keyword-rank baseline.

**Where all three agree, once the numbers are corrected:**
- Store-page work (captions, a custom product page, an iOS 27 search asset, name or subtitle) adds at most about 1
  download a month.
- At ~6 TW impressions a week, no store-page lever can be measured in any useful time. PPO cannot reach
  significance within its 90-day limit.
- The binding limit is visibility in Taiwan. Only outside traffic (the owner's posts) or paid search ads change
  it.

They also agree on what not to do:
- ship a binary only for metadata;
- re-pitch the declined In-App Event;
- touch the icon during the freeze;
- solicit reviews.

## Decision (agent, under Jason's delegation)

- **No store-page work, and no 1.9.2.** RoastMate stays in maintenance as planned.
- **The one lever that could move the number costs money:** Apple Search Ads, keyword-targeted in TW. Spending is
  Jason's decision and is not set up. Nothing has been verified about its prices here.
- **If a binary ships for another reason later,** the cheap riders are already listed in `three-lenses.json`:
  captioned iPhone frames 1–3 in zh-Hant first, a ja name descriptor, and a zh-Hant Mac screenshot set.
