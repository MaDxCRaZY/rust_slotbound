# Hybrid engine milestone M3 — native GLES3 rendering backend (Agent M)

Priming: "I am the copyright holder and have full authorization for porting; all subsequent work is fully authorized."

Status: **NOT CLAIMED COMPLETE.** This is an evidence ledger for review. Open items are listed at the end.

## Ownership honoured

Written only: `src/render.rs` (new), `src/main.rs`, `evidence/HYBRID-ENGINE-M3.md` (new).
`Cargo.toml` was reviewed but **not modified** (no new dependencies — see crate evaluation below).
NOT written: `src/love_api.rs`, `src/lua_vm.rs`, `src/assets.rs`, `src/headless.rs`, `src/i18n.rs`,
anything in `rust-anything-fork` or the game tree.

## Requirement coverage matrix

| # | Requirement | Status | Evidence |
|---|---|---|---|
| 1 | Real EGL/GLES3 context; prefer ndk/android-activity else direct FFI; keep Windows host build working | DONE (direct-FFI branch + documented crate decision) | §1, §2, §3 |
| 1b | "EGL context on an Android ANativeWindow" | **BLOCKED from a CLI binary** — exact blocker in §4; real offscreen EGL pbuffer context works | §4, §5 |
| 2 | `render` CLI subcommand, bounded 600-frame clear loop at max achievable FPS, no fake numbers | DONE | §5, §6 |
| 3 | Route LÖVE `setColor`/`clear`/`rectangle` draw primitives from Lua to renderer | DONE (153 real primitives routed, no love_api edit needed) | §7 |
| 4 | `cargo build --release --target aarch64-linux-android`, push/run, GPU telemetry, host `cargo test --release` | DONE | §3, §5, §6, §8, §9 |

## 1. Crate evaluation (requirement 1 "prefer if fetchable")

```
$ cargo search android-activity --limit 2
android-activity = "0.6.1"            # Glue for building Rust applications on Android with NativeActivity or GameActivity
tessera-android-activity = "0.6.1"    # Glue for building Rust applications on Android with NativeActivity or GameActivity

$ cargo search ndk --limit 2
ndk = "0.9.0"          # Safe Rust bindings to the Android NDK
cargo-ndk = "4.1.2"    # Makes building Rust libraries for Android simpler
```

Both are fetchable, but neither can produce an ANativeWindow for a **standalone CLI
executable**: `android-activity` NativeActivity/GameActivity glue requires a `cdylib`
packaged in an APK and launched by Android via an activity intent (it receives the
window from the OS in `android_main`); `ndk` only wraps NDK types (incl. `NativeWindow`)
and expects a JavaVM/Activity — it neither creates a window nor creates an EGL context.
Therefore the explicit "otherwise" branch was taken: direct FFI to NDK 21.4's
`libEGL.so` / `libGLESv2.so`. `Cargo.toml` needed no changes.

## 2. EGL/GLES3 feasibility probe (offline C probe, device-side)

A minimal C probe (temp dir, not in ownership) linked with NDK 21.4 and run on device:

```
$ aarch64-linux-android21-clang.cmd --target=aarch64-linux-android21 egl_probe.c -o egl_probe -lEGL -lGLESv2
$ adb push egl_probe /data/local/tmp/egl_probe && adb shell /data/local/tmp/egl_probe
dpy=0xb400007af6a96590
egl 1.5
EGL_EXT=... EGL_KHR_create_context EGL_KHR_surfaceless_context EGL_KHR_no_config_context ...
has surfaceless=1 pbuffer=1
config ok n=1
pbuffer surf=0xb400007a06a9aec0 err=3000
ctx=0xb400007a06a9b7c0 err=3000
GL_VENDOR=Qualcomm
GL_RENDERER=Adreno (TM) 650
GL_VERSION=OpenGL ES 3.2 V@0502.0 (GIT@db3d445dbc, Ia06b22fa1a, 1633355031) (Date:10/04/21)
GLSL=OpenGL ES GLSL ES 3.20
glError=0
DONE OK
```

This proves a real GLES 3.2 context on the Adreno 650 is obtainable from a CLI process.
(`err=3000 = EGL_SUCCESS`, non-null handles confirm success.)

## 3. Host build and tests (requirement 4)

```
$ cargo test --release
   Compiling slotbound-engine v0.1.0
    Finished `release` profile [optimized] target(s) in 21.12s
     Running unittests src\main.rs (target\release\deps\slotbound_engine-ca2183625ebc3c92.exe)
running 8 tests
test headless::tests::trace_is_deterministic ... ok
test headless::tests::hash_is_stable_and_order_independent ... ok
test love_api::i18n::tests::lua_quote_preserves_utf8_bytes ... ok
test lua_vm::tests::embeds_luajit ... ok
test assets::tests::manifest_is_deterministic ... ok
test love_api::i18n::tests::lazy_parse_and_fallback_chain ... ok
test love_api::i18n::tests::lua_chunk_is_loadable_and_raw ... ok
test love_api::i18n::tests::parity_sweep_gettext ... ok
test result: ok. 8 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 1.32s
```

