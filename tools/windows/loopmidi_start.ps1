# Starts loopMIDI (its loopback ports) in the logged-in desktop session, if it is not running
if (-not (Get-Process loopMIDI -ErrorAction SilentlyContinue)) {
    $exe = 'C:\Program Files (x86)\Tobias Erichsen\loopMIDI\loopMIDI.exe'
    schtasks /Create /TN gmx_rtmidi_loop /TR "`"$exe`"" /SC ONCE /ST 00:00 /RU $env:USERNAME /IT /F | Out-Null
    schtasks /Run /TN gmx_rtmidi_loop | Out-Null
    Start-Sleep -Seconds 5
    schtasks /Delete /TN gmx_rtmidi_loop /F | Out-Null
}
Get-Process loopMIDI -ErrorAction SilentlyContinue | Select-Object Id, SessionId
