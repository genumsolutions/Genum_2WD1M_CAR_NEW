# SESSION — 2026-10-30 — 2WD1M New Car (Genum_2WD1M_CAR_NEW)

## Recovery point
- Tag: `recovery-2wd1m-new-2026-10-30` -> `bdebb40` (local, do not delete).
- Base initial commit: `ce0c9b7` (origin/main at clone time — the first commit of this repo's fresh
  git history, before the 2WD1M repurpose commits).
- HEAD: now **`728520e`** (the latest pushed commit as of this edit; see Current state below).

## Repurpose commits on top of initial (now pushed to origin/main)
1. `9fcd73b` Fix CI: correct sketch filename in page-js gate; disable deltas report on fresh repo
2. `2584df9` Fix compile: correct include case/name in TwoWD1M.cpp (2WD1M.h -> TwoWD1M.h)
3. `bdebb40` Fix compile: move setDriveTrim out of header (g_2wd1mHandler not in scope)
4. `728520e` Add `libraries/WebSockets/` (2.7.2) + track it in the repo (v2 reference design: always-on AP/STA + WebSocket layer)

## What this project is
Fresh-git-history v2 fleet reference design, repurposed from `Genum_WIRELESS_CAR` 1.8.4 (not a clone of
`Genum_4WD4M_CAR`) and renamed for the 2WD1M:
- Mode registry flipped: `2WD1M` = LIVE (signed SPD + SERVO steering), `4WD4M` = CS (legacy alias kept).
- Boot default `Mode::M2WD1M`; `BT`/`BLUETOOTH` -> M2WD1M alias retained.
- 2WD1M drive via `g_2wd1mHandler` (trim, steer limit, 1200 ms failsafe holding steering).
- OLED from the donor, upgraded in the v2 line: link context, transport toggles, tick() rotation, page-buffer driver.
- Config identity: FW_NAME/BT_SPP_NAME `2WD1M Car`, WIFI_AP_NAME `2WD1MCar_WiFi`, WIFI_AP_IP `192.168.245.1`.
- **Libraries:** WebSockets 2.7.2 (tracked in `libraries/WebSockets/` — the v2 always-on web layer), U8g2, ESP32 core 3.3.12.

## Current state (as of this edit — stale entries below this line have been corrected)
- **Remote:** `origin/main` is at **`728520e`** (pushed), NOT `ce0c9b7`. The "push pending" note below is stale.
- **Local HEAD:** `728520e` — Includes the 3 repurpose commits + the `libraries/WebSockets/` addition. Working tree clean (at time of edit).
- **Firmware version:** `FW_VERSION` `"2.0.0"` in `Config.h:10` — the source of truth. README §1/§2 and CHANGELOG.md reflect 2.0.0.
- **ESP32 core:** 3.3.12 (per `.github/workflows/arduino-ci.yml` and README §5/§6).
- **CI gates (when run):** `node tools/check-webpage-js.mjs` -> PASS (exit 0); `node tools/check-firmware-contract.mjs` -> 0 gate failures.
  Arduino compile not run locally (arduino-cli not installed); the CI compile job is the gate.
- **Push:** The repurpose commits + `libraries/WebSockets/` are ALREADY pushed to `origin/main` (`728520e`).
  The old "push pending, network/auth unavailable" note was stale (written before the fresh clone + push was completed).

## Corrected stale entries (previously said the wrong thing)
- **DOCS.md §210** listed remote `Genum_2WD1M_CAR_NEW` at 2.0.1 / `d528754` — that is stale; local + remote are now
  2.0.0 / `728520e`. Update DOCS.md when convenient.
- **`TRACKS/CHANGELOG.md`** was entirely the 4WD4M 1.3.x history (wrong repo) — replaced with a 2WD1M 2.0.0 entry.
- **`TRACKS/RUNSHEET.md`** referenced 4WD4M's 1.3.19/1.3.11 and owner rounds (U-113/U-120/U-121/etc.) — rewritten for the 2WD1M bench.
- This SESSION file said "push pending, origin/main at `ce0c9b7`" — corrected above.

## Pending work (see guide/SESSION note for full list)
- Docs/comments still say "4WD4M" in storyboard.md, Readme.md §1 identity, Config.h banners, ModeManager.h, CATALOG.md,
  CHANGELOG.md, and tools scripts — where that text is still wrong for THIS repo, correct it to `2WD1M`.
  (Some `4WD4M` appearances are intentional: the mode token `4WD4M` = CS legacy alias is kept by design; do not blanket-replace.)
- App + website do not yet recognize `2WD1M Car` / `2WD1MCar_WiFi` (device registry, dial.ts) — that is the app repo's concern.

## Restart recipe
- If a change breaks the build: `git stash && git checkout recovery-2wd1m-new-2026-10-30`, verify gates, then re-apply.
- Push (if anything new is committed): `git push -u origin main` (network required). Re-run CI: GitHub Actions -> Re-run all jobs.
- Re-run gates after edits: page-js + firmware-contract + Arduino compile (huge_app).
- Never rename `2WD1M Car` / `2WD1MCar_WiFi` without a pairing-impact review (device-registry rule #1).