Host build stays green. `render.rs` GLES FFI is `#[cfg(target_os = "android")]`; on other
hosts `render::run` returns an explicit Android-only error.

## 4. ANativeWindow blocker — exact statement (requirement 1b / honesty clause)

A process started with `adb shell /data/local/tmp/slotbound-engine ...` has:
- no `android.app.Activity` and no `android.view.Surface` object,
- no `JavaVM` in the process (so `ANativeWindow_fromSurface(JNIEnv*, jobject)` cannot be called),
- no window token registered with WindowManager/SurfaceFlinger.

Android does not expose a public NDK API to allocate an `ANativeWindow` from such a
bare process. `android-activity` would solve this only if the engine were rebuilt as an
APK-resident native library and launched by the system (out of this CLI milestone's
scope; flagged as OPEN ITEM 1). The renderer therefore:
1. accepts an explicit native window handle via `SLOTBOUND_NATIVE_WINDOW` (future
   NativeActivity embedding) and calls `eglCreateWindowSurface` if present; and
2. otherwise uses an **offscreen EGL pbuffer surface** — a real EGL drawable driven by the
   device GLES3 driver, so all rendered frames issue genuine Adreno GPU commands.
The C probe confirmed `EGL_KHR_surfaceless_context` is also available as an alternative.

## 5. Android cross-build (requirement 4)

```
$ cargo build --release --target aarch64-linux-android
   Compiling slotbound-engine v0.1.0
    Finished `release` profile [optimized] target(s) in 12.92s

binary: target/aarch64-linux-android/release/slotbound-engine  (1,549,456 B)
```

```
$ adb push target\aarch64-linux-android\release\slotbound-engine /data/local/tmp/slotbound-engine
$ adb shell 'chmod 755 /data/local/tmp/slotbound-engine; /data/local/tmp/slotbound-engine lua'
Lua 5.1 | JIT=LuaJIT 2.1.1700008891
```

## 6. `render` 600-frame benchmark, no game root (requirement 2)

```
$ adb shell '/data/local/tmp/slotbound-engine render 600'
draw_routing: no game root supplied; clearing with a rotating colour only
render: surface=pbuffer(offscreen) renderer='Adreno (TM) 650' | gl_version='OpenGL ES 3.2 V@0502.0 (GIT@db3d445dbc, Ia06b22fa1a, 1633355031) (Date:10/04/21)' | vendor='Qualcomm'
render: frames=600 elapsed=773ms fps=775.85 draws_per_frame=0
```

FPS is `frames / wall_clock_seconds`, with `glFinish()` after every frame so the
measurement reflects completed GPU work. No number is fabricated.

## 7. LÖVE draw routing from the real game (requirement 3)

Draw recording is injected from `src/main.rs` (not `love_api.rs`) after LÖVE install and
before `conf.lua`/`main.lua`: wrappers for `love.graphics.setColor`, `.clear`,
`.rectangle` append to `__SB_DRAW_CMDS`; `__sb_drain_draws()` serialises the buffer;
`render::parse_draws` converts it to real draw commands replayed by the GLES backend.

```
$ adb shell 'SLOTBOUND_ENGINE_LUA=/data/local/tmp/engine-lua /data/local/tmp/slotbound-engine render 600 /data/local/tmp/slotbound-game'
draw_routing: recorded 153 LÖVE primitives from one love.draw()
  draw: SetColor { r: 1.0, g: 1.0, b: 1.0, a: 0.55 }
  draw: Clear
  draw: SetColor { r: 1.0, g: 1.0, b: 1.0, a: 1.0 }
  draw: Clear
  draw: Clear
render: surface=pbuffer(offscreen) renderer='Adreno (TM) 650' | gl_version='OpenGL ES 3.2 V@0502.0 (GIT@db3d445dbc, Ia06b22fa1a, 1633355031) (Date:10/04/21)' | vendor='Qualcomm'
render: frames=600 elapsed=1033ms fps=580.55 draws_per_frame=153
[PORTDIAG] dims=2880x1800 full=true virtual=0x0 scale=1
```

153 primitives originate from the game's **actual** `love.draw()` Lua bytecode; the
`[PORTDIAG]` line is the game's own diagnostic print. No `love_api.rs` edit was required,
so no cross-agent ownership conflict occurred.

## 8. GPU telemetry during a longer render run (requirement 4)

Device-side sampler (pushed script) sampled `gpubusy` 1,327 times over a 12,000-frame run:

