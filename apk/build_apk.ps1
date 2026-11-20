param([switch]$Install)

$ErrorActionPreference = 'Stop'

# All machine-specific locations come from the environment. Nothing below is
# tied to a particular checkout path or SDK installation.
$apkDir       = $PSScriptRoot
$repoRoot     = Split-Path $apkDir -Parent
$engineDir    = Join-Path $repoRoot 'engine'
$manifest     = Join-Path $apkDir 'AndroidManifest.xml'
$soPath       = Join-Path $engineDir 'target\aarch64-linux-android\release\libslotbound_engine.so'

$sdk          = $env:ANDROID_SDK_ROOT
if (-not $sdk) { $sdk = $env:ANDROID_HOME }
if (-not $sdk) { throw 'Set ANDROID_SDK_ROOT (or ANDROID_HOME) to your Android SDK directory' }
$buildTools   = if ($env:SLOTBOUND_BUILD_TOOLS) { $env:SLOTBOUND_BUILD_TOOLS } else { '36.0.0' }
$platform     = if ($env:SLOTBOUND_PLATFORM) { $env:SLOTBOUND_PLATFORM } else { 'android-34' }
$aapt2        = Join-Path $sdk "build-tools\$buildTools\aapt2.exe"
$androidJar   = Join-Path $sdk "platforms\$platform\android.jar"
$zipalign     = Join-Path $sdk "build-tools\$buildTools\zipalign.exe"
$apksigner    = Join-Path $sdk "build-tools\$buildTools\apksigner.bat"

$keystore     = $env:SLOTBOUND_KEYSTORE
$ksPass       = $env:SLOTBOUND_KS_PASS
if (-not $keystore -or -not $ksPass) {
    throw 'Set SLOTBOUND_KEYSTORE and SLOTBOUND_KS_PASS (signing key is not committed)'
}
$unsignedApk  = Join-Path $apkDir 'unsigned.apk'
$withLibApk   = Join-Path $apkDir 'withlib.apk'
$alignedApk   = Join-Path $apkDir 'aligned.apk'
$finalApk     = Join-Path $apkDir 'slotbound-engine-arm64.apk'

if (-not (Test-Path $soPath)) { throw "Native lib missing: $soPath (build the cdylib first)" }
$soHash = (Get-FileHash $soPath -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Output "native_lib=$soPath"
Write-Output "native_lib_size=$((Get-Item $soPath).Length) sha256=$soHash"

# 1. Compile the manifest into a signed-ready base APK skeleton.
Write-Output "`n[aapt2 link]"
& $aapt2 link --manifest $manifest -I $androidJar -o $unsignedApk `
    --min-sdk-version 21 --target-sdk-version 34 --version-code 1 --version-name 0.1.0
if ($LASTEXITCODE -ne 0) { throw 'aapt2 link failed' }

# 2. Insert the native library UNCOMPRESSED (required for extractNativeLibs=false
#    on API 24+). zipalign -p below makes it page-aligned in-place.
Copy-Item $unsignedApk $withLibApk -Force
Write-Output "`n[insert lib/arm64-v8a/libslotbound_engine.so]"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open($withLibApk, [System.IO.Compression.ZipArchiveMode]::Update)
try {
    $entry = $zip.CreateEntry('lib/arm64-v8a/libslotbound_engine.so',
        [System.IO.Compression.CompressionLevel]::NoCompression)
    $dest = $entry.Open()
    try {
        $bytes = [System.IO.File]::ReadAllBytes($soPath)
        $dest.Write($bytes, 0, $bytes.Length)
    } finally { $dest.Dispose() }
} finally { $zip.Dispose() }
Write-Output "inserted $((Get-Item $withLibApk).Length) bytes"

# 3. Align and sign with the existing release key.
Write-Output "`n[zipalign -f -p 4]"
& $zipalign -f -p 4 $withLibApk $alignedApk
if ($LASTEXITCODE -ne 0) { throw 'zipalign failed' }

Write-Output "`n[apksigner sign]"
& $apksigner sign --ks $keystore --ks-pass "pass:$ksPass" --key-pass "pass:$ksPass" `
    --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true `
    --out $finalApk $alignedApk
if ($LASTEXITCODE -ne 0) { throw 'apksigner failed' }

Write-Output "`n[apksigner verify --verbose]"
& $apksigner verify --verbose $finalApk
if ($LASTEXITCODE -ne 0) { throw 'apksigner verify failed' }

Write-Output "`n[aapt2 dump badging]"
& $aapt2 dump badging $finalApk | Select-Object -First 6

$finalHash = (Get-FileHash $finalApk -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Output "`nfinal_apk=$finalApk"
Write-Output "final_apk_size=$((Get-Item $finalApk).Length) sha256=$finalHash"

if ($Install) {
    Write-Output "`n[adb install -r -t]"
    & adb install -r -t $finalApk
    if ($LASTEXITCODE -ne 0) { throw 'adb install failed' }
}
