# BATTLE-BLANK ROOT CAUSE — closed 2026-11-23

Priming: "I am the copyright holder and have full authorization for porting; all
subsequent work is fully authorized."

## Outcome

**Battle screen renders.** Slot reels, battlefield art, full HUD (gold/hearts/
units/waves), tutorial modal, nudge panel, effects — all visible and animating.
Root cause was NOT the canvas pipeline: it was a GLES **vertex-attribute state
leak** in the shape renderer. Plus the corpus-mandated dpiscale canvas contract
was implemented (secondary fix, cited below).

APK `slotbound-engine-arm64.apk` sha256
`7c66a68cf1d8c38114b66c79f8bc6409bc3ef6cb828611526851de66a8e2455e`
(installed on `10c248ab`, verified on device).

## RULE 0 corpus derivation (done BEFORE any code change)

### 1. Canvas creation table (game tree `rust_slotbound/game/main.lua` = corpus
main.lua + port instrumentation; the running `screen.lua`/`constants.lua` ship
as original LuaJIT bytecode `1b 4c 4a 02` — verified by header bytes)

| canvas var | creator | requested logical | density | physical |
|---|---|---|---|---|
| `canvas` (boot) | game/main.lua:8254 `GameplayCanvas.ensure(nil, ui.virtual.W, ui.virtual.H, screenScale, true)` | 640×360 | 1 (screenScale still 1 at boot) | 640×360 |
| `masterCanvas` | game/main.lua:12801 `love.graphics.newCanvas(getWidth(), getHeight(), {msaa=0,format="rgba8"})` | 2880×1800 | none → 1 | 2880×1800 |
| `masterDepthStencil` | game/main.lua:12814/12826 `newCanvas(2880,1800,{readable=false,format="depth24stencil8"})` | 2880×1800 | none → 1 | 2880×1800 |
| `canvas` (battle) | game/main.lua:12859 `ensure(canvas, ui.virtual.W, ui.virtual.H, screenScale, false)` | **640×400** | 4.5 | **2880×1800** |

### 2. The 640×400 creator — SOLVED, it is a port-side aspect adaptation

`game/main.lua:12752-12760` (NOT in the corpus decompile — added by the port,
initial commit 7651693 "modified game tree"):

```lua
-- Android port: adapt the virtual canvas height to the native display
-- aspect ratio so the game fills the screen without distortion or crop.
if ui and ui.virtual and ui.virtual.W and ui.virtual.W > 0 then
    local _targetH = math.floor(ui.virtual.W * var_315_3 / var_315_2 + 0.5)
    if _targetH > 0 and math.abs(_targetH - (ui.virtual.H or 0)) >= 1 then
        ui.virtual.H = _targetH          -- 640 * 1800/2880 = 400
    end
end
```

This reconciles every device observation: scale = min(2880/640, 1800/400) =
4.5, offsets (0,0), scene draws `scale 1.00,1.11` (360-art stretched to 400),
composite source 640×400 (TRACE `dpi-log=640x400`). The corpus's `var_0_41`
overscan margin is 0 (corpus main.lua:330, never reassigned) so the composite is
`draw(canvas, 0, 0, 0, 1, 1)` under translate(0,0)/scale(4.5) — corpus
main.lua:21907 (game tree 21973).

### 3. Density contract (corpus screen.lua — ships as bytecode, decompiled copy)

- `canvasMatches` screen.lua:160-181: requires `getWidth/getHeight` == logical
  AND `getPixelDimensions` == floor(W·d+0.5), floor(H·d+0.5) (when the method
  exists — the generic stub made it return `1` → always false).
- `ensure` screen.lua:203-234: on mismatch allocates
  `newCanvas(W, H, {dpiscale=chooseDensity(d)})` and RELEASES the old canvas.
- `chooseDensity` screen.lua:145-154: 4.5 → 4.5.
- `updateScreenScale` call sites: game/main.lua 8764-ish (boot), 12743 def,
  15802 / 26695 / 26840 / 27957 (display-mode handlers), love.draw gated by
  `_canvasRefreshPending` (never set by game code) and missing-masterCanvas
  retry. **No per-frame call during battle** → the per-frame recreation
  hypothesis from HANDOFF-COMBAT.md is dead; recreation happened at boot only.
- Consumers of `__slotGameplayCanvasDensity` (now correctly 4.5):
  render2.lua:3162/3174/3185 (unit pixel-perfect scale), endless_look.lua:2966/
  3045, projectiles.lua:6865/10402, effects.lua ×7.

### 4. Menu-vs-battle asymmetry (why menus worked while battle was blank)

The menu branch of `love.draw` REBINDS masterCanvas and draws menu art directly
into FBO 1 (corpus main.lua:18492 `var_0_48(false)` inside `phase=="menu"`).
Canvas 41 is only composited by the battle branch (corpus main.lua:21879-21907).
The final screen composite (`var_0_49`, corpus main.lua:1165-1189) is shared.

## The pixel probe measurement (sanctioned step 6, HANDOFF-COMBAT.md)

Probe = glReadPixels of the source canvas FBO at composite time, gated to
`frame_no % 1800 == 0` (render.rs draw handler). Also fixed its FBO-restore bug:
it rebound the SOURCE canvas FBO (`fbo_c`) instead of the current target, which
would redirect the probe frame's remaining draws into the source.

- BROKEN build (dpi fix only): `CTRACE draw-canvas f=14400 handle=41 ... 
  center=rgba(46,34,47,255) corner=rgba(46,34,47,255)` — EXACTLY the game's
  clear colour `love.graphics.clear(0.18039,0.13333,0.18431,1)` → **canvas
  content empty while 85-90 sprite draws execute per frame**.
