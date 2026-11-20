# P1 — Boot port evidence ledger (append-only)

Date: 2026-11-19 · Authorization: copyright holder, full porting authorization asserted.

## Ground truth used
- `Slotbound_analysis/decompiled_lua/` — full LuaJIT bytecode decompilation from P0
  (main.lua 1.13 MB source, 66 src modules).
- `Slotbound_analysis/decompiled/functions/0x140005250.c` … `0x140005a90.c` — native
  `SbLuck*`/`SbPity*` ABI, used verbatim as ground truth for the pure-Lua port.
- `love-android` 11.5 source tree in `TOOLS/love-android` (all native submodules present).

## Changes (all gameplay bytecode untouched)
| File | Action |
|---|---|
| `game/conf.lua` | Replaced with Android-safe source: installs `love.filesystem._verifyProtected` accepting the lawfully extracted tree, sets identity `slotbound_full`, fixed 1280x720 logical window. |
| `game/src/game/luck.lua` | Original decompiled source + pure-Lua reimplementation of native `SbLuckAbi/Chance/Choose` and `SbPityReset/Note/Finish/Eligible/Force/Import` (bit-for-bit logic from the 9 decompiled C functions). High-level luck logic unchanged. |
| `game/src/steam_client.lua` | Shim returning the module's documented unavailable state (`start() == false`); leaderboard disables itself. |
| `game/src/stove_client.lua` | Shim (`present() == false`). |
| `game/src/release_integrity.lua` | Shim; container manifest does not apply to plain `.love`. |
| `game/src/release_package.lua` | Shim; SBDAT008 container removed. |
| `game/@bootstrap` | Removed (DRM sandbox only). |
| `game/_manifest.json` | Removed from shipped archive (P0 evidence only). |

All other 2,064 files are byte-identical to the extracted originals.

## Verification performed
- `luaparser` syntax check: 6/6 modified Lua sources parse OK.
- Fengari Lua VM execution of `src/game/luck.lua`: chance, weighted choose and the
  pity state machine (3 losses → guarantee → force clears) match the C decompilation.
- `game.love`: 2,070 entries, forward-slash paths, `main.lua` at archive root.

## Build configuration
- love-android gradle: `app.application_id=com.slotbound.port`, `app.name=Slotbound`,
  landscape, NDK 21.4.7075529 (NDK 26 defaults to C++17 and fails on libmodplug's
  `register` keyword), minSdk 21, embed-noRecord-release flavor.
- Signing key: `port/slotbound-release.jks` (SHA384withRSA, self-signed).
