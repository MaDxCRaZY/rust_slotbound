//! Rust-backed i18n store for SlotBound.
//!
//! The original `src/data/language.lua` pays ~1.0-1.4 s at load because it parses
//! every language JSON with a character-by-character pure-Lua JSON parser.  This
//! module moves the parsing to `serde_json`, keeps the *current* language (the
//! `getText` default, `ko`) eagerly parsed, and parses every other language on
//! first access.  The Lua shim reaches this store through the C-ABI entry points
//! installed by `love_api.rs` (`sb_i18n_get`, `sb_i18n_lookup`,
//! `sb_i18n_lua_chunk`), so all returned strings come from the shipped JSON —
//! no translations are fabricated here.

use std::cell::RefCell;
use std::collections::HashMap;
use std::ffi::{CStr, CString};
use std::os::raw::c_char;
use std::path::{Path, PathBuf};
use std::ptr;
use std::sync::{Mutex, OnceLock};

/// Language code -> shipped JSON filename, in the same order as the original
/// `var_0_5()` loader (decompiled `src/data/language.lua`, lines 165-231).
pub const LANG_FILES: [(&str, &str); 13] = [
    ("ko", "korean.json"),
    ("en", "english.json"),
    ("ja", "japanese.json"),
    ("zh", "chinese.json"),
    ("zh-Hant", "chinese_traditional.json"),
    ("fr", "french.json"),
    ("it", "italian.json"),
    ("de", "german.json"),
    ("es", "spanish.json"),
    ("ru", "russian.json"),
    ("pl", "polish.json"),
    ("pt", "portuguese_brazil.json"),
    ("tr", "turkish.json"),
];

/// The language eagerly parsed at startup: `getText` defaults to `ko`, and the
/// original module iterates `pairs(var_0_0.ko)` at load to build
/// `enemyNameAliasKeys`, so a real (fully-populated) `ko` table is mandatory.
pub const EAGER_LANG: &str = "ko";

type Table = HashMap<String, String>;

pub struct I18nStore {
    root: PathBuf,
    tables: HashMap<String, Table>,
}

impl I18nStore {
    pub fn new(root: &Path) -> Self {
        Self {
            root: root.to_path_buf(),
            tables: HashMap::new(),
        }
    }

    fn file_for(lang: &str) -> Option<&'static str> {
        LANG_FILES
            .iter()
            .find(|(code, _)| *code == lang)
            .map(|(_, file)| *file)
    }

    /// Parse a language on first touch. Returns `false` for unknown codes or
    /// unreadable/invalid JSON (the original module simply omits missing
    /// languages, so this keeps the same "not available" behaviour).
    pub fn ensure(&mut self, lang: &str) -> bool {
        if self.tables.contains_key(lang) {
            return true;
        }
        let Some(file) = Self::file_for(lang) else {
            return false;
        };
        let path = self.root.join("src").join("language").join(file);
        let Ok(bytes) = std::fs::read(&path) else {
            return false;
        };
        // Several shipped JSON files begin with a UTF-8 BOM; the original Lua
        // parser strips it explicitly (`gsub("^﻿", "")`), serde_json does not.
        let body = if bytes.starts_with(&[0xEF, 0xBB, 0xBF]) {
            &bytes[3..]
        } else {
            &bytes[..]
        };
        let text = String::from_utf8_lossy(body);
        let Ok(parsed) = serde_json::from_str::<serde_json::Map<String, serde_json::Value>>(&text)
        else {
            return false;
        };
        let mut table = Table::with_capacity(parsed.len());
        for (key, value) in parsed {
            if let Some(s) = value.as_str() {
                table.insert(key, s.to_owned());
            }
        }
        self.tables.insert(lang.to_owned(), table);
        true
    }

    /// Eagerly parse the current language. Called once from `love_api::install`.
    pub fn prime(&mut self) {
        self.ensure(EAGER_LANG);
    }

    /// Raw lookup in one language table — no fallback (mirrors `T[lang][key]`).
    pub fn lookup(&self, lang: &str, key: &str) -> Option<&str> {
        self.tables
            .get(lang)
            .and_then(|t| t.get(key))
            .map(String::as_str)
    }

    /// Faithful port of the decompiled `var_0_7(key, lang, default)` fallback
    /// chain (lines 235-263 of the decompiled original):
    ///   1. direct hit in the requested language
    ///   2. for non-ko/en languages: hit in `en`
    ///   3. for non-ko/en languages: a non-Hangul `default`, else `key`
    ///   4. for `en`/`ko`: `default`
    pub fn get_text(&mut self, key: &str, lang: &str, default: Option<&str>) -> Option<String> {
        let lang = if lang.is_empty() { "ko" } else { lang };
        // Lazy parse: only the requested language (plus `en` as its fallback)
        // is ever touched; everything else stays on disk.
        self.ensure(lang);
        if lang != "ko" && lang != "en" {
            self.ensure("en");
        }
        if let Some(v) = self.lookup(lang, key) {
            return Some(v.to_owned());
        }
        if lang != "ko" && lang != "en" {
            if let Some(v) = self.lookup("en", key) {
                return Some(v.to_owned());
            }
            if let Some(d) = default {
                if !contains_hangul(d) {
                    return Some(d.to_owned());
                }
            }
            return Some(key.to_owned()); // `key or default`; key is non-nil here
        }
        if lang == "en" {
            return default.map(str::to_owned);
        }
        // lang == "ko": the second `T.ko[key]` check is redundant with step 1.
        default.map(str::to_owned)
    }

}

