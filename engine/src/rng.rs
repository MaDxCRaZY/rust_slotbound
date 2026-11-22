//! Deterministic splitmix64 PRNG behind the `love.math` shims.
//!
//! Implemented in Rust, not Lua: the on-device LuaJIT (2.1.1700008891) is a
//! Lua 5.1 parser — the `~`/`>>` operators of a pure-Lua splitmix64 fail to
//! compile there (`')' expected near '~'`), while the newer host build accepts
//! them. Keeping the mixing on the Rust side makes the semantics identical on
//! every target. Global state seeds itself from the wall clock on first use;
//! `setRandomState`/`getRandomState` round-trip through a hi/lo pair so no
//! 64-bit value ever passes through a rounding Lua double.

use std::collections::HashMap;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Mutex, OnceLock};
use std::time::{SystemTime, UNIX_EPOCH};

const GOLDEN: u64 = 0x9E37_79B9_7F4A_7C15;
const MIX1: u64 = 0xBF58_476D_1CE4_E5B9;
const MIX2: u64 = 0x94D0_49BB_1331_11EB;
const SEED_MASK: u64 = 0x2545_F491_4F6C_DD1D;

static GLOBAL_STATE: AtomicU64 = AtomicU64::new(0);

fn splitmix(state: &mut u64) -> u64 {
    *state = state.wrapping_add(GOLDEN);
    let mut z = *state;
    z = (z ^ (z >> 30)).wrapping_mul(MIX1);
    z = (z ^ (z >> 27)).wrapping_mul(MIX2);
    z ^ (z >> 31)
}

fn u01(z: u64) -> f64 {
    (z >> 11) as f64 / 9_007_199_254_740_992.0
}

/// One splitmix step over the atomic global state (lock-free).
fn global_next() -> u64 {
    let old = GLOBAL_STATE.fetch_add(GOLDEN, Ordering::Relaxed);
    let mut z = old.wrapping_add(GOLDEN);
    z = (z ^ (z >> 30)).wrapping_mul(MIX1);
    z = (z ^ (z >> 27)).wrapping_mul(MIX2);
    z ^ (z >> 31)
}

fn ensure_global_seeded() {
    if GLOBAL_STATE.load(Ordering::Relaxed) == 0 {
        let nanos = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map(|d| d.as_nanos() as u64)
            .unwrap_or(1410199);
        GLOBAL_STATE.store(nanos | 1, Ordering::Relaxed);
    }
}

fn gens() -> &'static Mutex<HashMap<u64, u64>> {
    static GENS: OnceLock<Mutex<HashMap<u64, u64>>> = OnceLock::new();
    GENS.get_or_init(|| Mutex::new(HashMap::new()))
}

fn next_gen_id() -> u64 {
    static NEXT: AtomicU64 = AtomicU64::new(1);
    NEXT.fetch_add(1, Ordering::Relaxed)
}

// ---------------------------------------------------------------------------
// C ABI used by the Lua shims in love_api.rs
// ---------------------------------------------------------------------------

/// `sb_rng_u01` — global generator, uniform in [0, 1).
#[unsafe(no_mangle)]
pub extern "C" fn sb_rng_u01() -> f64 {
    ensure_global_seeded();
    u01(global_next())
}

/// `sb_rng_set_seed` — mix a numeric seed into the global state.
#[unsafe(no_mangle)]
pub extern "C" fn sb_rng_set_seed(seed: f64) {
    ensure_global_seeded();
    let bits = (seed as u64).wrapping_mul(SEED_MASK);
    let old = GLOBAL_STATE.load(Ordering::Relaxed);
    GLOBAL_STATE.store(old ^ bits, Ordering::Relaxed);
}

/// `sb_rng_state_hi` — upper 32 bits of the global state (exact export).
#[unsafe(no_mangle)]
pub extern "C" fn sb_rng_state_hi() -> u32 {
    (GLOBAL_STATE.load(Ordering::Relaxed) >> 32) as u32
}

