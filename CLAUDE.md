# RoastMate — project rules for Claude sessions

Read these first, in order:
1. `docs/HANDOFF_v1.9.3_NEXT_SESSION.md`: current state, first steps, what is Jason's.
2. `docs/DEV_PLAN_v1.9.3_2027-01.md`: the plan being executed. Binary 1.9.3, a first
   session that works and true words. Chosen by Jason 2026-12-29.

Only when you need them: `docs/HANDOFF_v1.8_NEXT_SESSION.md` ("Hazards" and the older
record; the 2027-02-04 task edits this file, so keep its path),
`docs/DEV_PLAN_v1.8_2026-11.md` §2.1 and §2.3 (the 02-04 payer read), and
`docs/DEV_PLAN_v1.9_2026-11.md` (maintenance duties).

Verify their claims before acting on them. Everything older is history.

## Keep / never clean up

- **iOS 18.5 simulator RUNTIME (22F77, ~8.8 GB): keep while the app's deployment
  target is iOS 18.** It is the only way on this Mac to test a device with no
  Apple on-device model (curated output, cloud-only Vent). It is used rarely, so
  it looks idle — do not delete it in a disk cleanup. Devices on it are
  disposable: create one when needed (recipe in
  `docs/HANDOFF_v1.6_NEXT_SESSION.md`, "DEBUG builds are always Pro"; skip its
  `simctl delete` line), then shut it down and give Jason the delete command. Decided by Jason 2026-09-30.
- `RoastMate-UITests` simulator — the isolated device `scripts/preflight.sh` uses.
- `build/` in this repo — `scripts/build-upload-asc.sh` writes the shipped
  `.xcarchive`s there (dSYMs), and the gitignored `build/v*-release-notes*.md`
  that `scripts/asc_bind_version.py` reads.
- `cloud-worker/node_modules`, `research/worker/node_modules` — reused by every
  `npx wrangler` deploy.
- `~/Documents/RoastMate-research/` — offer codes, outreach and balance logs;
  private, no git backup.
- Production is never "cleanup": the `roastmate-vent` Worker, the GitHub Pages
  config (`research/web/`), App Store Connect records.

## Hard-won rules

- Debug builds are always Pro (`StoreService.isPro`); verify credits/paywall only
  in Release with `ENABLE_TESTABILITY=YES`, against a control on the previous tag.
- Never stop a UI-test run without shutting its simulator down — it orphans
  ~160 simulator daemons and pins the load average near 900.
- Never send a message in Jason's name without his confirmation of the exact
  recipient and text.
