# Visual comparison: original vs rust (4 s frame sampling)

Method (user-supplied): 4 s `screenrecord` of each build's main menu, `ffmpeg -vf fps=2`,
then per-frame pixel-diff and animation heat-map (12x8 grid, threshold >16/255).

## Capture params

- Device: Xiaomi 23043RP34I, 2880x1800, Android 16, adb connected.
- Original: `com.slotbound.port` / `org.love2d.android.GameActivity`
- Rust: `com.slotbound.engine` / `android.app.NativeActivity`
- Files: `port/out/orig_menu.mp4`, `port/out/orig_f01..08.png`, `port/out/heat_orig.png`
- Rust: `port/out/rust_steady.mp4`, `port/out/rs01..16.png`

## Original game (clean capture)

Every consecutive 0.5 s pair changes 217,562–308,647 pixels out of 5,184,000 (~4–6 %).
Animation is **localized, not a single cloud**:

| Screen region (12x8 grid) | Peak changed cells/0.5 s | Interpretation |
|---|---|---|
| Left-middle, col 1, rows 1–3 | 1,275 / 1,764 / 543 | animated character or banner on left |
| Lower-left, col 2, row 6 | 1,579 | second character / effect |
| Right, cols 9–11, rows 4–7 | 2,318 / 1,959 / 1,750 / 1,581 | largest animated cluster — effects / campfire / particles |
| Top-right, cols 8–9, row 1 | 143 / 406 | smaller effect / banner |
| Center cols 3–7 | mostly 0–224 | essentially static background |

Heat-map image: `port/out/heat_orig.png` (red = most animated).

Conclusion: the original menu has **several independently animated elements spread
across the screen**. A single animated cloud is not parity.

## Rust build (pre-repair APK — capture contaminated)

`rs01..rs06` were byte-identical (changed=0, 473 distinct colours), then repeated
blank→partial→art cycles (distinct 19→6,660). Logcat showed Agent A's live debug
logging at frame 1440 and two game processes alive, i.e. the agents were actively
rebuilding/testing on the same device during this capture. **This capture is NOT a
valid steady-state comparison of the final build.** It only confirms the earlier
M5 finding (static/loading artefacts and slow full-art appearance) on the old APK.

A clean rust capture must be redone after both repair agents finish and the final
signed APK is installed, with no other app launching on the device.

## Input / UI map captured from the original game (for final recording)

Critical: `adb shell input tap` is ignored by this game. A **zero-distance swipe with
>=250 ms dwell** is required: `adb shell input swipe X Y X Y 250`.

Main menu (2880x1800 device pixels; `port/out/orig_menu_grid.png`):
- PLAY (1440, 780), OPTION (1440, 950), QUIT (1440, 1120)
- Telegram (150, 1680), UPGRADE (1080, 1690), COLLECTION (1440, 1690), ACHIEVEMENTS (1800, 1690)
- static text: "v1.0.0 (8)" bottom-left, "Port by MaDxCRaZY" bottom-centre

Options / Settings screen (`orig_options2_grid.png`, `opt_scrolled_grid.png`):
- Max FPS `<` (1280, 790) / `>` (1840, 790) — verified 3,100 px text change
- Screen Shake toggle (1800, 870) — verified 729 px change
- BGM slider knob (1850, 990) drag-left — verified 4,216 px change
- General SFX slider knob (1850, 1130) drag-left — verified 6,922 px change
- scroll gesture (1400,1100)→(1400,650) — verified 121,595 px change
- second page: Controls `>` (1800, 790), Language `v` (1800, 880),
  Tutorial `<` (1280,1010) / `>` (1840,1010), Reset Save Data (1440, 1130)
- The original options screen has NO touch/ESC/BACK exit (probed 4 points + keyevents 4 and 111) — harness relaunches instead.

Harness updated: `port/record_hybrid_10min.ps1` exercises all options controls,
then relaunches for gameplay. Reset Save Data deliberately excluded to preserve
playthrough state.

## Action for render agent

Replicate the localized animation regions, not just one cloud: ensure the game's
per-frame draw commands for the left character, lower-left character, and the
right-side effect cluster all reach the GLES renderer and are not dropped or
coalesced. The heat map is the reference.
