# SlotBound ARM64 Android port — final delivery

Date: 2026-11-19 · Device: Xiaomi 23043RP34I (Android 16, arm64-v8a)

## Deliverables

| Item | Path | Verification |
|---|---|---|
| Signed release APK | `port/out/Slotbound-arm64-release.apk` (108,340,160 B) | `apksigner verify`: v1/v2/v3 valid, 1 signer |
| Installed package | `com.slotbound.port` | `pm path` returns base.apk |
| 10-min gameplay proof | `port/out/slotbound_gameplay_10min.mp4` | H.264 1280x720, **659.98 s (11 min)**, 71,551,172 B |
| Port source | `port/game/` (2,070 files) | gameplay bytecode original; platform modules source |
| Control/perf report | `port/evidence/CONTROLS-AND-PERF-REPORT.md` | — |
| Build/record logs | `port/evidence/build1.log`, `build2.log`, `record.log`, `record2.log` | — |

## Video proof samples
Frames extracted at 120 s, 300 s, 480 s and 640 s (`port/out/proof_*.png`) all show
the live slot-machine battle: reels, wave counter, deployed unit, resources and HUD.
Segment 1 frame at 60 s also shows wave 2 with a unit on the battlefield.

## Functional sign-off
- Boot to main menu, fullscreen 2880x1800, immersive bars hidden, no Lua/runtime errors.
- Menu → Campaign → stage → difficulty → tutorial → slot spins → wave progression →
  relic selection all driven by touch (`adb input tap`) only.
- Native `SbLuck*` ABI replaced by pure Lua, verified against the decompiled C corpus.
- Telegram icon/link and "Port by MaDxCRaZY" credit applied; Steam/STOVE/leaderboard
  degrade to documented unavailable branches; no network dependency at boot.
- Options: Display Mode / V-Sync / Window Size removed on Android; touch swipe scrolls.
- Boot ~8.7 s, dominated by synchronous decode of 1,870 PNGs (logged in perf report).
