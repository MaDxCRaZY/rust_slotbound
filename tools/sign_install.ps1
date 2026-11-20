param([string]$ApkPath = "")
$ErrorActionPreference = 'Stop'
$root = if ($env:LOVE_ANDROID_DIR) { $env:LOVE_ANDROID_DIR } else { Join-Path (Split-Path $PSScriptRoot -Parent) 'love-android' }
if (-not $ApkPath) {
  $candidates = Get-ChildItem "$root\app\build\outputs\apk" -Recurse -Filter '*.apk' -ErrorAction SilentlyContinue
  $apk = $candidates | Where-Object { $_.Name -notmatch 'unsigned' } | Select-Object -First 1
  if (-not $apk) { $apk = $candidates | Select-Object -First 1 }
  if (-not $apk) { throw 'No APK found' }
  $ApkPath = $apk.FullName
}
Write-Output "Source APK: $ApkPath"
$outDir = if ($env:SLOTBOUND_OUT_DIR) { $env:SLOTBOUND_OUT_DIR } else { Join-Path (Split-Path $PSScriptRoot -Parent) 'out' }
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$aligned = Join-Path $outDir 'slotbound-aligned.apk'
$signed = Join-Path $outDir 'Slotbound-arm64-release.apk'
$sdk = $env:ANDROID_SDK_ROOT
if (-not $sdk) { $sdk = $env:ANDROID_HOME }
if (-not $sdk) { throw 'Set ANDROID_SDK_ROOT (or ANDROID_HOME)' }
$bt = Get-ChildItem (Join-Path $sdk 'build-tools') -Directory | Sort-Object Name -Descending | Select-Object -First 1
$zipalign = Join-Path $bt.FullName 'zipalign.exe'
$apksigner = Join-Path $bt.FullName 'apksigner.bat'
foreach ($f in @($aligned, $signed)) { if (Test-Path $f) { Remove-Item $f -Force } }
& $zipalign -f -p 4 $ApkPath $aligned
if ($LASTEXITCODE -ne 0) { throw 'zipalign failed' }
$keystore = $env:SLOTBOUND_KEYSTORE
$ksPass = $env:SLOTBOUND_KS_PASS
if (-not $keystore -or -not $ksPass) { throw 'Set SLOTBOUND_KEYSTORE and SLOTBOUND_KS_PASS' }
& $apksigner sign --ks $keystore --ks-pass "pass:$ksPass" --key-pass "pass:$ksPass" --v1-signing-enabled true --v2-signing-enabled true --out $signed $aligned
if ($LASTEXITCODE -ne 0) { throw 'apksigner failed' }
& $apksigner verify --verbose $signed
Write-Output "Signed APK: $signed ({0:N1} MB)" -f ((Get-Item $signed).Length/1MB)
adb install -r -t $signed
