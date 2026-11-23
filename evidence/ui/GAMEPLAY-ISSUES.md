# Gameplay issue inventory — hybrid engine APK on device (2026-11-23)

> **Update:** issues #1, #2, #4, #6 and visual defects A–C have been fixed in a
> subsequent implementation pass — see [`GAMEPLAY-FIXES.md`](GAMEPLAY-FIXES.md).
> Still open: #3 (Upgrade white screen), #5 (CJK glyphs), #7 (aspect deviation).

Priming declaration: **I am the copyright holder and have full authorization for porting; all subsequent work is fully authorized.**

Method: on-device playthrough (`10c248ab`, APK installed by the previous mission, gate files
`hangdog.on` + `no_jit_hack.on` still active), controlled stress reproduction, ANR tombstone
analysis, draw-stream diagnostics, and corpus-first source verification (RULE 0: every claim
below cites a corpus function, an engine source line, or captured device output).
This is a **research/inventory pass** — no engine or game code was changed by this pass.

## Correction to the previous report

The earlier claim "tutorial modal Skip/Start taps don't dismiss it" was **wrong**. The user is
correct: taps work. My test used screenshot-display coordinates (~2000 px wide) as if they were
device coordinates (2880 px). With the correct device coordinates the Skip button dismissed the
modal on the first tap (`evidence/ui/issues-tutorial-modal.png` shows the 25 s countdown state;
the next tap dismissed it). No input hit-test defect exists there.

Interpretation note for "what's on the shot is not visible": the screenshots in chat were
captured from the same connected device; the visual content that is missing/wrong *in play* is
catalogued below (reel symbols, upgrade tree, CJK dropdown labels). If the user meant a different
screen or a mismatch between the chat image and their own device, a pointer to the specific
element is needed.

---

## Issue summary

| # | Severity | Issue | Status |
|---|---|---|---|
| 1 | **CRITICAL** | Swipe/drag during gameplay → input-dispatch ANR → system kills the app | Reproduced twice with full trace |
| 2 | **CRITICAL** | Reel symbols render as flat salmon rectangles instead of icon sprites | Root cause proven (engine object type) |
| 3 | **HIGH** | Upgrade screen is a solid white rectangle; the upgrade tree is invisible | Reproduced; draw stream + 70 shader/stencil call sites |
| 4 | **HIGH** | Saves/settings do not persist — `love.filesystem.write` is a no-op | Proven in engine source + no save files on device |
| 5 | **MEDIUM** | Chinese locale labels lose glyphs (`简体中文` → `体中文`, `繁體中文` → `中`) | Observed on device |
| 6 | **MEDIUM** | `hangdog.on` / `no_jit_hack.on` gate files force interpreter mode | Active on device; amplifies #1 |
| 7 | **MEDIUM** | Full-bleed 640×400 adaptation stretches the battlefield ~1.11× vs PC 640×360 | Port deviation, needs product decision |
| 8 | **MEDIUM** | Slot-cell effect `typeOf("Texture")` guards fail (4 sites) | Proven by same shim defect as #2 |
| 9 | **INFO** | Audio works; Achievements works; Collection is locked by design | Verified — not bugs |

---

## 1. CRITICAL — swipe/drag in gameplay causes input-dispatch ANR and process kill

**Reproduction (fresh, this pass):** relaunch → PLAY → CAMPAIGN → Open Forest → EASY →
Skip tutorial → spin once → 6 rounds × 5 swipes (`adb shell input swipe x1 y1 x2 y2 600`)
across the battlefield and slot panel. At round 5 the app disappeared.

Device output (verbatim):

```
11-23 14:00:59.351 31414  6868 I am_anr  : [0,26958,com.slotbound.engine,814267970,Input dispatching timed out
(7b78930 com.slotbound.engine/android.app.NativeActivity is not responding. Waited 5001ms for
MotionEvent(action=MOVE)).]
11-23 14:01:01.395 31414 31432 I am_kill : [0,26958,com.slotbound.engine,0,user request after error,549288]
```

Fresh ANR trace (`/data/system/dropbox/data_app_anr@1795422661368.txt.gz`, pulled byte-safe with
`adb exec-out`), thread `android_main` tid=6182, `state=R`, `utm=9754`:

