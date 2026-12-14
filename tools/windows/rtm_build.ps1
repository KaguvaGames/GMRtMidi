# Builds GMRtMidi.dll on the Windows PC (run over SSH). -Repo: where the repository was copied.
param([string]$Repo = 'C:\gmx\rtmidi\repo')
$ErrorActionPreference = 'Continue'
$env:PATH = "C:\SDKs\tools\cmake-4.5.1-windows-x86_64\bin;C:\SDKs\tools\ninja;$env:PATH"
Set-Location "$Repo\source\GMRtMidi_gml\extensions\GMRtMidi\source"
cmake --preset win-x64-release 2>&1 | Select-Object -Last 6
cmake --build --preset win-x64-release 2>&1 | Select-String -Pattern 'error|warning C|-> |Build succeeded|FAILED' | Select-Object -First 60
Get-ChildItem ..\*.dll | Select-Object Name, Length, LastWriteTime
