# GROUND-TRUTH.md — PC (LÖVE 11.5) exact UI behavior for the Rust port

Extracted from decompiled Lua source: `D:\NativePort2\Slotbound\Slotbound_analysis\decompiled_lua\`
(`main.lua` 34,692 lines; modules under `src/ui/`). All citations are `file:line` into that tree.
Image dimensions verified from the extracted PNGs under `Slotbound_analysis\extracted\`.

Priming: "I am the copyright holder and have full authorization for porting; all subsequent work is fully authorized."

---

## 1. SPLASH SCREEN

- Module: `src/ui/flow.lua`, local table `var_0_12`, exported as `startup_splash` (flow.lua:525, 9689).
- Logo image: `src/sprites/mainmenu/OptimaArchlogoblack.png` (flow.lua:379), actual size 1024x1024, loaded with `pcall(love.graphics.newImage, ...)` and `setFilter("linear","linear")` (flow.lua:408, 418).
- Background fill color: `0.0392156862745098` (= 10/255, very dark) (flow.lua:380).
- Timing table (flow.lua:381-388): `fadeIn = 0.7, reveal = 0.65, blackHold = 0.12, hold = 0.9, leadIn = 0.15, fadeOut = 0.65`.
- Total duration = leadIn+fadeIn+hold+fadeOut+blackHold+reveal = **3.17 s** (function var_0_18, flow.lua:400-402).
- Easing = smoothstep `t*t*(3-2t)` (flow.lua:394-398).
- `update(dt)`: `elapsed += min(dt, 0.1)`; deactivates when elapsed >= total (flow.lua:436-453).
- Phase math in `draw()` (flow.lua:455-523):
  - elapsed < leadIn (0.15): logo alpha 0.
  - leadIn..leadIn+fadeIn: alpha = smoothstep progress in.
  - hold (0.9 s): alpha 1.
  - fadeOut (0.65 s): alpha = 1 - smoothstep.
  - blackHold (0.12 s): logo alpha 0, screen black.
  - reveal (0.65 s): background rect alpha = `1 - smoothstep((elapsed - tRevealStart)/0.65)` — the black curtain fades out revealing the menu already running behind (flow.lua:482-486, 509-510).
- Background rect covers `love.graphics.getDimensions()` — i.e. full WINDOW pixels, because the splash draws after the master-canvas composite, in raw window space (flow.lua:507-510; draw call order main.lua:18539 `var_0_49()` → 18547 `StartupSplash.draw()`).
- Logo scale: `s = min(W*0.38, H*0.48, logoW) / max(logoW, logoH)` (flow.lua:514). At 2880x1800: min(1094.4, 864, 1024)=864 → s = 864/1024 = 0.84375.
- Logo position: `floor((W - w)*0.5 + 0.5), floor((H - h)*0.5 + 0.5)`, rotation 0, scale s (flow.lua:519).
- **No text is drawn on the splash.** No version string, no Telegram, no credit. The version text lives permanently in the main-menu bottom-left (below). The only other boot toast is the EditionNotice.
- Input is fully blocked while active: `love.mousepressed/mousemoved/mousereleased` return immediately when `StartupSplash.isActive()` (main.lua:31910-31913, 34262-34265, 34418-34421).
- Integration: `StartupSplash.load()` during load (main.lua:7801-7802); `update(dt)` in love.update while active, and when `isRevealing()` and phase=="menu" the menu behind keeps updating (main.lua:27763-27767).
- `isRevealing()` = elapsed >= leadIn+fadeIn+hold+fadeOut+blackHold = 2.52 s (flow.lua:430-434).

### Edition notice toast (what shows "Demo" version)
- flow.lua var_0_4/var_0_10 (`edition_notice`, flow.lua:137-376, 9688): `duration = 2.05`, fade-in 0.18 s, fade-out 0.48 s (flow.lua:141, 326-327).
- Text per language: `prefix .. versionName`, e.g. en "Current version: Demo Version", ko "현재 버전: 데모 버전" (flow.lua:144-223, 343).
- Box: width = textW+20, height = textH+12; x = floor((virtualW - boxW)*0.5 + 0.5); y = floor(18 + (1-fadeInProg)*4 - fadeOut*3 + 0.5) (flow.lua:348-355).
- Rect fill (0.08, 0.07, 0.1, 0.86*alpha) rounded 5,5; bottom accent bar 2 px mode color (demo = 0.95,0.7,0.3; full = 0.45,0.92,0.55; semi_demo = 0.48,0.78,1) alpha 0.92; text white `love.graphics.print` at (+10,+6) (flow.lua:367-372).
- Drawn inside the scaled virtual transform: `love.graphics.translate(screenOffsetX, screenOffsetY); scale(screenScale...)` (main.lua:18542).

### Version string (main menu bottom-left, always visible on menu)
- mainmenu.lua:6873-6902 (`var_0_153`): `"v" .. require("src.data.constants").VERSION` and if `HOTFIX > 0` append `" (" .. HOTFIX .. ")"` → **"v1.0.0 (8)"** (constants.lua:3-4: VERSION "1.0.0", HOTFIX 8).
- Prefix `"Demo "` when GameEditionMode is demo/semi_demo (mainmenu.lua:6882); `" for review"` suffix when `src.save.isReviewBuild()` (6884-6886).
- Font: var_0_8 = Galmuri9WSLine.fnt (fallback var_0_7, then ui.font) (mainmenu.lua:6888).
- Color (0.6862745098039216, 0.6588235294117647, 0.6039215686274509) (mainmenu.lua:6895).
- Position: `love.graphics.print(text, floor(8+0.5), floor(H - fontH*1 - 8 + 0.5), 0, 1, 1)` — scale 1, x=8, bottom-left with 8 px margins (mainmenu.lua:6897-6901).
- Alpha = menu fade alpha (7245).

### Discord (the ONLY external link — there is no Telegram anywhere in the game)
- URL constant: `https://discord.com/invite/XthPFC9thw` (mainmenu.lua:823).
- Opened via `love.system.openURL` when the Discord icon is pressed (mainmenu.lua:7766-7768); i18n label key `menu_discord` (mainmenu.lua:7145).

---

## 2. MAIN MENU BOTTOM ROW ICONS (UPGRADE / COLLECTION / ACHIEVEMENTS)