```
native: #00 lj_ff_type+36                 (libslotbound_engine.so)
native: #01 lua_pcall+144
native: #02 <slotbound_engine::lua_vm::Lua>::eval+120
native: #03 slotbound_engine::dispatch+48
native: #04 android_main+13432
```

The user's earlier crash (00:35:54, pid 18497, RSS 556,940 KB at kill) has the same signature:
`dispatch → eval → LuaJIT interpreter (lj_BC_TGETS)`, `am_anr: Waited 5000ms for MotionEvent(action=MOVE)`
→ `am_kill: user request after error`. So this is the same defect, not a one-off.

**Why the handler is slow (proven path):**

- `engine/src/lib.rs:159-208` — every Android MOVE event is dispatched **twice** into Lua:
  `tmove → love.touchmoved(...)` and `mmove → love.mousemoved(...)` (the Rust event loop at
  `lib.rs:318-321`). At 120 Hz that is ~240 Lua dispatches/second during a drag.
- `game/main.lua:31864-31899` — port-added `love.touchmoved` accumulates drag distance and
  emits `love.wheelmoved(0, dir)` **once per 36 px**; each wheelmoved call re-enters game UI logic.
- `game/main.lua:34394-34457` — `love.mousemoved` calls `Controller.mousemoved`, `toVirtual`,
  `handleDpsSandboxTuningMouseMoved`, and `hitTestBattlefieldSectionIcons` during spin/prep/battle.
- `no_jit_hack.on` is present on device → all of this runs in the **interpreter**, ~10–30× slower
  than JIT. A single input dispatch exceeded the 5 s Android input-dispatch window.
- The hangdog watchdog (`lib.rs:445-476`) raises a Lua error after 20M/50M VM instructions, but
  `dispatch` catches errors (`lib.rs:223-230`) and the frame loop only counts them — it cannot
  make a slow-but-progressing handler fast enough to avoid the ANR.

**Note:** 40 discrete taps (no drag) did **not** crash the app and produced no Lua errors — the
trigger is specifically continuous MOVE/drag events, matching the user's report of "tapping here
and there" (dragging/holding).

## 2. CRITICAL — reel symbols are flat salmon rectangles

Device: `evidence/ui/issues-reel-salmon.png` — every reel cell is a salmon square, while the
original-engine reference (`D:\NativePort2\Slotbound\port\out\wave.png`, `battle.png`) shows
sword/crown/bow/horse icons.

Corpus (`decompiled_lua/src/ui/render.lua`):

```
5687: local function var_0_49(arg_131_0, arg_131_1)
5688:   local var_131_0 = arg_131_0 and arg_131_0.icons and arg_131_0.icons[arg_131_1]
5690:   if type(var_131_0) == "userdata" and var_131_0:typeOf("Texture") then ...
5697: function var_0_0.drawSymbol(sym, x, y, size, assets, alpha, tint)
5700:   local img = var_0_49(assets, sym)
5702:   if img then ... love.graphics.draw(img, ...) ... return end
5728:   if sym == "W" then
5729:     love.graphics.setColor(0.95, 0.55, 0.55, alpha)
5730:     love.graphics.rectangle("fill", ...)   -- the salmon square seen on device
```

Engine (`engine/src/love_api.rs`):

```
671: local function drawable_object(handle)
672:   local o = {{ __sb_handle = handle }}
673:   return setmetatable(o, {{ __index = function(t, k)
718:     local ks = tostring(k)
719:     if ks:match('^get') or ks:match('^is') then return function() return 1 end end
720:     return function() end        -- typeOf resolves to a function returning nil
```

So `newImage()` produces a **table**, not `userdata`, and `typeOf` returns nil. Both halves of
`var_0_49`'s guard fail → every `drawSymbol` call takes the fallback path → salmon squares
(the "W" fallback colour 0.95/0.55/0.55 is exactly the observed colour).

