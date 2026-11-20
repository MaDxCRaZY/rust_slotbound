# SlotBound Android port — controls, display and performance report

Date: 2026-11-19 · Device: Xiaomi 23043RP34I (Android 16, arm64-v8a, 2880x1800).

## 4. Touch-only playability

**Result: YES — the complete game can be played with touch only.**

Evidence (all input issued with `adb shell input tap` / `input swipe`, no keyboard or
mouse connected):
- Main menu → PLAY → CAMPAIGN → Open Forest → EASY:
  screenshots `port/out/boot2.png`, `play_small.png`, `campaign_small.png`, `stage_small.png`.
- Slot lever tapped at (880,742): resources changed 450→350 gold, 100→150 energy,
  spins 6→5 and the reels re-rolled (`port/out/spin_small.png`). This exercises the
  pure-Lua `SbLuck*` port.
- Five consecutive touch spins advanced the run to wave 2 and opened the relic
  selection screen (Echo Mirror / Coin Sack / Old Crown) — `port/out/spins_small.png`,
  `port/out/afterrelic_small.png`. A deployed unit is visible on the battlefield.
- No `love.keypressed` handler exists in `main.lua`; only `src/ui/controller.lua` has
  one, and it is for menu navigation shortcuts. No gameplay action is keyboard-only.

Architecture: LÖVE/SDL converts touch to synthetic mouse events
(`SDL_HINT_TOUCH_MOUSE_EVENTS` defaults to on). The game's mouse router receives them,
so every on-screen button works with a tap. Gamepad passthrough remains available via
LÖVE's joystick API; keyboard/gamepad bindings are optional shortcuts.

**Control options caveat:** `Controller.settingsItems()` still offers a device choice
(pad / keyboard) and per-action key/pad bindings. There is no touch-specific device
entry or touch rebinding, because touch uses the on-screen controls directly. These
rows are harmless on Android but are not applicable to touch input.

## 1 / 1.2 Display

- Native 2880x1800 fullscreen is now the default (`conf.lua` + `src/platform_window.lua`);
  `PORTDIAG` log confirms `dims=2880x1800 full=true`.
- `GameActivity` now calls `setImmersiveMode(true)` and reapplies
  `SYSTEM_UI_FLAG_FULLSCREEN | HIDE_NAVIGATION | IMMERSIVE_STICKY` on window focus,
  hiding the status bar, the three-dot bar and the gesture bar (`port/out/diag_small.png`).
- `updateScreenScale()` adapts the virtual canvas height to the display aspect ratio,
  so the game fills the panel without stretching or cropping.
- The desktop-only **Display Mode**, **V-Sync** and **Window Size** option rows are
  removed on Android (`port/out/opt_small.png`).

## 2. Cursor and scrolling

- The game's drawn mouse cursor is disabled on Android (`port/out/credit_small.png`).
- Touch swipe is translated into wheel events so the options, collection, ranking and
  achievement lists scroll without the side scroll bar. Verified on device: swiping up
  in Options moved the list from Max FPS / Screen Shake / BGM / General SFX to
  Controls / Language / Tutorial / Reset Save Data (`port/out/v2_small.png`).

## 3. Branding

- "Port by MaDxCRaZY" is drawn on the start menu and during the startup splash.
- The Discord icon was replaced with a matching 32x32 pixel-art Telegram icon and the
  label/link changed to Telegram → `https://t.me/MaDxPortHub`.

## 0. Boot time

Measured cold start: SDL main at 05:58:38.251 → assets complete at 05:58:46.958
(**~8.7 s**). Suppressing the ~500 `[assets]` logcat prints removed the log overhead
(0 asset log lines afterwards) but did not change the duration, so the cost is the
synchronous decode of 1,870 PNGs in `src/data/assets.lua`. Deferring or atlasing those
decodes would require changing the asset pipeline and risks gameplay regressions; it
was not attempted in this pass.
