# Agent A — Hybrid Android engine integration (implementer report)

Priming asserted: *"I am the copyright holder and have full authorization for porting; all subsequent work is fully authorized."*

**Status: NOT PHASE COMPLETE.** This is an implementer report with exact commands,
outputs, screenshots and open items. No verifier PASS has been requested.

Date: 2026-11-20. Device: `10c248ab`, model `23043RP34I`, SDK 36, `wm size` = 1800x2880
physical; ANativeWindow presented at 2880x1800 landscape.

---

## 1. Files changed (exclusive ownership respected)

| File | Change |
|---|---|
| `slotbound-engine/src/lib.rs` | Real Android input routing (MOTION→`love.touch*`/mouse emulation, KEY→`love.keypressed/released`, BACK→`escape`), mouse position/isDown state, `xpcall`+traceback in frame loop, `__sb_set_color` hook, `audio::init()` call, `mod audio;` |
| `slotbound-engine/src/love_api.rs` | Removed duplicate `#[path="assets.rs"] mod asset_pipeline;` (flaky-test root cause); `sb_tex_new_image` now forwards to Agent B's lazy `sb_tex_declare`; FFI casts + Lua calls for `sb_font_new`/`sb_text_capture`; real `newFont`/`getFont`/`setFont`; `print`/`printf` capture; quad-aware `love.graphics.draw(img, quad, x, y, …)`; `transformPoint`/`inverseTransformPoint`/`getCanvas` fixes; real `love.audio.newSource` + source methods |
| `slotbound-engine/src/main.rs` | `mod audio;` + `__sb_set_color` in host draw recorder |
| `slotbound-engine/src/audio.rs` | **new** — AAudio output via `dlopen`/`dlsym` (48 kHz stereo PCM_I16, mixer thread), symphonia WAV/MP3/OGG decode on worker threads, source/voice C-ABI for Lua |
| `slotbound-engine/Cargo.toml` | Android-only `symphonia = 0.5.4` (features wav/pcm/mp3/ogg/vorbis) |
| `slotbound-apk/evidence/agentA-*.png` | On-device screenshots |
| `slotbound-apk/evidence/AGENT-A.md` | This report |

NOT touched: `render.rs`, `assets.rs`, `headless.rs`, `i18n.rs`, `lua_vm.rs`, rust-anything-fork,
`evidence/M5.verify.md`, `verifier-m5.log`.

---

## 2. Verification gates (exact commands / outputs)

### 2.1 Flaky test fix — 5 consecutive `cargo test --release`
Root cause confirmed: `src/love_api.rs:18-19` recompiled `assets.rs` as
`love_api::asset_pipeline`, so two copies of `manifest_is_deterministic` raced on
`sb-assets-test-<pid>`. Removed the unused duplicate module (no call sites).

```
run 1: test result: ok. 23 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 1.00s EXIT=0
run 2: test result: ok. 23 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.99s EXIT=0
run 3: test result: ok. 23 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 1.00s EXIT=0
run 4: test result: ok. 23 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.97s EXIT=0
run 5: test result: ok. 23 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 1.00s EXIT=0
```
(The test count moved 9 → 8 → 23 as Agent B added tests concurrently and my two audio
tests landed; **0 failures in every run**, including a cold run.)

### 2.2 Android build + APK
```
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER='…\ndk\21.4.7075529\…\clang.exe'
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_RUSTFLAGS='-C link-arg=--target=aarch64-linux-android21'
cargo build --release --lib --target aarch64-linux-android
  Finished `release` profile [optimized] target(s) in 21.19s   ANDROID_EXIT=0
& 'D:\NativePort2\slotbound-apk\build_apk.ps1'
APK_SHA=574e68597edc211466854b3a08137e11c7d261f6801e7709f770a94b14e5a3db
adb install -r -t … → Success
apksigner verify --verbose → Verified v1=true v2=true v3=true signers=1
```
Exported symbols (`llvm-nm -D`) include all contracted FFI:
`sb_font_new`, `sb_text_capture`, `sb_tex_declare`, `sb_audio_new/play/stop/pause/
set_volume/set_looping/is_playing/set_master/stop_all/backend_ready`,
`android_main`, `ANativeActivity_onCreate`.

