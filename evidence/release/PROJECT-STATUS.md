# SlotBound hybrid port — PM requirements tracker

Priming: "I am the copyright holder and have full authorization for porting; all subsequent work is fully authorized."

Objective (user-approved, 2026-11-20):
1. Fully working game: options, menu, touch, options scroll, in-game artefacts — nothing missing.
2. Lowest cold boot / GPU / RAM while keeping native resolution and maximum FPS (no regression).
3. 10-minute gameplay recording: start → options (all buttons) → gameplay.

## Requirement matrix

| # | Requirement | Status | Evidence / owner |
|---|---|---|---|
| 1a | Base game fully functional (LÖVE APK) | DONE (earlier) | signed `Slotbound-arm64-release.apk`, 10-min recording 659.98 s, frames sampled |
| 1b | Hybrid Rust engine boots real game natively | DONE | boot 385–408 ms on device; M2 ledger |
| 1c | On-screen GLES3 surface | DONE | M4 verifier: ANativeWindow 2880x1800, ~52 fps, signed APK installed |
| 1d | Real game art on screen in hybrid APK | DONE (pending M5 verifier) | Agent O: 11,438 distinct colours; SLOTBOUND logo, buttons, characters, campfire; screenshots `slotbound-apk/evidence/agent-o-final*.png` |
| 1e | Options/menu/touch/scroll in hybrid APK | NOT STARTED (input drained, not routed) | Agent N open item; owner after O |
| 1f | In-game artefacts/effects in hybrid APK | BLOCKED by 1d | renderer stubs |
| 2a | Cold boot < 1 s native resolution | REGRESSED — must fix | Agent O build: 4,930 ms (whole-file PNG reads in love.load); previous 385–408 ms |
| 2b | RAM minimal | REGRESSED — must fix | Agent O build: ~399 MB RSS (prev ~205 MB on-screen, ~55 MB headless) |
| 2c | GPU minimal at native res / max FPS | REGRESSED — must fix | real art 33% @ 150 MHz but FPS 38 (prev ~52); no regression allowed |
| 3 | 10-min recording with full menu/options/gameplay | NOT STARTED for hybrid | earlier LÖVE APK recording exists but objective now targets final hybrid build |

## PM reality check (2026-11-20, verified from screenshot + logcat)
- Visual menu art IS present (`agent-o-final1.png`: logo, buttons, characters, campfire, 11,438 colours) — but dynamic LÖVE text is not rasterised, so version/labels/credit are missing; the UI is mostly static.
- Touch events are drained but not forwarded to `love.touch`/`love.mouse` (`lib.rs:191-197`) — menus cannot be clicked or scrolled.
- Audio is stubbed (`love.audio.newSource` returns no-op) — no sound.
- Boot 4,930 ms, FPS 38, RSS ~399 MB — all regressed vs targets.
These are defects, not acceptable caveats.

## Repair work order (binding)
| Order | Defect | Owner files | Gate |
|---|---|---|---|
| 1 | Input routing (touch/mouse/key, scroll, back) | `src/lib.rs`, `src/love_api.rs` | tap PLAY/OPTION, scroll options, launch gameplay on device |
| 2 | Dynamic text rasterisation (font glyph atlas) | `src/render.rs`, `src/love_api.rs`, `src/assets.rs` | all labels visible; parity with LÖVE reference screenshot |
| 3 | Audio: decode WAV/MP3/OGG + AAudio playback | new `src/audio.rs`, `src/love_api.rs`, `Cargo.toml` | audible BGM/SFX on device |
| 4 | Perf: boot <1 s, RAM <205 MB, FPS >=52 at native res | `src/assets.rs`, `src/render.rs` | measured on device, no visual regression |
| 5 | Gameplay/services parity + 10-min recording | final APK | full menu/options/gameplay + 659 s video |

## Visual comparison (user-supplied 4 s sampling method, 2026-11-20)
- Captured 4 s of original menu, `ffmpeg -vf fps=2`, pixel-diffed consecutive frames; full report `port/out/VISUAL-COMPARISON-4S.md`, heatmap `port/out/heat_orig.png`.
- Original menu changes 217k–309k pixels per 0.5 s in **several localized regions**: left-mid character (peak 1,764 cells), lower-left character (1,579), right-side effects/campfire cluster (2,318 / 1,959 / 1,750), top-right effect (406). Center is static. A single animated cloud is NOT parity.
- Rust capture during agent live testing is contaminated (app restarts, frame-1440 debug logging); a clean capture must be redone on the final APK. Sent animation map to Agent B.
- M5 independent verifier: visuals PASS (11.6k colours, matches Agent O to MAD <1.4/255); boot 4,865 ms / FPS 37.8 / RSS 400 MB all FAIL. Also proved `cargo test --release` flake from duplicate `#[path] assets.rs` — Agent A fixing.