/// Original `var_0_6`: true when the UTF-8 byte string contains a Hangul
/// syllable (leading byte 0xEA..0xED followed by two continuation bytes).
fn contains_hangul(s: &str) -> bool {
    let b = s.as_bytes();
    if b.len() < 3 {
        return false;
    }
    for i in 0..=b.len() - 3 {
        if (0xEA..=0xED).contains(&b[i])
            && (0x80..=0xBF).contains(&b[i + 1])
            && (0x80..=0xBF).contains(&b[i + 2])
        {
            return true;
        }
    }
    false
}

static STORE: OnceLock<Mutex<I18nStore>> = OnceLock::new();

/// Install the game root and eagerly parse the current language. Idempotent:
/// the first call wins (the engine installs once per VM).
pub fn init(root: &Path) {
    let _ = STORE.set(Mutex::new({
        let mut s = I18nStore::new(root);
        s.prime();
        s
    }));
}

fn store() -> &'static Mutex<I18nStore> {
    STORE.get_or_init(|| {
        let mut s = I18nStore::new(Path::new("."));
        s.prime();
        Mutex::new(s)
    })
}

thread_local! {
    static OUT_GET: RefCell<Option<CString>> = const { RefCell::new(None) };
    static OUT_LOOKUP: RefCell<Option<CString>> = const { RefCell::new(None) };
    static OUT_CHUNK: RefCell<Option<CString>> = const { RefCell::new(None) };
}

fn to_c(s: &str) -> CString {
    CString::new(s.as_bytes()).unwrap_or_else(|_| CString::new("").unwrap())
}

fn publish(
    out: CString,
    slot: &'static std::thread::LocalKey<RefCell<Option<CString>>>,
) -> *const c_char {
    slot.with(|cell| {
        let mut b = cell.borrow_mut();
        *b = Some(out);
        b.as_ref().map(|c| c.as_ptr()).unwrap_or(ptr::null())
    })
}

/// Convert a Lua-supplied `const char*` to a borrowed `&str`. NULL means Lua
/// `nil`; LuaJIT strings are NUL-terminated and live through the call.
unsafe fn from_ptr<'a>(p: *const c_char) -> Option<&'a str> {
    if p.is_null() {
        return None;
    }
    // SAFETY: caller guarantees p is a valid NUL-terminated C string (or NULL,
    // handled above) that stays alive for the duration of the binding call.
    unsafe { CStr::from_ptr(p) }.to_str().ok()
}

/// `var_0_7(key, lang, default)` — full fallback chain. Returns NULL only when
/// the original would return Lua `nil` (e.g. a nil key/default for `en`/`ko`).
#[unsafe(no_mangle)]
pub extern "C" fn sb_i18n_get(
    key: *const c_char,
    lang: *const c_char,
    default: *const c_char,
) -> *const c_char {
    let result = unsafe {
        let Some(key) = from_ptr(key) else {
            return ptr::null();
        };
        let lang = from_ptr(lang).unwrap_or("ko");
        let default = from_ptr(default);
        match store().lock() {
            Ok(mut s) => s.get_text(key, lang, default),
            Err(_) => None,
        }
    };
    match result {
        Some(text) => publish(to_c(&text), &OUT_GET),
        None => ptr::null(),
    }
}

/// Raw per-language lookup (no fallback). NULL when the key is absent, which
/// is exactly what `T[lang][key]` yields in the original Lua module.
#[unsafe(no_mangle)]
pub extern "C" fn sb_i18n_lookup(key: *const c_char, lang: *const c_char) -> *const c_char {
    let result = unsafe {
        let Some(key) = from_ptr(key) else {
            return ptr::null();
        };
        let Some(lang) = from_ptr(lang) else {
            return ptr::null();
        };
        let mut s = match store().lock() {
            Ok(s) => s,
            Err(_) => return ptr::null(),
        };
        s.ensure(lang);
        s.lookup(lang, key).map(str::to_owned)
    };
    match result {
        Some(text) => publish(to_c(&text), &OUT_LOOKUP),
        None => ptr::null(),
    }
}

