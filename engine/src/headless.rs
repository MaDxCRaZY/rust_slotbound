//! Headless engine mode: run the original game to a deterministic state-hash trace.
//! This replaces the fragile pure-Lua stub — the engine implements the LÖVE API natively
//! (via Lua bindings in a later stage) and produces the R4 real-game session evidence.

use std::collections::BTreeMap;
use std::fmt::Write as _;

/// FNV-1a 64-bit hash with canonical (sorted-key) serialization, matching the harness
/// driver so recorded and replayed hashes are comparable across implementations.
pub fn state_hash(state: &BTreeMap<String, String>) -> String {
    let mut canonical = String::new();
    for (key, value) in state {
        let _ = write!(canonical, "{key}={value};");
    }
    let mut hash = 0xcbf29ce484222325u64;
    for byte in canonical.as_bytes() {
        hash = (hash ^ u64::from(*byte)).wrapping_mul(0x100000001b3);
    }
    format!("{hash:016x}")
}

/// Lua chunk that canonicalizes a snapshot of live game globals into a stable string.
/// Only numbers/strings/booleans and depth-limited tables are hashed; functions and
/// userdata (resource handles) are intentionally ignored so the hash measures game state.
pub const HASH_CHUNK: &str = r#"
local function encode(v, depth, seen)
  local t = type(v)
  if t == 'nil' then return 'n' end
  if t == 'boolean' then return v and 'T' or 'F' end
  if t == 'number' then
    if v ~= v then return 'N' end
    return string.format('%.14g', v)
  end
  if t == 'string' then return 'S' .. #v .. ':' .. v end
  if t ~= 'table' or depth > 6 or seen[v] then return 'X' end
  seen[v] = true
  local keys = {}
  for k in pairs(v) do
    if type(k) == 'string' or type(k) == 'number' then keys[#keys+1] = k end
  end
  table.sort(keys, function(a,b)
    if type(a) == 'number' and type(b) == 'number' then return a < b end
    return tostring(a) < tostring(b)
  end)
  local parts = {}
  for _, k in ipairs(keys) do
    parts[#parts+1] = tostring(k) .. '=' .. encode(v[k], depth+1, seen)
  end
  seen[v] = nil
  return '{' .. table.concat(parts, ';') .. '}'
end

local snapshot = {}
local tracked = { 'phase', 'ui', 'slot', 'battlefield', 'GameState', 'run',
                  'MainMenuLeakMonitor', 'TransitionStress' }
for _, name in ipairs(tracked) do
  if _G[name] ~= nil then snapshot[name] = encode(_G[name], 0, {}) end
end
local keys = {}
for k in pairs(snapshot) do keys[#keys+1] = k end
table.sort(keys)
local out = {}
for _, k in ipairs(keys) do out[#out+1] = k .. '=' .. snapshot[k] end
return table.concat(out, '|')
"#;

/// Hash the canonical state string produced by `HASH_CHUNK`.
pub fn state_hash_from_state(state: &str) -> String {
    let mut hash = 0xcbf29ce484222325u64;
    for byte in state.as_bytes() {
        hash = (hash ^ u64::from(*byte)).wrapping_mul(0x100000001b3);
    }
    format!("{hash:016x}")
}

#[derive(Debug, Clone, serde::Serialize, serde::Deserialize)]
pub struct Frame {
    pub index: u32,
    pub events: Vec<String>,
    pub hash: String,
}

/// Generate a deterministic input trace for a session of `frames` frames.
pub fn trace_inputs(frames: u32) -> Vec<Vec<String>> {
    (0..frames)
        .map(|i| {
            vec![
                "update(0.016666666666666666)".to_string(),
                "draw()".to_string(),
                if i % 2 == 0 {
                    "keypressed(space)".to_string()
                } else {
                    "keyreleased(space)".to_string()
                },
            ]
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn hash_is_stable_and_order_independent() {
        let mut a = BTreeMap::new();
        a.insert("wave".into(), "2".into());
        a.insert("gold".into(), "350".into());
        let mut b = BTreeMap::new();
        b.insert("gold".into(), "350".into());
        b.insert("wave".into(), "2".into());
        assert_eq!(state_hash(&a), state_hash(&b));
        assert_eq!(state_hash(&a).len(), 16);
    }

    #[test]
    fn trace_is_deterministic() {
        assert_eq!(trace_inputs(3), trace_inputs(3));
        assert_eq!(trace_inputs(1)[0].len(), 3);
    }
}