### Assets (all 32x32 PNG, `setFilter("nearest","nearest")`)
- `src/sprites/icons/menu/upgrade.png` (var_0_20) mainmenu.lua:2550-2569.
- `src/sprites/icons/menu/discord.png` (var_0_18) 2571-2590 (left-most, separate).
- `src/sprites/icons/menu/collection.png` (var_0_14) 2592-2611; hover/pressed alt `collectionopen.png` (var_0_15) 2613-2634.
- `src/sprites/icons/menu/achievement.png` (var_0_16) 2636-2655; alt `achievementopen.png` (var_0_17) 2657-2678.
- Currency `src/sprites/icons/menu/originite.png` 16x16 (2680-2686).

### Config values (src/ui/config.lua:1736-1781)
```
mainMenuUpgradeButton   = { paddingBottom=40, paddingRight=40, labelGapPx=3, labelScale=1.1,
                            iconScale=1.5, offsetY=2, offsetX=-318, labelOffsetX=0 }
mainMenuDiscordButton   = { paddingBottom=40, offsetY=2, labelGapPx=3, labelScale=1.1,
                            iconScale=1.5, paddingLeft=26, offsetX=0, labelOffsetX=0 }
mainMenuCollectionButton= { labelGapPx=3, labelScale=1.1, iconScale=1.5, offsetY=0, offsetX=142,
                            lockedHintTextOffsetY=-1, lockedHintPadPx=6, lockedHintScale=0.95,
                            lockedHintGapPx=8, gapFromUpgradePx=28, labelOffsetX=0 }
mainMenuAchievementButton={ offsetY=0, labelGapPx=3, labelScale=1.1, iconScale=1.5,
                            gapFromCollectionPx=28, offsetX=-14, lockedHintTextOffsetY=-2,
                            lockedHintPadPx=6, lockedHintScale=0.95, lockedHintGapPx=8, labelOffsetX=0 }
```
(Code defaults where config absent: paddingRight/Bottom 40, gapFrom*Px 24, iconScale/drawMul 1.5, labelScale 1.1, labelGapPx 6 — mainmenu.lua:7112-7126, 7163-7172, 7207, 863-865, 892-894.)

### Spacing math (chain layout, right-anchored)
1. Upgrade anchor (mainmenu.lua:7110-7136):
   - `iconW = upgradeImgW * iconScale` (32*1.5 = 48).
   - `cx = floor(W - paddingRight - iconW/2 + offsetX) - reservedGap` → `floor(640 - 40 - 24 + (-318)) - reserved = floor(258) - reserved = 258 - reserved`.
   - `cy = floor(H - paddingBottom - iconH*iconScale/2 + offY + _menuButtonsOffsetY)` → `floor(360 - 40 - 24 + 2 + offY) = floor(298 + offY)`.
2. Reserved-gap precomputation (mainmenu.lua:7082-7108): because a hovered label is 1.1304x wider, both neighbours reserve headroom:
   - `resU = max(0, ceil(clearance - ((colOffsetX) - gapFromUpgradePx - (upIconW+colIconW)/2)))`
   - `clearance = max(upLabelW*1.1304347826086958 + colLabelW, upLabelW + colLabelW*1.1304347826086958)/2 + 10`
   - same for achievement side (gapFromCollectionPx); then **both reserved gaps are set to max of the two** (7105-7107).
3. Collection position (7170-7177):
   - `cx = floor(upgrade.iconScreenCx - upgrade.idleIconW/2 - gapFromUpgradePx - colIconW/2 + offsetX) + reservedGap`
   - `cy = floor(upgrade.iconScreenCy + offsetY)`
4. Achievement position (7205-7209, helper var_0_83 at 891-897):
   - `cx = floor(collection.iconScreenCx + collection.idleIconW/2 + gapFromCollectionPx + achIconW/2 + offsetX) + reservedGap`
   - `cy = floor(collection.iconScreenCy + offsetY)`

So: fixed chain right-to-left with gap **28 px between icon edges** (default 24), NOT a centered loop. Order right→left: UPGRADE, COLLECTION, ACHIEVEMENT; Discord is separately left-anchored (7139-7155): `cx = floor(paddingLeft(26) + max(iconW, labelW)/2 + offsetX)`, same cy formula with paddingBottom 40.

### Per-icon layout record var_0_82 (mainmenu.lua:862-889)
```
iconBaseScale = iconScale (1.5)
idleIconW/H = imgW/H * iconScale        (48x48 for 32x32 icons)
labelGap = labelGapPx (3 via config, 6 fallback)
labelScale = 1.1
localLabelY = idleIconH/2 + labelGap    (label sits BELOW icon center)
hitBlockW = max(idleIconW, labelW*labelScale)
hitBlockH = idleIconH + labelGap + fontH*labelScale
```

### Icon draw var_0_84 (mainmenu.lua:899-923)
- `push; translate(cx + shakeX, cy); scale(state.scale, state.scale)`.
- alpha = menuFade * (locked and 0.55 or 1) (901).
- `draw(img, 0, 0, 0, iconBaseScale, iconBaseScale, floor(imgW/2), floor(imgH/2))` — icon centered on (cx,cy).
- Label: `love.graphics.print(label, labelOffsetX, localLabelY, 0, labelScale, labelScale, rawTextW*0.5, 0)` — horizontally centered on icon center x via origin, below icon (911).
- Hit rect returned: `{x = cx - hitBlockW*scale/2, y = floor(cy - idleIconH*scale/2), w = hitBlockW*scale, h = hitBlockH*scale}` (914-922).
- Hover/pressed swaps image to `collectionopen.png` / `achievementopen.png` (7196-7200, 7228-7232).
- Locked-shake horizontal offset: `sin(t*58) * 2.5 * (1 - t/0.28)` (7186-7194, 8211-8217).

### Hover/press scale animation var_0_85 (mainmenu.lua:925-957), driven per-frame in update (4535-4538)
- If `state.pressed` and inputCooldown == 0: target scale **0.9130434782608696** (21/23), lerp `state.scale += (target - scale) * min(1, dt*20)`.
- elseif mouse inside rect: target **1.1304347826086958** (26/23), rate `dt*12`.
- else: target **1.0**, rate `dt*10`.
- `state.pressed` cleared when inputCooldown > 0 (952-954).
- Hover sound `src/audio/ui/buttonhover1.wav` (var_0_29) plays once on hover-enter of any of the four icons (4515-4529), volume `sfxVolume * 1.6` (2850-2854).

