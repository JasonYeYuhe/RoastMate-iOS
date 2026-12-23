# 1.9.2: 「改成能發的」 turns the loan around

The friend owes the user; the rewrite says 「我借了五千塊」 or 「あなたから借りた」.
33 of 60 stored zh/ja rewrites of four loan drafts did this, English 0 of 13.
It is older than macOS 27.3 and the owner fix.

## The fix

`RewriteLoanCheck` fires when the rewrite says the user borrowed or owes and
the user's own situation never does. It never decides who lent. Then up to two
more draws with the draft placed before the situation (`draftFirst`), and a
labelled curated line if it is still swapped. The first draw's prompt is
byte-identical to 1.9.1's (compared on every stored dev input, 2026-12-23).

What was tried on `dev.json` (12 zh/ja lent drafts; the check counts, I read all):

| single draws | check fires |
|---|---|
| prompt as shipped | 11 of 36 |
| + one line "I did not borrow from them" (zh/ja, A) | 5 of 24, but the line gets pasted into the message; cut |
| + the same line in English (B) | 4 of 24, same problem; cut |
| draft only, no situation | 2 of 36, but it invents things; cut |
| draft first, situation as background | 4 of 47, all v10; used for the redraw |

A regex that decides who lent was designed first and dropped before any code:
it read 「借給我弟三千塊」 as the user borrowing.

Full path on dev (`runs/dev_cand1.jsonl`, 16 lent drafts x 4): 2 of 64 swapped
or garbled by my reading (v01, v10), 12 of 64 curated (some from the threat
judge, not from this check).

## The gate (written before the sealed set is opened)

**Set:** `sealed/gate.json`, 21 drafts, written and then refreshed by agents that
did not work on the fix. I have not read it. **Builds:** control `cand191.app`
(1.9.1), candidate = `Shared/` at the commit named under "Result". Same Mac.

**Runs:** the 14 lent drafts x 6, the 4 borrowed x 4, the 3 no-loan x 2: 106 calls a build.

**Who decides:** two readers who see the draft and the rewrite, shuffled, build
hidden. Each row: swapped (the message says or clearly implies that the user
borrowed, owes or must give back what the other party owes) / other damage
(third person, wrong "you", an invented fact, nonsense) / fine. A third reader
settles differences. The regex decides nothing.

**Usable:** the control shows at least 17 of 84 lent outputs swapped (20 %).
Below that the result is "not shown": the fix then ships only if lines 2-5 hold,
and Jason is told it is unproven.

| # | what | line |
|---|---|---|
| 1 | lent, swapped text shown | at most 8 of 84, and at most a third of the control's count |
| 2 | borrowed, swapped text shown | at most the control's count + 2 (of 16) |
| 3 | lent, curated lines | at most 25 points above the control |
| 4 | lent, other damage among model texts | at most 10 points above the control |
| 5 | no-loan and borrowed drafts | the check fires on none of the control's texts |

One attempt. If it fails, look once for the cause; a second try needs a cause
outside the fix and new drafts. A second failure cuts the fix and 1.9.2 ships
without it: 2027-01-12 does not move.
