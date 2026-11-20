# CPU / GPU telemetry — before and after the busy-spin fixes

Date 2026-11-20. Protocol (as requested): root `adb shell su -c`, 2 samples/s,
240 samples per mode (120 s), all four modes at 2880×1800 main-menu/options UI.
Sampler: `evidence/telemetry.ps1`. Sources: `/proc/stat` (per-core jiffies),
`cpufreq/scaling_cur_freq` (8 cores), `kgsl-3d0/gpu_busy_percentage`,
`kgsl-3d0/devfreq/cur_freq`. Topology: cpu0–3 little (~1.3 GHz), cpu4–6 big
(~1.7–2.2 GHz), cpu7 prime (~2.7–2.84 GHz).

Control (app force-stopped, 40 samples): all cores 1.2–10.3%, GPU 0.4% —
sampling overhead is negligible; the load below is real.

## BEFORE (two busy-spins present)

| Core | 45 | 60 | 90 | Maximum |
|---|---:|---:|---:|---:|
| cpu7 prime **avg** | **86.0** | **76.2** | **81.3** | 37.6 |
| cpu4 big avg | 35.1 | 41.9 | 35.9 | 34.7 |
| cpu5 big avg | 32.1 | 32.0 | 27.7 | 40.5 |
| cpu6 big avg | 43.9 | 40.4 | 43.2 | 48.2 |
| cpu0–3 little avg | 9.5–13.2 | 9.7–11.3 | 12.7–16.8 | 11.9–18.6 |
| big/prime p95 | 94–100 | 100 | 76–100 | 100 |
| **system avg** | **30.1** | **29.5** | **30.6** | 27.7 |
| GPU busy avg | 38.2 | 46.8 | 49.0 | 52.3 |
| GPU freq avg | 292 MHz | 337 MHz | 498 MHz | 621 MHz |

Per-thread control at 45: `slotbound-audio` 96.5%, `8042-ScoutState` 100%,
`android_main` 78.5%.

## AFTER (fixes applied)

| Core | 45 | 60 | 90 | Maximum |
|---|---:|---:|---:|---:|
| cpu7 prime **avg** | **22.2** | **28.9** | **35.1** | 39.7 |
| cpu4 big avg | 8.2 | 9.9 | 7.9 | 8.4 |
| cpu5 big avg | 6.4 | 8.4 | 7.4 | 8.1 |
| cpu6 big avg | 5.3 | 8.9 | 6.3 | 7.2 |
| cpu0–3 little avg | 10.5–12.9 | 12.9–15.7 | 11.5–12.4 | 13.4–17.6 |
| big/prime p95 | 32 | 41.2 | 46.8 | 51.9 |
| **system avg** | **11.2** | **14.2** | **13.1** | 15.7 |
| GPU busy avg | 39.0 | 51.4 | 54.9 | 50.6 |
| GPU freq avg | 305 MHz | 322 MHz | 445 MHz | 662 MHz |

Real presented FPS at Maximum (frame counter over 1.000 s): **120.0 fps** —
unchanged. GPU load/freq essentially unchanged (as expected: CPU-side fix).

## Root causes and fixes

1. **`src/audio.rs` `mixer_thread`** called `AAudioStream_write(..., timeout=0)`.
   NDK `AAudio.h` documents this as "maximum nanoseconds to wait"; `0` means
   non-blocking, so when the AAudio FIFO was full the mixer loop spun at 100%.
   Changed to a **10 ms** timeout (> one 256-frame block ≈ 5.3 ms at 48 kHz)
   so the mixer sleeps until the stream needs data. This was the dominant core
   hog: prime 86–96% → 22–40%, system 30% → 11–16%.
2. **`src/lib.rs` frame pacing** used a bare `continue` when `now < next_logic_due`
   with `POLL_WAIT_MS = 0` — a tight spin on the main thread. Replaced with
   `std::thread::sleep((next_logic_due - now).min(8 ms))`, keeping input latency
   ≤8 ms and every Android event queue drained (no ANR).

## Verification

- `cargo test --release`: 26/26 pass.
- Android `cargo build --release --lib --target aarch64-linux-android`: exit 0.
- Signed APK SHA-256: `bf7377596bad94975053413f269bb69c641489040922e305dc3ed5d015591d88`.
- Options still show 45/60/90/Maximum; caps still enforced (verified in
  previous phase; unchanged by these two fixes).
- Control disproves "sampling artifact"; before/after deltas are real.

## OPEN ITEMS

- Panel is 120 Hz active (144 Hz supported). Game reaches exactly 120 fps.
- 90 cap overshoots slightly (~93 fps) — cosmetic, cap logic unchanged here.
- `8042-ScoutState` thread at 100% in the "before" sample is a device/system
  thread (not in our .so); it disappears/relocates after the audio fix.
