// SBDAT008 container extractor for Slotbound.
//
// Format reverse-engineered from Slotbound.exe (sha256 2650c2ed...4cca)
// via REA/Ghidra 12.1.4 corpus (Slotbound_analysis/decompiled/functions/):
//   0x140001fe0  bootstrap: header/trailer validation + master key derivation
//   0x140003810  index parser (HMAC "slotbound:index:v6", AES-256-GCM, SBIDX006)
//   0x1400040a0  file reader  (HMAC "slotbound:file:v6", per-entry AES-256-GCM)
//   0x140001c70  BCrypt SHA-256(data1||data2)
//   0x140001980  BCrypt AES-256-GCM decrypt (nonce 12B, tag 16B, aad)
//   0x140006a10  HMAC-SHA-256 (software, ipad/opad)
//
// Layout (all little-endian):
//   Header 0x54:  magic "SBDAT008" | u64 exeSize | u64 payloadSize P | salt[32]
//                 | nonce[12] | tag[16] | u32 indexLen
//   indexCt    = dat[0x58 : 0x58+indexLen]
//   blobRegion = dat[0x58+indexLen : 0x54+P]     (length P - indexLen - 4)
//   trailer    = dat[0x54+P : 0x54+P+0x38] == header[0:0x38]
//   masterKey  = SHA256( g12(32) || SHA256(exe)(32) || salt(32) || g3(32) )
//   indexPt    = AES256GCM_Dec(HMAC(mk,"slotbound:index:v6"), nonce, ct, tag,
//                              aad = header[0:0x38] || u32le(indexLen))
//   indexPt    = "SBIDX006" | u32 fileCount | u32 mustBe0
//              | entries... | 32B sha256(blobRegion)
//   entry      = u16 nameLen | name | u64 blobOff | u64 blobSize | nonce[12]
//              | expectedSHA256[32]     (total = nameLen + 0x3e)
//   fileKey    = HMAC(mk, "slotbound:file:v6" || rawEntryBytes)
//   plain      = AES256GCM_Dec(fileKey, entry.nonce, ct=blob[16:16+size],
//                               tag=blob[0:16], aad=rawEntryBytes)
//
// Usage: node sbdat_extract.js <Slotbound.exe> <Slotbound.dat> <outDir>

"use strict";
const crypto = require("crypto");
const fs = require("fs");
const path = require("path");

const [exePath, datPath, outDir] = process.argv.slice(2);
if (!exePath || !datPath || !outDir) {
  console.error("usage: node sbdat_extract.js <exe> <dat> <outDir>");
  process.exit(2);
}

// Key-derivation constants embedded in Slotbound.exe .data
// (VA 0x140022008 / 0x140022028 XOR pair, VA 0x140022048; raw offsets 0x20808/28/48)
const G12 = Buffer.from(
  "1333bdd881807f1a6c14223ec9320f59bd94e613e2dccb03f5345cf7f5d48260", "hex");
const G3 = Buffer.from(
  "08dbee3158c9a3460f52135dd4594718986a5d74e5104396aee01aae92157e94", "hex");

const exe = fs.readFileSync(exePath);
const dat = fs.readFileSync(datPath);

function sha256(b) { return crypto.createHash("sha256").update(b).digest(); }
function hmac(key, ...parts) {
  const h = crypto.createHmac("sha256", key);
  for (const p of parts) h.update(p);
  return h.digest();
}
function gcmDecrypt(key, nonce, ct, tag, aad) {
  const d = crypto.createDecipheriv("aes-256-gcm", key, nonce);
  d.setAuthTag(tag);
  if (aad && aad.length) d.setAAD(aad);
  return Buffer.concat([d.update(ct), d.final()]); // throws if tag invalid
}

// ---- header ----
const magic = dat.subarray(0, 8).toString("latin1");
if (magic !== "SBDAT008") throw new Error(`bad magic: ${magic}`);
const exeSize = dat.readBigUInt64LE(8);
const P = dat.readBigUInt64LE(0x10);
const salt = dat.subarray(0x18, 0x38);
const indexNonce = dat.subarray(0x38, 0x44);
const indexTag = dat.subarray(0x44, 0x54);
const indexLen = dat.readUInt32LE(0x54);
const trailer = dat.subarray(dat.length - 0x38);
const header56 = dat.subarray(0, 0x38);

if (exeSize !== BigInt(exe.length))
  throw new Error(`exe size mismatch: dat wants ${exeSize}, got ${exe.length}`);
if (BigInt(dat.length) !== P + 0x8cn)
  throw new Error(`dat size mismatch: ${dat.length} != ${P} + 140`);
if (!header56.equals(trailer)) throw new Error("trailer != header[0:0x38]");

console.log(`header ok: exeSize=${exeSize} P=${P} indexLen=${indexLen} ` +
            `datSize=${dat.length}`);

// ---- master key ----
const exeSHA = sha256(exe);
const masterKey = sha256(Buffer.concat([G12, exeSHA, salt, G3]));