/// Emit a Lua chunk `return { ["key"]="value", ... }` for a language. The shim
/// uses `load(chunk)()` to materialise a *real* Lua table on first access,
/// which keeps `pairs(language[lang])` and direct `T[lang][key]` reads working
/// exactly as in the original module.
#[unsafe(no_mangle)]
pub extern "C" fn sb_i18n_lua_chunk(lang: *const c_char) -> *const c_char {
    let result = unsafe {
        let Some(lang) = from_ptr(lang) else {
            return ptr::null();
        };
        let mut s = match store().lock() {
            Ok(s) => s,
            Err(_) => return ptr::null(),
        };
        if !s.ensure(lang) {
            return ptr::null();
        }
        let table = match s.tables.get(lang) {
            Some(t) => t,
            None => return ptr::null(),
        };
        let mut out = String::from("return {");
        for (k, v) in table {
            out.push_str("[");
            lua_quote(&mut out, k);
            out.push_str("]=");
            lua_quote(&mut out, v);
            out.push(',');
        }
        out.push('}');
        out
    };
    publish(to_c(&result), &OUT_CHUNK)
}

/// Append a Lua double-quoted string literal. Lua strings are *byte* strings,
/// so every byte >= 0x7F is emitted as an exact `\ddd` byte escape rather than
/// being re-encoded as a Rust UTF-8 character (which would corrupt CJK text).
fn lua_quote(out: &mut String, s: &str) {
    use std::fmt::Write as _;
    out.push('"');
    for &b in s.as_bytes() {
        match b {
            b'"' => out.push_str("\\\""),
            b'\\' => out.push_str("\\\\"),
            b'\n' => out.push_str("\\n"),
            b'\r' => out.push_str("\\r"),
            b'\t' => out.push_str("\\t"),
            0x00..=0x1F | 0x7F..=0xFF => {
                let _ = write!(out, "\\{b:03}");
            }
            _ => out.push(b as char),
        }
    }
    out.push('"');
}

#[cfg(test)]
mod tests {
    use super::*;

    fn fixture_store() -> I18nStore {
        static SEQ: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
        let seq = SEQ.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
        let dir = std::env::temp_dir().join(format!(
            "slotbound_i18n_test_{}_{seq}",
            std::process::id()
        ));
        let lang_dir = dir.join("src/language");
        std::fs::create_dir_all(&lang_dir).unwrap();
        std::fs::write(
            lang_dir.join("korean.json"),
            "\u{feff}{\"menu_start\":\"게임 시작\",\"shared\":\"한국어\"}",
        )
        .unwrap();
        std::fs::write(
            lang_dir.join("english.json"),
            "{\"menu_start\":\"Start Game\",\"only_en\":\"EN\",\"fmt\":\"Wave %d {gold.png}\"}",
        )
        .unwrap();
        std::fs::write(
            lang_dir.join("japanese.json"),
            "{\"menu_start\":\"ゲーム開始\"}",
        )
        .unwrap();
        I18nStore::new(&dir)
    }

    #[test]
    fn lazy_parse_and_fallback_chain() {
        let mut s = fixture_store();
        assert_eq!(s.tables.len(), 0, "nothing parsed before first touch");
        assert_eq!(s.get_text("menu_start", "ko", None).as_deref(), Some("게임 시작"));
        assert_eq!(s.tables.len(), 1, "only ko parsed eagerly");
        assert_eq!(s.get_text("menu_start", "en", None).as_deref(), Some("Start Game"));
        assert_eq!(s.tables.len(), 2, "en parsed on demand");
        assert_eq!(s.get_text("menu_start", "ja", None).as_deref(), Some("ゲーム開始"));
        // non-ko/en miss falls back to en, then to the default, then the key
        assert_eq!(s.get_text("only_en", "ja", None).as_deref(), Some("EN"));
        assert_eq!(s.get_text("missing", "ja", Some("fallback")).as_deref(), Some("fallback"));
        // a Hangul default is treated exactly like the original var_0_6 gate
        assert_eq!(s.get_text("missing", "ja", Some("한국어")).as_deref(), Some("missing"));
        assert_eq!(s.get_text("missing", "en", Some("d")).as_deref(), Some("d"));
        assert_eq!(s.get_text("missing", "ko", Some("d")).as_deref(), Some("d"));
        assert_eq!(s.get_text("fmt", "fr", None).as_deref(), Some("Wave %d {gold.png}"));
        assert_eq!(s.lookup("missing", "ja"), None);
        assert!(!s.ensure("xx"), "unknown language is not fabricated");
    }

