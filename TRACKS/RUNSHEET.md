# RUNSHEET — 2WD1M Car bench session

> One sheet for the owner's next bench session on the 2WD1M Car (`Genum_2WD1M_CAR_NEW`).
> Firmware **2.0.0** (`Config.h` `FW_VERSION`) — the v2 fleet reference design, repurposed from
> `Genum_WIRELESS_CAR` 1.8.4 with a fresh git history and renamed identity. Arduino ESP32 core **3.3.12**.
> Tick the rows in `TRACKS/DEVICE-TESTS.md` as you go. **F-61: every gate behind this build is green and
> none of it is device evidence** — until a row is ticked on the bench, the pipeline is a necessary gate, not a sufficient one.

## 0 · What this repo is (2WD1M Car, v2 reference design)

- **Identity (fleet rule — unique per car).** Bluetooth SPP `2WD1M Car` (PIN 1234);
  Wi-Fi AP SSID `2WD1MCar_WiFi` (open); AP subnet 192.168.245.1/24; FW_NAME/FW_VERSION `2WD1M Car`/`2.0.0`.
  All from `Config.h`; the OLED and the app talk to this car under this name.
- **Architecture (v2).** Wi-Fi is an **always-on connection/setup channel** — the AP WebServer + WebSocket
  run from boot (non-blocking) regardless of active mode, and STA joins stored routers with auto-rejoin.
  Drive and provisioning (`WIFICFG`, `ROUTERS;ADD|USE|DEL|CLEAR`) run over **both** Bluetooth and the AP WebSocket.
  Same `
`-terminated line protocol, same `STATE`/`CAPS`/`NACK`/`NETW` responses, JSON-over-WS telemetry kept. Phase 1 of
  the v2 reference plan has landed.
- **Libraries.** WebSockets 2.7.2 (checked in, tracked in `libraries/WebSockets/`), U8g2, ESP32 core 3.3.12
  (WebServer/BluetoothSerial/Preferences ship with the core). Partition scheme **`huge_app` REQUIRED**.
- **Source of truth.** `Config.h:10` is `FW_VERSION`. This RUNSHEET is written for this repo from 2.0.0 on;
  the 4WD4M 1.3.x history lives in its own repo, not here.

## 1 · Build + upload 2.0.0 (USB)

ESP32 Dev Module, **Partition Scheme = Huge APP (required)**, upload **115200** (this CH340 fails at the default 921600):

    arduino-cli compile --fqbn esp32:esp32:esp32:PartitionScheme=huge_app .
    arduino-cli upload  --fqbn esp32:esp32:esp32:PartitionScheme=huge_app -p COM<port> --upload-property upload.speed=115200 .

> **If `arduino-cli` answers `Platform 'esp32:esp32' not found`:** on this box it defaults its data dir to
> `%TEMP%\opencode	ools\data` while the real install lives in `%LOCALAPPDATA%\Arduino15` (esp32 core 3.3.12).
> Add `--config-file <file>` to both commands, with that file carrying `directories.data: C:\Users\...\Arduino15`.

(2.0.0 is a fresh baseline — there is no prior saved-router wipe to worry about on first install.)

Capture the first boot while you are at it:

    python tools/serial_capture.py COM<port> 15 boot-2.0.0.log

**Expect in that log:** the boot splash, `Own AP active: 2WD1MCar_WiFi` (or equivalent, from `WIFI_AP_NAME`),
and the always-on web layer coming up — the AP name must NOT be empty. No relay/Internet lines (that transport does
not exist in this repo). The serial capture tools are shared; adapt the car name to `2WD1M Car`.

## 2 · Bluetooth: forget and re-pair

1. Android Settings → Bluetooth → **forget any old bond** for this car (if a stale `2WD CAR`/`4WD CAR`/`4WD4M Car` bond
   exists, it is not this car's identity).
2. In the app, scan → pair to **`2WD1M Car`**. **No PIN is asked**; if one is ever requested it is `1234`.
3. The bond completes and the app's Bluetooth link opens.

## 3 · Own hotspot: forget, re-join, read /status

Android caches a stale profile against an open AP — forget `2WD1MCar_WiFi` once, re-join. Expect an `192.168.245.x`
address, then open:

    http://192.168.245.1/status

Check `ap` = `2WD1MCar_WiFi` (**never empty** — that was the donor's U-109 bug, gone in v2), the firmware version (`fw`),
and whatever crash/phase fields the build exposes. The page's mode dropdown and router table must work.

## 4 · Re-add a router

App → Connectivity panel → Wi-Fi → add your router; the car switches and reports the new IP on the OLED and in `/status`.
Optional bench switch script: `python tools/bench_u90_u92.py <car-ip>` (adapt to the 2WD1M car).

## 5 · Dual-transport sanity (v2 reference design)

- **Both transports up, in either order.** Pair Bluetooth first then join Wi-Fi; then reverse — Wi-Fi first, then open the
  Bluetooth scan (it must not hide behind a live Wi-Fi link). Both transports show live at once.
- **Each link disconnects independently.** With both up, drop each; only that transport's chip goes down.
- **Commands over each link, no double-apply.** Drive over BT, then over Wi-Fi; the car must not apply a line twice.
- **Wi-Fi OFF hides everything.** With BT ON, send `WIFICFG;WIFI;OFF` and keep the phone's Wi-Fi scan open. Within a few seconds
  the scan must stop listing `2WD1MCar_WiFi` and `http://192.168.245.1` must become unreachable. Leave it OFF ≥ 1 min and
  re-scan: the SSID must NOT come back. `WIFICFG;WIFI;ON` brings everything back.

## 6 · Field failures — capture, do not guess

If the car resets or freezes:

1. Note what the OLED / app shows before you power-cycle, if you can.
2. Capture the serial log across the reset:
   `python tools/serial_capture.py COM<port> 30 <name>.log`
3. Report the **reset reason + phase + boot/crash counters** (this repo carries the same RTC breadcrumb the donor's 1.3.6 added,
   if the v2 build retains it — `TRACKS/DEVICE-TESTS.md` records what the current build exposes).

## 7 · Still open after the pass

- **v2 reference design is a fresh baseline.** The 2WD1M's own issue list, gates, and device rows are tracked in
  `TRACKS/DEVICE-TESTS.md` and the session records in `TRACKS/`, written for this repo from 2.0.0 on.
- **The 4WD4M 1.3.x item list does not belong here.** Any 4WD4M-specific round (U-113, U-120, U-121, Q1, P4, P5, P6, P7,
  etc.) is the 4WD4M repo's concern; this RUNSHEET is for the 2WD1M bench.
- **DOCS.md §210/211** list both car repos and their live remote HEADs; verify the local + remote agree before assuming a version.
- Every row stays **DEVICE VERIFY PENDING** until it is ticked on the bench (F-61).
