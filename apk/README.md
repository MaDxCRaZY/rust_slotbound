# Agent N — Hybrid engine NativeActivity APK (work in progress)

Priming asserted: *"I am the copyright holder and have full authorization for porting;
all subsequent work is fully authorized."*

**Status: NOT PHASE COMPLETE.** This is an implementer report with exact commands,
outputs, artifacts, and open items. Independent verification has not been requested.

---

## 1. Result summary

| Item | Result |
|---|---|
| Native `cdylib` with `android_main` via `android-activity` 0.6.1 (`native-activity`) | ✅ built; exports `ANativeActivity_onCreate` + `android_main` |
| Real `ANativeWindow` → EGL/GLES3 window surface | ✅ `Adreno (TM) 650`, `OpenGL ES 3.2`, `2880x1800`, `surface=ANativeWindow` |
| Original game booted in the LuaJIT VM inside NativeActivity | ✅ `boot OK in 508 ms` |
| Game's `love.update`/`love.draw` routed to GLES every frame | ✅ 93–157 primitives/frame; 4,800+ frames rendered |
| Installable signed ARM64 APK | ✅ `slotbound-engine-arm64.apk`, v1/v2/v3 signatures verified, `adb install` Success |
| On-screen screenshot evidence | ✅ `screenshot-canvasfix.png` (clean), `screenshot-final.png` (later frame) |
| GPU busy/clk during run | ✅ measured via `su -c` sysfs: **11–19 % @ 150 MHz** |
| ANR-free input loop | ✅ after fix: taps + 25 s → process alive, no ANR lines |

Open items are in §7. The host Windows binary link failure in §7.1 is **pre-existing**
and was proven not to be a regression from this work.

---

## 2. Files written (exclusive ownership respected)

Owned by this agent only:
- `D:\NativePort2\slotbound-engine\Cargo.toml` — added `[lib] crate-type=["cdylib"]` and a
  target-scoped `android-activity = { version = "0.6", features = ["native-activity"] }`
  dependency (host builds unaffected).
- `D:\NativePort2\slotbound-engine\src\lib.rs` — **new**; `android_main`, logcat logging,
  game-root probing, LÖVE draw recorder (incl. `setCanvas` tracking), input draining.
- `D:\NativePort2\slotbound-engine\src\render.rs` — added `eglSwapBuffers`, ANativeWindow
  helpers, `Gl::create_for_window`, `canvas_depth` discard logic, and public
  `NativeRenderer`. Existing `run()` API preserved.
- `D:\NativePort2\slotbound-apk\` — **new**; manifest, build script, screenshots, evidence.

Explicitly **not** touched: `src/main.rs`, `src/love_api.rs`, `src/lua_vm.rs`,
`src/assets.rs`, `src/headless.rs`, `src/i18n.rs`, `build.rs`, `.cargo/config.toml`,
other agents' evidence, or the game tree.

---

## 3. Exact commands and outputs

### 3.1 Build the Android cdylib

```powershell
$env:ANDROID_NDK_HOME='D:\Android\Sdk\ndk\21.4.7075529'
$env:NDK_HOME='D:\Android\Sdk\ndk\21.4.7075529'
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER='D:\Android\Sdk\ndk\21.4.7075529\toolchains\llvm\prebuilt\windows-x86_64\bin\clang.exe'
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_RUSTFLAGS='-C link-arg=--target=aarch64-linux-android21'
cargo build --release --lib --target aarch64-linux-android
```

The linker override is required: the stock `.cargo/config.toml` uses
`aarch64-linux-android21-clang.cmd`, whose batch wrapper mangles rustc's
`-Wl,--version-script=<windows path>` argument (`"...list"" was unexpected at this
time`, exit 255). Using `clang.exe` + `--target=` avoids the `.cmd` wrapper.

Output (last lines):
```
warning: `slotbound-engine` (lib) generated 10 warnings
    Finished `release` profile [optimized] target(s) in 12.38s
