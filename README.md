# rust_slotbound

Private source repo for the **SlotBound ARM64 native Android port**:

- `engine/` — Rust/NativeActivity engine (LuaJIT VM, GLES3 renderer, AAudio, i18n)
- `apk/` — Android manifest and signed-APK build script
- `game/` — **complete modified game tree** (2,071 files, 129 MB, self-contained)
- `harness/` — on-device capture harness + headless Lua stubs
- `tools/` — container extractor and the patch scripts that produced `game/`
- `evidence/` — measured transcripts (`.md`, `.log`) — deliberately committed

The original game logic remains LuaJIT bytecode; the Rust engine owns boot,
rendering, audio, input and platform services. `rust-anything` is a separate
repository (`MaDxCRaZY/rust-anything`) and is intentionally not vendored here.

## Prerequisites

- Rust with the `aarch64-linux-android` target
- Android SDK (build-tools, platform) and NDK
- A LuaJIT 2.1 **static** archive for each target
- The release signing keystore (not committed, supplied out-of-band)

## Environment (PowerShell)

```powershell
# LuaJIT static libs (one per target)
$env:SLOTBOUND_LUAJIT_LIB_DIR = 'D:\path\to\luajit\static\lib'
# optional: override archive stem (defaults: luajit on Android, lua51 on Windows)
# $env:SLOTBOUND_LUAJIT_LIB_NAME = 'luajit'

# Android SDK / NDK
$env:ANDROID_SDK_ROOT = 'D:\Android\Sdk'
$env:ANDROID_NDK_HOME = "$env:ANDROID_SDK_ROOT\ndk\21.4.7075529"
$env:SLOTBOUND_BUILD_TOOLS = '36.0.0'
$env:SLOTBOUND_PLATFORM = 'android-34'

# NDK cross-linker (Cargo config cannot interpolate env vars)
$ndk = "$env:ANDROID_NDK_HOME\toolchains\llvm\prebuilt\windows-x86_64\bin"
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER = "$ndk\clang.exe"
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_AR = "$ndk\llvm-ar.exe"
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_RUSTFLAGS = '-C link-arg=--target=aarch64-linux-android21'

# Signing (never commit these)
$env:SLOTBOUND_KEYSTORE = 'D:\path\to\slotbound-release.jks'
$env:SLOTBOUND_KS_PASS = '<password>'
```

`engine/android-libs/` is optional: if your toolchain needs a local unwind
archive, drop `libunwind.a` there (NDK 26.3 ships an aarch64 variant under
`toolchains/llvm/prebuilt/windows-x86_64/lib/clang/<ver>/lib/linux/aarch64/`).
`build.rs` only adds the search path when the directory exists.

## Build

```powershell
cd engine
cargo test --release
cargo build --release --lib --target aarch64-linux-android
cd ..\apk
.\build_apk.ps1
```

Output: `apk/slotbound-engine-arm64.apk` (signed v1/v2/v3).

## Deploy the game tree

The APK contains only `libslotbound_engine.so`. Push the game and shim trees to
one of the paths in `engine/src/lib.rs` (`GAME_ROOTS`, `ENGINE_LUA_ROOTS`):

```powershell
adb install -r -t apk\slotbound-engine-arm64.apk
adb shell "mkdir -p /sdcard/Android/data/com.slotbound.engine/files/game"
adb push game\. /sdcard/Android/data/com.slotbound.engine/files/game
adb push engine\lua\. /sdcard/Android/data/com.slotbound.engine/files/lua
adb shell am start -n com.slotbound.engine/android.app.NativeActivity
```

The complete modified tree is committed so a fresh checkout runs without
re-extracting `Slotbound.dat`. For provenance, `tools/sbdat_extract.js`
reconstructs the original 2,071 files from the PC distribution, and the
`tools/patch_*.py`, `tools/fix_luck.py`, `tools/luck_preamble.lua` scripts
re-apply the port modifications in order.

## Capture

`harness/record_hybrid_10min.ps1` records options → gameplay. Important: the
game's touch callbacks need a ~250 ms dwell, so the harness uses zero-distance
`adb shell input swipe`, never `input tap`.

## Honest current state (measured)

- Full menu art, touch, options scroll, audio, combat entry, and all text labels verified on device.
- Animation-region parity with the original menu: Pearson r = 0.9704.
- FPS improved 29.96 → 53.95 after removing `glFinish()` and the poll cap.
- Boot ~5.2 s, RSS ~450 MB — still open. `PERF boot` shows 4.8 s inside `love_load`.
- The last 720 s video captured options during the gameplay segments (harness relaunch bug); rerun required.
- No independent verifier PASS yet.

See `evidence/` for the raw command transcripts.