## Repair status (2026-11-20)
- **Agent B (render.rs/assets.rs) DONE, not phase-complete claim.** Host tests 21/21, Android `cargo build --release --lib --target aarch64-linux-android` exit 0; FFI `sb_font_new` / `sb_text_capture` / `sb_tex_declare` exported in `.so` (llvm-nm confirmed). BMFont parsed on real shipped `Galmuri9W.fnt` (3,036 glyphs); text queue drains after command stream with per-codepoint atlas quads; IHDR-only texture declaration with lazy rayon decode/upload; unseen art never decoded (RAM fix). Wrote evidence logs `evidence/agentB-*.log` (outside declared ownership — noted, harmless).
- **CRITICAL root cause found by B:** 55 `newQuad` uses across 12 modules (incl. mainmenu/effects/render/widgets) but `love_api.rs` `love.graphics.draw(img,x,y,...)` has no quad overload → `draw(img,quad,x,y)` binds quad table to `x`, collapses sprite to (0,0). This matches PM's logcat `rectangle=103 ... w:0.0 h:0.0` and explains missing animated regions ("only cloud animates"). Sent to Agent A as priority fix along with `__SB_CUR_COLOR` text tinting.
- Agent A still running: input routing, audio, text bindings, lazy texture wiring, duplicate-assets module fix, APK rebuild + device verification. Audit shows it has ALREADY landed real audio bindings, FFI-backed newImage/newFont/newQuad/newCanvas, `__sb_set_color`, and the quad-aware `draw(img,quad,x,y,r,sx,sy,ox,oy)` overload (love_api.rs:452-477) with exact signature confirmed from decompiled `mainmenu.lua:5341`.
- **Second integration gap found by PM — CLOSED by Agent B.** `parse_draws` now carries quad UVs in the mode string, `draw_mode_uv()` converts top-left-origin LÖVE rect to GL space `[u, 1-v-uh, uw, uh]` (consistent with flipped PNG upload + shader `vUV.y = y + (1-aPos.y)*uh`), `draw_quad` sets `uUvRect` from the passed array, legacy/full-texture default preserved. PM independently verified: `render.rs` hash `99ACD5D5…CA537` matches report, `assets.rs` hash `AEE43C18…AF2D27` unchanged, `cargo test --release` 23/23 pass exit 0. Android build exit 0 per Agent B. Both integration gaps now closed; awaiting Agent A's APK integration + device verification.

## Decision log (PM choices, no user input needed)
- Hybrid Rust engine + original Lua game is the chosen architecture (user approved).
- Rust owns boot/render/GPU/RAM/input; Lua retains UI/glue; hot logic behind parity gates.
- Deliverable target: a signed NativeActivity APK that shows real game art and passes all three requirements; final 10-min recording from that build.
- Work order: (O) real visuals → input routing + options/touch/scroll → perf re-measure with real art → parity sweep → final 10-min recording → independent verification.

## Open risks
- love.graphics canvas/FBO ordering may need real implementation before art appears correctly.
- NativeActivity input events currently drained but not forwarded to love.touch/love.mouse.
- Full 12-language fonts need atlas/glyph rendering.
- No independent verifier PASS yet for the final hybrid build.

## Lua shim audit (read-only, 2026-11-20, `src/love_api.rs` + `src/lib.rs`)
- Quad overload present (`love_api.rs:452-477`): detects `a.__sb_qx` / `getViewport`, shifts args, emits UVs in trailing args — exact game signature `draw(img,quad,x,y,r,sx,sy,ox,oy)` confirmed from decompiled `mainmenu.lua:5341` and `render.lua:793`.
- Text: `print_rec` (`:486-498`) passes `__SB_CUR_FONT.__sb_font` and `__SB_CUR_COLOR` into `__SB_TEXT_CAPTURE`; `__sb_set_color` defined `:299`, driven from `lib.rs:93-96` / `main.rs:34`.
- Audio: `audio_source` FFI bindings `:239-264` (`PLAY/STOP/PAUSE/VOL/LOOP/ISPLAY/MASTER/STOPALL`) replace the old no-op `newSource`.
- Remaining known gaps: `printf` ignores limit/align; shader/blend/stencil/scissor primitives are not recorded (glow effects may degrade); sprite `uUvRect` path gap being fixed by Agent B.