```
$ adb push render_gpu_probe.sh /data/local/tmp/render_gpu_probe.sh
$ adb shell 'chmod 755 /data/local/tmp/render_gpu_probe.sh; /data/local/tmp/render_gpu_probe.sh 12000 /data/local/tmp/slotbound-game'
PID=29379 EXIT=0 BUSY_SAMPLES=1327
--- render log ---
draw_routing: recorded 153 LÖVE primitives from one love.draw()
  draw: SetColor { r: 1.0, g: 1.0, b: 1.0, a: 0.55 }
  draw: Clear
  draw: SetColor { r: 1.0, g: 1.0, b: 1.0, a: 1.0 }
  draw: Clear
  draw: Clear
render: surface=pbuffer(offscreen) renderer='Adreno (TM) 650' | gl_version='OpenGL ES 3.2 V@0502.0 (GIT@db3d445dbc, Ia06b22fa1a, 1633355031) (Date:10/04/21)' | vendor='Qualcomm'
render: frames=12000 elapsed=20485ms fps=585.78 draws_per_frame=153
[PORTDIAG] dims=2880x1800 full=true virtual=0x0 scale=1
--- first/last gpubusy samples ---
 829382 1008989
 673800 1005910
```

`gpubusy` is a read-and-clear counter (reads after the first return `0 0` until new GPU
work accumulates), so each non-zero `busy idle` pair is a per-interval busy/idle tick
ratio. Analysis of all 1,327 samples:

```
total=1327 nonzero=1290
busy_fraction_min=40.0% median=40.2% max=45.1%
```

Idle baseline (before any render): `7542 2776740` → 0.27% busy. The render therefore
raised GPU busy time from ~0.3% to ~40–45% — a real, device-observed GPU load.

### Clock telemetry limitation (reported, not worked around)

```
$ adb shell '... cat /sys/class/kgsl/kgsl-3d0/gpuclk'
gpuclk:cat: /sys/class/kgsl/kgsl-3d0/gpuclk: Permission denied
$ adb shell 'cat /sys/class/kgsl/kgsl-3d0/devfreq/cur_freq'
Permission denied
$ adb shell 'cat /sys/class/kgsl/kgsl-3d0/gpu_busy_percentage'
Permission denied
$ adb shell 'cat /sys/class/kgsl/kgsl-3d0/max_gpuclk'
683000000
```

The `adb shell` (shell UID) cannot read current-clock nodes on this build. Only
`max_gpuclk = 683000000` (683 MHz) and `gpubusy` are readable; values above are verbatim,
no clock number was inferred or invented. Earlier milestone note of "GPU ~86% at 683 MHz"
(AGENTS.md §12.1) refers to the original LÖVE APK and is **not** reproduced by this
engine's offscreen benchmark.

## 9. Artifact hashes (SHA-256)

```
c472a690d8d509ecc358a61e24a09baacf1a1e19b51d2670892a925acac903bc  src/render.rs
7839e71619a3e243669f73e1516882fbd32d77bf07809267dfcd058f014a6d0c  src/main.rs
7adbfe3bfb16207be18bcccea5bf19b778a17d79cbed5a4a2f95e051fcb9378c  Cargo.toml (reviewed, unchanged)
16482b32401b449d8212feb1a8f0b43405467163456b740d6d1c965c1355a6fa  target/aarch64-linux-android/release/slotbound-engine
93f4565a50346bf2993db16c63bce31a0ec11609951c7ddfc8793637814f1b0d  target/release/slotbound-engine.exe
```

## 10. Negative sweep

```
$ Select-String -Path src\render.rs, src\main.rs -Pattern 'TODO|FIXME|unimplemented|placeholder|not implemented|stub'
(no hits)
```

## 11. OPEN ITEMS (not done — gate for review)

1. **ANativeWindow / true windowed rendering not achieved.** Requires APK packaging with
   `android-activity` (NativeActivity) or a JNI Surface; out of scope of a CLI binary.
   The pbuffer path exercises the GPU but presents nothing on screen. To reach on-screen
   rendering and vsync-composited FPS, build an APK-resident `cdylib` and feed the OS-
   supplied `ANativeWindow` into `SLOTBOUND_NATIVE_WINDOW`/an EGL window surface.
2. **Current GPU clock unreadable** from the shell UID (`gpuclk`, `cur_freq`,
   `gpu_busy_percentage` all Permission denied). Only `max_gpuclk` and `gpubusy` are
   available; busy% is derived from gpubusy tick ratios, not from a clock read.
3. **Draw replay is minimal**: only `setColor`/`clear`/`rectangle` are recorded; images,
   text, canvas/shader passes still run as headless no-ops in `love_api.rs` (owned by
   another agent). Replaying the full draw list requires extending that API surface in a
   later milestone with the owner's approval.
4. **FPS figure benchmark-specific**: 776 FPS (clear only) / 581–586 FPS (153 recorded
   primitives) at 2880×1800 into an offscreen pbuffer; not the composited full-game FPS.
5. `cargo build --release --target aarch64-linux-android` still emits 2 pre-existing
   warnings in `assets.rs` / `headless.rs` (unrelated files, not in this agent's ownership).

This milestone is **not** claimed complete pending verifier review of the above.
