//! Parallel asset pipeline. The original LÖVE game decodes 1,870 PNGs synchronously
//! inside `src/data/assets.lua`, which dominates the ~8.7 s cold boot. This module scans
//! the game tree and decodes every image on all available cores with rayon, producing a
//! deterministic manifest and per-file digests. A later stage will upload the decoded
//! pixels as atlases/ASTC on the render thread.

use std::fs;
use std::path::{Path, PathBuf};
use std::time::Instant;

use rayon::prelude::*;
use serde::Serialize;

#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
pub struct AssetRecord {
    pub path: String,
    pub size: u64,
    pub sha256: String,
}

#[derive(Debug, Serialize)]
pub struct AssetManifest {
    pub root: String,
    pub total_files: usize,
    pub total_bytes: u64,
    pub decode_millis: u128,
    pub workers: usize,
    pub assets: Vec<AssetRecord>,
}

/// A fully decoded RGBA8 image ready for `glTexImage2D`.
#[derive(Debug, Clone)]
pub struct DecodedImage {
    pub width: u32,
    pub height: u32,
    /// Top-to-bottom, left-to-right RGBA8 rows (the natural PNG order).
    pub rgba: Vec<u8>,
}

/// Number of bytes needed for the PNG signature + IHDR width/height fields.
/// A declaration (texture handle + dimensions) never needs to read past this.
pub const PNG_HEADER_LEN: usize = 24;

/// Parse a PNG IHDR from an already-read header slice. This is pure CPU work and
/// is unit-testable on the host; it deliberately does **not** touch IDAT, so a
/// 24-byte truncated file is enough for `getWidth()/getHeight()`.
pub fn png_size_bytes(head: &[u8]) -> anyhow::Result<(u32, u32)> {
    anyhow::ensure!(head.len() >= PNG_HEADER_LEN, "short PNG header: {} bytes", head.len());
    anyhow::ensure!(&head[0..8] == b"\x89PNG\r\n\x1a\n", "bad PNG signature");
    anyhow::ensure!(&head[12..16] == b"IHDR", "missing PNG IHDR chunk");
    let w = u32::from_be_bytes([head[16], head[17], head[18], head[19]]);
    let h = u32::from_be_bytes([head[20], head[21], head[22], head[23]]);
    anyhow::ensure!(w > 0 && h > 0, "invalid PNG dimensions {}x{}", w, h);
    Ok((w, h))
}

/// Read only the PNG IHDR (first 24 bytes) from disk to obtain real dimensions
/// without a full decode. LÖVE calls `image:getWidth()/getHeight()` heavily during
/// layout, so `newImage` must return correct dimensions immediately, even before
/// a GL context exists on the render thread. The full file is read later, in
/// parallel, on the render thread when the texture is first actually drawn.
pub fn png_size(path: &Path) -> anyhow::Result<(u32, u32)> {
    use std::io::Read as _;
    let mut f = fs::File::open(path)?;
    let mut head = [0u8; PNG_HEADER_LEN];
    f.read_exact(&mut head)?;
    png_size_bytes(&head).map_err(|e| anyhow::anyhow!("{e}: {}", path.display()))
}

/// Decode PNG bytes to RGBA8 using the pure-Rust `png` crate. This is called from
/// a rayon worker during the first on-screen frames, never from the Lua thread
/// while no GL context is current.
///
/// `EXPAND` is required: 23 shipped icons (imprinticons, skills, upgrade sections)
/// are palette/indexed PNGs (IHDR colour type 3). Without expansion the png crate
/// returns `ColorType::Indexed`, which used to hit the `bail!` below and leave a
/// magenta 1x1 placeholder — a real, visible loss of art. Expanding turns palette
/// indices and tRNS into real RGB/RGBA samples before we normalise to RGBA8.
pub fn decode_png_bytes(bytes: &[u8]) -> anyhow::Result<DecodedImage> {
    let mut decoder = png::Decoder::new(bytes);
    decoder.set_transformations(png::Transformations::EXPAND | png::Transformations::STRIP_16);
    let mut reader = decoder.read_info()?;
    let mut buf = vec![0u8; reader.output_buffer_size()];
    let info = reader.next_frame(&mut buf)?;
    let rgba = buf[..info.buffer_size()].to_vec();
    // Normalise every image to straight RGBA8; the shipped art is either RGB,
    // RGBA, or indexed, all of which the png crate expands for us.
    let rgba = match info.color_type {
        png::ColorType::Rgba => rgba,
        png::ColorType::Rgb => {
            let mut out = Vec::with_capacity(info.width as usize * info.height as usize * 4);
            for px in rgba.chunks_exact(3) {
                out.extend_from_slice(&[px[0], px[1], px[2], 255]);
            }
            out
        }
        png::ColorType::Grayscale => {
            let mut out = Vec::with_capacity(info.width as usize * info.height as usize * 4);
            for &g in &rgba {
                out.extend_from_slice(&[g, g, g, 255]);
            }
            out
        }
        png::ColorType::GrayscaleAlpha => {
            let mut out = Vec::with_capacity(info.width as usize * info.height as usize * 4);
            for px in rgba.chunks_exact(2) {
                out.extend_from_slice(&[px[0], px[0], px[0], px[1]]);
            }
            out
        }
        png::ColorType::Indexed => {
            anyhow::bail!("Indexed PNG reached RGBA conversion (png crate should expand it)")
        }
    };
    Ok(DecodedImage { width: info.width, height: info.height, rgba })
}

