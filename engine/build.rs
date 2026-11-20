//! Link the LuaJIT static library.
//!
//! Prebuilt archives are vendored in `third_party/luajit/`, so a fresh checkout
//! links without any machine-specific setup:
//!
//!   Android arm64: ../third_party/luajit/android/arm64-v8a/libluajit.a
//!   Windows x64:   ../third_party/luajit/windows-x64/lua51.lib
//!
//! Override with SLOTBOUND_LUAJIT_LIB_DIR and (optionally)
//! SLOTBOUND_LUAJIT_LIB_NAME if your toolchain needs different archives.

fn main() {
    let target = std::env::var("CARGO_CFG_TARGET_ARCH").unwrap_or_default();
    let os = std::env::var("CARGO_CFG_TARGET_OS").unwrap_or_default();

    let (vendored, default_lib, kind) = if os == "android" && target == "aarch64" {
        ("../third_party/luajit/android/arm64-v8a", "luajit", "android")
    } else if os == "windows" && target == "x86_64" {
        ("../third_party/luajit/windows-x64", "lua51", "windows")
    } else {
        println!("cargo:warning=unsupported target {os}/{target}; Lua VM will not link");
        return;
    };

    let manifest = std::env::var("CARGO_MANIFEST_DIR").unwrap_or_else(|_| ".".to_string());
    let dir = std::env::var("SLOTBOUND_LUAJIT_LIB_DIR")
        .unwrap_or_else(|_| format!("{manifest}/{vendored}"));
    let lib = std::env::var("SLOTBOUND_LUAJIT_LIB_NAME").unwrap_or_else(|_| default_lib.to_string());

    println!("cargo:rustc-link-search=native={dir}");
    println!("cargo:rustc-link-lib=static={lib}");

    if kind == "android" {
        println!("cargo:rustc-link-search=native={dir}");
        println!("cargo:rustc-link-search=native={manifest}/../third_party/luajit/android/arm64-v8a");
    }
}
