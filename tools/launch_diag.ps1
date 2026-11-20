param([int]$Seconds = 25)
$ErrorActionPreference = 'Continue'
$pkg = 'com.slotbound.port'
adb logcat -c
adb shell "am force-stop $pkg"
adb shell "am start -n $pkg/org.love2d.android.GameActivity" 2>&1
Write-Output "Waiting $Seconds seconds for boot..."
Start-Sleep -Seconds $Seconds
Write-Output "=== LOGCAT (love/SDL/AndroidRuntime) ==="
adb logcat -d -v brief 2>&1 | Select-String -Pattern 'love|Love|LOVE|SDL|Slotbound|slotbound|AndroidRuntime|ERROR|FATAL|Error|error|lua|Lua' | Select-Object -Last 120 | Out-String -Width 300
Write-Output "=== TOP ACTIVITY ==="
adb shell dumpsys activity activities 2>&1 | Select-String -Pattern 'mResumedActivity|topResumedActivity' | Select-Object -First 3
Write-Output "=== WINDOW SIZE ==="
adb shell wm size
Write-Output "=== SAVE DIR FILES ==="
adb shell "run-as $pkg ls -la /data/data/$pkg/files 2>/dev/null || ls -la /sdcard/Android/data/$pkg/files 2>/dev/null" 2>&1 | Select-Object -First 20
adb exec-out screencap -p > 'D:\NativePort2\Slotbound\port\out\boot.png'
Write-Output "screenshot: out/boot.png"
