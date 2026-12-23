# 1.9.2: 「改成能發的」 turns the loan around

The friend owes the user; the rewrite says 「我借了五千塊」 or 「あなたから借りた」.
33 of 60 stored zh/ja rewrites of four loan drafts did this, English 0 of 13.
It is older than macOS 27.3 and the owner fix.

## The fix

`RewriteLoanCheck` fires when the rewrite says the user borrowed or owes and
the user's own situation never does. It never decides who lent. Then up to two
more draws, the first with the draft placed before the situation (`draftFirst`),
the second with the usual prompt, and a labelled curated line if it is still
swapped. Skipped in Reply Helper and Social, where the "situation" is the other
party's message. The first draw's prompt is
byte-identical to 1.9.1's (compared on every stored dev input, 2026-12-23).

What was tried on `dev.json` (12 zh/ja lent drafts; the check counts, I read all):

| single draws | check fires |
|---|---|
| prompt as shipped | 11 of 36 |
| + one line "I did not borrow from them" (zh/ja, A) | 5 of 24, but the line gets pasted into the message; cut |
| + the same line in English (B) | 4 of 24, same problem; cut |
| draft only, no situation | 2 of 36, but it invents things; cut |
| draft first, situation as background | 4 of 47, all v10; used for the first redraw |

The two older money drafts r03 and r11 are not in that table: draft first
swapped 7 of 8 there, the usual prompt 8 of 20 in the os273/ownerfix runs. That
is why the second redraw goes back to the usual prompt.

A regex that decides who lent was designed first and dropped before any code:
it read 「借給我弟三千塊」 as the user borrowing.

Full path on dev (`runs/dev_cand1.jsonl`, 16 lent drafts x 4): 2 of 64 swapped
or garbled by my reading (v01, v10), 12 of 64 curated (some from the threat
judge, not from this check).

**Review before the gate (2026-12-23).** A reviewer wrote about 280 sentences
against the check. Fixed: denials (「不是我欠你」), quoted speech, 妳/您,
「你问我借了」, dropped subjects in ja (「あなたが困っていると言うから貸した」),
and lender's complaints that switched the check off (「跟我說下個月還錢」,
「好像我欠他」, 「勝手に借りていく」). The sentences are in
`RewriteLoanCheckTests`. Over 1,003 stored dev rewrites the only new fire is
v10's 「スーツケースを貸された」, a swap it used to miss.

Then the five hardest drafts x 6 (`runs/dev_cand2.jsonl`): 1 of 30 swapped
or garbled (v08 「あなたから一度だけ返済を要求された」, no pattern for it), 17 of 30
curated (r03 4, r11 2, v10 6, v07 3, v08 2; the same five gave 10 of 20 before
the change). Single draws with the usual prompt swap in 15 of 26 for r03 and 3
of 3 for v10, so those users mostly get the labelled sample.

## The gate (written before the sealed set is opened; unchanged since 7e12572)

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

## Result (2026-12-23): not shown on new drafts; lines 2-5 hold, so the fix ships as unproven

Candidate `b58600d` (`Shared/` from that commit). `runs/gate1.jsonl` has the 212
rows, `runs/gate1_verdicts.json` every reader's label and reason. The two readers
agreed on 199 of 205 model texts; the third settled 6, none of them "swapped".

| | control 1.9.1 | candidate | line |
|---|---|---|---|
| lent, swapped | 11 of 84 | 8 of 84 (Fisher p = 0.63) | control below 17: **not shown** (8 is also more than a third of 11) |
| borrowed, swapped | 1 of 16 | 1 of 16 | holds |
| lent, curated | 3 of 84 | 4 of 84 | holds (+1 point) |
| lent, other damage | 22 of 81 (27 %) | 24 of 80 (30 %) | holds (+3 points) |
| check fires on borrowed / no-loan control texts | 0 of 22 | | holds |

What this says:
- The sealed drafts rarely produce the plain 「我借了五千塊」 the check looks for:
  it fires on 4 of the control's 11 swaps (all g07, 「あなたからお金を借りた」) and
  on none of the texts the candidate showed.
- The 8 that got through: g06 x4 say she asked the user for the money
  (「2万1千円を求められた」), g12 is a dropped quote mark (「说…再给你」), and three
  do say it outright in a shape the check misses: g07 x2 「あなたは…私に5万円を
  貸したはず」, g05 「我知道你借我車」. I added no patterns for them: the build that
  ships is the one that was read, and no unseen drafts are left to check a change on.
- So the fix helps the typical draft it came from (「朋友跟我借了五千塊，說下個月
  還」: r03 swaps in 15 of 26 single draws, 0 of 10 shown now, 6 of those 10 as a
  labelled sample) and makes no measurable difference on unusual loans.
- **Bigger than the swap:** about 4 in 10 rewrites of these drafts are wrong in
  some way in both builds (readers: 33 of 81 and 32 of 80). One draft (g11,
  borrowed on a false story) came out wrong 12 of 12 times. That is the on-device
  model, not this change.
