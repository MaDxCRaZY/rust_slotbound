param([int]$Segments=4,[int]$Seconds=165,[string]$Out='D:\NativePort2\port\out\slotbound_hybrid_10min.mp4')
$ErrorActionPreference='Continue'
$pkg='com.slotbound.engine'
$dir='D:\NativePort2\port\out'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$dev='/sdcard/slotbound_record'
adb shell "mkdir -p $dev" | Out-Null

# Original game uses LÖVE mouse callbacks; adb "input tap" is too short and is
# ignored. A zero-distance swipe with >=250 ms dwell is registered reliably.
function Touch([int]$x,[int]$y,[int]$ms=250){ adb shell input swipe $x $y $x $y $ms 2>$null }
function Drag([int]$x1,[int]$y1,[int]$x2,[int]$y2,[int]$ms=400){ adb shell input swipe $x1 $y1 $x2 $y2 $ms 2>$null }
function Shot([string]$name){
  adb shell "screencap -p $dev/$name.png" 2>$null | Out-Null
  adb pull "$dev/$name.png" "$dir/$name.png" 2>$null | Out-Null
}
function Launch {
  adb shell am force-stop $pkg 2>$null
  adb logcat -c
  adb shell am start -n "$pkg/android.app.NativeActivity" 2>$null
  Start-Sleep -Seconds 10   # regressed boot is ~5 s; 10 s guarantees full art
}
function Record([string]$remoteName,[int]$secs){
  $remote="$dev/$remoteName.mp4"; $local="$dir\$remoteName.mp4"
  adb shell "rm -f $remote" 2>$null
  $p=Start-Process -FilePath adb -ArgumentList @('shell',"screenrecord --size 1280x720 --bit-rate 6000000 --time-limit $secs $remote") -PassThru -NoNewWindow
  # Drive gameplay WHILE recording — a blocking sleep here would produce a
  # static video with all taps happening after the recorder stopped.
  $sw=[Diagnostics.Stopwatch]::StartNew(); $i=0
  while($sw.Elapsed.TotalSeconds -lt ($secs-5)){
    $i++
    Touch 800 688                              # slot lever
    if($i % 9 -eq 0){ Touch 1254 1504 }         # dismiss modal
    if($i % 13 -eq 0){ Drag 1400 1100 1400 800 }
    Start-Sleep -Milliseconds 4200
  }
  $p | Wait-Process -Timeout ($secs+20) -ErrorAction SilentlyContinue
  adb pull $remote $local 2>$null | Out-Null
  if(Test-Path $local){ Write-Output ("segment {0}: {1:N1} MB" -f $remoteName,((Get-Item $local).Length/1MB)) }
  return $local
}

# --- Phase 1: menu + all options buttons -----------------------------------
$optParts=@()
$remote="$dev/h_options.mp4"
adb shell "rm -f $remote" 2>$null
$rec=Start-Process -FilePath adb -ArgumentList @('shell',"screenrecord --size 1280x720 --bit-rate 6000000 --time-limit 60 $remote") -PassThru -NoNewWindow
Launch
Shot 'hybrid_00_menu'
Touch 1440 950            # OPTION (sustained touch)
Start-Sleep -Seconds 2
Shot 'hybrid_01_options'
# top group
Touch 1280 790            # Max FPS <
Start-Sleep -Milliseconds 700; Shot 'hybrid_02_maxfps_left'
Touch 1840 790            # Max FPS >
Start-Sleep -Milliseconds 700; Shot 'hybrid_03_maxfps_right'
Touch 1800 870            # Screen Shake toggle
Start-Sleep -Milliseconds 700; Shot 'hybrid_04_shake'
Drag 1850 990 1600 990    # BGM slider
Start-Sleep -Milliseconds 700; Shot 'hybrid_05_bgm'
Drag 1850 1130 1550 1130  # General SFX slider
Start-Sleep -Milliseconds 700; Shot 'hybrid_06_sfx'
Drag 1400 1100 1400 650   # scroll down
Start-Sleep -Seconds 1
Shot 'hybrid_07_options_scrolled'
Touch 1800 790            # Controls -> submenu
Start-Sleep -Milliseconds 800; Shot 'hybrid_08_controls'
# (dismiss controls submenu with its own back control if present)
Touch 1800 880            # Language dropdown
Start-Sleep -Milliseconds 800; Shot 'hybrid_09_language'
Touch 1840 1010           # Tutorial >
Start-Sleep -Milliseconds 700; Shot 'hybrid_10_tutorial'
# Reset Save Data is intentionally NOT tapped here: it would wipe the
# playthrough state needed for the gameplay portion of this recording.
$rec | Wait-Process -Timeout 80 -ErrorAction SilentlyContinue
$optLocal="$dir\hybrid_options.mp4"; adb pull $remote $optLocal 2>$null | Out-Null
$optParts += $optLocal

# --- Phase 2: gameplay -----------------------------------------------------
# The original options screen has no touch/ESC exit, so relaunch cleanly.
Launch
# Verified on-device sequence (Agent D + PM, 2026-11-20): PLAY -> CAMPAIGN ->
# STAGE 1 -> DIFFICULTY 1 enters a real slot-machine battle.
Touch 1440 820            # PLAY
Start-Sleep -Seconds 2
Touch 1440 940            # CAMPAIGN
Start-Sleep -Seconds 2
Touch  988 788            # STAGE 1
Start-Sleep -Seconds 2
Touch  873 806            # DIFFICULTY 1 -> combat
Start-Sleep -Seconds 4
Shot 'hybrid_11_gameplay_start'
Shot 'hybrid_12_gameplay'

$parts=$optParts
for($s=1;$s -le $Segments;$s++){
  $local=Record "hybrid_part$s" $Seconds   # taps happen inside Record, during capture
  $parts += $local
}

# --- Concatenate -----------------------------------------------------------
$list="$dir\hybrid_concat.txt"
$parts | Where-Object { Test-Path $_ } | ForEach-Object { "file '$($_.Replace('\','/'))'" } | Set-Content $list -Encoding ASCII
& ffmpeg -y -f concat -safe 0 -i $list -c copy $Out 2>&1 | Select-Object -Last 3
Write-Output ("FINAL: duration={0} s size={1:N1} MB" -f `
  ((& ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 $Out) -join ''),`
  ((Get-Item $Out).Length/1MB))
