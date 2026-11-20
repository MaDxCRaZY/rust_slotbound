param(
  [int]$Segments = 4,
  [int]$Seconds = 165,
  [string]$Out = 'D:\NativePort2\Slotbound\port\out\slotbound_gameplay_10min.mp4'
)
$ErrorActionPreference = 'Stop'
$outDir = 'D:\NativePort2\Slotbound\port\out'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$deviceDir = '/sdcard/slotbound_record'
adb shell "mkdir -p $deviceDir" | Out-Null

function Invoke-GameplayInput([int]$duration) {
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $i = 0
  while ($sw.Elapsed.TotalSeconds -lt $duration) {
    $i++
    # Lever / spin button (slot machine handle)
    adb shell input tap 800 688 2>&1 | Out-Null
    if ($i % 7 -eq 0) {
      # Dismiss relic/shop modal (Back) if one is open
      adb shell input tap 1254 1504 2>&1 | Out-Null
    }
    if ($i % 11 -eq 0) {
      # Interact with battlefield
      adb shell input tap 1400 1050 2>&1 | Out-Null
    }
    if ($i % 13 -eq 0) {
      # Speed / next-wave control
      adb shell input tap 2422 496 2>&1 | Out-Null
    }
    Start-Sleep -Milliseconds 4200
  }
  $sw.Stop()
}

$parts = @()
for ($s = 1; $s -le $Segments; $s++) {
  $remote = "$deviceDir/part$s.mp4"
  $local = Join-Path $outDir "part$s.mp4"
  Write-Output "SEGMENT $s/$Segments - starting screenrecord ($Seconds s)"
  adb shell "rm -f $remote" | Out-Null
  $proc = Start-Process -FilePath 'adb' -ArgumentList @('shell', "screenrecord --size 1280x720 --bit-rate 6000000 --time-limit $Seconds $remote") -PassThru -NoNewWindow
  Start-Sleep -Seconds 2
  Invoke-GameplayInput ($Seconds - 6)
  Write-Output "SEGMENT $s - waiting for recorder to finalize"
  $proc | Wait-Process -Timeout ($Seconds + 30) -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 2
  adb pull $remote $local | Out-Null
  if (-not (Test-Path $local)) { throw "Segment $s was not pulled" }
  $len = (Get-Item $local).Length
  Write-Output ("SEGMENT $s - pulled {0:N1} MB" -f ($len/1MB))
  $parts += $local
}

$list = Join-Path $outDir 'concat.txt'
$parts | ForEach-Object { "file '$($_.Replace('\','/'))'" } | Set-Content $list -Encoding ASCII
Write-Output "Concatenating $($parts.Count) segments"
& ffmpeg -y -f concat -safe 0 -i $list -c copy $Out 2>&1 | Select-Object -Last 4
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg concat failed' }
$dur = & ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 $Out
Write-Output "FINAL: $Out"
Write-Output ("FINAL SIZE: {0:N1} MB, DURATION: {1} s" -f ((Get-Item $Out).Length/1MB), $dur)
