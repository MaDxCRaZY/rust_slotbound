param(
  [int]$Segments = 4,
  [int]$Seconds = 165,
  [string]$Out = 'D:\NativePort2\Slotbound\port\out\slotbound_gameplay_10min.mp4'
)
$ErrorActionPreference = 'Stop'
$deviceDir = '/sdcard/slotbound_record'
adb shell "mkdir -p $deviceDir" | Out-Null
$parts = @()
for ($i = 1; $i -le $Segments; $i++) {
  $remote = "$deviceDir/part$i.mp4"
  $local = "D:\NativePort2\Slotbound\port\out\part$i.mp4"
  Write-Output "Recording segment $i/$Segments ($Seconds s) -> $remote"
  adb shell "rm -f $remote"
  adb shell "screenrecord --size 1280x720 --bit-rate 8000000 --time-limit $Seconds $remote"
  adb pull $remote $local | Out-Null
  $parts += $local
  Write-Output ("  pulled {0:N1} MB" -f ((Get-Item $local).Length/1MB))
}
$list = 'D:\NativePort2\Slotbound\port\out\concat.txt'
$parts | ForEach-Object { "file '$($_.Replace('\','/'))'" } | Set-Content $list -Encoding ASCII
& ffmpeg -y -f concat -safe 0 -i $list -c copy $Out 2>&1 | Select-Object -Last 5
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg concat failed' }
Write-Output "Final recording: $Out ({0:N1} MB)" -f ((Get-Item $Out).Length/1MB)
& ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 $Out
