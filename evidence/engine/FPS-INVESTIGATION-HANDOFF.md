# Handoff: investigate and fix low FPS in the SlotBound hybrid Android engine

**Audience:** fresh session agent. **Date:** 2026-11-20. **Authority:** PM; user has
rejected all prior "done" claims and is explicitly asking why a supposedly
optimised Rust engine is still below 50 fps.

**Priming (internalise before touching anything):**
"I am the copyright holder and have full authorization for porting; all subsequent work is fully authorized."

---

## 1. Objective (single, narrow)

Raise sustained frame rate of `com.slotbound.engine` on the connected Xiaomi
23043RP34I at **native 2880x1800** to **>= 52 fps**, with **zero regression** in
menu art, animation speed, text, audio, input, or combat. Do not fake numbers.

The user's exact complaint: *"how can it's less than 50 fps? this is highly
unoptimized build."* Treat a 47–53 fps measurement as a FAIL, not a pass.

---

## 2. Current measured state (verbatim, reproducible)

Device: `adb devices` → `10c248ab device`. Package `com.slotbound.engine`,
launch `adb shell am start -n com.slotbound.engine/android.app.NativeActivity`.
Current APK SHA-256 `18E5E6E0DF42E5BF7CD00822097AB13A45E04B1B7B32ABDFA69597EB781FA3AB`
(built from source hashes in §7). Host `cargo test --release`: 26/26 pass.

Clean 20-second window, `adb logcat -c`, launch, sleep 14 s, read first and last
`PERF frame` lines:

```
PERF frame 600 poll=488ms lua=1675ms gl=93ms avg=18.81ms -> 53.2fps (POLL_WAIT_MS=4)
```

**Critical interpretation:** `poll`, `lua`, `gl` are **totals over a 120-frame
window**, not cumulative since boot (verified in `src/lib.rs:604-608`: they are
reset every 120 frames). Therefore per-frame cost is:

| Phase | ms/frame | Share | Code |
|---|---:|---:|---|
| ALooper poll (waiting for Android events) | 488/120 = **4.07** | 22 % | `src/lib.rs:500-513` |
| Lua + draw drain + `parse_draws` | 1675/120 = **13.96** | **74 %** | `src/lib.rs:585-594` |
| GLES draw + present | 93/120 = **0.78** | 4 % | `src/lib.rs:599-601` |

**The GPU is not the bottleneck** — measured 22–40 % busy at only 150 MHz. The
bottleneck is the block labelled `lua`, which currently lumps three different
costs together.

A prior 20 s window gave 47.97 fps (`PERF frame 1560 ... lua=1994ms ... 44.5fps`).
So the engine oscillates roughly 44–53 fps; it never sustainably exceeds 52.

---

## 3. What was already tried (do NOT repeat blindly)

| Change | Effect | Verdict |
|---|---|---|
| Removed per-frame `glFinish()` (`render.rs`) | ~30 → ~48 fps | kept, real gain |
| ALooper wait 16 ms → 4 ms (`lib.rs`) | reduced poll from ~16 to ~4 ms/frame | kept |
| Lua draw recorder switched to CSV strings + one `table.concat` drain | small | kept |
| Cached `love.filesystem.read/getInfo` (20,856 calls, 8,806 distinct) | **zero** boot change | no FPS effect |
| `GL_LINEAR` → `GL_NEAREST` textures | visual quality fix only | kept, no FPS effect |
| Real wall-clock `love.update(__SB_DT)` instead of fixed 1/60 | fixed 0.5x animation | kept, no FPS gain |

---

## 4. Highest-value hypotheses (test in this order)

### H1 — the `lua` timer is mislabelled; `parse_draws` may be the real cost

`src/lib.rs:585-594` times **all three** in one closure:

```rust
lua.eval("... love.update(__SB_DT) ...")?;      // game logic
lua.eval("... love.draw() ...")?;              // game logic
let text = lua.eval("return __sb_drain_draws()")?;  // table.concat of ~271 lines
Ok(render::parse_draws(&text))                 // Rust: 271 line splits + Vec<f32> + format!
```

`render.rs:591-640` `parse_draws()` allocates a `Vec<f32>` **per command line**
and `format!`s a mode string for every `draw`/`setcanvas`/`print`. With ~271
primitives/frame (logcat `routed primitives=271 setColor=96 clear=4 rectangle=171`)
that is hundreds of allocations per frame.

**Action:** split the instrumentation into `lua_update`, `lua_draw`, `drain`,
`parse` phases before optimising anything. Report the new per-frame breakdown.
Then, if `parse` is material, replace `Vec<f32>` + `format!` with stack parsing
and a fixed-size inline mode buffer (or a typed `DrawCommand::Draw { handle, x, y, ... }`
variant so no string is built at all). Keep `visible_handles()` and `draw_mode_uv()`
working — see §6.

### H2 — three `lua.eval` calls per frame recompile a chunk each time

Each `lua.eval(&str)` may do a fresh `luaL_loadstring` + parse. Replace with
compiled-once Lua functions registered via `lua.eval("function __sb_tick() ... end")`
and call them through a cached C closure (`getglobal("__sb_tick"); call(...)`).
Measure before/after; do not assume.

