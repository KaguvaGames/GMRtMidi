# Runs rtm_run.ps1 (or -Script rtm_web_run.ps1) as a one-time task in the logged-in desktop session (a game started from SSH has no window)
# and prints its transcript.
param([string]$Dir = 'C:\gmx\rtmidi', [string]$Script = 'rtm_run.ps1')
$log = "$Dir\task.log"; $done = "$Dir\task.done"; $cmd = "$Dir\task.cmd"; $wrap = "$Dir\task_wrap.ps1"
Remove-Item $log, $done -ErrorAction SilentlyContinue
Set-Content -Path $wrap -Encoding ascii -Value "Start-Transcript -Path `"$log`" -Force | Out-Null`r`n& '$Dir\$Script'`r`nStop-Transcript | Out-Null`r`nSet-Content -Path `"$done`" -Value done"
Set-Content -Path $cmd -Encoding ascii -Value "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$wrap`""
schtasks /Create /TN gmx_rtmidi /TR "`"$cmd`"" /SC ONCE /ST 00:00 /RU $env:USERNAME /IT /F | Out-Null
schtasks /Run /TN gmx_rtmidi | Out-Null
$t0 = Get-Date
while (-not (Test-Path $done) -and ((Get-Date) - $t0).TotalSeconds -lt 600) { Start-Sleep -Seconds 2 }
schtasks /Delete /TN gmx_rtmidi /F | Out-Null
if (Test-Path $log) { Get-Content $log } else { 'TIMEOUT: no output (is anyone logged on?)' }