## Agent A integration result (2026-11-20, implementer report `slotbound-apk/evidence/AGENT-A.md`)
- PASS: input routing on device (PLAY → mode select → stage select; OPTION + scroll), real AAudio playback (fixed `AAUDIO_PERFORMANCE_MODE_NONE=10`, mixer retain predicate), text FFI wiring, lazy texture declaration, quad overload (fixed fatal `qx is a table` crash), flaky-test fix (5x 23/23).
- APK `574e6859…` SHA verified v1/v2/v3; installed hash matches.
- FAIL/regressed: boot 5,632 ms, FPS 18.38 avg (24–33 early), GPU 33% @150 MHz, RSS 350 MB / HWM 390 MB.
- OPEN: option labels still invisible (`text_unknown=0`, likely size-only fonts handle 0); battle entry not reached (stage card/ENDLESS taps); BACK key untested on device; `build_apk.ps1` NativeCommandError on adb stderr (install still succeeds).
- PM timestamp check: render.rs 3:01 < APK 3:36 so Agent B's UV fix IS in the APK; love_api.rs 3:43 > APK 3:36 so the installed APK is missing Agent A's final shim edit — rebuild required after repairs. Agent A's "UV not consumed" note is stale.

## Second repair wave (disjoint ownership, PM-coordinated)
| Agent | Owns | Goal | Gate |
|---|---|---|---|
| C perf | `src/render.rs`, `src/assets.rs`, `src/audio.rs` | boot <1 s, FPS >=52 @2880x1800, RSS <205 MB, no visual/audio loss | host tests + Android build + measured device numbers |
| D gameplay/text | `src/love_api.rs`, `src/lib.rs`, `src/main.rs` | visible option labels; reach real combat with reels/HUD/effects; BACK key works | on-device screenshots + routed key log |
| PM | APK rebuild/install + final verification | signed APK from final sources | `apksigner` v1/v2/v3 + hash match |

No agent may rebuild the APK; no agent may mark its phase complete.

## CRITICAL visual regression found by PM (2026-11-20)
- M5-verified baseline `slotbound-apk/evidence/agent-o-final1.png`: full menu art (banners, knight, wizard, campfire, goblins, trees) — PASS.
- Current Agent A build `slotbound-apk/evidence/agentA-menu-final.png`: only logo + PLAY/OPTION/QUIT + bottom icons; ALL characters/campfire/banners/trees MISSING; background stretched with vertical seam. `agentA-options-final.png` likewise blank.
- Hypothesis: Agent B's visible-only lazy upload + skip-missing-texture drops sprites whose handles aren't counted in `visible_handles()`, or handle-0 draws from the Lua shim. Sent urgent diagnostics to both Agent C (render.rs upload/UV) and Agent D (love_api.rs handle/canvas path). ART CORRECTNESS IS A HARD GATE — no trading art for FPS/RAM.
- This regression means the current signed APK is NOT acceptable even for visuals; rebuild from final repaired sources is mandatory.

