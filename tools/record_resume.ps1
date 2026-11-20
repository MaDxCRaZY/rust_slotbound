param([int]$Start = 2, [int]$Segments = 4, [int]$Seconds = 165, [string]$Out = 'D:\NativePort2\Slotbound\port\out\slotbound_gameplay_10min.mp4')
$ErrorActionPreference = 'Continue'
$outDir = 'D:\NativePort2\Slotbound\port\out'
$deviceDir = '/sdcard/slotbound_record'

function Invoke-GameplayInput([int]$duration) {
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $i = 0
  while ($sw.Elapsed.TotalSeconds -lt $duration) {
    $i++
    & adb shell input tap 800 688 2>$null
    if ($i % 7 -eq 0) { & adb shell input tap 1254 1504 2>$null }
    if ($i % 11 -eq 0) { & adb shell input tap 1400 1050 2>$null }
    if ($i % 13 -eq 0) { & adb shell input tap 2422 496 2>$null }
    Start-Sleep -Milliseconds 4200
  }
  $sw.Stop()
}

for ($s = $Start; $s -le $Segments; $s++) {
  $remote = "$deviceDir/part$s.mp4"
  $local = Join-Path $outDir "part$s.mp4"
  Write-Output "SEGMENT $s - recording"
  & adb shell "rm -f $remote" 2>$null
  $proc = Start-Process -FilePath 'adb' -ArgumentList @('shell', "screenrecord --size 1280x720 --bit-rate 6000000 --time-limit $Seconds $remote") -PassThru -NoNewWindow
  Start-Sleep -Seconds 2
  Invoke-GameplayInput ($Seconds - 6)
  $proc | Wait-Process -Timeout ($Seconds + 30) -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 2
  & adb pull $remote $local 2>$null | Out-Null
  if (-not (Test-Path $local)) { Write-Output "SEGMENT $s FAILED"; continue }
  Write-Output ("SEGMENT $s - {0:N1} MB" -f ((Get-Item $local).Length/1MB))
}

$parts = @()
for ($s = 1; $s -le $Segments; $s++) {
  $p = Join-Path $outDir "part$s.mp4"
  if (Test-Path $p) { $parts += $p }
}
Write-Output "parts: $($parts.Count)"
$list = Join-Path $outDir 'concat.txt'
$parts | ForEach-Object { "file '$($_.Replace('\','/'))'" } | Set-Content $list -Encoding ASCII
& ffmpeg -y -f concat -safe 0 -i $list -c copy $Out 2>&1 | Select-Object -Last 4
$dur = & ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 $Out
Write-Output "FINAL $Out"
Write-Output ("SIZE {0:N1} MB DURATION {1} s" -f ((Get-Item $Out).Length/1MB), $dur)
