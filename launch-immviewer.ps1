# Play hello-world.imm with open-source ImmViewer (no Theater Elsewhere / Meta catalog).
param(
    [string]$Serial = "",
    [string]$ImmName = "hello-world.imm",
    [string]$ApkPath = ""
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$localImm = Join-Path $here $ImmName
$pkg = "org.linuxfoundation.imm.player"
$remoteDir = "/sdcard/Android/data/$pkg/files/IMM"
$releaseApkUrl = "https://github.com/icosa-mirror/IMM/releases/download/release-20261206-b89baa3/ImmViewer-Android-OpenGL-VR.apk"

if (-not (Test-Path $localImm)) { throw "Missing IMM: $localImm" }

if (-not $Serial) {
    $devices = adb devices | Select-String -Pattern "^\S+\s+device$" | ForEach-Object { ($_ -split "\s+")[0] }
    if (-not $devices) { throw "No adb device connected." }
    if (@($devices).Count -gt 1) { throw "Multiple devices; pass -Serial <id>." }
    $Serial = @($devices)[0]
}

$installed = adb -s $Serial shell pm path $pkg 2>$null
if (-not $installed) {
    if (-not $ApkPath) {
        $tools = Join-Path $here "tools"
        New-Item -ItemType Directory -Force -Path $tools | Out-Null
        $ApkPath = Join-Path $tools "ImmViewer-Android-OpenGL-VR.apk"
        if (-not (Test-Path $ApkPath)) {
            Write-Host "Downloading ImmViewer VR APK..."
            curl.exe -L --fail -o $ApkPath $releaseApkUrl
        }
    }
    Write-Host "Installing ImmViewer..."
    adb -s $Serial install -r -g $ApkPath
}

adb -s $Serial shell "mkdir -p $remoteDir"
adb -s $Serial push $localImm "$remoteDir/$ImmName"
adb -s $Serial shell "cp '$remoteDir/$ImmName' '$remoteDir/default.imm'"
adb -s $Serial shell input keyevent KEYCODE_WAKEUP 2>$null | Out-Null
adb -s $Serial shell "am force-stop $pkg; sleep 1; am start -n $pkg/.MainActivity"
Write-Host "Launched ImmViewer with $ImmName (Meta-free). Put the headset on."
