# ENGINE-AUDIT.md — Rust engine LÖVE-API implementation audit (read-only)

Agent RT, 2026-11-21.
Priming internalized: "I am the copyright holder and have full authorization for porting; all subsequent work is fully authorized."

Scope: exact implementation of each LÖVE API the UI paths use, in
`D:\NativePort2\rust_slotbound\engine\src\` (`lib.rs`, `love_api.rs`, `render.rs`,
`audio.rs`, `assets.rs`, `lua_vm.rs`, `main.rs`), cross-checked against the game
tree at `D:\NativePort2\rust_slotbound\game\` (bytecode string scans + decompiled
`main.lua`/`src/ui/mainmenu.lua`). All citations are `file:line` at HEAD
(`engine/src/lib.rs` carries an uncommitted +59-line diff: FITDIAG + FPS-option +
input-diag work).

Every item below is a *measured fact about the code*; the final map flags suspects,
not conclusions. No fixes proposed here.

---

## 1. TEXT CAPTURE PATH (love_api.rs + lib.rs)

### Implemented behavior

FFI surface, quoted in full (love_api.rs:431):

```lua
__SB_TEXT_CAPTURE = cast('void (*)(const char*, size_t, uint64_t, float, float, float, float, float, float)', {...})
```

i.e. `(text, text_len, font_handle, x, y, r, g, b, a)`. The capture signature has
**no rotation, no sx/sy, no ox/oy, no limit, no align** — those cannot be carried.

The Lua-side capture wrapper (love_api.rs:758–787), quoted fully:

```lua
local function print_rec(x, y, s, size)
  x, y = tonumber(x) or 0, tonumber(y) or 0
  local str = type(s) == 'string' and s or (s == nil and '' or tostring(s))
  -- Keep the existing recorded primitive intact for the command stream.
  rec('print', x, y, #str, size or 12)
  -- Also capture the real string into Agent B's per-frame text queue.
  local fh = 0
  if type(__SB_CUR_FONT) == 'table' then fh = tonumber(__SB_CUR_FONT.__sb_font) or 0 end
  if fh == 0 then
    local p = size_font_path()
    if p then
      local f = font_from_path(p, tonumber(__SB_CUR_FONT and __SB_CUR_FONT.__sb_size) or 12)
      fh = f.__sb_font
      __SB_CUR_FONT = f
    end
  end
  local col = __SB_CUR_COLOR or { 1, 1, 1, 1 }
  __SB_TEXT_CAPTURE(str, #str, fh, x, y,
    tonumber(col[1]) or 1, tonumber(col[2]) or 1,
    tonumber(col[3]) or 1, tonumber(col[4]) or 1)
  diag(string.format('T|...'), __SB_TEXT_DIAG)
end
love.graphics.print = function(s, x, y, ...) print_rec(x, y, s, 12) end
love.graphics.printf = function(s, x, y, limit, align, ...) print_rec(x, y, s, 12) end
```

Captured: text, x, y, current font handle (`__SB_CUR_FONT.__sb_font`), current RGBA
(`__SB_CUR_COLOR`, set by `love.graphics.setColor` installed in lib.rs:109–113 →
`__sb_set_color` at love_api.rs:438–442).

Font shim (love_api.rs:557–580):

- `newFont` (love_api.rs:612–633): numeric-size form maps EVERY size to the same
  shipped BMFont atlas chosen by language (`size_font_path()`, love_api.rs:585–604:
  Galmuri9W / _J / _Ru / _La). The requested number is stored only as `__sb_size`.
  String paths go to `sb_font_new` (render.rs:434–468, text-format BMFont parser).
  `.ttf/.otf` requests degrade to the same universal atlas (love_api.rs:625–628).
- `getHeight`/`getLineHeight` return `tonumber(t.__sb_size) or 12` (love_api.rs:558–560)
  — the *requested* size, **not** the BMFont `lineHeight`. All shipped atlases have
  `lineHeight=8 base=8` (game/src/data/font/Galmuri9W.fnt:2, Galmuri9WS.fnt:2,
  Galmuri9WSLine.fnt:2). On PC, real LÖVE `Font:getHeight()` for a BMFont returns
  that 8 — the engine returns the requested size instead.
- `getWidth` (love_api.rs:561–576): exact BMFont advance via
  `__SB_FONT_TEXT_WIDTH` → `sb_font_text_width` (render.rs:477–487) when the font
  handle resolved; the exact fallback when the handle is 0 or width returns 0 is:

```lua
      -- Fonts that never resolved to a BMFont handle still need a width close
      -- to the rendered glyph advance (~9 px in the shipped Galmuri atlases).
      -- The old `#chars * size * 0.6` overestimated badly for size-only fonts
      -- (e.g. 88 -> 211 px for "100%"), pushing right-aligned volume readouts
      -- on top of the row captions (main.lua:17403).
      return #str * 9
```

(love_api.rs:574 — the fixed constant is `#str * 9`; there is **no `4.5` constant
anywhere** in the engine sources.)
- `getPadding` returns 0,0,0,0; `getType` returns 'Font'; every other method is a
  silent no-op (love_api.rs:577–579).
