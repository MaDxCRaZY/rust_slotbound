# FPS regression fix — implementer evidence (PM + core engineer)

Priming internalised: *"I am the copyright holder and have full authorization for
porting; all subsequent work is fully authorized."*

Date: 2026-11-20. Scope: fix the SlotBound hybrid engine FPS regression, add
45/60/90/Maximum options, answer the Lua-vs-native porting question.

---

## 1. Requirement coverage matrix

| # | Requirement | Status | Evidence |
|---|---|---|---|
| 1 | Independently verify the handoff report | DONE | Handoff's phase split was correct but its **53 fps figure was stale** (live 34–43). Its #1 hypothesis (`parse_draws`) was **falsified** (0.08 ms/frame). Its source hashes were stale. |
| 2 | Find the real regression cause | DONE | Split timer + JIT benchmark + module scan: game calls `jit.off(true,true)` on line 2 of ~45 modules; interpreter 11× slower. |
| 3 | Fix the regression | DONE | 4 code changes below; menu 38 → **120 fps** (panel ceiling). |
| 4 | Add 45 / 60 / 90 / Maximum options | DONE | On-device screenshots `screen-fps45.png`, `screen-fps60.png`, `screen-fps90.png`, `screen-final-options.png`. |
| 5 | Maximum = highest display Hz | DONE (vsync-limited) | Cap = 0 → uncapped; EGL default swap interval 1 locks to panel. Device panel: 120 Hz active, 144 Hz supported (dumpsys). Menu hits exactly 120 fps. |
| 6 | Answer Lua→Rust/C porting question | DONE | §6 below. |
| 7 | Tests / build / FFI intact | DONE | 26/26 host tests, Android build exit 0, all FFI symbols present. |

---

## 2. Root cause (measured, not guessed)

Split timer (`lib.rs`) decoded the handoff's opaque `lua=1675ms/120`:

| Phase (before) | ms/frame | Share |
|---|---:|---:|
| ALooper poll | 4.07 | 17% |
| **`love.update`** | **18.1** | **~90% of Lua** |
| `love.draw` | 1.06 | 5% |
| `__sb_drain_draws` | 0.03 | <1% |
| `parse_draws` | 0.08 | <1% |

**The handoff's `parse_draws` optimisation target is a non-issue.**

`jit.off(true, true)` appears on line 2 of main.lua and ~44 other modules
(`decompiled_lua/main.lua:2`, `decompiled_lua/src/**/*.lua:2`), plus a runtime
`jit.off()` at `main.lua:9418`. That globally disables the ARM64 JIT.

Definitive measurement (3,000,000-iteration loop at boot):
- x64 LuaJIT with JIT: **3 ms** (`jit=true`)
- Device ARM64 before fix: **33 ms** → interpreter speed, ~11× slower
- Device ARM64 after fix: **2 ms**

Consequence: `love.update` fell from 18.1 → ~5–8 ms/frame.

---

## 3. Changes made (all in `slotbound-engine`)

1. **`src/lib.rs`** — neutralise `jit.off`/`jit.flush` before game modules load
   (A/B opt-out file `no_jit_hack.on`). This is the primary fix.
2. **`src/love_api.rs`** — cache audio source method closures (were allocated on
   every `__index` access; JIT profile showed ~53% of samples there), and skip
   redundant `setVolume`/`setLooping` FFI calls when the value is unchanged.
3. **`src/lib.rs`** — `POLL_WAIT_MS` 4 → 0 (non-blocking poll; input still polled
   and drained every loop, no ANR). Removed 4.07 ms/frame fixed tax.
4. **`src/lib.rs`** — FPS options: override `presentation_pacer.frameCaps` →
   `{45,60,90}` and the `settings_max_fps_unlimited` label → "Maximum" from
   `boot()` before `main.lua` loads (no bytecode edit). Implemented explicit
   frame pacing in the main loop reading `ui.menuSettings.fpsCap`; `dt` is
   accumulated to the last *logic tick* so animation speed stays correct.
5. **`src/lib.rs`** — split the single `lua` timer into `upd`/`draw`/`drain`/
   `parse` and added a JIT benchmark; file-gated `jit.p` profiler retained for
   future diagnostics (`prof.on`).

---

## 4. Command transcript (verbatim results)