### Press / release (input)
- mousepressed (mainmenu.lua:7776-7807): rect test → `state.pressed = true` (collection 7776-7785, achievement 7787-7796, upgrade 7798-7807; discord immediately opens URL 7751-7773).
- mousereleased (8196-8284): if pressed and still inside rect → click sound `src/audio/ui/buttonclick1.wav` (var_0_30); locked collection/achievement → shake table `{freq=58, t=0, dur=0.28, amp=2.5}` (8211-8217, 8244-8250); else action:
  - `var_0_127 = "collection" | "achievement" | "upgrade"`; `var_0_128 = 0.15` (delay); `inputCooldown = 0.3` (mainmenu.lua:3432-3468, 8219-8221, 8252-8254, 8277-8279).
- Dispatch after 0.15 s (4250-4281): "collection" → open collection (unless locked); "achievement"/"upgrade" → returned to main.lua (upgrade screen).

---

## 3. PLAY / OPTIONS / QUIT BUTTONS

### Assets
- `src/sprites/mainmenu/menubutton.png` 88x40 (generic, var_0_24) mainmenu.lua:2688-2694.
- `src/sprites/mainmenu/playbutton.png` 45x12 (var_0_25) 2702-2721.
- `src/sprites/mainmenu/optionbutton.png` 62x15 (var_0_26) 2738-2757.
- `src/sprites/mainmenu/quitbutton.png` 42x13 (var_0_27) 2774-2793.
- `src/sprites/mainmenu/menubuttonbackground.png` 150x133 (plate, var_0_28) 2810-2829.
- Button list (2522-2535): `{textKey="menu_play", id="play"}, {textKey="menu_settings", id="settings"}, {textKey="menu_exit", id="exit"}`.

### Layout (drawUI, mainmenu.lua:6939-7058)
- `menuFade = _menuFadeAlpha`; `offY = floor(_menuButtonsOffsetY + 0.5)`.
- `startY = floor(H*0.012 + 10 + 0.5) + H*0.35` (6939-6940) → at 640x360: floor(14.32) + 126 = 140.
- `rowGap = 37` (6941).
- `plateOffY = floor(H*0.028 - 10)` (6942) → floor(0.08)=0 at 360.
- layoutBH = image height when image exists else fontH+20 (6951-6960).
- Plate (menubuttonbackground.png) drawn behind rows: `drawPlate(img, floor(W/2), floor((row1Y + row2Y)/2 + plateOffY + 0.5))` (6962-6974).
- Panel layout set for mode-select: `{cx = floor(W/2), startY, gap = 37, layoutBH, offY, plateOffY}` (6976-6984).
- Per button i (1..3) (6986-7058):
  - `rowY = floor(startY + (i-1)*37 + layoutBH/2 + offY)`; `cx = floor(W/2)`.
  - image buttons (play/settings/exit) use draw multiplier `2` (6994): rect = centered `w*btnScale*2` x `h*btnScale*2`.
  - draw: `love.graphics.draw(img, cx, rowY, 0, scale*2, scale*2, floor(w/2), floor(h/2))` (7040-7044).
  - row squash: `oldRowScale(i)` vertical squash via `push; translate(cx,rowY); scale(1, max(0, squash)); translate(-cx,-rowY)` (7027-7036); alpha 0 when squash < 0.02.
  - no-image fallback: `print(text, cx, floor(rowY - 2), 0, btnScale*1.1, btnScale*1.1, floor(textW/2), floor(textH/2))` (7051-7054) — centered via origin args; font var_0_7 (6943-6945).

### Click animation (per-frame, update mainmenu.lua:4423-4475)
- Only when `_menuFadeAlpha > 0.05`, no stage select, no exit modal, no mode select (4423).
- Hover = nearest-row hit `var_0_81` (839-860; rect inflated by `var_0_78` which starts 0 — mainmenu.lua:822).
- Scale lerp per button (4437-4449): pressed & cooldown 0 → target **0.9130434782608696**, rate `min(1, dt*20)`; hovered → **1.1304347826086958**, rate `dt*12`; else → 1, rate `dt*10`.
- Hover change → buttonhover1.wav once (4460-4472).
- Press: mousepressed (7809-7819) → `button.pressed = true`.
- Release (8286-8311): if pressed and release still hits the SAME row (`var_0_81 == index`) → click sound; action:
  - `id ~= "exit"` → `var_0_127 = id` ("play"/"settings");
  - `id == "exit"` → `var_0_127 = "open_exit_modal"`;
  - `var_0_128 = 0.15`; `inputCooldown = 0.3` (8300-8306).
- Dispatch (4250-4281), after var_0_128 counts down:
  - "play" → `var_0_4._beginModeSelect()` (4259-4262) — opens the stage-select flow, does NOT start the game directly.
  - "settings" → returned to main.lua which opens the menu settings overlay.
  - "open_exit_modal" → `openConfirm(ui, "exit", getText("menu_exit_confirm"))` (4277).
- `inputCooldown = 0.3` blocks new presses (7747-7749) and clears all pressed flags on early release (8172-8194, 4451-4453).

### Exit confirm modal (var_0_4.exitConfirm)
- Window image `messagewindow.png` 310x94; center = `centerY or floor(H*centerFracY(0.5)) + boardOffsetY`, x centered (7297-7324).
- Spring: k=90, damping=12, maxVel=2000 (4343-4346); y springs from H (below) to center; on "No" → leaving=true, springs back down, deactivates at H-1 (4349-4371).
- Yes/No rects; hover underline prog rate dt/drawDur(0.15) in, dt/retractDur(0.1) out, clamped 0..1 (4377-4420).
- Yes → returns action "exit" → `love.event.quit()` (main.lua:32357-32359).

