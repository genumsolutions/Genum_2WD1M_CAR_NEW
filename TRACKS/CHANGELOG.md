# CHANGELOG - Genum_2WD1M_CAR_NEW

Per-release firmware notes, newest first.

`Config.h:10` is the single source of truth for the version. This file tracks
2WD1M Car firmware releases (FW_VERSION `2.0.x`). The 2WD1M was repurposed from
the v2 fleet reference design; its changelog is independent of the 4WD4M donor.

> Source-level only (F-61) unless a release is marked FLASHED. Bench rows: 
> `TRACKS/DEVICE-TESTS.md`.

## 2.0.0 (2026-10-28, R2 baseline + WebSocket library) — fresh v2 reference design, WebSockets 2.7.2 onboard

**Version.** `Config.h` `FW_VERSION` `"2.0.0"`; `FW_NAME` `"2WD1M Car"`. This is the first
installed release of the 2WD1M Car (`Genum_2WD1M_CAR_NEW`); the changelog below is independent of the
4WD4M donor and starts here.

**What this release is.** The v2 fleet reference design, repurposed from `Genum_WIRELESS_CAR` 1.8.4 as a fresh
git history with a renamed identity (Bluetooth SPP `2WD1M Car`, AP `2WD1MCar_WiFi`, AP 192.168.245.1/24,
FW_NAME/FW_VERSION `2WD1M Car`/`2.0.0`). No donor history, no donor tags — owner ruling R-2. The donor repo
(`Genum_WIRELESS_CAR`) is untouched.

**What changed for this repo.**
- ESP32 Arduino core **3.3.12** (per `arduino-ci.yml` + `Config.h`-anchored README §5/§6). The 4WD4M donor's 1.3.x
  items below ended at core 3.3.11; 3.3.12 is the current core for the v2 line and is what the CI compiles against.
- **`libraries/WebSockets/`** (2.7.2) is checked in and tracked — the v2 architecture's always-on AP/STA + WebSocket
  layer (Wi-Fi as an always-on connection/setup channel; drive and provisioning over both Bluetooth and Wi-Fi).
  Not a library borrowed from the SPIFFS path: the v2 web server is the one Wi-Fi setup path.
- Firmware run-sheet / session records in `TRACKS/` are written for this repo from this point on.

**Gates (source only — F-61 unless noted).** `check-firmware-syntax.ps1` compiles the
whole tree against core 3.3.12; `arduino-ci.yml` is the compile gate on every push. No firmware-contract/
mutate-gate passes were written yet for this repo — the v2 reference design's own gates are tracked in
`TRACKS/DEVICE-TESTS.md` and the session records.

**Status.** Source-level reference design; the first installed build on the bench is 2.0.0.

### Changelog entry format

New entries go **below** this one, newest first. Each entry records: the version (or `UNRELEASED`),
the owner report / decision that produced it, the source-traced root cause, the fix, the pins (contract
rules / mutants), the gate results, and the device-verification status. `Config.h:10` (`FW_VERSION`)
is always the source of truth for the version string. Entries that are not yet flashed are marked
**UNFLASHED (F-61)**.
