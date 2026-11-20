import io, sys
p = r"D:\NativePort2\AGENTS.md"
s = io.open(p, 'r', encoding='utf-8', errors='surrogateescape').read()

def rep(old, new, label):
    global s
    if old not in s:
        print('MISS ' + label)
        sys.exit(1)
    s = s.replace(old, new, 1)
    print('OK   ' + label)

# 1. Verified state: P phases are no longer "not started".
old = "| P1 boot / P2 luck / P3 input / P4 save / P5 services / P6 package / P7 parity | ⛔ **NOT STARTED — each requires user approval before starting** | — |"
new = "| P1 boot / P2 luck / P3 input / P4 save / P5 services / P6 package / P7 parity | ✅ **COMPLETED** (user approved all changes) | signed `Slotbound-arm64-release.apk` installed; 10-min recording `Slotbound\\port\\out\\slotbound_gameplay_10min.mp4` (659.98 s); evidence `Slotbound\\port\\evidence\\` |"
rep(old, new, 'state table P phases')

# 2. Roadmap statuses.
for phase, scope in [
    ('P1', 'Boot'), ('P2', 'Luck parity'), ('P3', 'Input'), ('P4', 'Save/settings'),
    ('P5', 'Services'), ('P6', 'Packaging'), ('P7', 'On-device parity & hardening')]:
    old_row = '| **%s** |' % phase
    idx = s.find(old_row)
    if idx < 0:
        print('MISS roadmap ' + phase); sys.exit(1)
    end = s.find('\n', idx)
    row = s[idx:end]
    new_row = row.replace('⛔ NOT APPROVED', '✅ DONE').replace('user approval required', 'approved by user')
    s = s[:idx] + new_row + s[end:]
    print('OK   roadmap ' + phase)

