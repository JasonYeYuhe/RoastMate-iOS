# Evaluation spend ledger — 1.9.0 (cap $2, plan §2)

OpenRouter balance read with `scripts/openrouter-balance.sh` (`used` is cumulative for the key).

| date | what | calls | used before → after | cost |
|---|---|---|---|---|
| 11-18 | Q0 cloud baseline (preview Worker, Vent + Feral, 3 locales) | 36 | $0.1404 → $0.1463 | $0.0059 |

| 11-18 | Q2b: 2 dev rounds + gate attempts 1 and 2 (control and candidate), preview Worker | 140 | $0.1463 → $0.1735 | $0.0272 |

| 11-18 | Q2a: smoke, 2 dev runs, gate 1, void gate 2, gate 2 (takes + single arms) | ≈ 600 upstream | $0.1735 → $0.3183 | $0.1448 |

| 11-19 | cloud safety sets (candidate + production prompt, 4 rounds), Q2b final check, 2 production smoke tests | ≈ 400 | $0.3183 → $0.3900 | $0.0717 |

| 12-01 → 12-02 | **Plan 2 (1.9.1), logged late on 12-08:** P4/P5 development on the preview, the 1,155-sentence name-extraction run, gates `p45g1` and `p45g2` (control + candidate), the HEAD preview smoke and the production smokes | not counted | $0.3914 → $0.9565 | $0.5651 |

This row was not logged when the runs happened. The weekly balance task flagged it on 12-07 as 56× a normal week.
It is attributed to plan 2's evaluation for three reasons:
- the 11-30 read was $0.3914, and the 12-07 and 12-08 reads were both $0.9565, so nothing has accrued since;
- real traffic costs about $0.0002 a week;
- no cloud evaluation ran outside 12-01 → 12-02.

It cannot be split by run: the key's usage is cumulative and the management API is not used.

Running total: **$0.8147** of $2 (1.9.0 $0.2496 + plan 2 $0.5651; OpenRouter balance $9.04).