- `setFont`/`getFont` (love_api.rs:645–659); a size-only `setFont(n)` also maps to the
  universal atlas; a boot-time default font is installed at love_api.rs:655–659.

Transforms: `love.graphics.push/pop/translate/scale/rotate/origin` are recorded as
command-stream strings (love_api.rs:751–756) and replayed in render.rs (see §2).
`love.graphics.transformPoint`/`inverseTransformPoint` return **identity**
(love_api.rs:638–639). `getScissor` returns nil; `setScissor`/`intersectScissor` are
no-ops (love_api.rs:641–643).

### Gap list

| # | Gap | Citation |
|---|-----|----------|
| G1.1 | `love.graphics.print(text, x, y, angle, sx, sy, ox, oy, kx, ky)` — the wrapper's `...` discards **angle, sx, sy, ox, oy entirely**. The game passes scale + origin args on hot UI paths (`game/main.lua:602`, `game/src/ui/mainmenu.lua:911` `print(t,x,y,0,labelScale,labelScale,rawTextW*0.5,0)`, `mainmenu.lua:4624,4691`). | love_api.rs:788 |
| G1.2 | `love.graphics.printf` — `limit` and `align` discarded: no wrapping, no right/center offset. Game uses `printf(...,"center")` for the splash credit (`game/main.lua:166`) and menu credit (`mainmenu.lua:7281`). | love_api.rs:789–791 |
| G1.3 | Newlines in strings are not line breaks: the renderer walks chars and `\n` hits the unknown-glyph path (see G2.4) — all lines concatenate horizontally. | love_api.rs:760 + render.rs:1342–1370 |
| G1.4 | `font:getHeight()`/`getLineHeight()` return the requested size, not BMFont `lineHeight` (8). Layout math that centers on `getHeight` shifts rows by `(size-8)/2` vs PC. | love_api.rs:557–560 |
| G1.5 | Numeric `newFont(n)`/`setFont(n)` ignore the size for atlas choice; PC semantics (real font rasterized at `n` px) replaced by one fixed 8-px-lineHeight atlas. Call sites: `game/main.lua:160` (splash, `h*0.032` ≈ 57), `main.lua:26088` (credit font), `main.lua:17211–17213`. | love_api.rs:612–617, 646–654 |
| G1.6 | `getWidth` fallback `#str * 9` is in atlas-pixel units regardless of requested size; only correct while the font handle is 0 (then rendering also falls back — see G2.3). | love_api.rs:574 |
| G1.7 | `transformPoint`/`inverseTransformPoint` hard-coded identity; `setScissor` no-op, `getScissor` nil. The settings-overlay marquee widget (`scrolling_text` in `game/src/ui/widgets.lua` bytecode) and other widgets (`transformPoint` strings found in `game/src/ui/widgets.lua`, `ranking.lua`, `collection.lua`, `endless_look.lua`, `game/src/game/enemy_skills.lua`) get false geometry. | love_api.rs:638–643 |
| G1.8 | `love.graphics.newText`/Text objects are the generic stub (`engine_obj`, love_api.rs:237) — `Text` objects would render nothing; no `love.graphics.draw(textObj)` path. | love_api.rs:234–239 |
| G1.9 | The recorded `print` command hard-codes font size `12` in the command stream (`rec('print', x, y, #str, 12)`); render.rs:1469 ignores it, so it is inert but misleading. | love_api.rs:762, render.rs:1464–1474 |

---

## 2. TEXT RASTER PATH (render.rs)

### Implemented behavior