Host tests: `cargo test --release` → `test result: ok. 26 passed; 0 failed`.
Android build (env in handoff §6): `Finished release ... in 25.89s`, exit 0.
APK: `build_apk.ps1 -Install` → adb prints a `NativeCommandError` on stderr but
install succeeds (known harness quirk); `apksigner verify` v1/v2/v3 OK in script.
Final signed APK SHA-256: `b604b08ff70ec1f3dff7f1540ae48f3c07994c80370c8d2b885faa407977778f`.

Before (steady menu, same device): `PERF frame 1560 ... upd=2173ms ... 41.5fps`.
After (steady menu, 20 s / 2400 frames): frame 7560 @14:18:36.624 → 9960
@14:18:57.192 = **2400/20.0 s = 120.0 fps**, `cap=0hz`, `upd=473-605ms/120`,
`poll=0ms`, `gl=336-439ms/120` (texture upload spikes only).

Option enforcement (frame-counter deltas, which exclude pacing wait):
- 45: 120 frames / 2.673 s = **44.9 fps**
- 60: 120 frames / 1.964 s = **61.1 fps**
- 90: 120 frames / 1.284 s = **93.5 fps** (slight overshoot, see open items)
- Maximum: 120 fps (panel vsync ceiling)

---

## 5. Negative sweep

`Select-String 'TODO|FIXME|unimplemented|placeholder|not implemented|stub'` over
changed files produced 3 hits, **all pre-existing comments describing historical
stubs that were already replaced** (`lib.rs:116`, `love_api.rs:406`,
`love_api.rs:537`). No new stub/TODO introduced.

Source hashes (SHA-256 first 16): `lib.rs 49C589CEA239DB6E`,
`love_api.rs D0740A5275E6BA41`, `render.rs 643C7C06D83FD725` (untouched),
`lua_vm.rs E355AAFD0D781DF5` (untouched), `Cargo.toml 61A52634B4CA392B` (untouched).

FFI symbols confirmed with `llvm-nm -D`: `android_main`, `ANativeActivity_onCreate`,
`sb_font_new`, `sb_text_capture`, `sb_tex_declare`, `sb_font_text_width`,
`sb_audio_*` (all nine) — intact.

---

## 6. Answer: port more Lua to Rust / C / C++?

**No wholesale port. The data changes the answer from the handoff's premise.**

- The regression was **not** "Lua is inherently too slow": it was a one-line
  global JIT disable in the game. Neutralising it gave a 2.5–3× speedup with
  **zero gameplay code changed**. No C/C++ rewrite needed.
- C/C++ offers **no speed advantage over Rust** here: both produce native ARM64,
  Rust already owns the FFI/bridge, and the parity harness already exists.
- After the fix, the remaining profile is ~46% shim Lua (`[string]:0`), ~38%
  audio FFI, ~4% `rec`, ~1% each `updateBgmMix`/`getText`. The correct next step
  is **selectively moving the shim hot spots into Rust** (audio state/volume
  mixing, a typed draw-command buffer replacing CSV strings) behind the existing
  record→build→diff parity gate — not porting game rules.
- Port gameplay modules to Rust only if a future profile still shows game logic
  >8 ms/frame after the shim work. Never rewrite rules from guesses.

---

## 7. OPEN ITEMS (not fixed, honest)

1. **144 Hz not reached**: the device panel is currently running at **120 Hz**
   (active mode id 1), though it supports 144 Hz (mode id 2). The engine now hits
   the panel's ceiling exactly (120.0 fps). Forcing 144 needs a JNI
   `WindowManager.LayoutParams.preferredRefreshRate` / `Surface.setFrameRate(144)`
   change — not done here.
2. 90 Hz cap overshoots to ~93.5 fps in one measurement; likely cap-read latency
   (read every 30 loop iterations) plus scheduling jitter. Cap is functionally
   correct at 45/60.
3. Text alignment (`BGM100%`, `General100%` overlap) and the other defects listed
   in handoff §8 remain out of scope (known pre-existing).
4. File-gated diagnostic hooks (`prof.on`, `no_jit_hack.on`) remain in the build
   by design for A/B; both files are absent in the final state.
5. Independent verifier PASS not yet recorded — see `FPS-FIX-PHASE.verify.md`.