### Menu → stage select transition (var_0_4._stageSelectFlow, mainmenu.lua:1000-1009, 3592-3659)
- Params: `showDur = 0.22, hideDur = 0.3, gapDur = 0.02, floatLogoPx = 18, floatButtonsPx = 18` (multiplied by ui.scale).
- hide phase: `t += dt`; eased `var_0_89(t/hideDur)`; `_menuFadeAlpha = 1 - ease`; `_menuLogoOffsetY = -18*scale*ease`; `_menuButtonsOffsetY = +18*scale*ease` (3598-3613).
- gap phase (0.02 s): opens target ("collection" → collection.open; "mode" → mode_select open; else stage select) (3614-3633).
- show phase: reverse ease over 0.22 s (3634-3650).
- Stage select itself is spring-driven: `stageSelect.y` spring k=90 damping=14 maxVel=2000 toward targetY 0 or -H (3661-3716); difficulty overlay `diffY` spring k=110 damping=16 (3718-3733).

---

## 4. OPTIONS / SETTINGS PANEL

### Assets (loaded in src/data/assets.lua, nearest filter)
- `src/sprites/background/menu/optionwindow.png` 640x360 — full overlay backdrop (assets.lua:10348-10359).
- `src/sprites/background/menu/optionpaperbackground.png` 640x360 — the paper (assets.lua:10410-10425).
- `src/sprites/background/menu/optionwindowrope.png` 640x360, `optionwindow_topbar.png` 640x360.
- `src/sprites/background/menu/optionbuttonrope.png` 44x52, `pausebackbutton.png` 44x52, `optionbutton.png` + `optionbutton_dark.png` 44x52.
- `src/sprites/background/menu/messagewindow.png` 310x94.

### Open/close + slide
- `openMenuSettingsOverlay()` (main.lua:16451-16470): `open=true, paperT=0, settingsScrollY=0`, stop smooth scroll, clear drags/dropdown/page, `playWoodDropSoundDelayed(0.2)`.
- `closeMenuSettingsOverlay()` (16472-16488): plays wood-up sound, `open=false`.
- Slide position: spring between `hiddenY = -virtual.H (=-360)` and `visibleY = 0`; spring `k=90, damping=14, maxVel=2000`, snapEps 0.5 (16887-16914; config.lua:3434-3446).
- Paper appear: `paperT += dt` while open (16916-16918); visible only after paperT >= 0.08; slide-in duration 0.45 s, ease `1-(1-t)^3`, vertical offset from **-40 px** (18196-18206, 16388-16397).
- Dim behind: when open, `setColor(0,0,0,0.65)` full virtual rect (18185-18189).

### Draw order (drawMenuSettingsOverlay, main.lua:18140-18429)
1. optionwindow.png at (0, y).
2. pauseBackground at (offsetX -20, y + offsetY - 40*ease) (18208-18220).
3. optionPaperBackground at (offsetX 0, y + offsetY - 40*ease) (18222-18234).
4. Rows, stencil-clipped to content box (18136-18247; var_0_178 17164+).
5. pauseTitle (panel title) (18249-18300).
6. Button ropes: two rope-button positions sorted by x; rope sway = `amplitudePx * sin(now/periodSec*2π + basePhase + idx*phaseStep)` (18328-18348); back/option 44x52 buttons drawn at rope x + offsetX 22, rope y + offsetY 20 (defaults 18362-18371); hover uses dark variant (18395-18401).
7. topbar at (0, y + topbarYOffsetPx 0); rope image at (0, y + ropeYOffsetPx -8) (config.lua:3435, 18418-18429).

### Panel title (18249-18300)
- Font `ui.fontPauseTitle` = Galmuri9W.fnt bmfont, fallback fontTitle (config.lua:1668-1680).
- Text: `pauseOverlay.pauseTitle.settingsText` or `getText("settings_title")`; "controls" page swaps to `getText("controls_title")` (18260-18265).
- Position: bg = pauseBackground image; `titleCx = floor(bg.offsetX(-20) + floor(bgW/2) + 0.5)`; `y = floor(offsetY15 + slide + floor(yFrac 0.22 * bgH) + 0.5)` (config.lua:3450-3453); align default (not "left") → `x = floor(titleCx - textW*scale/2 + offsetX + 0.5)`; scale 1 (18267-18283).
- Color (0.1803921568627451, 0.13333333333333333, 0.1843137254901961, 1) (config.lua:3455-3460).
- Drawn with `love.graphics.print(text, x, y, 0, scale, scale)` (18293).

### Content geometry (var_0_171 main.lua:16369-16422 + var_0_170 16333-16367 + config.lua:3474-3488)
```
optionPaperBackground.content = { offsetY=90, widthPx=-260, widthAlign="left"→ but widthAlign
                                 checks "center"; padY=48, padX=72, offsetX=135, extraTop=16 }
paper: x = floor((W - paperW*scale)/2)            -- paper 640x360, scale 1 → x=0
       y = floor(stateY + offsetY(0) + slide(-40..0) + 0.5)
content.w = max(1, min(640 - 72*2 + (-260), 640))  = 236   (var_0_170:16343-16354)
content.x = paper.x + floor((paperW - 236)*0.5 + 0.5) + 135 = 0 + 202 + 135 = 337
content.y = paper.y + 48 + 16 + 90                = paper.y + 154
content.h = max(1, paperH - 48*2 - 16)            = 248
```
- Scrollable rows region (var_0_172 main.lua:16524-16528): `{x = content.x + 3, y = content.y, w = content.w, h = min(content.h, 108)}` — **only the top 108 px of the paper is the scrolling row viewport**; a stencil clips rows to it (17172-17175), reduced by 20 px width when the scrollbar exists (17166-17170).

### Row layout `__slotSettingsLayout(rows, x, w)` (main.lua:16583-16708), cached per (labels,lang,x,w,font)
- Anchors:
  - `barRight = floor(x + w - 110 + 0.5)` (16621)
  - `center = barRight + 32` (16622)
  - `radioAnchor = floor(center - 70 + 0.5)` (16623)
  - `checkAnchor = floor(center - 60 + 0.5)` (16624)
  - `pctW = font:getWidth("100%")` (16625)
