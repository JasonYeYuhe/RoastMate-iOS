# RoastMate — project rules for Claude sessions

Read these first, in order:
1. `docs/HANDOFF_v1.8_NEXT_SESSION.md`: current state, the plan being executed,
   what is Jason's.
2. `docs/DEV_PLAN_PRO_QUALITY_2_2026-12.md`: binary 1.9.1, the second round of
   paid-feature quality. Chosen 2026-12-01. Scope P1 (3 versions) → P3 (rewrite
   retry) → P2 (Q4 simulator code; Jason overrode the two-failure rule for it) →
   P4 + P5 (cloud names, en strong word; one shared deploy). Release after
   approval; submit 12-11.
3. `docs/DEV_PLAN_PRO_QUALITY_2026-11.md`: binary 1.9.0, now live. Its bench, §2
   measurement rules and §7 guardrails carry over.
4. `docs/DEV_PLAN_v1.9_2026-11.md`: D+ maintenance. Its maintenance duties still
   apply.
5. `docs/DEV_PLAN_v1.8_2026-11.md`: it still governs the 01-31 payer read.

Verify their claims before acting on them. The v1.7 handoff and plan are history,
except the sections the v1.8 handoff names.

## Keep / never clean up

- **iOS 18.5 simulator RUNTIME (22F77, ~8.8 GB): keep while the app's deployment
  target is iOS 18.** It is the only way on this Mac to test a device with no
  Apple on-device model (curated output, cloud-only Vent). It is used rarely, so
  it looks idle — do not delete it in a disk cleanup. Devices on it are
  disposable: create one when needed and delete it after (recipe in the handoff,
  "DEBUG builds are always Pro" section). Decided by Jason 2026-09-30.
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