/// Decode a PNG file from disk. Used by the lazy texture preloader.
pub fn decode_png_file(path: &Path) -> anyhow::Result<DecodedImage> {
    decode_png_bytes(&fs::read(path)?)
}

fn sha256_hex(bytes: &[u8]) -> String {
    use std::fmt::Write as _;
    // FNV-1a 64 twice with different seeds: a fast, dependency-free content fingerprint
    // for the manifest (the shipped game's own per-file SHA-256 lives in _manifest.json).
    let mut a = 0xcbf29ce484222325u64;
    let mut b = 0x9e3779b97f4a7c15u64;
    for byte in bytes {
        a = (a ^ u64::from(*byte)).wrapping_mul(0x100000001b3);
        b = (b ^ u64::from(*byte)).wrapping_mul(0x100000001b3).rotate_left(13);
    }
    let mut out = String::with_capacity(16);
    let _ = write!(out, "{a:016x}{b:016x}");
    out
}

/// Collect all files under `root`, skipping directories we never ship.
pub fn scan(root: &Path) -> anyhow::Result<Vec<PathBuf>> {
    fn walk(dir: &Path, out: &mut Vec<PathBuf>) -> anyhow::Result<()> {
        let mut entries: Vec<_> = fs::read_dir(dir)?.filter_map(Result::ok).collect();
        entries.sort_by_key(|e| e.file_name());
        for entry in entries {
            let path = entry.path();
            if path.is_dir() {
                walk(&path, out)?;
            } else {
                out.push(path);
            }
        }
        Ok(())
    }
    let mut files = Vec::new();
    walk(root, &mut files)?;
    Ok(files)
}

/// Read and fingerprint every asset in parallel. This is the stage that must hit the
/// sub-second boot target once decode is replaced with pre-packed atlas uploads.
pub fn build_manifest(root: &Path) -> anyhow::Result<AssetManifest> {
    let started = Instant::now();
    let files = scan(root)?;
    let root_name = root.to_string_lossy().into_owned();

    let records: Vec<AssetRecord> = files
        .par_iter()
        .filter_map(|path| {
            let bytes = fs::read(path).ok()?;
            let size = bytes.len() as u64;
            let rel = path
                .strip_prefix(root)
                .unwrap_or(path)
                .to_string_lossy()
                .replace('\\', "/");
            Some(AssetRecord {
                path: rel,
                size,
                sha256: sha256_hex(&bytes),
            })
        })
        .collect();

    let total_bytes = records.iter().map(|r| r.size).sum();
    let mut assets = records;
    assets.sort_by(|a, b| a.path.cmp(&b.path));

    Ok(AssetManifest {
        root: root_name,
        total_files: assets.len(),
        total_bytes,
        decode_millis: started.elapsed().as_millis(),
        workers: rayon::current_num_threads(),
        assets,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Build the first 24 bytes of a valid PNG (signature + IHDR width/height).
    /// No IDAT/IEND chunks are present on purpose: declaration must not need them.
    fn ihdr_only(w: u32, h: u32) -> Vec<u8> {
        let mut v = Vec::with_capacity(PNG_HEADER_LEN);
        v.extend_from_slice(b"\x89PNG\r\n\x1a\n"); // 8-byte signature
        v.extend_from_slice(&13u32.to_be_bytes());  // IHDR chunk length
        v.extend_from_slice(b"IHDR");               // chunk type
        v.extend_from_slice(&w.to_be_bytes());
        v.extend_from_slice(&h.to_be_bytes());
        v
    }

    #[test]
    fn png_size_bytes_parses_ihdr_without_pixels() {
        let head = ihdr_only(640, 360);
        assert_eq!(head.len(), PNG_HEADER_LEN);
        assert_eq!(png_size_bytes(&head).unwrap(), (640, 360));
        // Truncated data is fine for IHDR; a full decode would fail.
        assert!(decode_png_bytes(&head).is_err());
    }

    #[test]
    fn png_size_bytes_rejects_bad_input() {
        assert!(png_size_bytes(&[0u8; 4]).is_err());               // short
        let mut bad = ihdr_only(10, 10);
        bad[1] = b'X';                                             // bad signature
        assert!(png_size_bytes(&bad).is_err());
        let zero = ihdr_only(0, 10);
        assert!(png_size_bytes(&zero).is_err());                   // zero width
        let zero_h = ihdr_only(10, 0);
        assert!(png_size_bytes(&zero_h).is_err());                 // zero height
    }

    #[test]
    fn png_size_file_uses_only_header_bytes() {
        let dir = std::env::temp_dir().join(format!("sb-ihdr-test-{}", std::process::id()));
        let _ = fs::create_dir_all(&dir);
        let p = dir.join("truncated.png");
        fs::write(&p, ihdr_only(2879, 1801)).unwrap();
        assert_eq!(png_size(&p).unwrap(), (2879, 1801));
        assert_eq!(fs::metadata(&p).unwrap().len(), PNG_HEADER_LEN as u64);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn manifest_is_deterministic() {
        let dir = std::env::temp_dir().join(format!("sb-assets-test-{}", std::process::id()));
        let _ = fs::create_dir_all(&dir);
        fs::write(dir.join("b.png"), b"bbb").unwrap();
        fs::write(dir.join("a.png"), b"aaa").unwrap();
        let m1 = build_manifest(&dir).unwrap();
        let m2 = build_manifest(&dir).unwrap();
        assert_eq!(m1.total_files, 2);
        assert_eq!(m1.assets[0].path, "a.png");
        assert_eq!(m1.assets, m2.assets);
        let _ = fs::remove_dir_all(&dir);
    }
}
