# Builds GMSteamAudio.dll with CMake (Visual Studio 2022) and puts Valve's phonon.dll beside it.
#   sa_build.ps1 -Sdk <unzipped "steamaudio" folder of steamaudio_<version>.zip>      cmake has to be on the PATH
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Sdk = $env:STEAMAUDIO_SDK_ROOT)
$ErrorActionPreference = 'Continue'
$env:STEAMAUDIO_SDK_ROOT = $Sdk
Set-Location "$Root\source\GMSteamAudio_gml\extensions\GMSteamAudio\source"
# read to the end: a pipe that stops early (Select-Object -First) leaves the compiler waiting for ever
$c = @(cmake --preset win-x64-release 2>&1 | ForEach-Object { "$_" })
$c | Select-String -Pattern 'Error|failed' -Context 0,6 | Select-Object -First 6
$b = @(cmake --build --preset win-x64-release 2>&1 | ForEach-Object { "$_" })
$b | Select-String -Pattern 'error|warning C|-> |FAILED' | ForEach-Object { $_.Line -replace ' \[.*vcxproj\]', '' } | Select-Object -Unique | Select-Object -First 40
Get-ChildItem ..\*.dll | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize | Out-String
