# Push hello-world.imm and launch it inside Theater Elsewhere (Quest + ADB).
param(
    [string]$Serial = "",
    [string]$ImmName = "hello-world.imm"
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$localImm = Join-Path $here $ImmName
$remoteDir = "/sdcard/Android/data/com.facebook.arvr.quillplayer/files"
$remoteImm = "$remoteDir/$ImmName"

if (-not (Test-Path $localImm)) {
    throw "Missing IMM: $localImm"
}

if (-not $Serial) {
    $devices = adb devices | Select-String -Pattern "^\S+\s+device$" | ForEach-Object {
        ($_ -split "\s+")[0]
    }
    if (-not $devices) { throw "No adb device connected." }
    if (@($devices).Count -gt 1) {
        throw "Multiple devices; pass -Serial <id>. Found: $($devices -join ', ')"
    }
    $Serial = @($devices)[0]
}

Write-Host "Device: $Serial"
adb -s $Serial shell "mkdir -p $remoteDir"
adb -s $Serial push $localImm $remoteImm
adb -s $Serial shell input keyevent KEYCODE_WAKEUP 2>$null | Out-Null
adb -s $Serial shell "am force-stop com.facebook.arvr.quillplayer; sleep 1; am start -a com.facebook.arvr.demoquillplayer.QuillPlayerVrActivity.VIEW -n com.facebook.arvr.quillplayer/com.facebook.arvr.demoquillplayer.QuillPlayerVrActivity --es QUILL_PATH $remoteImm --es QUILL_NAME HelloWorld --es QUILL_ARTIST_NAME Quest2Lab"
Write-Host "Launched $remoteImm — put the headset on to view."
