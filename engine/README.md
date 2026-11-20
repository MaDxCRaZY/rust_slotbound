# slotbound-engine

Rust cdylib / NativeActivity host. See the repository root `HOW-TO-COMPILE.md`
for the full prerequisite list and exact build commands.

`build.rs` finds the vendored LuaJIT archives in `../third_party/luajit/`
automatically. Override with `SLOTBOUND_LUAJIT_LIB_DIR` / `_LIB_NAME` only if
your toolchain needs different archives.

`.cargo/config.toml` intentionally contains no absolute toolchain paths; set
`CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER`, `_AR` and `_RUSTFLAGS` in the
environment before cross-building (documented in `HOW-TO-COMPILE.md`).