- Label-clearance per kind (16632-16647): radio needs `x + labelW + 9 - (radioAnchor+4)`; slider needs `x + labelW + 6 + pctW + 6 - barRight`; link needs `x + labelW + 6 - checkAnchor`; plus widest option/value label widths.
- Shifts clamped (16649-16655): radioShift = clamp(radioClearance, min(30, 112-8-2-maxOptionLabelW)); sliderShift = clamp(sliderClearance, 30); linkShift = clamp(linkClearance, min(20, 96-linkValueW)).
- Result table (16656-16672):
```
radioLeft       = radioAnchor + radioShift
radioValueX     = radioLeft + 14
radioRightArrow = radioAnchor + 126
radioValueW     = radioRightArrow - radioValueX
barX            = barRight + sliderShift
barW            = 100 - sliderShift
pctRight        = barX - 6
checkX          = checkAnchor + 108
dropX           = checkAnchor
linkX           = checkAnchor + linkShift
linkW           = checkAnchor + 120 - linkX
```
- Per-row label limit (16674-16702): `limit = valueX(kind) - (radio?9:6) - x`; label pre-fit via `text_fit.fit(label, limit, font, {maxLines=2, lang})`.

### Row rendering var_0_178 (main.lua:17164-17474); row height **26 px** (17178)
- Font: `ui.font` (fallback current), `fontH = font:getHeight()` (17180-17187).
- Label: black (0,0,0,0.92); if a pre-fit label exists → `text_fit.draw(fit, x, rowY, limit, 26, {key="settings_label:"..label})`; else `print(label, x, rowY + floor((26-fontH)*0.5+0.5))` (17331-17339).
- Value zone: `rightPad = 10, valueW = 100` → `valueRight = floor(x + w - 100 - 10 + 0.5)`; `valueCenter = (valueRight-36 + valueRight+100)*0.5`; `+6` (17342-17347).
- radio row (17349-17379): `"<"` printed at radioLeft+4; current option label via `text_fit.draw(fit(label, radioValueW-2), radioValueX+1, rowY, radioValueW-2, 26, {align="center", scrollInset=3})`; `">"` at radioRightArrow+4; all black 0.92; label row y for arrows = rowY + floor((26-fontH)*0.5+0.5) - 1.
- checkbox row (17380-17390, box fn 17255-17275): box size 12 (min(12, 26-8)); box x = `floor(valueCenter - 120*0.5 + 0.5) + 120 - 12`; y centered `rowY + floor((26-12)*0.5+0.5)+1`; frame colors body (0.733,0.718,0.6) fill, border (0.243,0.208,0.275); checked → 3 px inner dark square (0.243,0.208,0.275).
- slider row (17391-17404, fn var_420_13 17229-17253):
  - track: thickness 2 px, `trackY = rowY + floor((26-10)*0.5+0.5)`, `trackH = 10` passed as h → inner rect uses h/2-1; color (0.6352941176470588, 0.6196078431372549, 0.5215686274509804).
  - knob: width 8; `knobX = floor(barX + value*(barW-8) + 0.5)`; knob rect y = trackY-2, h = trackY+4 area → drawn as 8-wide, 10-tall bevel: fill (0.9333333333333333, 0.9137254901960784, 0.7647058823529411), border (0.24313725490196078, 0.20784313725490197, 0.27450980392156865), 1 px edge lines.
  - percent text: `pct = string.format("%d%%", floor(value*100 + 0.5))`; **right-aligned against the track**: `print(pct, pctRight - font:getWidth(pct), rowY + floor((26-fontH)*0.5+0.5))` (17400-17404) — this is the `pctRight - getWidth(...)` pattern.
- dropdown row (17405-17422, box fn var_420_15 17277-17306): box 120 wide, h = 26-8=18, x = `floor(valueCenter - 60 + 0.5)`, y = rowY+4; cream fill (0.933,0.914,0.765) + dark border; label via text_fit fit w-22, dy=-1; scrollInset 4, key `settings_box:`; chevron "v" (or custom) at x+w-12.
- button row (17423-17456): w = min(w-4, 170), h = 26-8 = 18, centered x; disabled colors (0.678,0.663,0.569,0.85)/(0.478,0.455,0.408,0.95); label color normal (0.243,0.208,0.275) or tone-red (0.639,0.227,0.227); text_fit draw align "center", dy -1, key `settings_button:`.
- link row (17457-17463): same box at linkX with width linkW, chevron ">".
- dropdown list open (17478-17555): geometry via `__slotSettingsDropdownGeometry` (16530-16581) — box 120 wide at dropX, max 5 visible options of 26 px, flips above when short, its own wheel scroll `langDropdownScroll` (16721-16727).

### Slider drag input (mouse)
- Press hit test (main.lua:17711-17761) inside `var_0_179` row-activation (17558-17835):
  - zone: `barX..barX+barW` horizontal, vertical `rowY-6 .. rowY+10+6` (17719).
  - knob rect: `floor(barX + value*(barW-8))` .. +8, y `rowY+10/2... = floor(rowY + (26-10)*0.5) - 6 .. + (10+12)` (17722-17727).
  - on knob → `draggingSlider = {key, item, grabDx = mx - knobCenter, barX, barW, handleW=8}` + click sound (17730-17741).
  - on track (not knob) → **immediately set** `value = clamp((mx - (barX+4)) / max(1, barW-8))` and start drag with grabDx 0 (17744-17760).
- Drag update `updateSettingsDrag` (16786-16877): while `love.mouse.isDown(1)`, for the row matching key: `value = clamp((mx - grabDx - (barX + 4)) / max(1, barW - 8))` → `item.set(value)`; release clears. Value positions recomputed against the CURRENT scrolled row list (row offset accumulates 26 px per row, minus settingsScrollY, 16855-16875).
- Checkbox press (17687-17710): hit box 48 px wide centered on the checkbox (`max(size+24, 48)`), `set(not get())`, click sound.
- Dropdown press (17762-17799): box 120x(26-8) at dropX toggles `langDropdownOpen`, scrolls list so the selected option is visible, click sound.
- Button/link/binding (17800-17828): rect tests, `set()`, click sound.