- Capture queue: `TextDraw { text, font: u64, x: f32, y: f32, color: [f32;4] }`
  (render.rs:400–406); `sb_text_capture` pushes (render.rs:493–503).
- Replay: after the whole recorded command stream, `render_text(&text_ctx)`
  (call site render.rs:1574; body render.rs:1294–1388). Each recorded `print`
  command pushes a `TextCtx { m: current_transform, canvas: bound_canvas }`
  (render.rs:1464–1474); the i-th queued string is paired with the i-th ctx.
- Target: `text_target_canvas(_print_canvas)` **always returns 0** (render.rs:585–587)
  — every glyph is presented to the default framebuffer, never to the canvas the
  game had bound at print time. Rationale documented at render.rs:578–584 and
  1281–1293: the game composites `scene → master → default FB` inside one
  `love.draw()`; writing glyphs into an already-composited canvas made them vanish.
  Consequence: text is drawn AFTER all art, on top of everything, unaffected by any
  canvas-level scale/fade/blend the game applies at composite time.
- Glyph quads: per-glyph atlas UV from the BMFont char table; pen advances by
  `xadvance`; `xoffset`/`yoffset` honored; transform `c.m * translate(td.x+pen_x+xoff, td.y+yoff)`
  (render.rs:1342–1361). No per-glyph scale factor exists — glyphs render at the
  atlas's native pixel size, scaled only by the recorded transform matrix. Letter
  spacing is `xadvance` only; kerning is ignored by design ("the shipped fonts have
  0 kerning pairs", render.rs:373–375).
- Atlas: **only `font.atlas_handles.first()`** is sampled (render.rs:1324–1330) — a
  multi-page BMFont would render later-page glyphs with page-0 pixels. All shipped
  fonts are single-page (`pages=1`), so this is latent, not active.
- Unknown codepoints: skipped, counted in `TEXT_UNKNOWN_GLYPHS`, pen advances by
  `font.size.max(1) * 0.6` (render.rs:1365–1370 — fixed constants `0.6 * size`).
- Blend/color: same quad shader; `uColor` multiplies the atlas texel; blending is the
  single fixed `GL_SRC_ALPHA / GL_ONE_MINUS_SRC_ALPHA` (render.rs:1097–1098).
- Right-align: there is **no right-align in the raster path at all** — it depends
  entirely on the game computing x via `font:getWidth` (exact via
  `sb_font_text_width`, render.rs:477–487) or on printf align (dropped, G1.2).

### Gap list

| # | Gap | Citation |
|---|-----|----------|
| G2.1 | Text never lands in the print-time canvas; it is stamped on the final framebuffer in stream order. Any game effect that scales/fades/masks the canvas (click transitions, splash zoom, panel fades) does not apply to text; text also draws over art that should cover it. | render.rs:585–587, 1294–1336, 1574 |
| G2.2 | Font fallback when `td.font` is not in the store picks the **first key of a HashMap** — an arbitrary, order-dependent font. | render.rs:1313–1322 |
| G2.3 | If the fallback font differs from the requested one, measured width (exact BMFont of the requested font) and rendered glyphs (fallback atlas) use different metrics. | render.rs:1313–1322 + love_api.rs:561–576 |
| G2.4 | Unknown glyph advance `0.6 * font.size` where `size` is the BMFont `info size` — includes the `\n` case, so multi-line strings become one line with spurious gaps. | render.rs:1365–1370 |
| G2.5 | Only the first atlas page is ever bound (multi-page fonts would corrupt). | render.rs:1324–1330 |
| G2.6 | Text color state and canvas binding at capture time are honored, but the *scissor* at capture time is not (no scissor exists at all, G1.7) — marquee/clip regions leak. | love_api.rs:641–643 |
| G2.7 | `diag` eprintln in render_text runs at frame 1 and every 300th frame (render.rs:1301–1307, 1372–1381) — log noise, not a behavior gap. |

---

## 3. QUAD/IMAGE PATH (love_api.rs + render.rs)

### Implemented behavior

- `newQuad` stores a real 4-value viewport; `getViewport`/`setViewport` work
  (love_api.rs:538–551).
- `love.graphics.draw(img, quad, x, y, r, sx, sy, ox, oy)`: the wrapper detects the
  quad table, converts its viewport to normalized `(u, v, uw, uh)` in top-left
  texture space, and records
  `draw, handle, x, y, r, sx, sy, ox, oy, u, v, uw, uh` (love_api.rs:710–749).
- parse_draws maps it to `mode = "draw|handle|rot|ox|oy|u|v|uw|uh"`, x/y positional,
  w/h = sx/sy (render.rs:591–640; the `draw` arm at 621–626).
- render.rs applies the full LÖVE transform for image quads:
  `T(x,y) * R(r) * S(sx,sy) * T(-ox,-oy)` composed with the replayed transform stack
  (render.rs:1501–1507). **Rotation IS applied; scale IS applied; ox/oy ARE applied.**
- Quad pixel size = viewport size (`quad_draw_size`, render.rs:573–576) — sprite
  sheets draw the quad viewport, not the whole image.
- `draw_mode_uv` converts top-left-origin UVs to GL space `[u, 1-v-uh, uw, uh]`
  (render.rs:558–567). Non-quad draws default to full texture.
- Missing texture → draw skipped (no white 1×1 substitution), reported as
  `no_gl_texture` in the periodic diagnostic (render.rs:1496–1500).
- `love.graphics.scale` recorded at capture time becomes part of the replayed
  transform, so it scales subsequent quad draws *and* subsequent print contexts
  (render.rs:1454–1456, 1464–1474). It does NOT scale print's own per-call sx/sy —
  those are dropped at the source (G1.1).
- Texture pipeline: IHDR-only declaration at boot (render.rs:509–518), lazy parallel
  decode+upload on first frame (render.rs:1123–1227), NEAREST filtering
  (render.rs:1171–1172), rows flipped on upload (render.rs:1183–1189).

### Gap list

| # | Gap | Citation |
|---|-----|----------|
| G3.1 | Negative sx/sy work via the matrix, but `draw_quad` early-outs on `w <= 0.0 || h <= 0.0` for the *quad size* — a quad with zero-size viewport is skipped (correct), but the check is on unscaled w/h, so zero scale still draws a degenerate quad instead of nothing (cosmetic edge). | render.rs:1244–1246, 1518–1519 |
| G3.2 | `love.graphics.draw` with a Text/drawable-stub table that resolves to handle 0 is recorded as a `Z|` diag line and dropped — any object the stubs return silently disappears. | love_api.rs:712–717 |
| G3.3 | `love.graphics.rectangle` mode string is dropped by the parser (unparseable tokens filtered, render.rs:604) and the default arm draws a **filled** quad — `rectangle("line", ...)` renders as a solid block. Game uses `"line"` rects in the options volume +/- hit outlines (`game/main.lua:23885,23895`) and debug overlays (`main.lua:740,761`). | render.rs:604, 1522–1527 |
| G3.4 | `love.graphics.circle`, `line`, `polygon`, `arc`, `ellipse` are not captured at all (generic noop fallback) — invisible geometry. The upgrade-transition circular wipe uses `circle("fill", ...)` (`game/main.lua:18574,18638,25205`). | love_api.rs:279–286 (generic metatable fallback) |

---

## 4. INPUT PATH (lib.rs)

### Implemented behavior

- `install_input_dispatcher` (lib.rs:136–189) installs `__sb_input(kind, ...)` which
  forwards to the game's real LÖVE callbacks:
  - touch: `tpress` → `love.touchpressed(a=id, b=x, c=y)`; `tmove` →
    `love.touchmoved(id, x, y, dx, dy)`; `trelease` → `love.touchreleased(id, x, y)`.
  - mouse emulation: **every** touch Down additionally dispatches
    `mpress(x, y, 1, true, 1)`, every Move `mmove(x, y, dx, dy, true)`, every
    Up/Cancel `mrelease(x, y, 1, true, 1)` (lib.rs:282–314). So touch callbacks AND
    mouse callbacks both fire for one physical gesture.
  - real mouse/trackpad branch: `mpress/mmove/mrelease` with `isTouch=false`
    (lib.rs:316–345).
  - `wheel` → `love.wheelmoved(hs, -vs)` (lib.rs:308–313, 336–341).
  - `kdown`/`kup` → `love.keypressed(a)` / `love.keyreleased(a)` (lib.rs:172–175).
  - `text` → `love.textinput(a)` — defined but never emitted (no IME path exists).
- Cursor state: `__SB_MOUSE_X/Y` updated on press/move/release;
  `love.mouse.getPosition/getX/getY/isDown` read it (lib.rs:142–147).
- Coordinates: `p.x(), p.y()` are the **raw ANativeWindow pixels** (lib.rs:276–277).
  There is **no 4.5× factor and no engine-side conversion** — the game itself
  converts: `toVirtual(x,y) = (x-screenOffsetX)/screenScale` (`game/main.lua:27018`),
  used by `love.mousepressed` (`game/main.lua:32042–32058`) and wheel paths.
- BACK: Android `Back` maps to LÖVE `"escape"` and is forwarded as a plain keypress
  so the game's own back logic governs (lib.rs:227–229, 358–366). Android's default
  finish is suppressed by not handling it otherwise.
- Keys: `keypressed(key)` gets no scancode (nil) and no isrepeat; auto-repeat spam is
  suppressed only for VolumeUp/VolumeDown/Power/DpadUp/DpadDown (lib.rs:351–355);
  other held keys repeat at the Android rate but always as fresh presses.
- Event loop: `poll_events` with `POLL_WAIT_MS = 0` (lib.rs:50, 664–677); when
  `InputAvailable`, the queue is drained in a bounded loop and **every** event is
  answered `InputStatus::Handled` (lib.rs:682–696) — required to avoid ANR.
- Frame pacing: when a 45/60/90 cap is active and the next tick is not due, the loop
  sleeps in ≤8 ms slices and `continue`s (lib.rs:753–767); input is re-polled and
  re-drained at the top of every iteration, so the queue cannot back up beyond one
  frame slice.

### Gap list / stall analysis

| # | Gap | Citation |
|---|-----|----------|
| G4.1 | Touch drag emits **two** full Lua chunk compilations per Move event (`tmove` + `mmove`); `dispatch()` calls `lua.eval` which does `luaL_loadstring` + `lua_pcall` of a fresh chunk (lua_vm.rs:42–69). At 120 Hz touch-report rates with several Move events per frame, the input drain phase serially executes N×2 compiled chunks before the frame renders — no batching, no coalescing, no per-frame Move cap. | lib.rs:200–210, 292–300; lua_vm.rs:42–69 |
| G4.2 | The game's own `love.touchmoved` converts drag into `love.wheelmoved` steps (one wheelmoved per 36 px, loop-emitted, `game/main.lua:31872–31893`), and each wheelmoved fans out into overlay scroll logic — multiplicative per-event work on top of G4.1. | game/main.lua:31872–31893 |
| G4.3 | `love.touchpressed/touchreleased` are invoked with `(id, x, y)` only — LÖVE's real signature carries `dx, dy, pressure` (press/release) which are dropped; `touchmoved` drops `pressure`. | lib.rs:153, 158, 303–306 |
| G4.4 | `love.touch.getTouches` returns an empty table — any polling of active touches sees none. | love_api.rs:290 |
| G4.5 | `love.keyboard.isDown` always false; `textinput` never delivered; `keypressed` scancode/isrepeat nil/absent. | love_api.rs:289, lib.rs:172–175, 357–361 |
| G4.6 | No engine-side hard freeze was found (input is drained every loop; sleeps are ≤8 ms slices; dispatch errors are caught and logged). The freeze symptom must come from work executed inside the per-event Lua (G4.1+G4.2) or a game-side scroll handler — the engine merely serializes it synchronously before the next frame. | lib.rs:682–696, 753–767 |

---

## 5. ANIMATION PRIMITIVES (love_api.rs + render.rs)

| API | Status | Citation |
|-----|--------|----------|
| `love.graphics.scale/rotate/translate` | REAL — recorded and applied to quads and print contexts each frame. | love_api.rs:753–755; render.rs:1451–1458 |
| `love.graphics.push/pop` | Matrix-only. The `"all"` argument is ignored; pop restores the matrix but **not** color/blend/scissor/canvas (LÖVE restores all of them). | love_api.rs:751–752; render.rs:1447–1450 |
| `love.graphics.origin` | Real for matrix; also clears the stack (matches LÖVE). | love_api.rs:756; render.rs:1460–1463 |
| `love.graphics.setCanvas` | Captured with the real canvas handle via the `__newindex` interceptor (love_api.rs:795–816). NOTE: lib.rs:119–121 installs its own `pushCanvas/popCanvas` recorder AFTER love_api, but the interceptor replaces it — the final binding always records `setcanvas,handle`; `setCanvas()` (pop) records `setcanvas,0` and render.rs binds the default framebuffer. The lib.rs PushCanvas/PopCanvas enum arms are dead (render.rs:1432 ignores them). Table form `{canvas, depthstencil=…}` is handled via element 1 (love_api.rs:801–804); game uses it (`game/main.lua:1188,1193`). Depth/stencil buffers are not implemented (no depth attach, render.rs:1202–1213). | love_api.rs:795–816; lib.rs:119–121; render.rs:1229–1242, 1432, 1444–1446 |
| canvas→canvas composite | REAL — canvas textures are sampled by the same quad path. | render.rs:1176–1179, 1516–1519 |
| stencil / stencil ops | NOT implemented (noop; `GL_SCISSOR_TEST` constant declared but never enabled). | love_api.rs:279–286; render.rs:686 |
| `setBlendMode` | NOT implemented — fixed `SRC_ALPHA/1-SRC_ALPHA`; game's additive glow (`"add","alphamultiply"`, `game/src/ui/mainmenu.lua:5318,5346,5383`) renders as ordinary alpha. | render.rs:1097–1098 |
| particles (`newParticleSystem` + update/draw) | STUB — generic `engine_obj`; nothing renders. | love_api.rs:234–239 |
| shader (`newShader`/`setShader`/`send`) | STUB — `newShader` returns the generic stub, `setShader` noop, `shader:send` noop (get/is→1 fallback). Game's hover-outline shader (`game/main.lua:21884+`) and menu glows are dropped. | love_api.rs:238, 279–286; render.rs (no shader uniform path) |
| `love.graphics.drawLayer` | NOT captured (generic noop). | love_api.rs:279–286 |
| `love.timer.getTime/getDelta/getFPS` | REAL wall clock — `__SB_NOW`/`__SB_DT` are re-injected every loop iteration from `Instant` (lib.rs:781–782), dt clamped to 0.1 s (lib.rs:775), `__SB_FPS` refreshed every 0.5 s (lib.rs:777–780). | love_api.rs:254–256; lib.rs:771–782 |
| `love.math.random` | FAKE — `random()` → 0.5, `random(b)` → 1, `random(a,b)` → a (always the lower bound). Game uses it for menu particle drift (`game/src/ui/mainmenu.lua:3396–3404`): particles spawn at x=0 with fixed phase/speed. | love_api.rs:259–263 |
| `love.graphics.circle/line/polygon` | NOT captured — invisible (see G3.4). | love_api.rs:279–286 |
| `rectangle("line")` | Renders filled (see G3.3). | render.rs:604, 1522–1527 |

---

## 6. AUDIO PATH (audio.rs + love_api.rs)

### Implemented behavior

- `love.audio.newSource(path, kind)` (love_api.rs:380–388): accepts only non-empty
  **string file paths** (prefixed with `SLOTBOUND_ROOT`); re-passing an existing
  source table is idempotent. `kind` is ignored — everything is a fully decoded
  static buffer.
- Source method surface (love_api.rs:360–375): `play, stop, pause, setVolume,
  setLooping, isPlaying, getVolume, getType('static')`. `setVolume` caches `last_vol`
  and skips the FFI call when unchanged; `getVolume` returns the cached value.
- Volume chain (file sources): Lua `src:setVolume(v)` → `__SB_AUDIO_VOL(h,v)` →
  `sb_audio_set_volume` sets `voice.volume` (audio.rs:552–558) → mixer multiplies
  per-voice `volume` and the global `master` each frame (`mix_frame`, audio.rs:300–327)
  → clamped to i16 → `AAudioStream_write` (audio.rs:370–372). Master:
  `love.audio.setVolume(v)` → `sb_audio_set_master` (audio.rs:576–578). The chain is
  real end-to-end for file sources; the game calls both
  (`game/main.lua:7972–7973`, `15836–15837`, per-voice gains in
  `game/src/audio/procedural_audio.lua` bytecode strings).
- Backend: AAudio opened via dlopen (audio.rs:266–297), 48 kHz stereo PCM_I16,
  decode deferred to first `play()` on a worker thread (audio.rs:471–524); every
  failure logged, no fake playing state (audio.rs:9, 347–380).

### Gap list

| # | Gap | Citation |
|---|-----|----------|
| G6.1 | **Procedural SoundData sources are dropped.** The engine never creates a `love.sound` table at all (module list love_api.rs:190–201, 279–286 covers graphics/window/audio/filesystem/timer/math/system/mouse/keyboard/touch/data/image/video/joystick/gamepad — no `sound`). `love.sound.newSoundData` is nil; the game's procedural SFX module wraps it in pcall and loses. Additionally `newSource(table)` without `__sb_audio` returns nil. Result: every procedurally generated SFX (UI ticks/presses) is silently silent. Game module: `game/src/audio/procedural_audio.lua` (bytecode strings show `newSoundData`, `setSample`, `newSource(...,'static')`). | love_api.rs:190–201, 279–286, 380–388 |
| G6.2 | `setPitch` is not in the source method table → `src:setPitch(...)` is a nil-method call (error, or silent skip under pcall). Game calls `setPitch` in ≥9 modules (`procedural_audio.lua`, `ui/widgets.lua`, `game/battlefield.lua`, `game/slot.lua`, `game/stone.lua`, `ui/collection.lua`, `ui/flow.lua`, `ui/effects.lua`, `ui/render2.lua` — bytecode string scan). | love_api.rs:360–377 |
| G6.3 | No `love.audio.play/pause/stop(source)` module-level form (generic noop fallback); game uses `love.audio.stop()` (global form works) and `src:play()` (works), but any `love.audio.play(src)` call would be a silent noop. | love_api.rs:282–286, 389–390 |
| G6.4 | No seek/tell/getDuration/setPosition/setRelative — any use is a nil-method error like G6.2. | love_api.rs:360–377 |
| G6.5 | No streaming: all sources fully decoded to RAM (8.1 M-frame OGG ≈ 65 MB noted at audio.rs:104–106). Not a UI-symptom cause, but a resource constraint. | audio.rs:104–106, 471–524 |
| G6.6 | `newSource` limit `len > 1 << 20` (1 MiB path) and `decode_file` has no file-size guard — path only; a >1 MiB *path string* returns 0 (unlikely hit). Minor. | audio.rs:450–453 |

The "volume slider changes visual % but nothing audible" symptom is therefore
consistent with: master/per-source gain plumbing being real (G6 chain above), while
the *audible* things the slider should affect in the menus (procedural UI ticks,
pitch-shifted SFX) are exactly the sources G6.1/G6.2 drop. File-based BGM/SFX in
`game/src/audio/soundtrack/` (battle.ogg, mainmenu.ogg, stage*.mp3) are on the real
path.

---

## 7. Known diagnostic hooks (lib.rs)

- **FITDIAG** (uncommitted, lib.rs:425–452 + boot probe 520–537 + dump at frame 600
  812–817): wraps `src.ui.widgets.text_fit.fit`; logs up to 40 rows of
  `text / maxw / font:getWidth / font handle / scroll / scale / line-count` into
  `__SB_FIT_LOG`, dumped via logcat at frame 600; plus a boot-time probe of
  `ui.font.__sb_font/__sb_size` and widths of sample strings. Pure observer; it does
  not alter fit results.
- **`no_jit_hack.on`** (lib.rs:405–415): device file gate. If the file is absent,
  `jit.off`/`jit.flush` are replaced with no-ops so the JIT stays enabled (the game
  itself calls `jit.off(true,true)` in ~45 modules, which would disable JIT). If the
  file is present, the real `jit.off` applies (JIT disabled, ~11× slower interpreter
  per the comment).
- **`prof.on`** (lib.rs:557–577): device file gate; starts `jit.p` profiler writing
  `update.prof`, stopped at frame 1200 (lib.rs:818–820).
- **AgentD dumps**: at frame 120 (menu) and on F9 (lib.rs:364–366, 856–859);
  `__sb_draw_diag_dump` writes bounded samples (3000 each) of draws/texts +
  handle→path map (love_api.rs:821–837). Windows host equivalent via
  `SLOTBOUND_DUMP_DRAWS` (render.rs:595–599, main.rs:269–275).
- **FPS-option behavior patch** (lib.rs:473–497): overrides
  `src.presentation_pacer.frameCaps` to `{45,60,90}` and injects
  `settings_max_fps_unlimited → 'Maximum'`; cap re-read every 30 loops from
  `ui.menuSettings.fpsCap` (lib.rs:736–745); pacing sleep ≤8 ms (lib.rs:753–767).
  This is a behavior patch, not a pure diagnostic.

---

## SUSPECTED ROOT-CAUSE MAP (suspects, not conclusions)

| Symptom | Engine line(s) most likely responsible | Mechanism |
|---------|----------------------------------------|-----------|
| (a) labels oscillate left↔forever (marquee-like) | `love_api.rs:638–643` (identity `transformPoint`/`inverseTransformPoint`, nil scissor, noop `setScissor`) consumed by the `scrolling_text` widget in `game/src/ui/widgets.lua` (bytecode string confirmed); plus `render.rs` has no scissor (G2.6) | The widget's scroll bounds/clip never resolve, so its scroll state never converges |
| (b) some option texts oversized (FPS value, last rows) | `love_api.rs:788` (print sx/sy dropped); secondary: `love_api.rs:612–617` (numeric newFont → fixed 8-px atlas) + `557–560` (getHeight = requested size) mixed units | The game prints shrink-to-fit text with `scale` args (`text_fit` returns `scale` per FITDIAG); the drop renders at full atlas size |
| (c) options panel labels high vs PC low | `love_api.rs:557–560` (`getHeight`/`getLineHeight` return requested size, not BMFont `lineHeight=8`) | Row centering `y = center - getHeight()/2` moves text up by `(size-8)/2` vs PC |
| (d) bottom menu icons misaligned / too-wide spacing | `love_api.rs:788` (print `ox` dropped — game centers labels with `ox = rawTextW*0.5`, `game/src/ui/mainmenu.lua:911`); secondary `love_api.rs:574` (`#str*9` fallback) | Each label shifted right by half its measured width; icon-label rhythm wrong |
| (e) PLAY/OPTIONS/QUIT click animations broken | `love_api.rs:788` (scale/ox dropped on the animated label print); plus `render.rs:585–587` (text exempt from canvas transforms/fades, always on top) | Label-scale press pulse invisible; text ignores any canvas-level animation |
| (f) volume slider changes % but nothing audible | `love_api.rs:190–201, 279–286` (`love.sound` absent → `newSoundData` fails) and `love_api.rs:380–388` (`newSource(table)` → nil); secondary `love_api.rs:360–377` (no `setPitch`) | Procedural UI SFX (the slider's audible feedback) are SoundData sources — all silently nil; file-source volume chain itself is wired (audio.rs:552–578) |
| (g) scrolling options can freeze touch | `lib.rs:200–210, 292–300` (2 fresh Lua chunk compiles per Move event, serialized before the frame) × `game/main.lua:31872–31893` (drag → wheelmoved fan-out) | Per-event Lua cost + overlay scroll work executed synchronously in the input drain; no batching. No engine-side unbounded block found |
| (h) splash-screen text misaligned | `love_api.rs:789–791` (printf `"center"` dropped — credit drawn at x=0) + `love_api.rs:612–617` (numeric newFont → 8-px atlas vs PC ~57 px default font, `game/main.lua:160`) | Position AND size both diverge from PC |
| (i) stage-select texts moving | `love_api.rs:788` (print scale args dropped on animated labels, `game/src/ui/mainmenu.lua:4624,4691`) | Scale-animated text rendered static at full atlas size |

Cross-cutting suspects that amplify several rows above:
- `render.rs:585–587` — text always presented to the default framebuffer after the
  whole command stream (z-order + effects mismatch).
- `love_api.rs:751–756` + `render.rs:1447–1450` — `push("all")`/`pop` restore only
  the matrix (color/blend/scissor leaks across state boundaries).
- `love_api.rs:259–263` — `love.math.random` returns constants (menu particle
  motion degenerate).
- `render.rs:604, 1522–1527` — `rectangle("line")` filled; `circle/polygon` absent.

Not found: any `4.5` scale constant, any engine-side input coordinate conversion, or
any letter-spacing constant — glyph advance is pure BMFont `xadvance`
(render.rs:1364).

Audit method note: engine files read in full; game-side claims cite decompiled
`game/main.lua` / `game/src/ui/mainmenu.lua` or bytecode string scans (LuaJIT
bytecode preserves string literals; `widgets.lua`, `procedural_audio.lua` are
bytecode — their API usage was verified by literal scan, not by decompiling).