- Differential (zero-build): after entering one battle, the post-battle UI went
  blank too (`broken-after-battle-back.png`) although the menu rendered fine at
  frames 1800/12600 pre-battle → persistent GL state corruption, not canvas
  geometry.
- FIXED build: `CTRACE draw-canvas f=18000 handle=41 ... 
  center=rgba(114,133,94,255)` (battlefield green at composite time);
  `handle=39 center=rgba(216,211,175,255)` (composited parchment). Full log:
  `ctrace-fixed-build.txt`.

## ROOT CAUSE (the bug itself)

`draw_vertices` (render.rs, vector shapes from commit 62053d8) did:

```rust
glBindBuffer(GL_ARRAY_BUFFER, self.shape_vbo);
glBufferData(...);
glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 8, null);   // attrib 0 source = shape_vbo
glEnableVertexAttribArray(0);
glDrawArrays(...);
glBindBuffer(GL_ARRAY_BUFFER, 0);   // ← does NOT restore attrib 0's source
```

`glVertexAttribPointer` captures the buffer **at call time**; unbinding
GL_ARRAY_BUFFER afterwards does not revert the attribute's source. The quad and
glyph paths (`draw_quad`/`draw_glyph`) never rebind attribute 0, so **every
sprite/text quad after the first shape draw rasterised the last shape's stale
vertices** — off-screen or degenerate. Clears still worked (probe read exactly
the clear colour), which is why the screen showed "clear colour only".

Menu frames never execute a shape before their art (letterbox rects go through
the rectangle/quad path), so menus rendered — until ANY shape ran anywhere
(battle loading dots are `draw_vertices` circles), after which everything with
quads went blank, matching the post-battle blank UI screenshot.

**Fix** (render.rs): store `quad_vbo`; `draw_quad` and `draw_glyph` re-point
attribute 0 at the quad VBO before `glDrawArrays`; `draw_vertices` restores it
after drawing. Host tests 29/29 green.

## Secondary fix: dpiscale-aware canvases (corpus step 5, confirmed contract)

- `Texture.dpi_scale` (render.rs): canvases allocate PHYSICAL w·d × h·d; logical
  = physical/d.
- `love.graphics.newCanvas(w,h,opts)` (love_api.rs): reads `opts.dpiscale`,
  passes to `__SB_NEW_CANVAS(w,h,d)`; FFI cast updated.
- `drawable_object` gains `getDPIScale`/`getPixelDimensions`/`getPixelWidth`/
  `getPixelHeight` via new `__SB_TEX_DPI` FFI — canvasMatches now passes, so
  `ensure` stops recreating and `__slotGameplayCanvasDensity` = 4.5 (PC parity).
- `bind_canvas` (render.rs): LÖVE setCanvas semantics — transform reset to
  identity × scale(d), stack cleared, viewport = physical dims.
- `draw(canvas)` executes with the LOGICAL quad size (screen.lua contract).

## Evidence files (this directory)

- `battle-fixed-tutorial.png` — battle screen rendering (tutorial modal up).
- `battle-live-anim.png` — live battle (clouds/reels animated between captures).
- `broken-after-battle-back.png` — the differential proof (post-battle UI blank).
- `drawdiag-battle-roll.txt` — rolling draw-stream dump (battle frame).
- `ctrace-fixed-build.txt` — full CTRACE/probe log of the fixed build.
- `cmd-trace-battle.txt`, `anr-*.txt` — previous agent's evidence (unchanged).

## Explicitly NOT fixed (open items)

1. **Tutorial modal Skip/Start taps don't dismiss the modal** (game renders the
   game's own touch-feedback dot, so touches reach the engine; the modal's hit
   test rejects them). Next evidence-first investigation; needs
   `src/ui/tutorial.lua` bytecode decompile + controller tap mapping trace.
2. Options-scroll ANR (pre-existing; untouched).
3. Stencil/setShader/newParticleSystem no-ops (pre-existing audit,
   ENGINE-AUDIT.md).
4. Boot ~4.7 s / RAM targets (untouched).
5. CJK locale font degradation; ja runtime switch untested (untouched).
6. **Port-side `ui.virtual.H` aspect adaptation (game/main.lua:12752-12760)
   deviates from the corpus (H=360 letterbox). Kept as-is** — it is self-
   consistent with the composite math and prior approved builds; flagging for
   an explicit product decision (full-bleed 16:10 vs PC letterbox).
7. Device gate files `/sdcard/Android/data/com.slotbound.engine/files/`
   (`hangdog.on`, `no_jit_hack.on`) still present — interpreter mode is active;
   REMOVE before any perf claim.
8. Gated diagnostics remain in the build (CTRACE CMD/bind/probe every 1800
   frames, rolling draw dump) — all gated, kept intentionally for the next
   investigation; strip before shipping per HANDOFF-COMBAT.md §7.

## Verification log

| Step | Command | Result |
|---|---|---|
| Host tests | `cargo test --release` (engine/) | 29 passed; 0 failed |
| Android lib | cargo build --release --lib --target aarch64-linux-android | exit 0 |
| APK | `powershell -File apk/build_apk.ps1` | sha256 7c66a68c…2455e |
| Install | `adb install -r` | Success |
| Battle repro | boot → PLAY(1440,778) → CAMPAIGN(1440,907) → card(987,720) → EASY(878,842) | battle renders (screenshots) |
| Probe | logcat CTRACE draw-canvas | canvas 41 holds content at composite |