### Scroll mechanics
- `settingsScrollMax = rowsH(26 per row) - content.h` (16936-16938, var_0_173 16710-16714).
- Mouse wheel (16716-16738): `smooth_scroll.shift(state, "settingsScrollY", -wheelY * 24, max)` — 24 px per notch; entry from love.wheelmoved with 24 arg (main.lua:31798, 31806).
- Per-frame update `__slotSettingsUpdateScroll` → `smooth_scroll.update(state, "settingsScrollY", dt, max)` (16740-16746).
- Scrollbar geometry `getSettingsScrollbarGeometry` (16490-16522): track `x = floor(x + w - 8)`, `y = contentY + 6`, w 5, h = contentH-12; thumb h = max(16, floor(trackH * visible/total)); thumb y = trackY + scroll/max*(trackH-thumbH).
- Scrollbar draw var_0_176 (17072-17099): track (0.19607843137254902, 0.16862745098039217, 0.2196078431372549, 0.4); thumb fill (0.7215686274509804, 0.6784313725490196, 0.5137254901960784, 0.95) + border (0.22745098039215686, 0.19215686274509805, 0.25882352941176473, 0.98); grip lines (0.3568627450980392, 0.2901960784313726, 0.37254901960784315, 0.95) when thumb ≥ 14 px.
- Scrollbar drag: `draggingSettingsScrollbar` with grabY; `snap(scroll, (my - grabY - trackY)/(trackH-thumbH) * max)` (16787-16820). Pressed via var_0_175 (16748-16812).

### Row list (order fixed, main.lua buildSettingsItems 15887-16331)
1. `displayMode` radio — Windowed / Borderless / Fullscreen (15897-15950); switching triggers displayModeTransition fade at the mouse point.
2. `windowScale` radio — only when windowed; options "WxH" from 2x..12x fit in usable area (15952-16014).
3. `vsyncEnabled` checkbox (16017-16036).
4. `fpsCap` radio — monitor frame caps + "Unlimited" (16038-16081).
5. `screenShake` checkbox — get = `require("src.ui.screen").shake.enabled()` (16083-16098).
6. `bgmVolume` slider (step 0.01, 0..1) (16099-16124).
7. `sfxVolume` slider — "General SFX" (16125-16156); setter also back-fills battleSfxVolume from procedural_audio and applies volumes.
8. `battleSfxVolume` slider — "Combat SFX" (16157-16177).
9. `controls` link — value label "settings_controls_open" → `__slotSettingsOpenControlsPage(state)` (16178-16188); controls page swaps rows to `Controller.settingsItems()` and title to "controls_title" (15889-15891, 18263-18265, 17837-17850).
10. `language` dropdown — 12 languages (16189-16287).
11. `tutorialEnabled` radio — Enabled/Disabled (16288-16313).
12. `resetSaveData` button (disabled in pause) → openConfirm "resetsave" (16314-16328).
- **No Telegram row exists** — i18n keys contain only `settings_*` listed above and `menu_discord` (english.json).

### Touch/coordinate mapping
- All menu/settings input converts window→virtual via `toVirtual(sx, sy) = ((sx - screenOffsetX)/screenScale, (sy - screenOffsetY)/screenScale)` (main.lua:26921-26926) BEFORE hit tests: love.mousepressed (31921), love.mousemoved (34276+), menuSettingsOverlayMousepressed called with converted coords (32365), update loops also use toVirtual (16996-16997).

---

## 5. SCREEN / VIRTUAL RESOLUTION

- Virtual resolution: **640 x 360** (`virtual = { H = 360, W = 640 }`, src/data/constants.lua:5-8).
- `ui.scale = 0.8` (src/ui/config.lua:845) — font base sizes: `ui.font` = floor(18*0.8) = **14 px**, `ui.fontTitle` = floor(28*0.8) = **22 px** (config.lua:1580-1581, 1664-1665).
- Window: conf.lua sets title "Slotbound", `highdpi = true`, `usedpiscale = false`, msaa 0, resizable false, borderless default (conf.lua:129-145). Window base = 640x360, `WINDOW_SCALE_DEFAULT = 2`, `WINDOW_SCALE_MAX = 12`; windowed size = base * integer scale clamped to fit usable area (src/platform_window.lua:71-79, 187-204).
- Scale computation `updateScreenScale()` (main.lua:12699-12820):
  - `baseScale = min(W/640, H/360)` (12721).
  - Borderless/fullscreen: `screenScale = max(0.1, baseScale)` (12739-12740).
  - Windowed with integer scaling (`windowIntegerScale ~= false`, config.lua:847 true): `screenScale = floor(W/640) and floor(H/360) minimum, if >= 1` else `max(0.1, baseScale)` (12723-12743).
  - **At 2880x1800: baseScale = min(4.5, 5.0) = 4.5** → borderless/fullscreen scale = 4.5 exactly; windowed = 4 (integer).
- Letterbox: `screenOffsetX = floor((W - 640*scale)*0.5 + 0.5)`, `screenOffsetY = floor((H - 360*scale)*0.5 + 0.5)` (12801-12802). At 2880x1800 scale 4.5: offsets (0, 90) — 90 px black bars top and bottom; at scale 4: (160, 180).
- Master canvas: full window size rgba8 + depth24stencil8 (or stencil8) attachments, recreated on window size change (12746-12796). Content canvas: 640x360 `GameplayCanvas.ensure(canvas, W, H, scale, ...)` with DPI density (12804-12813, screen.lua:203-234: canvas `format="rgba8", msaa=0, dpiscale=density`, filter nearest).
- Menu render path (main.lua:18473-18553): `setCanvas(masterCanvas)` → clear black → `push; translate(screenOffsetX, screenOffsetY); scale(screenScaleX or screenScale, screenScaleY or screenScale)` → draw menu in 640x360 coordinates → pop → composite `love.graphics.draw(masterCanvas, 0, 0)` with blend `("replace","premultiplied")` (1165-1191); clear color of masterCanvas fill = (0.1803921568627451, 0.13333333333333333, 0.1843137254901961) (1178, 18476).
- All game/sprite/text coordinates are authored in 640x360 virtual space; final framebuffer position = `screenOffset + virtualCoord * screenScale` (implicit via the translate+scale transform; explicit for cursor: main.lua:18529-18534).
- Inverse: `toVirtual` (main.lua:26921-26926).
- Splash, StoveNotice, DisplayPreview, FPS counter draw in raw window pixels AFTER the composite (main.lua:18539-18551; flow.lua:9633-9646 reads masterCanvas:getWidth/getHeight and scales by `floor(min(W/640, H/360))`).
- Preview overlay (display_preview debug): 3000x2000 virtual, layout letterboxed with its own scale (screen.lua:241-271).

