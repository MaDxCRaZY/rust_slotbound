# slotbound-engine

Rust cdylib / NativeActivity host. See the repository root `README.md` for the
full environment setup and build commands.

`build.rs` requires `SLOTBOUND_LUAJIT_LIB_DIR` to point at a directory holding
the LuaJIT static archive (`libluajit.a` for Android arm64, `lua51.lib` for
Windows x64). Optional `SLOTBOUND_LUAJIT_LIB_NAME` overrides the archive stem.

`.cargo/config.toml` intentionally contains no absolute toolchain paths; set
`CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER`, `_AR` and `_RUSTFLAGS` in the
environment before cross-building.