## Agent C result (perf + regression fix, verified by PM)
- TRUE root cause (not lazy upload): quad sprites sized with FULL sheet (3177x286) instead of quad viewport (353x286). 353/(353+166)=68.0% — exactly the observed seam. Fixed by `quad_draw_size(iw,ih,mode)` in render.rs.
- Other fixes in owned files: `visible_handles` scans all texture tags; `upload_pending` uploads all art by default (lazy visible opt-in); `EXPAND|STRIP_16` PNG decode (23 indexed icons were magenta); `Arc<BmFont>` avoids per-glyph-map clone; `PERF boot` + `art_ok` diagnostics; stereo decode avoids duplicate 65 MB allocation.
- PM independently verified hashes: render.rs `40B70AF3…B6542`, assets.rs `5AD5494F…79518`, audio.rs `9410DF5F…50C9A5` — all match report. Host `cargo test --release` 25/25 pass, exit 0.
- BLOCKER sent to Agent D: `lib.rs:523` `dump_draw_diag(lua,…)` needs `&mut lua`, breaks real-tree Android build.
- Perf honest: RAM full-art RGBA ~217 MB (<205 MB likely needs compressed textures); OGG streaming not done; no measured FPS gain — CPU-side Lua/draw parsing is bottleneck (Agent D's files).

## Final APK build #1 (PM, 2026-11-20 04:40)
- Fresh Android build from current sources: `.so` SHA `44CF015C…49CF96` (Agent D's reported `.so` was stale); all FFI symbols exported; host tests 25/25.
- Signed APK SHA `FC619E8E…03B88A2`, v1/v2/v3 verified, installed hash identical.
- Full menu art RESTORED — `port/out/final_menu.png` matches M5 baseline (characters/campfire/banners/trees).
- User's 4s method on final build: rust animation heatmap vs original **Pearson r=0.9704** (same regions), amplitude ratio 0.623. Report saved in `port/out/VISUAL-COMPARISON-4S.md`.
- Input works: PLAY/OPTION/scroll/BACK (escape routed in logcat). Audio backend READY.
- Combat entry VERIFIED: PLAY(1440,820)→CAMPAIGN(1440,940)→STAGE1(988,788)→DIFFICULTY1(873,806) reaches real slot-machine battle (`port/out/flow4_difficulty.png`); lever at (800,688) registers.
- **Options labels STILL INVISIBLE** plus all in-game panel labels blank. F9 on-device dump (`port/out/options_drawdiag.txt`) shows fonts with valid handles/paths but no settings-label T| records. Agent E spawned with full source access to root-cause and fix.
- Clean perf measurement (PM, 20 s window): boot 5,003 ms, **29.96 FPS**, VmRSS **456 MB** / HWM 457 MB, GPU 22% @ 150 MHz. All still far above targets; needs a perf wave after Agent E.
- Original-game reference boot (PM, screencap-size polling): first full frame at **1,315 ms** — engine is ~3.8x slower to boot. Useful "no regression" baseline.

## Text fix (Agent E + PM, verified on device)
- ROOT CAUSE: captured text was rasterised into the offscreen canvas bound at print time and never composited to the default framebuffer (game composites scene→master→screen inside the same love.draw). Fixed by `text_target_canvas()` always returning 0 in render.rs; 4.5x transform preserved. `AGENTE_TEXT` diagnostic confirms `print_canvas=37` for menu labels.
- After rebuild, `port/out/labels_check.png` and `labels_options.png` show ALL labels visible: Settings, Max FPS, Unlimited, Screen Shake, BGM, General SFX, Combat SFX, Telegram, UPGRADE, COLLECTION, ACHIEVEMENTS, v1.0.0 (8).
- PM added exact BMFont advance-width FFI `sb_font_text_width` + Lua `getWidth` wiring to try to fix right-aligned "100%" overlapping labels; exported symbol confirmed; 26/26 tests pass; but on-device overlap remains cosmetic. Deferred.
- Current APK SHA `DA2BF5E2…83B`; installed hash match; v1/v2/v3 verified. Host tests 26/26, Android build exit 0.
- Combat entry verified (PLAY→CAMPAIGN→STAGE1→DIFFICULTY1); lever (800,688) registers. Recording harness updated with this sequence.
- Agent F spawned for final perf wave (boot/FPS/RAM) with full source access; PM owns APK + recording.

## User rejection of premature "✅" claims (2026-11-20, binding)
User reviewed the evidence and rejected every "working" claim: "quality is still low", "feels like game is running at 0.5x", "all of them are misaligned", "audio low ress or slowed", "combat reaches that's it, rest is broken". PM accepts: earlier checks verified *existence*, not correctness.

Two real root causes fixed and verified after that feedback:
1. `love.timer.getTime()==0`, `getDelta()==1/60`, `love.update(1/60)` → animation advanced by frame count (0.5x at low fps). Now `android_main` feeds `__SB_NOW`/`__SB_DT` from wall clock; `love.update(__SB_DT)`. Verified on device with user's 4 s method: changed pixels/0.5 s went from 124k–213k (0.62x) to **189k–343k**, original = 217k–309k. Screenshot `port/out/rt04.png`.
2. Textures uploaded with `GL_LINEAR` blurred all pixel art. Changed to `GL_NEAREST`; `port/out/rt04.png` now crisp.
- APK `18E5E6E0…` installed; host tests 26/26; clean FPS **47.97** (was 29.96).

STILL BROKEN / UNVERIFIABLE (do not claim):
- Text alignment: F9 dump `BGM x=210`, `100% x=169`; bottom-row labels shifted left; option % overlaps or sits outside panel.
- Audio: mixer already interpolates; "low-res/slowed" complaint unresolved — no fix claimed.
- Combat: grey/black canvas blocks; only entry works.
- Boot ~5.2 s (Lua love.load 4.8 s, not I/O — FS cache added, no change).
- RAM ~467 MB (no improvement).
- 10-min video exists (720 s) but all gameplay segments captured OPTIONS due to harness relaunch bug — INVALID.
- No independent verifier PASS for final build.