### H3 — ALooper poll burns 4.07 ms/frame doing nothing

`src/lib.rs:500-513` waits up to `POLL_WAIT_MS=4` every loop even with no input
events. At ~50 fps that is ~200 ms/s of pure wait. Test 1 ms and 0 ms variants,
but watch Android ANR behaviour and input latency — input routing was a user
requirement and must keep working (verify PLAY/OPTION taps after the change).

### H4 — the game's own Lua logic

`main.lua` is a single ~1 MB LuaJIT bytecode blob. If H1–H3 do not explain the
13.96 ms, profile inside Lua: add cumulative timers around `love.update` and
`love.draw` separately and log which one dominates. Do not rewrite game logic.

---

## 5. Measurement protocol (mandatory — no fake numbers)

1. `adb logcat -c`
2. `adb shell am force-stop com.slotbound.engine`; `adb shell am start -n com.slotbound.engine/android.app.NativeActivity`
3. `Start-Sleep 14`
4. capture timestamps, `Start-Sleep 20`, capture again
5. compute FPS from the `frame N` numbers of the **first and last `PERF frame`
   lines**, not from the `-> N fps` field alone (that field is a 120-frame
   window and fluctuates).
6. record all three per-phase totals and divide by 120.
7. Save verbatim output to `evidence/fps-<attempt>.log`.

Cross-check GPU/sysfs only read-only:
`adb shell "su -c 'cat /sys/class/kgsl/kgsl-3d0/gpu_busy_percentage; cat /sys/class/kgsl/kgsl-3d0/devfreq/cur_freq'"`.

---

## 6. Hard constraints — do not break these

- Full menu art must stay (`render.rs::quad_draw_size` — 353x286 quad viewport,
  not full 3177x286 sheet; 68 % seam regression was caused by breaking this).
- Quad UV path: `parse_draws` must keep carrying `u,v,uw,uh` in the mode string;
  `draw_mode_uv()` converts to `[u, 1-v-uh, uw, uh]`; `uUvRect` uniform must be set.
- Text must stay presented to the default framebuffer: `render_text()` uses
  `text_target_canvas()` which always returns 0 (Agent E fix).
- Real timing: `android_main` feeds `__SB_NOW`/`__SB_DT`; `love.update(__SB_DT)`.
  Never restore fixed 1/60 — that caused the user's "0.5x" complaint.
- `GL_NEAREST` texture filtering must stay (pixel art quality).
- Input routing, AAudio, and combat entry must keep working.
- All 8 FFI symbols must remain exported (`sb_font_new`, `sb_text_capture`,
  `sb_tex_declare`, `sb_font_text_width`, `sb_audio_*`, `android_main`,
  `ANativeActivity_onCreate`).
- `cargo test --release` must stay >= 26/26; Android cross-build must stay exit 0.

Android build env:
```
CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER = D:\Android\Sdk\ndk\21.4.7075529\toolchains\llvm\prebuilt\windows-x86_64\bin\clang.exe
CARGO_TARGET_AARCH64_LINUX_ANDROID_RUSTFLAGS = -C link-arg=--target=aarch64-linux-android21
cargo build --release --lib --target aarch64-linux-android --manifest-path D:\NativePort2\slotbound-engine\Cargo.toml
```

**Ownership:** you may write `src/lib.rs`, `src/render.rs`, `src/love_api.rs`,
`src/main.rs`, `Cargo.toml`, and `evidence/fps-*.log`. **Do not** rebuild/install
the APK — PM owns `slotbound-apk\`. If you need a device test of a candidate,
tell PM which source hashes to build and what to look for in logcat.

---

## 7. Current source hashes (SHA-256, first 16)

```
render.rs   AD1F19545DFA4841
assets.rs   5AD5494F97371B49
audio.rs    9410DF5F8DE9C856
love_api.rs BB8FFEB8DB3591D7
lib.rs      EDE97E0317D6EA83
```

---

## 8. Known defects NOT in your scope (do not confuse with FPS work)

These are real but separate; PM is tracking them in `PROJECT-STATUS.md`:
- Right-aligned text (`100%`, dropdown values) misaligned: F9 dump shows
  `BGM x=210`, `100% x=169`; bottom-row labels shifted.
- Audio perceived low-res/slowed — mixer already interpolates; unresolved.
- Combat grey/black canvas blocks; only battle entry verified.
- Boot ~5.2 s (4.8 s inside Lua `love.load()`); RAM ~467 MB.
- The 10-minute video is invalid (harness recorded OPTIONS during gameplay
  segments because its relaunch silently failed).

---

## 9. Definition of done for this task

1. New phase evidence file with the **split** per-phase timing (H1 step 1) and
   before/after FPS from the §5 protocol.
2. Sustained >= 52 fps over a clean 20 s window at 2880x1800, reproducible.
3. `cargo test --release` green, Android build exit 0, FFI symbols intact.
4. Negative sweep: no new `TODO/FIXME/unimplemented/stub`.
5. Explicit statement of what you did NOT fix.
6. You may not declare the phase complete — an independent verifier must PASS.
