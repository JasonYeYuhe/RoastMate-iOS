# 1.9.3: what was checked, 2026-12-30

Code: `11a086e` (first full draft) and `db62208` (review fixes). Control: 1.9.2 = `96e2357`.

| check | result |
|---|---|
| `scripts/mac-unit-tests.sh`, on both versions | 561 ran, passed except the known iPhone-wording test |
| iPhone Release build for testing, Mac Debug build, on both versions | exit 0 |
| Release paywall tests, iOS 27.0 simulator with Apple's model (`RoastMate-UITests`), after the fixes | 6 of 6 passed, with the new Argument Simulator test |
| GitHub run 52544437171: 1.9.2, the control | all passed except the purchase test on iOS 18.5: the simulator started the purchase later than the 300 s the test waited |
| GitHub run 52548548238: `11a086e` | all passed except the new small-iPhone test: paywall and purchase on iOS 18.5 and 26.2, launch and voice also on 27.2. Its own mistake: it tapped a sample that isn't among the five shown in English. Vent was in reach at 375 pt |
| GitHub run 52557897372: `db62208`, with the review fixes | everything passed, same coverage: on 27.2 only launch and voice. The Argument Simulator test skipped itself on 18.5 and 26.2 (no Apple model); it passed on iOS 27.0 here. The purchase test on iOS 18.5 took 351 s |
| iPhone SE shots from that run, en and ja, read by eye | consent sheet scrolls to its last line, nothing cut, both buttons always visible; Vent beside Sharp without dragging |
| GitHub run 52550450564 (`upgrade-check.yml`): 1.9.2 installed and started, then `11a086e` installed over it, iOS 18.5 and 26.2 | same store file, same rows (24 sessions, 27 texts, 1 thread), a write went in, no crash report |
| `store-trial.swift`: `cloudKitDatabase: .none` on a copy of a real Mac store with its `-wal` and `-shm` | same rows, a write showed after a reopen, `integrity_check` ok |
| Mac consent sheet drawn off screen at 440 x 600, en and ja | all text and both buttons visible |

So the app no longer attempts the iCloud sync that never worked (`.none` stays in `SharedModelContainer`).

## Independent review of `11a086e`
Four reviewers, each finding then attacked by a second agent. 14 findings: 11 judged real, 3 refuted (two
of those are test weaknesses older than this commit, fixed anyway). Two findings said the upgrade check was missing: it
ran on its own branch, see the table.
Fixed: typed text that got only an example stays when voice is added; the "couldn't rewrite" line shows under the draft
it is about and in the app's language; the help line shows in the Argument Simulator's first screen and does not carry over
to a new text; a price request that hangs gives Retry after 15 s; the paywall can't be opened over a running Restore in
Settings; the voice joining rule is one tested function; five test weaknesses.

A second review looked only at `db62208` (two reviewers, two verifiers): 4 small findings, all real, all fixed in the next
commit. The trial line now follows whichever price load fills the list; the Argument Simulator test skips a Debug build;
an example no longer counts as an answer in the sample test, with a positive check of the same match on iOS 18.5; this
record no longer says the purchase was tested on 27.2. After it: 561 unit tests, both builds and the six paywall tests on
iOS 27.0 passed again, and GitHub run 52566730570 (`0c24981`) passed every job, same coverage as above.

Not covered: a real microphone, a real purchase, a real device.