// ---- index ----
const idxLenBuf = Buffer.alloc(4);
idxLenBuf.writeUInt32LE(indexLen);
const indexAad = Buffer.concat([header56, idxLenBuf]);
const indexCt = dat.subarray(0x58, 0x58 + indexLen);
let index;
try {
  index = gcmDecrypt(hmac(masterKey, "slotbound:index:v6"), indexNonce,
                     indexCt, indexTag, indexAad);
} catch (e) {
  throw new Error("index GCM auth failed: " + e.message);
}
if (index.subarray(0, 8).toString("latin1") !== "SBIDX006")
  throw new Error(`index magic: ${index.subarray(0, 8).toString("latin1")}`);
const fileCount = index.readUInt32LE(8);
if (index.readUInt32LE(0xc) !== 0) throw new Error("index reserved != 0");
console.log(`index ok: SBIDX006 fileCount=${fileCount} indexLen=${indexLen}`);

// ---- entries ----
const entriesRegionEnd = indexLen - 0x20; // trailing 32B = blob digest
const blobDigest = index.subarray(indexLen - 0x20, indexLen);
const entries = [];
let off = 0x10;
let cursor = 0;
for (let i = 0; i < fileCount; i++) {
  if (off + 2 > entriesRegionEnd) throw new Error(`entry ${i}: truncated`);
  const nameLen = index.readUInt16LE(off);
  const entryLen = nameLen + 0x3e;
  if (off + entryLen > entriesRegionEnd)
    throw new Error(`entry ${i}: exceeds entries region`);
  const raw = index.subarray(off, off + entryLen);
  const name = index.subarray(off + 2, off + 2 + nameLen).toString("latin1");
  const meta = off + 2 + nameLen;
  const blobOff = Number(index.readBigUInt64LE(meta));
  const blobSize = Number(index.readBigUInt64LE(meta + 8));
  const nonce = index.subarray(meta + 0x10, meta + 0x1c);
  const want = index.subarray(meta + 0x1c, meta + 0x3c);
  if (i === 0) {
    if (name !== "@bootstrap")
      console.warn(`warn: first entry name = ${name} (expected @bootstrap)`);
  } else if (name <= entries[i - 1].name) {
    console.warn(`warn: entries not strictly ascending at ${name}`);
  }
  entries.push({ name, raw, blobOff, blobSize, nonce, want, start: off });
  cursor += blobSize + 16;
  off += entryLen;
}
if (off !== entriesRegionEnd)
  throw new Error(`entries end ${off} != ${entriesRegionEnd}`);

// ---- blob region ----
const blobBase = 0x58 + indexLen;
const blobLen = Number(P) - indexLen - 4;
const blobRegion = dat.subarray(blobBase, blobBase + blobLen);
const gotBlobDigest = sha256(blobRegion);
if (!gotBlobDigest.equals(blobDigest))
  throw new Error("blob region digest mismatch");
console.log(`blob region ok: base=0x${blobBase.toString(16)} len=${blobLen} ` +
            `consumed=${cursor}`);

// ---- per-file decrypt ----
fs.mkdirSync(outDir, { recursive: true });
const manifest = [];
let okCount = 0, badCount = 0;
for (const e of entries) {
  const rawEntry = index.subarray(e.start, e.start + (e.raw.length));
  const fileKey = hmac(masterKey, "slotbound:file:v6", rawEntry);
  const tag = blobRegion.subarray(e.blobOff, e.blobOff + 16);
  const ct = blobRegion.subarray(e.blobOff + 16, e.blobOff + 16 + e.blobSize);
  let pt = null, err = null;
  try {
    pt = gcmDecrypt(fileKey, e.nonce, ct, tag, rawEntry);
    const got = sha256(pt);
    if (!got.equals(e.want)) err = `sha256 mismatch got ${got.toString("hex")}`;
  } catch (ex) {
    err = "gcm: " + ex.message;
  }
  if (err) {
    // fallback hypothesis: HMAC over the name only
    try {
      const fk2 = hmac(masterKey, "slotbound:file:v6",
                       Buffer.from(e.name, "latin1"));
      const p2 = gcmDecrypt(fk2, e.nonce, ct, tag,
                            Buffer.from(e.name, "latin1"));
      if (sha256(p2).equals(e.want)) { pt = p2; err = null; }
    } catch (_) { /* keep first error */ }
  }
  const safe = e.name.replace(/[<>:"|?*\x00-\x1f]/g, "_").replace(/^\.+/, "_");
  const dest = path.join(outDir, safe);
  if (pt) {
    fs.mkdirSync(path.dirname(dest), { recursive: true });
    fs.writeFileSync(dest, pt);
    okCount++;
  } else {
    badCount++;
    console.error(`FAIL ${e.name}: ${err}`);
  }
  manifest.push({
    name: e.name, size: e.blobSize, blobOff: e.blobOff,
    nonce: e.nonce.toString("hex"), expectedSHA256: e.want.toString("hex"),
    status: pt ? "ok" : `failed: ${err}`,
  });
}
console.log(`extracted ${okCount}/${entries.length} files ` +
            `(${badCount} failed) -> ${outDir}`);
fs.writeFileSync(path.join(outDir, "_manifest.json"),
                 JSON.stringify({ masterKey: masterKey.toString("hex"),
                   entries: manifest }, null, 2));
console.log("manifest: " + path.join(outDir, "_manifest.json"));