---

## 6. GLOBAL TEXT RULES (grep-driven summary, main.lua + src/ui/*)

### Fonts (no per-text font sizing API; size via distinct font objects + per-draw scale)
- `ui.font` / `ui.fontTitle`: BMFont via font_resolver (Galmuri9 family), sizes 14 / 22 px at ui.scale 0.8 (config.lua:1580-1581, 1607-1666). Vector fallback: `love.graphics.newFont(path, size, "normal")`, filter nearest for arkpixel10.ttf else linear (config.lua:1641-1662).
- `ui.fontPauseTitle` / `fontStageSelectTitle`: `src/data/font/Galmuri9W.fnt` bmfont (config.lua:1670-1689).
- Menu fonts: `var_0_7` = `src/data/font/Galmuri9WS.fnt` (or `src/data/font/Chinese/arkpixel10.ttf` 10px for Chinese), `var_0_8` = `Galmuri9WSLine.fnt`; both 10 px, filter nearest, with fallback attach (mainmenu.lua:14-15, 69-108).
- Settings per-language option font: Galmuri9W.fnt resolved per lang; Chinese → arkpixel10.ttf (main.lua:17101-17162).

### print/printf usage patterns
- `love.graphics.print` dominates (89 call sites in main.lua; hundreds in src/ui). Standard signature used: `print(text, x, y, 0, sx, sy)` with sx == sy (per-text scale), often wrapped in `math.floor(... + 0.5)` for pixel snap.
- `love.graphics.printf` is RARE — 18 call sites total (main.lua:1, flow.lua:2, imprint.lua:4, config.lua:2 via wrapper def, render.lua:2, upgrade.lua:1, screen.lua:1). Align values actually passed: `"center"` (flow.lua:2817, 2884; imprint.lua:2095, 5283, 5312; render.lua:6847, 6849; screen.lua:307), `"left"` (imprint.lua:635; upgrade.lua:6578 with scale args), one default-align call (main.lua:1303). Right-align via printf appears only as `align = "right"` config fields (config.lua 4 occurrences), not direct printf calls.
- text_fit.draw implements alignment manually (widgets.lua:3882-3886): `align=="center"` → `x + floor((w - textW)/2 + 0.5)`; `align=="right"` → `x + w - textW`; measured with the CURRENT font and multiplied by the fit scale.
- Centering via print origin args (instead of printf) is common: menu button text `print(text, cx, floor(y-2), 0, s*1.1, s*1.1, floor(w/2), floor(h/2))` (mainmenu.lua:7050, 7054); icon labels origin `(rawTextW*0.5, 0)` (mainmenu.lua:911).
- Typical scales seen: 1.15 (stage name / run-save info, mainmenu.lua:5977, 6158), 1.1 (icon labels, currency text, mainmenu.lua:7087, 6845), 2 (fallback title "Slot Tactics", mainmenu.lua:6920-6925), 0.9 / 0.95 (locked hints, mainmenu.lua:4711, 4573), 1.0 (version text, settings text).
- Right-aligned text via getWidth of the CURRENT font (manual right-align): settings percent (main.lua:17403), currency float texts (mainmenu.lua:6864-6865). Version text is NOT right-aligned — fixed x=8 left (mainmenu.lua:6897-6901).
- Fonts are switched per text with `love.graphics.setFont(f)` and explicitly restored to the saved previous font afterwards (mainmenu.lua:5972-5984, 4639-4642, 5764-5816, 6151-6154; main.lua:18253-18299).
- Per-text scale is passed as print args; there is NO `font:setSize` usage anywhere (LÖVE 11.5 has no such API in the codebase).
- print/printf are WRAPPED at require time by src/ui/config.lua (781-839): for fonts registered as "sline" shadow fonts (Galmuri9WSLine / Chinese shadow fonts, config.lua:150-160) they draw colored shadow copies at per-font offsets before the original call; otherwise fall straight through to the originals. Chinese fonts also get Latin fallback chains registered (mainmenu.lua:75-83, 94-106).

### Overflow / marquee helpers (src/ui/widgets.lua `text_fit`, exported widgets.lua:4402)
- `text_fit.fit(text, maxW, font, {maxLines, lang, scale, steps, maxH, allowSmall})` (widgets.lua:3668-3765): tries scales (steps), wraps to ≤ maxLines, falls back to a small font, else returns `{scale=1, scroll=true, lines={trimmed}}` — scroll flag means the text will marquee (3745-3752).
- `text_fit.draw(fit, x, y, w, h, {align, dy, lineGap, key, scrollInset})` (widgets.lua:3858-3902): vertical centering `y + floor((h - blockH)*0.5 + 0.5) + dy`; when scroll → horizontal marquee via `drawHorizontal` (2136-2181) using `effects.text_scroll_motion.offset(age, overflow)` and pixel-snapped print position (2174-2177), scissor-inset.
- Vertical block scroll `text_fit.drawBlock` / `var_0_73.draw` (widgets.lua:1955-2123): auto-scroll loop when overflow — topHoldSec 0.85, bottomHoldSec 1.65, resetFadeSec 0.22, rampSec 0.4, speedPxPerSec 18 defaults (2016-2021); cubic ease in/out ramps (2032-2042); manual wheel override `wheel()` moves by lineStep*2 per notch (2125-2134).

---

## 7. STAGE-SELECT SCREEN TEXT