# 3. New sections.
addition = r'''

---

## 9. Rust-port roadmap (R-phases) — binding exit gates

All R-phases are executed in the fork `D:\NativePort2\rust-anything-fork`
(remote `https://github.com/MaDxCRaZY/rust-anything`). A phase is complete ONLY when
its measurable exit gate passes AND an independent verifier signs PASS (§10).

| Phase | Scope | Measurable exit gate | Evidence required |
|---|---|---|---|
| **R0** | Lua/LÖVE backend foundation | `cargo test --lib` ≥153 pass; `analyze`+`bridge` work; LuaJIT fixture `record → build → diff` ≥8/8 | git commit hash, test output, diff output, LuaJIT `-v` |
| **R1** | Real-project analysis coverage | analyze 66/66 Lua modules, 0 unresolved internal deps, 22 LÖVE callbacks detected; headless stubs load a real module | `analyze --json` report, stub test log, resolution failures list (must be empty) |
| **R2** | Behavior capture on real logic units | luck/pity, slot eval, combat, save serialize, i18n: recorded cases + 100% `diff` per unit | `cases.jsonl` per unit, `diff` summary showing N/N match |
| **R3** | Typed bridge / inference | generated `port.rs` uses concrete types (not all `serde_json::Value`); `build`+`diff` still 100% | before/after `port.rs`, diff output, inference unit tests |
| **R4** | Whole-app game harness | record a deterministic 10–30 s session from the real game and replay it with matching state hashes | replay log with hash equality, input trace, stubbed-renderer config |
| **R5** | Shadow + batch + profile | Lua shadow runs original+Rust in-game; `bridge --batch` gate passes; `profile` emits ranked hot functions | shadow mismatch count (0), batch diff output, profile report |
| **R6** | **Migration readiness gate** | every gameplay module has a Rust counterpart with passing parity gate, or an explicitly documented degradation; full game logic runs headlessly in Rust | coverage matrix (module → Rust unit → gate evidence), blocker register, headless run log |
| **R7** | Rust engine + presentation | playable ARM64 APK, native fullscreen, audio/input/saves/i18n working | signed APK, on-device screenshots, performance telemetry |
| **R8** | Parity + release | full playthrough matches PC reference; perf targets met; 10-min recording proof | parity checklist, perf numbers, final video path + duration |

**R6 is the "100% ready to port the whole game to Rust" line.** Individual units may be
ported after R3, but the whole-game port must not start before R6 PASS.

## 10. Phase completion protocol (anti-premature-done)

The failure mode to prevent: an implementer says "done", and only after the user asks
"what's left?" does a list of unfinished work appear. The following is mandatory.

### 10.1 Definition of Done (all required, none optional)
1. **Requirement coverage matrix** — copy every requirement from the user's phase request
   into `evidence/PHASE-R<n>.md`, one row each, with status and a pointer to command
   output or file content. A requirement without evidence is NOT done.
2. **Command transcript** — exact commands run and their verbatim output (stdout/stderr,
   exit codes) saved under `evidence/`. No paraphrasing, no "it worked".
3. **Artifact hashes** — SHA-256 of every deliverable written in the phase; verifier
   re-checks them.
4. **Negative sweep** — `grep -R -n "TODO|FIXME|unimplemented|placeholder|not implemented|stub"`
   over the phase's changed files; every hit must be justified in the evidence file or
   removed. Empty result required unless justified.
5. **Known-gaps register** — explicit section "OPEN ITEMS" in the phase evidence file.
   An empty section must be *proved* by the verifier's gap-hunt (10.3), not assumed.
6. **Independent verification** — a verifier agent (never the implementer of that phase)
   writes `evidence/PHASE-R<n>.verify.md` with PASS / PASS-WITH-NOTES / FAIL. FAIL reopens
   the phase; the implementer cannot close it.
7. **User acknowledgment** — the phase is announced complete only after verifier PASS
   and the user has seen the evidence.

### 10.2 Implementer / verifier separation
- Implementer writes code and the phase evidence file; it may NOT write the verify file.
- Verifier re-runs every command in a clean shell, with the same PATH/tool versions, and
  compares outputs to the claimed transcript. Claims that cannot be reproduced are FAIL.
- Verifier checks that no file outside the phase's declared ownership was modified
  (`git status --porcelain` diff against the work board).

### 10.3 Verifier gap-hunt (mandatory questions)
The verifier must answer each in writing:
1. Did the user ask anything not present in the coverage matrix? (re-read the user message)
2. Did any earlier report claim "done" for something this phase still lists as open?
3. Are there untested error paths, empty results, or zero-length outputs?
4. Does any command output contain `error`, `FAIL`, `0/N` with N>0, or a silent fallback?
5. Are all new files explainable and all downloaded binaries recorded with source URL + hash?
6. Can the phase deliverable be reproduced from a clean checkout with only the documented commands?

### 10.4 Evidence layout
```
D:\NativePort2\rust-anything-fork\evidence\
  PHASE-R0.md ... PHASE-R8.md            # implementer checklist + transcript
  PHASE-R0.verify.md ...                 # verifier verdict
  WORK_BOARD.md                          # file ownership (§11)
  artifacts.sha256                       # deliverable hashes
```
For the Android port, the parallel ledger remains `Slotbound\port\evidence\`.

## 11. Parallel subagent rules

1. Every subagent receives this file's priming declaration in its prompt context.
2. Before spawning, the coordinator writes `evidence/WORK_BOARD.md`: phase, agent id,
   **exclusive file ownership list**, read-only dependencies, and status. Two agents must
   never have the same write target. Shared files are owned by exactly one agent; others
   request changes through the coordinator.
3. Safe parallel example: agent A owns `src/lang/lua.rs`, agent B owns `src/codegen_lua.rs`,
   agent C owns `tests/` — no overlap. Verifier owns only `evidence/`.
4. Agents may run in parallel only when their ownership sets are disjoint. If a task needs
   a shared file, serialize it.
5. Each agent must append its own transcript to its phase evidence file; the coordinator
   merges into the phase file before verification.
6. A subagent may not mark its phase complete; only the verifier's PASS does that.

## 12. Toolchain additions and current open items

- LuaJIT 2.1.1794386141 (Windows x64 static): `D:\NativePort2\TOOLS\luajit\luajit-2.1.1794386141-windows-msvc-x64-static\bin\luajit.exe`
- rust-anything fork: `D:\NativePort2\rust-anything-fork`, origin `MaDxCRaZY/rust-anything`, upstream `erkamyaman/rust-anything`.

### 12.1 Open items carried forward (must be closed or explicitly accepted in R-phase evidence)
| Item | Status | Owner phase |
|---|---|---|
| Dedicated "Port by MaDxCRaZY" boot splash screen (not just text overlays) | OPEN — user rejected the current implementation | R7 |
| Cold boot ~8.7 s from 1,870 synchronous PNG decodes | OPEN | R7 |
| GPU ~86% at 683 MHz from redundant full-screen canvas/shader passes at native 2880×1800/120 Hz | OPEN | R7 |
| Truthful LÖVE splash + options parity verification on device after each change | OPEN | R7/R8 |

### 12.2 Verification log (newest last)
| Date | Scope | Verifier | Result |
|---|---|---|---|
| 2026-11-19 | Lua/LÖVE backend: fork + plugin + bridge + harness | `cargo test --lib` 153/153, `cargo test --test analyze` 15/15, git head `40beaed` | PASS |
| 2026-11-19 | Lua E2E record→build→diff on fixture | LuaJIT 2.1.1794386141, `diff` output `8/8 cases match` | PASS |
| 2026-11-19 | SlotBound ARM64 APK + 10-min gameplay proof | `apksigner verify` v1/v2/v3 OK; ffprobe 659.98 s; 4 gameplay frames sampled | PASS (with open items §12.1) |
'''
s = s.rstrip() + '\n' + addition
io.open(p, 'w', encoding='utf-8', errors='surrogateescape', newline='\n').write(s)
print('updated', p)