/// `sb_rng_state_lo` — lower 32 bits of the global state (exact export).
#[unsafe(no_mangle)]
pub extern "C" fn sb_rng_state_lo() -> u32 {
    GLOBAL_STATE.load(Ordering::Relaxed) as u32
}

/// `sb_rng_set_state` — restore the global state from an exact hi/lo pair.
#[unsafe(no_mangle)]
pub extern "C" fn sb_rng_set_state(hi: u32, lo: u32) {
    GLOBAL_STATE.store(((hi as u64) << 32) | lo as u64, Ordering::Relaxed);
}

/// `sb_rng_gen_new` — register an independent generator. `seed` NaN (Lua nil)
/// derives the initial state from the global generator, mirroring LÖVE's
/// seeded-from-entropy default; a numeric seed mixes deterministically.
#[unsafe(no_mangle)]
pub extern "C" fn sb_rng_gen_new(seed: f64) -> u64 {
    let initial = if seed.is_nan() {
        ensure_global_seeded();
        let g = GLOBAL_STATE.load(Ordering::Relaxed);
        let mut st = g;
        splitmix(&mut st);
        st ^ (g ^ g.wrapping_mul(SEED_MASK))
    } else {
        // Same path as sb_rng_gen_seed: seed*MASK. Consecutive integer seeds
        // diverge immediately anyway (the mask spreads them across the full
        // 64-bit space before the first splitmix step).
        (seed as u64).wrapping_mul(SEED_MASK)
    };
    let id = next_gen_id();
    gens().lock().unwrap().insert(id, initial);
    id
}

/// `sb_rng_gen_u01` — generator draw, uniform in [0, 1).
#[unsafe(no_mangle)]
pub extern "C" fn sb_rng_gen_u01(id: u64) -> f64 {
    let mut g = gens().lock().unwrap();
    match g.get_mut(&id) {
        Some(state) => u01(splitmix(state)),
        None => 0.5,
    }
}

/// `sb_rng_gen_seed` — replace a generator's state from a numeric seed.
#[unsafe(no_mangle)]
pub extern "C" fn sb_rng_gen_seed(id: u64, seed: f64) {
    if let Some(state) = gens().lock().unwrap().get_mut(&id) {
        *state = (seed as u64).wrapping_mul(SEED_MASK);
    }
}

/// `sb_rng_gen_state` — generator state as a number (may round above 2^53,
/// matching how a Lua double would store LÖVE's 64-bit seed anyway).
#[unsafe(no_mangle)]
pub extern "C" fn sb_rng_gen_state(id: u64) -> f64 {
    gens().lock().unwrap().get(&id).map(|s| *s as f64).unwrap_or(0.0)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn global_state_roundtrips_through_hi_lo() {
        GLOBAL_STATE.store(0x1234_5678_9ABC_DEF0, Ordering::Relaxed);
        assert_eq!(sb_rng_state_hi(), 0x1234_5678);
        assert_eq!(sb_rng_state_lo(), 0x9ABC_DEF0);
        sb_rng_set_state(0x1234_5678, 0x9ABC_DEF0);
        assert_eq!(GLOBAL_STATE.load(Ordering::Relaxed), 0x1234_5678_9ABC_DEF0);
    }

    #[test]
    fn generator_is_deterministic_and_seed_sensitive() {
        let a = sb_rng_gen_new(42.0);
        let first = [sb_rng_gen_u01(a), sb_rng_gen_u01(a), sb_rng_gen_u01(a)];
        sb_rng_gen_seed(a, 42.0);
        let second = [sb_rng_gen_u01(a), sb_rng_gen_u01(a), sb_rng_gen_u01(a)];
        assert_eq!(first, second);
        sb_rng_gen_seed(a, 43.0);
        assert_ne!(sb_rng_gen_u01(a), first[0]);
    }
}