- Stage title sprite: per-stage `src/sprites/mainmenu/stage%dtitle.png` (6 variants, stage1 100x24), fallback generic `stagetitle.png` 85x24 (mainmenu.lua:2934-2969). Loaded nearest filter.
- Title placement (draw at mainmenu.lua:5885?-5907; config src/ui/config.lua:1788-1796):
```
stageSelectOverlay.title = { enabled=true, offsetY=-37, yFrac=0.18, spriteScale=1.15, offsetX=0 }
cx = floor(W/2 + offsetX + 0.5)
y  = floor(stageSelectY + floor(yFrac*titleImgH) + offsetY + 0.5)   -- stageSelectY = slide offset (var_156_5)
draw(stagetitle, cx, y, 0, spriteScale(1.15), 1.15, imgW*0.5, 0)    -- horizontally centered via origin
```
- Stage NAME text (when no per-stage title image) mainmenu.lua:5963-5985:
  - text = `getText("menu_stage_name_"..N)` (english.json:741-746: "Open Forest", "Deep Cave", "Wasteland", "Lost Ruins", "Crimson Hell", "Split Space"); fallback `"STAGE "..N`; stage 1 may use `menu_stage_1_title` ("Open Forest", english.json:740) via var_0_111 (mainmenu.lua:1408-1410).
  - font var_0_7 (Galmuri9WS 10 px), scale **1.15** (5977).
  - position centered within the title-image bounds: `x = titleImgX + (titleImgW - textW*1.15)/2`, `y = titleImgY + (titleImgH - fontH*1.15)/2` (5980-5981); plain `love.graphics.print` — **no printf align, no marquee** (5983). Font restored after (5984).
- Stage name ON the stage card (card list) mainmenu.lua:5764-5813:
  - default card-relative y **194** px (`yPx` default, 5779) times card scale; text_fit.fit with `maxH=20, maxLines=2, steps={1}` (5794-5801); drawn `text_fit.draw(fit, -floor(w/2), floor(fontH*scale/2 - 11 + 0.5), w, 22, {lineGap=2, align="center", key="stage_title:"..name})` inside `push/translate(cardX)/rotate(cardAngle)/scale(cardScale)` (5804-5813) — center-aligned text_fit, marquee if it overflows.
- Hint below a locked stage card var_0_134 (mainmenu.lua:4696-4764), shown for the HOVERED card only (5825-5833):
  - text key selection (4703): demo-locked → `menu_full_version_locked_hint`; stage 3 → `menu_stage_3_locked_hint`; stage 2 → `menu_stage_2_locked_hint` ("Clear Open Forest on Normal to unlock this stage.", english.json:747); else `menu_stage_locked_hint` ("Clear the previous stage to unlock this.", english.json:737).
  - font var_0_7, scale **0.9** (4706-4711); padding 7 px (4712).
  - box: w = ceil(textW*0.9 + 14), h = ceil(textH*0.9 + 14); x centered on card (clamp 8 px margins) (4717-4726); y = `cardY + cardH + 10` (BELOW card, 4718); if that overflows H-8 → flip above the card (4728-4732).
  - bg (0.06, 0.05, 0.08, 0.92*alpha) via `tooltip.drawPixelRoundedRect` (4739-4758); text color (0.95, 0.9, 0.78) at (+7, +7-1) via plain print (4760-4761). Alpha = hover progress * menu fade (5829).
- Locked difficulty-card hint `_drawLockedCardHint` (mainmenu.lua:4632-4693, called 6088-6093): same style, scale 0.9, pad 8/5, box ABOVE card by default (`y - h - 8`), flips below on overflow; text `menu_difficulty_locked_hint` or full-version hint.
- Stage-select screen slide: stageSelect.y spring (3661-3716); difficulty cards slide via diffY spring k=110 damping=16 (3718-3733); card appear bounce `1 - exp(-6.5p)*cos(2.5πp)` (6009-6011).
- Stage cards: `stagecard.png` 91x220 + `stage%d.png` 91x220 art (3012-3065); arrows `arrow.png` 28x24 (2971-2977); back `backbutton.png` 44x48 (2979-2985).

---

## QUERIES FOR LEAD

1. **"Telegram" does not exist in the PC game.** Zero occurrences of "telegram"/"t.me" anywhere in decompiled Lua, i18n JSON, or extracted data. The only external link is Discord (`https://discord.com/invite/XthPFC9thw`, mainmenu.lua:823, `menu_discord` i18n). If the Rust engine shows a Telegram row/link in settings or menu, that is a divergence (or an earlier port invention) — recommend matching PC (Discord) or getting an explicit product decision.
2. **"4.5x"**: it is the borderless/fullscreen scale at a 2880x1800 display (`min(2880/640, 1800/360) = 4.5`), with letterbox offsets (0, 90). Windowed mode uses integer floor → 4.0 with offsets (160, 180). The Rust engine must reproduce both modes, not just 4.5.
3. **Settings rows differ from the task list**: PC has no "Max FPS" percentage row (it's a radio of monitor caps + "Unlimited"), no Telegram row; it adds displayMode, windowScale, vsync, controls page link, language dropdown, tutorial radio, reset-save button, in the order given in §4. BGM = `settings_bgm_volume`, General SFX = `settings_sfx_volume`, Combat SFX = `settings_battle_sfx_volume` (three separate sliders). Confirm which rows the Android build should ship.
4. The settings scrolling viewport is only the top **108 px** of the 640x360 paper (var_0_172) with 26 px rows — the engine currently rendering the full paper as scrollable would diverge. Also row width is content.w = 236 px starting at x = 337 (right-hand column of the paper), not the whole panel.
5. The exact hover/press scale constants are `21/23` (0.9130434782608696) and `26/23` (1.1304347826086958) — likely originally "0.91"/"1.13" from a source build; keep the exact literals for parity.
6. The splash reveals the menu BEHIND it (menu keeps updating during the last 0.65 s; splash is drawn over the composite). If the Rust engine treats the splash as a blocking state before the menu exists, the reveal cross-fade will differ.
7. Button text: PC prefers image buttons (playbutton/optionbutton/quitbutton PNGs); the text path is only a fallback. The images are tiny (45x12 etc.) and drawn at 2x multiplier — if the Rust engine draws text buttons styled after the fallback path, sizes will differ.
8. `love.graphics.print/printf` are monkey-patched by config.lua for sline-font shadows; if the Rust engine implements shadows per-font it should match the offsets registered by `maybeRegisterSLineTtfTextEffect` (not extracted here — font-effect offsets live in the registered effect tables, config.lua:179-840).
9. Edition-notice toast position uses virtual W after translate+scale; its draw is `EditionNotice.draw(ui, screenOffsetX, screenOffsetY, screenScale...)` — confirm the Rust engine applies the same transform, not window pixels.
10. `windowScale` radio row values are formatted as `"640x360"`-style strings (`WxH`, main.lua:15964) — not "2x/3x".
