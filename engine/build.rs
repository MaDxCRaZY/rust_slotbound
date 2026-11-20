//! Link the prebuilt LuaJIT static library.
//!
//! Nothing in this repo is machine-specific: the LuaJIT archive is supplied by
//! the environment so the same tree builds on any host/NDK combination.
//!
//!   Android arm64: SLOTBOUND_LUAJIT_LIB_DIR=<dir containing libluajit.a>
//!   Windows x64:   SLOTBOUND_LUAJIT_LIB_DIR=<dir containing lua51.lib>
//!
//! Optional overrides: SLOTBOUND_LUAJIT_LIB_NAME (default luajit / lua51).

fn main() {
    let target = std::env::var("CARGO_CFG_TARGET_ARCH").unwrap_or_default();
    let os = std::env::var("CARGO_CFG_TARGET_OS").unwrap_or_default();

    let (default_lib, kind) = if os == "android" && target == "aarch64" {
        ("luajit", "android")
    } else if os == "windows" && target == "x86_64" {
        ("lua51", "windows")
    } else {
        println!("cargo:warning=unsupported target {os}/{target}; Lua VM will not link");
        return;
    };

    let Ok(dir) = std::env::var("SLOTBOUND_LUAJIT_LIB_DIR") else {
        panic!(
            "SLOTBOUND_LUAJIT_LIB_DIR must point to the directory containing \
             lib{default_lib}.a ({kind} LuaJIT); see engine/README.md"
        );
    };
    let lib = std::env::var("SLOTBOUND_LUAJIT_LIB_NAME").unwrap_or_else(|_| default_lib.to_string());

    println!("cargo:rustc-link-search=native={dir}");
    println!("cargo:rustc-link-lib=static={lib}");
    // Optional: some toolchains need an unwind static archive on the link path.
    // The repo does not ship prebuilt binaries; drop one here locally if needed.
    if kind == "android" && std::path::Path::new("android-libs").is_dir() {
        println!("cargo:rustc-link-search=native=android-libs");
    }
}