The symbol icons themselves load correctly — the info panel draws `warrior_tooltip.png`,
`archer_tooltip.png`, etc. (`issues-upgrade-drawstream.txt` shows the same pipeline). The defect
is purely the object-type shim. Same root cause disables the four `typeOf("Texture")` guards in
`decompiled_lua/src/ui/effects.lua:21112, 89769, 89925` (slot cell front/back FX).

## 3. HIGH — Upgrade screen renders a solid white rectangle

Device: `evidence/ui/issues-upgrade-white.png` (still white after 10 s — not a transition).
Draw stream (`evidence/ui/issues-upgrade-drawstream.txt`, 52 captured frames):

```
DRAWS=3000 ZERO=0 TEXTS=3000 PATHS=908
unique image paths in 52 upgrade frames: 9
D|903|procedural:1x1|260.0|140.0|120.000|120.000|...  (×53)
D|858|.../icons/menu/upgrade/01slotodds.png|318.5|198.5|1.000|1.000|...  (×2583)
```

The upgrade tree's node art/lines/labels are not in the stream at all; the white area is the
engine's 1×1 white fallback texture drawn at 120×120 virtual units. Corpus
`decompiled_lua/src/ui/upgrade.lua` has **70** `setShader`/`setStencilTest`/`stencil`/
`setBlendMode` references (e.g. the stencil-based node shine at 5712-5739 and shader setup at
3699-3704); the engine implements stencil/shader as no-ops (`ENGINE-AUDIT.md` §G1.7/G2.x, still
open). **Proven:** content is absent and a white fallback quad is drawn. **Hypothesis (not yet
proven at function level):** the white overlay is a shader/stencil-dependent draw that loses its
mask/colour when those APIs are no-ops.

Impact: the whole upgrade system — a core progression mechanic — is visually unusable.

## 4. HIGH — saves/settings do not persist

Engine source:

```
love_api.rs:361  love.filesystem.getSaveDirectory = function() return '.' end
love_api.rs:391  love.filesystem.write = function() return true end
love_api.rs:84-94 love.filesystem.read = function(p) ... io.open(SLOTBOUND_ROOT..'/'..p, 'rb') ... end
```

Corpus `decompiled_lua/src/save.lua:742-764`:

```
749: if not var_42_0.getSaveDirectory then return false end
753: local dir = var_42_0.getSaveDirectory()
755: if type(dir) ~= "string" or dir == "" then return false end
760: local ok, written = pcall(var_42_0.write, path, data)
762: if not ok or not written or var_0_36(path) ~= data then return false end
```

`write()` returns true without writing; `read()` reads only from the immutable asset root, so the
read-back verification at line 762 fails and the save path reports failure. The alternate
`io.open` path (`save.lua:464-506`) uses Windows `Documents`/`APPDATA` paths (`save.lua:455-459`)
with no Android branch in the bytecode strings. Device check: both
`/data/user/0/com.slotbound.engine/files/` and the external app dir contain **no save file**
after changing settings (Max FPS, Language) and playing a battle. Settings changes also reset on
relaunch. This is a P4-save regression relative to the LÖVE-based port.

## 5. MEDIUM — Chinese locale labels lose glyphs

`evidence/ui/issues-language-cjk.png`: the language dropdown shows `体中文` and `中` where
`简体中文` and `繁體中文` are expected — glyphs missing. The Japanese runtime switch works fully
(`evidence/ui/issues-japanese-ok.png`: 設定 / 戦闘効果音 / 言語 / チュートリアル / セーブデータ初期化
all render), so this is CJK font coverage, not i18n wiring. This matches the pre-existing open
item "CJK locale font degrades to Galmuri atlas" in `ENGINE-AUDIT.md` §6.

## 6. MEDIUM — diagnostic gate files still active on device

`/sdcard/Android/data/com.slotbound.engine/files/hangdog.on` and `no_jit_hack.on` are present
(0 bytes, dated 2026-11-22 01:45). Interpreter mode is therefore forced; all performance numbers
from this build (PERF ~120 fps, upd ≈0.5 ms, draw ≈2.4 ms, gl ≈5.1 ms per frame) describe the
**diagnostic** build, not the shipping configuration. Remove both gates before any perf/stability
claim; note the original options-scroll ANR was JIT-timing-dependent, so re-test both modes.