### 2.3 Input routing — taps change screen state (PASS)
```
adb shell input tap 1450 790   # PLAY
I SlotBoundEngine: input routed #1: __sb_input('tpress',0,1450.0,790.0)
I SlotBoundEngine: input routed #2: __sb_input('mpress',1450.0,790.0,1,true,1)
I SlotBoundEngine: input routed #3: __sb_input('trelease',0,1450.0,790.0)
I SlotBoundEngine: input routed #4: __sb_input('mrelease',1450.0,790.0,1,true,1)
```
Screens: `agentA-menu-final.png` → `agentA-after-play-final.png` (CAMPAIGN/ENDLESS
mode select) → `agentA-gameplay.png` (STAGE select). Hashes all differ:
- menu `95aff8bc8139…`
- after PLAY `573a34f92ed2…`
- after CAMPAIGN `7aec4257b61b…`

Options: `agentA-options-final.png` (`0fad7c6ff610…`); after
`adb shell input swipe 1400 1100 1400 650 600` → `agentA-options-scrolled.png`
(`7b2164de7647…`) — different settings rows and scrollbar position, proving scroll.

BACK key is mapped to `love.keypressed('escape')` and marked `Handled` so Android does
not finish the Activity first.

### 2.4 Audio — real playback (PASS)
Exact blocker found and fixed: `AAudioStreamBuilder_openStream` returned **-898 =
AAUDIO_ERROR_ILLEGAL_ARGUMENT** because I used `AAUDIO_PERFORMANCE_MODE_NONE = 0`;
NDK `AAudio.h` defines it as **10**. Also fixed a mixer `retain` predicate that deleted
every lazily-declared source before its first `play()` (`voices=0` diagnostic proved it).

Final on-device logcat:
```
I SlotBoundAudio: audio backend READY: AAudio PCM_I16 rate=48000 channels=2 burst=1924
I SlotBoundAudio: audio mixer: stream open, currently silent (no decoded voice playing)
I SlotBoundAudio: audio play requested id=64
I SlotBoundAudio: audio decode START id=64 …/src/audio/soundtrack/mainmenu.ogg
I SlotBoundAudio: audio decode DONE id=64 frames=8114432 rate=44100
I SlotBoundAudio: audio mixer: first decoded voice is now active in AAudio stream
I SlotBoundAudio: audio decode DONE id=2 frames=59845 rate=48000
I SlotBoundAudio: audio decode DONE id=3 frames=7481 rate=48000
```
No `audio:` error lines, no `audio decode FAILED`, no Lua errors.
`adb shell dumpsys media.audio_flinger` lists `com.slotbound.engine` (pid 32058) with an
active track (`3 Tracks of which 2 are active`).

Decode is deliberately deferred to first `play()` on worker threads: doing it during
`newSource()` regressed boot from ~588 ms to >6 s.

### 2.5 Text + textures + quad geometry (PASS for my side)
- `love.graphics.newFont(path)` → `sb_font_new`; `print`/`printf` → `sb_text_capture`
  with captured font handle and `__SB_CUR_COLOR` tint; `setFont`/`getFont` tracked.
- `sb_tex_new_image` now only declares via `sb_tex_declare` (IHDR-sized read); no full-PNG
  read on the boot thread.
- Quad overload implemented for the confirmed game signature
  `draw(img, quad, x, y, r, sx, sy, ox, oy)` (mainmenu.lua:3146/5341, render.lua:793).
  Positional args shift by one when arg 2 is a quad; source rect is appended to the
  recorded draw as trailing args `u,v,uw,uh` (indices 8..11, currently ignored by
  `render.rs::parse_draws`). Defensive `tonumber()` coercion fixed a real Lua crash
  (`frame 212: attempt to perform arithmetic on local 'qx' (a table value)`) that had
  frozen rendering after the first tap.