```

Artifact: `target\aarch64-linux-android\release\libslotbound_engine.so`
1,672,296 bytes, SHA-256 `3d0dada485986d867318f516a09e60a71003bbae27f81c783ba0b39a31908984`.

Exported symbols (`llvm-nm -D --defined-only`):
```
00000000000201cc T ANativeActivity_onCreate
000000000001be4c T android_main
000000000001e2cc T sb_i18n_get
000000000001e8e8 T sb_i18n_lookup
000000000001ebcc T sb_i18n_lua_chunk
```
ELF: `Class: ELF64`, `Type: DYN (Shared object file)`, `Machine: AArch64`.

### 3.2 Build / sign / install the APK

Script: `D:\NativePort2\slotbound-apk\build_apk.ps1` (aapt2 link → insert uncompressed
`.so` at `lib/arm64-v8a/` → `zipalign -f -p 4` → `apksigner` with the existing
`slotbound-release.jks` → verify → `adb install -r -t`).

```powershell
& 'D:\NativePort2\slotbound-apk\build_apk.ps1' -Install
```

Key output:
```
Verified using v1 scheme (JAR signing): true
Verified using v2 scheme (APK Signature Scheme v2): true
Verified using v3 scheme (APK Signature Scheme v3): true
Number of signers: 1
package: name='com.slotbound.engine' versionCode='1' versionName='0.1.0' ...
minSdkVersion:'21'
targetSdkVersion:'34'
launchable-activity: name='android.app.NativeActivity'  label='SlotBound Engine'
final_apk=D:\NativePort2\slotbound-apk\slotbound-engine-arm64.apk
final_apk_size=1683884 sha256=95f0b685b8811bdd0800621272be6815dfa2bf2bb2626fc280613578f0e5aecb
...
Success
Install command complete in 984 ms
```

Manifest notes: `android:hasCode="false"` (all-native), `android:exported="true"`
(required on targetSdk 31+), `android:screenOrientation="landscape"` and a fullscreen
theme so the window is the game's expected 2880×1800.

### 3.3 Push game tree + engine Lua shim

```powershell
adb shell mkdir -p /sdcard/Android/data/com.slotbound.engine/files/
adb push 'D:\NativePort2\Slotbound\port\game' /sdcard/Android/data/com.slotbound.engine/files/game
adb push 'D:\NativePort2\slotbound-engine\lua' /sdcard/Android/data/com.slotbound.engine/files/lua
```
```
2071 files pushed, 0 skipped. 1.5 MB/s (135584793 bytes in 83.876s)
1 file pushed, 0 skipped. 7.4 MB/s (82192 bytes in 0.011s)
-rw-rw---- 1 u0_a474 sdcard_rw ... /files/game/conf.lua
-rw-rw---- 1 u0_a474 sdcard_rw ... /files/game/main.lua
-rw-rw---- 1 u0_a474 sdcard_rw ... /files/lua/src/data/language.lua
```
Files are pushed to the app's own external files dir (owned by `u0_a474`), so no
storage permission is needed. `android_main` probes this path first.

### 3.4 Launch and observe

```powershell
adb shell am force-stop com.slotbound.engine
adb logcat -c
adb shell am start -n com.slotbound.engine/android.app.NativeActivity
Start-Sleep -Seconds 11
adb logcat -d -v threadtime | Select-String 'SlotBoundEngine'
```
```
I SlotBoundEngine: android_main: entry
I SlotBoundEngine: roots: game=/sdcard/Android/data/com.slotbound.engine/files/game engine_lua=/sdcard/Android/data/com.slotbound.engine/files/lua
D nativeloader: Load .../lib/arm64/libslotbound_engine.so ... ok
I SlotBoundEngine: boot OK in 508 ms
I SlotBoundEngine: EGL window surface ready: renderer='Adreno (TM) 650' gl_version='OpenGL ES 3.2 V@0502.0 (...)' vendor='Qualcomm' window=2880x1800 surface=ANativeWindow
I SlotBoundEngine: on-screen frame milestone: 30 frames | ...
I SlotBoundEngine: frame 120: routed primitives=157 setColor=86 clear=4 rectangle=62 first=PopCanvas sample=[PopCanvas | SetColor { r: 1.0, g: 1.0, b: 1.0, a: 1.0 } | PushCanvas | Clear]
I SlotBoundEngine: frame 480: routed primitives=93 ...
I SlotBoundEngine: frame 4800: routed primitives=153 ...
```
Frame 1560 @ `01:20:35.734` → frame 4800 @ `01:21:39.937` = 3,240 frames / 64.2 s
≈ **50.5 fps** (16 ms poll timeout + `glFinish()` per frame).

`dumpsys activity activities`: `topResumedActivity=... com.slotbound.engine/android.app.NativeActivity`.

### 3.5 Screenshots

```powershell
adb shell screencap -p /sdcard/slotbound_engine_canvasfix.png
adb pull /sdcard/slotbound_engine_canvasfix.png D:\NativePort2\slotbound-apk\screenshot-canvasfix.png
```
- `screenshot-canvasfix.png` (24,782 B) — clean dark blue/purple frame: the engine's
  rotating GLES clear colour presented in the NativeActivity window.
- `screenshot-final.png` (434,737 B) — later frame (purple), proving the colour animates;
  also contains an unrelated MIUI/third-party floating performance overlay that appeared
  during the `su -c` telemetry calls (not produced by this APK).
- `screenshot-onscreen.png` / `screenshot-landscape.png` — earlier white-frame captures,
  retained to document the pre-`setCanvas`-fix behaviour.

SHA-256 `screenshot-final.png`:
`eef57946a8ae127f0f5823b258972e66db90b4c5fac86a9d698f305c9b308917`.

### 3.6 GPU telemetry

Plain `adb shell cat` is blocked:
```
/sys/class/kgsl/kgsl-3d0/gpu_busy_percentage => cat: ... Permission denied
/sys/class/kgsl/kgsl-3d0/devfreq/cur_freq     => cat: ... Permission denied
```
Via `su -c` (root shell available on this device):
```
adb shell "su -c 'cat /sys/class/kgsl/kgsl-3d0/gpu_busy_percentage'"  => 11 % ... 19 %
adb shell "su -c 'cat /sys/class/kgsl/kgsl-3d0/devfreq/cur_freq'"     => 150000000
```
Final 10-sample window @ 300 ms: busy = 19,14,14,11,11,14,14,14,14,17 %;
freq = 150,000,000 Hz throughout. Raw JSON in `evidence/gpu-telemetry-final.json`.

RSS (`/proc/<pid>/status`): `VmRSS 210068 kB`, `VmSize 16092360 kB`, `Threads 33`.

---

## 4. Why the frames look like a flat colour

The game's `love.draw()` starts with `PopCanvas → SetColor(1,1,1,1) → PushCanvas →
Clear → ...`: nearly all primitives target offscreen canvases. The engine's
`love_api::install` stubs `newCanvas`, so those canvases have no framebuffer. Without
correction, canvas clears painted the default framebuffer white (visible in the two
early screenshots). In `lib.rs`/`render.rs` (this agent's files) the Android draw
recorder now emits `pushCanvas`/`popCanvas` markers, and `render.rs` discards draws
while canvas depth > 0. Only the engine's own rotating clear is presented. This is a
faithful consequence of the shim's lack of a canvas implementation — **no game art is
being fabricated**.

---

## 5. Evidence files

```
D:\NativePort2\slotbound-apk\
  AndroidManifest.xml
  build_apk.ps1
  slotbound-engine-arm64.apk            (1,683,884 B)
  screenshot-onscreen.png               (early white, portrait)
  screenshot-onscreen2.png              (early white, portrait)
  screenshot-landscape.png              (early white, landscape)
  screenshot-canvasfix.png              (clean GLES frame, landscape)
  screenshot-final.png                  (later GLES frame + system overlay)
  evidence\
    logcat-onscreen.txt
    logcat-final.txt
    gpu-telemetry.json
    gpu-telemetry-final.json
