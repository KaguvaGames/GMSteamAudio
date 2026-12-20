# GMSteamAudio demo: builds it with Igor and runs the autotest (GMSA_AUTOTEST=1). Must run inside a logged-in
# desktop session (use autotest_windows_task.ps1 over SSH). Prints the log; exit code 0 only when every check passed.
param(
    [string]$Project = "$PSScriptRoot\..\..\source\GMSteamAudio_gml\GMSteamAudio.yyp",
    [string]$Work = "$env:TEMP\gmsteamaudio"
)
$ErrorActionPreference = 'Continue'
$out = "$Work\out"
New-Item -ItemType Directory -Force $Work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force
$rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
$rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
"runtime: $rt"
# Igor's cache must be wiped every run: a cached build can run stale GML
Remove-Item -Recurse -Force "$Work\cache", "$Work\temp" -ErrorAction SilentlyContinue
$bin = "$Work\bin"
Remove-Item -Recurse -Force $bin, "$Work\game.zip" -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $bin | Out-Null
Push-Location $Work
& $igor -j=8 "--project=$((Resolve-Path $Project).Path)" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$Work\cache" "--temp=$Work\temp" "--of=$bin\game.win" "--tf=$Work\game.zip" -r=VM -- windows PackageZip *> "$out\igor.log"
Pop-Location
if (-not (Test-Path "$Work\game.zip"))
{
    'COMPILE FAILED'
    Select-String -Path "$out\igor.log" -Pattern 'error|Error' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
    Get-Content "$out\igor.log" -Tail 25
    exit 1
}
'build ok'
Expand-Archive "$Work\game.zip" -DestinationPath $bin -Force
Get-ChildItem $bin -Filter *.dll | ForEach-Object { "  bin: $($_.Name) $($_.Length)" }
$save = Join-Path $env:LOCALAPPDATA 'GMSteamAudio'
Get-ChildItem $save -Filter 'autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Force
$env:GMSA_AUTOTEST = '1'
$p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner.log`"" -WorkingDirectory $bin -PassThru
if (-not $p.WaitForExit(900000)) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue; 'TIMEOUT' }
"exit code: $($p.ExitCode)"
Get-ChildItem $save -Filter 'autotest_*' -ErrorAction SilentlyContinue | Copy-Item -Destination $out
if (Test-Path "$out\autotest_log.txt") { Get-Content "$out\autotest_log.txt" } else { 'NO AUTOTEST LOG' }
Select-String -Path "$out\runner.log" -Pattern 'ERROR|exception|Exception|not found|failed to load' | ForEach-Object { $_.Line } | Select-Object -First 30
$log = if (Test-Path "$out\autotest_log.txt") { Get-Content "$out\autotest_log.txt" -Raw } else { '' }

# Again without the library of Steam Audio: steam_audio_init has to say so, and nothing may crash
Get-ChildItem $save -Filter 'autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Force
Remove-Item "$bin\phonon.dll" -Force
$p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner_missing.log`"" -WorkingDirectory $bin -PassThru
if (-not $p.WaitForExit(120000)) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue; 'TIMEOUT' }
$m = if (Test-Path "$save\autotest_log.txt") { Get-Content "$save\autotest_log.txt" -Raw } else { '' }
"-- without phonon.dll:"; $m
$missing = $m -match 'failed \(-11\): The GMSteamAudio library' -and $m -match 'done ok=(0|false)'
if ($missing) { 'MISSING LIBRARY TEST PASSED' } else { 'MISSING LIBRARY TEST FAILED' }
if ($missing -and $log -match 'done ok=(1|true)') { 'AUTOTEST PASSED'; exit 0 } else { 'AUTOTEST FAILED'; exit 1 }