    #[test]
    fn lua_chunk_is_loadable_and_raw() {
        let mut s = fixture_store();
        s.ensure("en");
        let mut chunk = String::from("return {");
        for (k, v) in &s.tables["en"] {
            chunk.push('[');
            lua_quote(&mut chunk, k);
            chunk.push_str("]=");
            lua_quote(&mut chunk, v);
            chunk.push(',');
        }
        chunk.push('}');
        let mut lua = crate::lua_vm::Lua::new().unwrap();
        let got = lua
            .eval(&format!(
                "local t = (load({:?}))(); return t['fmt'] .. '|' .. tostring(t['nope'])",
                chunk
            ))
            .unwrap();
        assert_eq!(got, "Wave %d {gold.png}|nil");
    }

    #[test]
    fn lua_quote_preserves_utf8_bytes() {
        let value = "게임 시작 — 設定\n\"quoted\" \\ path";
        let mut quoted = String::new();
        lua_quote(&mut quoted, value);
        assert!(
            quoted.bytes().all(|b| b.is_ascii()),
            "chunk literals must be pure ASCII byte escapes"
        );
        let mut lua = crate::lua_vm::Lua::new().unwrap();
        let got = lua.eval(&format!("return {quoted}")).unwrap();
        assert_eq!(got, value);
    }

    /// Fixed-key parity sweep against the original bytecode module, executed
    /// under the same embedded LuaJIT VM the engine ships.
    #[test]
    fn parity_sweep_gettext() {
        let root = PathBuf::from(r"D:\NativePort2\Slotbound\port\game");
        if !root.join("src/data/language.lua").exists() {
            eprintln!("PARITY skipped: game root not present");
            return;
        }
        let mut lua = crate::lua_vm::Lua::new().unwrap();
        crate::love_api::install(&mut lua, &root).unwrap();
        let orig = root
            .join("src/data/language.lua")
            .to_string_lossy()
            .replace('\\', "/");
        lua.eval(&format!("ORIG_LANG = assert(loadfile('{orig}'))()")).unwrap();
        lua.eval("SHIM_LANG = require('src.data.language')").unwrap();

        let keys = [
            "settings_title",
            "menu_start",
            "menu_play",
            "wave_label_fmt",
            "duration_waves_fmt",
            "upgrade_startgold2_desc",
            "imprint_absorb_stat_fmt",
            "spawn_chance_fmt",
            "stone.desc.GalaxyStone",
            "enemy.name.공허 기사",
            "quest_status_complete",
            "does_not_exist",
        ];
        let langs = ["ko", "en", "ja", "zh", "zh-Hant", "fr", "it", "de", "es", "ru", "pl", "pt", "tr"];
        let mut total = 0usize;
        let mut mismatches: Vec<String> = Vec::new();
        for lang in langs {
            for key in keys {
                let a = lua
                    .eval(&format!("return ORIG_LANG.getText({key:?}, {lang:?})"))
                    .unwrap();
                let b = lua
                    .eval(&format!("return SHIM_LANG.getText({key:?}, {lang:?})"))
                    .unwrap();
                total += 1;
                if a != b {
                    mismatches.push(format!("lang={lang} key={key} orig={a:?} shim={b:?}"));
                }
            }
        }
        println!("PARITY getText: {}/{} matches", total - mismatches.len(), total);
        for m in &mismatches {
            println!("MISMATCH {m}");
        }
        assert!(mismatches.is_empty(), "getText parity failures: {mismatches:?}");

        // Direct T[lang][key] reads plus two helpers exercise the lazy real
        // Lua tables the shim materialises for non-ko languages.
        let mut direct_total = 0usize;
        let mut direct_mism: Vec<String> = Vec::new();
        for lang in langs {
            for key in ["menu_start", "settings_title", "stone.desc.GalaxyStone"] {
                let expr = |m: &str| {
                    format!("local t={m}[{lang:?}]; return tostring(t and t[{key:?}])")
                };
                let a = lua.eval(&expr("ORIG_LANG")).unwrap();
                let b = lua.eval(&expr("SHIM_LANG")).unwrap();
                direct_total += 1;
                if a != b {
                    direct_mism.push(format!("direct lang={lang} key={key} orig={a:?} shim={b:?}"));
                }
            }
            let a = lua
                .eval(&format!("return ORIG_LANG.translateUnitName('수호 골렘', {lang:?})"))
                .unwrap();
            let b = lua
                .eval(&format!("return SHIM_LANG.translateUnitName('수호 골렘', {lang:?})"))
                .unwrap();
            direct_total += 1;
            if a != b {
                direct_mism.push(format!("unitName lang={lang} orig={a:?} shim={b:?}"));
            }
        }
        println!(
            "PARITY direct-table/helpers: {}/{} matches",
            direct_total - direct_mism.len(),
            direct_total
        );
        for m in &direct_mism {
            println!("MISMATCH {m}");
        }
        assert!(direct_mism.is_empty(), "direct-table parity failures: {direct_mism:?}");
    }
}
