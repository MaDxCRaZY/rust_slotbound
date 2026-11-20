//! Minimal LuaJIT C-API binding. The original game bytecode and Lua modules run inside
//! this VM, hosted natively by the Rust engine.

use std::ffi::{CStr, CString};
use std::os::raw::{c_char, c_int};

#[repr(C)]
pub struct lua_State {
    _private: [u8; 0],
}

#[cfg_attr(target_os = "android", link(name = "luajit", kind = "static"))]
#[cfg_attr(not(target_os = "android"), link(name = "lua51", kind = "static"))]
unsafe extern "C" {
    fn luaL_newstate() -> *mut lua_State;
    fn luaL_openlibs(state: *mut lua_State);
    fn lua_close(state: *mut lua_State);
    fn luaL_loadstring(state: *mut lua_State, script: *const c_char) -> c_int;
    fn lua_pcall(state: *mut lua_State, nargs: c_int, nresults: c_int, errfunc: c_int) -> c_int;
    fn lua_tolstring(state: *mut lua_State, index: c_int, len: *mut usize) -> *const c_char;
    fn lua_tointeger(state: *mut lua_State, index: c_int) -> i64;
    fn lua_settop(state: *mut lua_State, index: c_int);
}

pub struct Lua {
    state: *mut lua_State,
}

impl Lua {
    pub fn new() -> anyhow::Result<Self> {
        // SAFETY: LuaJIT allocates a fresh state; no other state is touched.
        let state = unsafe { luaL_newstate() };
        if state.is_null() {
            anyhow::bail!("luaL_newstate failed");
        }
        // SAFETY: state is valid and exclusive.
        unsafe { luaL_openlibs(state) };
        Ok(Self { state })
    }

    /// Execute a chunk and return the first result as a string (or an error message).
    pub fn eval(&mut self, script: &str) -> anyhow::Result<String> {
        let script = CString::new(script)?;
        // SAFETY: script is NUL-terminated and lives for the call.
        let status = unsafe { luaL_loadstring(self.state, script.as_ptr()) };
        if status != 0 {
            return Err(self.error("load"));
        }
        // SAFETY: one function on the stack, no arguments, no message handler.
        let status = unsafe { lua_pcall(self.state, 0, 1, 0) };
        if status != 0 {
            return Err(self.error("run"));
        }
        let mut len = 0usize;
        // SAFETY: result at index -1 is the only value on the stack.
        let ptr = unsafe { lua_tolstring(self.state, -1, &mut len) };
        let out = if ptr.is_null() {
            // SAFETY: numeric fallback for non-string results.
            unsafe { lua_tointeger(self.state, -1) }.to_string()
        } else {
            // SAFETY: Lua returns a NUL-terminated buffer of `len` bytes.
            unsafe { CStr::from_ptr(ptr) }
                .to_string_lossy()
                .into_owned()
        };
        // SAFETY: pop the result.
        unsafe { lua_settop(self.state, 0) };
        Ok(out)
    }

    fn error(&mut self, stage: &str) -> anyhow::Error {
        let mut len = 0usize;
        // SAFETY: error object is at -1 after a failed load/call.
        let ptr = unsafe { lua_tolstring(self.state, -1, &mut len) };
        let text = if ptr.is_null() {
            "unknown Lua error".to_string()
        } else {
            // SAFETY: NUL-terminated error string from Lua.
            unsafe { CStr::from_ptr(ptr) }.to_string_lossy().into_owned()
        };
        // SAFETY: clear the error object.
        unsafe { lua_settop(self.state, 0) };
        anyhow::anyhow!("lua {stage}: {text}")
    }
}

impl Drop for Lua {
    fn drop(&mut self) {
        // SAFETY: state is exclusive to this instance.
        unsafe { lua_close(self.state) };
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn embeds_luajit() {
        let mut lua = Lua::new().unwrap();
        assert_eq!(lua.eval("return 6 * 7").unwrap(), "42");
        assert_eq!(lua.eval("return 'SlotBound'").unwrap(), "SlotBound");
        assert!(lua.eval("error('boom')").is_err());
    }
}
