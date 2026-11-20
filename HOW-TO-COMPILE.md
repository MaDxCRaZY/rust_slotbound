# How to compile SlotBound ARM64 from this repo

This document assumes **Windows x64** (the scripts are PowerShell). The repo is
self-contained for native code: LuaJIT and unwind static archives are vendored
under `third_party/luajit/`. You do **not** need to download or build LuaJIT.

## 1. Prerequisites (what to download/install)

| Item | Version used here | Needed for |
|---|---|---|
| Rust / rustup + `cargo` | 1.99.1 (edition 2024) | compiling the engine |
| Rust target `aarch64-linux-android` | `rustup target add aarch64-linux-android` | Android `.so` |
| Android SDK Platform | `android-34` | `android.jar` for aapt2 |
| Android SDK Build-Tools | `36.0.0` | `aapt2`, `zipalign`, `apksigner` |
| Android NDK | `21.4.7075529` | cross-linker (`clang.exe`, `llvm-ar.exe`) |
| JDK | 21 (LTS) | `apksigner.bat` requires Java |
| Android platform-tools | any recent | `adb` (deploy / capture) |
| PowerShell | Windows PowerShell 5.1+ or PowerShell 7 | build scripts |

**Gradle is NOT required.** `apk/build_apk.ps1` calls `aapt2`, `zipalign` and
`apksigner` directly; there is no Gradle wrapper in this repo. (The optional
upstream `love-android` Gradle project is unrelated to this build.)

Node.js 24+ is only needed if you want to regenerate the game tree from the
original `Slotbound.dat` using `tools/sbdat_extract.js`. The complete modified
tree is already committed in `game/`, so this is **optional**.

### In-repo native libraries (already present)
```
third_party/luajit/android/arm64-v8a/libluajit.a    (4.9 MB)
third_party/luajit/android/arm64-v8a/libunwind.a    (0.9 MB, optional link search)
third_party/luajit/windows-x64/lua51.lib            (4.3 MB, host tests)
```
`engine/build.rs` finds these automatically. You can override with
`SLOTBOUND_LUAJIT_LIB_DIR` / `SLOTBOUND_LUAJIT_LIB_NAME`.

## 2. Environment setup (PowerShell)

```powershell
$env:ANDROID_SDK_ROOT = 'D:\Android\Sdk'          # your SDK path
$env:ANDROID_NDK_HOME = "$env:ANDROID_SDK_ROOT\ndk\21.4.7075529"
$env:JAVA_HOME        = 'C:\Program Files\Java\jdk-21'
$env:SLOTBOUND_BUILD_TOOLS = '36.0.0'             # optional (default 36.0.0)
$env:SLOTBOUND_PLATFORM    = 'android-34'         # optional (default android-34)

$ndk = "$env:ANDROID_NDK_HOME\toolchains\llvm\prebuilt\windows-x86_64\bin"
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER  = "$ndk\clang.exe"
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_AR      = "$ndk\llvm-ar.exe"
$env:CARGO_TARGET_AARCH64_LINUX_ANDROID_RUSTFLAGS = '-C link-arg=--target=aarch64-linux-android21'
```

Signing (only for the signed release APK — the keystore is intentionally not committed):

```powershell
# Generate once if you do not have a release key:
# keytool -genkeypair -v -keystore D:\secure\slotbound-release.jks `
#   -alias slotbound -keyalg RSA -keysize 2048 -validity 10000
$env:SLOTBOUND_KEYSTORE = 'D:\secure\slotbound-release.jks'
$env:SLOTBOUND_KS_PASS  = '<your keystore password>'
```

## 3. Build

```powershell
cd D:\NativePort2\rust_slotbound\engine
cargo test --release                                   # 26/26 expected
cargo build --release --lib --target aarch64-linux-android
# -> engine\target\aarch64-linux-android\release\libslotbound_engine.so

cd ..\apk
.\build_apk.ps1
# -> apk\slotbound-engine-arm64.apk  (v1/v2/v3 signed)
```

Verified on this machine: `cargo test --release` = 26 passed / 0 failed;
Android build exit 0; `apksigner verify --verbose` reports v1=true v2=true
v3=true, 1 signer.

## 4. Deploy to device

The APK ships only the native library. Push the game tree and Lua shim:

```powershell
adb install -r -t apk\slotbound-engine-arm64.apk
adb shell "mkdir -p /sdcard/Android/data/com.slotbound.engine/files/game"
adb push game\.     /sdcard/Android/data/com.slotbound.engine/files/game
adb push engine\lua\. /sdcard/Android/data/com.slotbound.engine/files/lua
adb shell am start -n com.slotbound.engine/android.app.NativeActivity
```

## 5. Sequential push gate

`tools/push_gate.ps1` waits until the current commit is confirmed on the remote
(beeps + console message), then optionally commits and pushes the next change
set and confirms that too.

```powershell
# just verify + notify that the current commit is pushed
.\tools\push_gate.ps1

# wait for current commit, then commit+push the next change, then confirm it
.\tools\push_gate.ps1 -CommitMessage "vendor luajit + compile guide"
```

Useful options: `-WaitSeconds 900`, `-PollSeconds 5`, `-Remote origin`,
`-Branch master`, `-Repo <path>`. A non-zero exit means the commit did not
appear on the remote in time — nothing is committed in that case.

## 6. Provenance / optional rebuild of the game tree

`game/` is the complete deployed tree (2,071 files, 129 MB) and its `main.lua`
matches the device copy, so no rebuild is needed. To reconstruct from the PC
distribution instead:

```powershell
node tools\sbdat_extract.js <Slotbound.exe> <Slotbound.dat> <outdir>
# then apply tools\patch_*.py, tools\fix_luck.py, tools\luck_preamble.lua
```

## 7. Known open items (measured, not claims of completion)

- Boot ~5.2 s; `PERF boot love_load=~4.8 s` is still unexplained.
- RAM ~450 MB; not yet reduced.
- Last 720 s video captured options during gameplay segments (harness relaunch bug).
- No independent verifier PASS yet.

Raw measurements are in `evidence/` (`.md`/`.log` transcripts).