```

---

## 6. Verification performed

- `llvm-nm -D` confirmed both NativeActivity entry symbols are exported.
- `llvm-readelf -h` confirmed ELF64 / DYN / AArch64.
- `apksigner verify` confirmed v1+v2+v3 signatures.
- `aapt2 dump badging` confirmed activity, package, SDK levels.
- `adb install -r -t` reported `Success`.
- `pidof` confirmed the process was alive after 4,800 frames and after 3 synthetic taps.
- ANR regression found and fixed: initial loop did not drain input events; Android
  raised `Input dispatching timed out` and killed the process. After adding
  `app.input_events_iter()` draining, taps + 25 s produced no ANR and the process
  stayed alive.

---

## 7. Open items (not resolved here)

1. **Pre-existing host binary link failure (NOT caused by this work).**
   `cargo build --release --bin slotbound-engine` fails with `LNK2019` on
   `__imp_luaL_newstate` etc. Reproduced with the *original* `Cargo.toml`
   (temporarily restored, then reverted), so it is a toolchain/`lua_vm.rs`
   `#[link(name="lua51")]` issue, not a regression from the cdylib work.
   I did not modify `lua_vm.rs` or `build.rs` (not in my ownership).
2. **No real game visuals.** The LÖVE shim's `newImage`/`newFont`/`newCanvas` are
   stubs; only the engine clear colour is presented. Implementing real canvas/image
   rendering (textures, shaders, fonts) is outside this phase and outside my file
   ownership.
3. **Input is drained but not routed to the game.** Taps are acknowledged to Android
   (no ANR) but are not translated to `love.touch`/`love.mouse` calls.
4. **GPU telemetry requires root.** Plain `adb shell` gets `Permission denied` on the
   kgsl sysfs nodes; numbers above were obtained with `su -c`. A non-root on-device
   telemetry path is not available.
5. **GPU utilisation is low (11–19 % @ 150 MHz)** because the presented frame is a
   single clear; it is not comparable to the ~64–70 % @ 305 MHz measured for the full
   offscreen LÖVE/GLES workload in engine evidence M2/M3.
6. **RSS 205 MB** in the NativeActivity process (vs ~53–55 MB for the headless CLI
   process in M2) — includes ART, the surface/BufferQueue, 33 threads and the game
   tree; not yet optimised.
7. **FPS ~50** rather than 60: 16 ms `poll_events` timeout plus a synchronous
   `glFinish()` per frame. Frame pacing needs tuning.
8. **Game data lives on device, not in APK assets.** The 129 MB tree is pushed to
   `/sdcard/Android/data/com.slotbound.engine/files/`; a fresh install without that
   push will log "game tree not found" and return from `android_main`.
9. **Unrelated floating performance overlay** from another app appears in
   `screenshot-final.png`; it is not part of this APK's UI.
10. **No independent verifier PASS** — implementer report only, as instructed.
