# GMRtMidi demo: builds the game with Igor and runs the autotest (RTMIDI_AUTOTEST=1) with a loopback port.
# Run inside the desktop session (rtm_task.ps1 does that). Results: $Work\out (autotest_log.txt, screenshots, logs).
param([string]$Repo = 'C:\gmx\rtmidi\repo', [string]$Work = 'C:\gmx\rtmidi\work', [switch]$NoLoop)
$ErrorActionPreference = 'Continue'
$proj = "$Repo\source\GMRtMidi_gml\GMRtMidi.yyp"
$out = "$Work\out"
New-Item -ItemType Directory -Force $Work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force
$rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
$rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
"runtime: $rt"
# a stale Igor cache runs old GML: always start clean
Remove-Item -Recurse -Force "$Work\cache", "$Work\temp", "$Work\bin", "$Work\game.zip" -ErrorAction SilentlyContinue
$bin = "$Work\bin"
New-Item -ItemType Directory -Force $bin | Out-Null
Push-Location "$Repo\source\GMRtMidi_gml"
& $igor -j=8 "--project=$proj" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$Work\cache" "--temp=$Work\temp" "--of=$bin\game.win" "--tf=$Work\game.zip" -r=VM -- windows PackageZip *> "$out\igor.log"
Pop-Location
if (-not (Test-Path "$Work\game.zip")) {
    'COMPILE FAILED'
    Select-String -Path "$out\igor.log" -Pattern '^Error|: Error|error :|ERROR' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
    Get-Content "$out\igor.log" -Tail 25
    exit 1
}
'build ok'
Expand-Archive "$Work\game.zip" -DestinationPath $bin -Force
Get-ChildItem $bin -Filter *.dll | ForEach-Object { "  bin: $($_.Name) $($_.Length)" }

$save = Join-Path $env:LOCALAPPDATA 'GMRtMidi'
Get-ChildItem $save -Filter 'autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Force
$stop = "$env:TEMP\rtmidi_loop.stop"
Remove-Item $stop -ErrorAction SilentlyContinue
$loop = $null
if (-not $NoLoop) {
    $loop = Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\loopback_port.ps1`" -Seconds 170" -WindowStyle Hidden -RedirectStandardOutput "$out\loopback.log" -PassThru
    # The runner reads the device list once: wait until a new process lists the port (seconds on a busy PC)
    $t0 = Get-Date; $listed = $false
    while (-not $listed -and ((Get-Date) - $t0).TotalSeconds -lt 60) {
        Start-Sleep -Seconds 1
        $listed = [bool](powershell -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\midi_list.ps1" | Select-String '^in .*RtMidi Loop')
    }
    "loop port listed: $listed after $([int]((Get-Date) - $t0).TotalSeconds) s"
}
$env:RTMIDI_AUTOTEST = '1'
$p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner.log`"" -WorkingDirectory $bin -PassThru
$t0 = Get-Date
while (-not $p.HasExited -and ((Get-Date) - $t0).TotalSeconds -lt 150) {
    # the game asks for a second port to test hot-plug: it lives 25 s
    if (Test-Path "$save\autotest_plug_request") {
        Remove-Item "$save\autotest_plug_request"
        Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\loopback_port.ps1`" -Name `"RtMidi Plug`" -Seconds 25 -StopFile none" -WindowStyle Hidden -RedirectStandardOutput "$out\plug.log" | Out-Null
    }
    Start-Sleep -Milliseconds 200
}
if (-not $p.HasExited) { $p.Kill(); 'TIMEOUT' }
"exit code: $($p.ExitCode)"
Set-Content $stop '1'
if ($loop) { $loop.WaitForExit(5000) | Out-Null; Get-Content "$out\loopback.log" }
if (Test-Path "$out\plug.log") { Get-Content "$out\plug.log" }
Get-ChildItem $save -Filter 'autotest_*' -ErrorAction SilentlyContinue | Copy-Item -Destination $out
if (Test-Path "$out\autotest_log.txt") { Get-Content "$out\autotest_log.txt" } else { 'NO AUTOTEST LOG' }
Select-String -Path "$out\runner.log" -Pattern 'ERROR|exception|Exception|RtMidi' | ForEach-Object { $_.Line } | Select-Object -First 30
