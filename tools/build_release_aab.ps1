# Builds the signed Sweep Bots! release AAB for Google Play.
# Run it yourself in PowerShell from the project folder:  .\tools\build_release_aab.ps1
# It asks for your upload-keystore password and gives it to Godot through an environment variable
# that exists only in this PowerShell window while the export runs. The password is never written
# to a file, to export_presets.cfg or to the repository.
# Implements: story-021-android-release (signed release AAB).

$ErrorActionPreference = "Stop"

$Keystore = "C:\Users\Blal\keys\sweepbots-upload.jks"
$Alias = "sweepbots-upload"
$Godot = "C:\Godot\Godot_v4.7.2-stable_win64_console.exe"
$Project = Split-Path -Parent $PSScriptRoot
$Output = "build/android/sweep-bots.aab"

if (-not (Test-Path $Keystore)) {
    throw "Keystore not found at $Keystore. Make it with the keytool command in production/store/android-release-steps.md first."
}

$env:JAVA_HOME = "C:\Users\Blal\Android\jdk-17.0.21.1+2"
$env:ANDROID_HOME = "C:\Users\Blal\Android\Sdk"
$env:ANDROID_SDK_ROOT = "C:\Users\Blal\Android\Sdk"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = $Keystore
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = $Alias

$secure = Read-Host "Upload keystore password" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

try {
    New-Item -ItemType Directory -Force (Join-Path $Project "build/android") | Out-Null
    & $Godot --headless --path $Project --export-release "Android" $Output
    if ($LASTEXITCODE -ne 0) { throw "Godot export failed with exit code $LASTEXITCODE" }
    $aab = Get-Item (Join-Path $Project $Output)
    "Built {0} ({1:N1} MB)" -f $aab.FullName, ($aab.Length / 1MB)
}
finally {
    Remove-Item Env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD -ErrorAction SilentlyContinue
}