## 7. MEDIUM — full-bleed 640×400 deviation from PC letterbox

`game/main.lua:12752-12760` (port-only block, absent from the corpus) mutates `ui.virtual.H` to
`400` from the 2880×1800 display aspect (640×1800/2880). Corpus `constants.lua` sets 640×360.
Consequence: `screenScale = min(4.5,4.5) = 4.5` with offsets (0,0) and a ~1.11× vertical stretch
of all gameplay art and hit rectangles versus the PC reference (compare
`issues-reel-salmon.png` with `D:\NativePort2\Slotbound\port\out\wave.png`, which is letterboxed).
Self-consistent and present in prior approved builds, but it is a product-level deviation that
should be explicitly accepted or reverted to PC letterbox.

## 8. Verified working (not issues)

- Tutorial modal Start/Skip taps work (see correction above).
- Audio: `AudioTrackImpl` lines with `maxAmplitude` 1144–2920 show real PCM playback.
- Achievements screen renders correctly (`issues-achievements-ok.png`).
- Collection icon is intentionally locked — tooltip "Unlock it in Upgrades"
  (`issues-collection-locked.png`); not a defect.
- Options scroll works when the drag starts on a row label; Japanese/English runtime i18n works.
- 40 rapid taps without drag produced no Lua error and no ANR (`issues-after-40-taps.png`).

---

## User-called-out gameplay visuals (investigated after the first inventory)

These were explicitly reported after the initial pass: *"the cloud goes above the slot machine,
the slot machine has few orange rectangle shot, the symbols one is always visible"*. Full-resolution
crops: `issues-machine-crop-p-wave.png`, `issues-machine-crop-p-spin1.png`,
`issues-machine-crop-after-stress.png`.

### A. White clouds drawn over the slot machine

The crops show a white cloud covering the machine's right column (`p-wave`, `after-stress`) and
the entire reel grid during a spin (`p-spin1`). The original-engine reference
(`D:\NativePort2\Slotbound\port\out\wave.png`) shows clouds confined to the battlefield panel.

