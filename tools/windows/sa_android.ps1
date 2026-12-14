# Builds libGMSteamAudio.so for every Android ABI into AndroidSource/libs/<abi>/, with Valve's libphonon.so beside it.
#   sa_android.ps1 -Ext <the GMSteamAudio extension folder> -Ndk <NDK r27 or newer> -Sdk <unzipped "steamaudio" folder of steamaudio_<version>.zip>
# cmake and ninja have to be on the PATH.
param([Parameter(Mandatory)][string]$Ext, [Parameter(Mandatory)][string]$Ndk, [Parameter(Mandatory)][string]$Sdk)
$ErrorActionPreference = 'Continue'
$env:ANDROID_NDK_HOME = $Ndk; $env:STEAMAUDIO_SDK_ROOT = $Sdk
Set-Location "$Ext\source"
foreach ($abi in 'arm64-v8a', 'armeabi-v7a', 'x86_64') {
    "== $abi"
    cmake --preset "android-$abi-release" 2>&1 | Select-String -Pattern 'Error|error|Build files' | Select-Object -First 10
    cmake --build --preset "android-$abi-release" 2>&1 | Select-String -Pattern 'error|warning:|FAILED|Copying' | Select-Object -First 20
}
Get-ChildItem "$Ext\AndroidSource\libs" -Recurse -Filter *.so | ForEach-Object {
    $al = & "$Ndk\toolchains\llvm\prebuilt\windows-x86_64\bin\llvm-readelf.exe" -lW $_.FullName | Select-String '^\s+LOAD' | ForEach-Object { ($_.Line -split '\s+')[-1] } | Select-Object -Unique
    "$($_.Directory.Name)/$($_.Name) $($_.Length) page size $($al -join ',')"
}