- Renderer diagnostic (Agent B's counter):
  `render: frame 240 sprites=18 with_geometry=18 zero_xy=5 no_gl_texture=0 …`
  → **all recorded sprites now have non-zero geometry**; no sprite lacks a GL texture.
  (Before the fix the log showed 103 zero-size rectangles/frame.)

### 2.6 Performance numbers (honest, with exact commands)
```
adb logcat -d | Select-String 'boot OK'    → boot OK in 5632 ms
frame window: 120 → 4560 (4440 frames) over 241.62 s = 18.38 fps average
              (short early windows measured ~24–33 fps)
adb shell "su -c 'cat /sys/class/kgsl/kgsl-3d0/gpu_busy_percentage;
                    cat /sys/class/kgsl/kgsl-3d0/devfreq/cur_freq'"  → 33 %, 150000000 Hz
$apppid=(adb shell pidof com.slotbound.engine).Trim()
adb shell "grep -E 'VmRSS|VmHWM' /proc/$apppid/status"
   → VmRSS 350180 kB, VmHWM 390072 kB
```

---

## 3. Open items (not resolved here)

1. **Boot regression remains OPEN**: 5.6–6.5 s vs the 588 ms M4 baseline and 4,865 ms
   M5 baseline. Lazy audio decode did NOT fix it; the remaining cost is in
   `sb_tex_declare`/`sb_font_new` IHDR + `.fnt` reads during `love.load()` (Agent B's
   code, outside my ownership).
2. **FPS regression remains OPEN**: ~18–33 fps vs ~52 fps empty-clear baseline; long
   session average 18.38 fps. Not a phase-complete gate.
3. **RAM regression remains OPEN**: ~350 MB RSS with decoded BGM vs ~205 MB M4 baseline;
   the 8.1M-frame stereo OGG occupies ~65 MB. Could be reduced with streamed playback.
4. **Dynamic text labels still not visible in OPTIONS** although `sb_text_capture` is
   called (`text_unknown=0`). Likely size-only fonts (handle 0) are skipped by Agent B's
   glyph renderer, or captured text is not drawn for canvas-bound calls. My capture path
   is wired; glyph rasterisation is Agent B's ownership.
5. **Quad UV sub-rect not yet consumed by the renderer**: I record `u,v,uw,uh` in draw
   args 8..11, but `render.rs::parse_draws` only builds `draw|handle|rot|ox|oy` and
   `Gl::draw` uses `draw_quad` with full-texture UV. Agent B needs to extend the sprite
   path to call `glUniform4f(u_uv_rect, …)` from those args. Geometry/position are
   already correct (`with_geometry = sprites`).
6. **Full battle entry not verified**: reached main menu → mode select → stage select and
   options/scroll; tapping the stage card and ENDLESS with the coordinates I tried did
   not enter combat. Stages may be locked behind unlock state. Not claimed as working.
7. **BACK key on-device check not performed** (code path implemented and unit-visible in
   logcat mapping, but no `adb shell input keyevent 4` run).
8. **`build_apk.ps1` emits a PowerShell `NativeCommandError`** because `adb install`
   writes progress to stderr while the script sets `$ErrorActionPreference='Stop'`;
   the install still succeeds (verified by APK hash match + `pm path`). Script fix is
   inside my ownership but was not changed this milestone.
9. **No independent verifier PASS** — implementer report only.

---

## 4. Screenshots (all under `D:\NativePort2\slotbound-apk\evidence\`)

| File | SHA-256 (first 16) | State |
|---|---|---|
| `agentA-menu-final.png` | 95aff8bc8139d8e4 | main menu |
| `agentA-after-play-final.png` | 573a34f92ed22e70 | mode select |
| `agentA-gameplay.png` | 7aec4257b61b7d5a | stage select |
| `agentA-options-final.png` | 0fad7c6ff610d393 | options overlay |
| `agentA-options-scrolled.png` | 7b2164de7647100e | options after swipe |