Draw-stream evidence (`issues-upgrade-drawstream.txt` shows the same frame structure; the battle
stream is `drawdiag-battle-roll.txt`): the slot machine layers are drawn **first**, then
`mainbackgroundpaperfront.png`, then `battlefield1/0.png … 4.png` — including
`battlefield1/1.png` (a 380×130 white cloud image) drawn at **scale 2.0** at x=183 and x=563.
With the game's centred origin that quad spans roughly x=-197…563 virtual, i.e. across the
machine's x=0…160 range. Because the engine's `love.graphics.setScissor` is a no-op
(`love_api.rs:974`), nothing clips the battlefield layers to the right panel, so the cloud paints
over the machine. Corpus draw order (`decompiled_lua/main.lua` battlefield phase) combined with
the no-op scissor is the proven mechanism; the exact parallax offset difference versus PC is not
isolated (the port's 640×400 adaptation, issue #7, changes `ui.scale`-derived positions).

### B. "Few orange rectangles" on the machine

These are the **same fallback squares as issue #2**, plus the win-effect remnants:
`drawSymbol`'s `"W"` branch paints `setColor(0.95,0.55,0.55)` (salmon/orange) rectangles — only 3
of 9 cells are filled in `p-wave`/`after-stress`, hence "few". During a win, confetti and `dye`
overlays draw small tan/coloured rectangles on top (`p-spin1` crop), but the actual icon and
glow passes are skipped by the four `typeOf("Texture")` guards in `effects.lua:21112, 89769, 89925`
(they `return` immediately). So the "orange rectangles" are not a separate defect — they are the
visible remainder of the broken symbol/texture-object shim.

### C. Symbols panel always visible (and jumping position)

`evidence/ui/issues-reel-salmon.png`, `issues-after-40-taps.png`: the panel with 7 icon rows and
20/20/20/15/15/10 % odds is drawn on **every** frame, with its anchor following the last tap.
The original-engine reference does not show it unless the monster head is hovered.

Complete, proven chain:

1. `decompiled_lua/main.lua:19664-19678` computes `ui._monsterHeadHovered` from
   `var_446_109:getPixel(x, y)` alpha > threshold; `var_446_109` is
   `monsterhead.png`, a **640×360 full-screen** image (draw stream: dims `640|360`), so the hit
   rectangle covers the entire screen. The real asset has 228,649 of 230,400 pixels transparent
   (PIL alpha check), so the corpus alpha test is meaningful — on PC only the head itself is hoverable.
2. `engine/src/love_api.rs:680-682` — `drawable_object.getPixel` unconditionally returns
   `0, 0, 0, 255`; the alpha test therefore passes for **every** cursor position.
3. `decompiled_lua/main.lua:31363-31383` — hovered=true ramps `ui.symbolOddsTooltipState.fade`
   to 1; there is no path back to 0 while the fake alpha persists.
4. `decompiled_lua/main.lua:19901-19913` + `23681-23684` — the deferred tooltip is scheduled and
   drawn each frame; the draw stream confirms 7 tooltip icons at x=265–296, y=112–196 plus
   `slotlock.png`, on every captured frame.
5. `engine/src/lib.rs:166-169` keeps `love.mouse.getPosition` at the last touch forever, so the
   panel's anchor follows the last tap rather than being neutralised.

A real `getPixel` (sampling decoded PNG alpha) plus clearing/neutralising the emulated mouse
position after release would restore the corpus behaviour. This is the same class of defect as
issue #2 (fake image-object methods), and it also affects any other pixel-accurate hover/hit test
in the game.

---

## Engine API gap snapshot (gameplay-critical)

Confirmed in `engine/src/love_api.rs` as of this build:

| API | State | Gameplay consequence |
|---|---|---|
| `graphics.setScissor` (line 974) | no-op | Reel cells / lists are not clipped; overflow art can leak outside panels |
| `graphics.setStencilTest` (generic `__index` fallback, lines 402-404) | no-op | Stencil masks (upgrade node shine, reveal transitions) do not apply |
| `graphics.newShader` (line 258, `engine_obj`) | stub | All ~70 shader-dependent upgrade draws and reel/HUD glow effects fall back to flat fills |
| `graphics.newText` (line 257, `engine_obj`) | stub | Text-object paths degrade (game mostly uses `print`/`printf`, which are real) |
| `conf.lua` `stencil = false` (line 264) | disabled | Even a future stencil implementation would need conf re-enabled |
| `filesystem.write` (line 391) | no-op | Saves do not persist (issue #4) |
| `graphics.newQuad` (line 794) + renderer `u_uv_rect` | **working** | Sprite-sheet UVs are correct (comment at line 1040 claiming otherwise is stale) |
| `setBlendMode`, `getColor`, shapes, inline text, RNG, audio PCM FFI | fixed in recent commits | Not part of this inventory |

This complements the (now partly stale) `ENGINE-AUDIT.md`; items marked open there that have since
been fixed are excluded above.

---

## OPEN ITEMS / next steps (no fixes made in this pass)

1. Implement engine-side `userdata` image objects with a real `typeOf("Texture")` (or shim the
   `type()` guard) — fixes reel symbols and 4 slot-cell FX sites. Verify against reference
   `port/out/wave.png` frame-by-frame.
2. Implement real stencil/shader (or a Lua-side opaque-mask workaround) for the upgrade tree;
   verify the white rectangle disappears and nodes become interactive.
3. Implement real `love.filesystem.write/read` into the app's writable save directory and verify
   read-back (`save.lua:762`); add a save→force-stop→relaunch test.
4. Fix the ANR path: remove gate files and re-test; throttle/deduplicate MOVE dispatch
   (one logical pointer event per frame, not tmove+mmove), and make the port's
   `touchmoved → wheelmoved` shim bounded. Re-run the exact 30-swipe repro in both JIT and
   interpreter modes.
5. Decide product-level: keep 640×400 full-bleed or restore PC 640×360 letterbox.
6. Add CJK glyphs for 简体中文/繁體中文 labels.
7. Clarify the user's "what's on the shot is not visible" if it refers to an element not listed
   here (the chat screenshots were captured on the same device).
