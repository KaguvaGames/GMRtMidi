# Creates a MIDI loopback port through the teVirtualMIDI driver (installed with loopMIDI by Tobias Erichsen) and keeps
# it for -Seconds: whatever an app sends to the port's output comes back on its input. Used by the autotest.
# -StopFile: the port closes early when this file appears ('none': never).
param([string]$Name = 'RtMidi Loop', [int]$Seconds = 120, [string]$StopFile = "$env:TEMP\rtmidi_loop.stop")
$src = @'
using System;
using System.Runtime.InteropServices;
public static class TeLoop {
    public delegate void DataCb(IntPtr port, IntPtr data, uint len, IntPtr inst);
    [DllImport("teVirtualMIDI64.dll", CharSet = CharSet.Unicode)]
    static extern IntPtr virtualMIDICreatePortEx2(string name, DataCb cb, IntPtr inst, uint maxSysex, uint flags);
    [DllImport("teVirtualMIDI64.dll")] static extern bool virtualMIDISendData(IntPtr port, IntPtr data, uint len);
    [DllImport("teVirtualMIDI64.dll")] static extern void virtualMIDIClosePort(IntPtr port);
    static DataCb keep = OnData;
    public static int Received = 0;
    static void OnData(IntPtr port, IntPtr data, uint len, IntPtr inst) {
        if (data == IntPtr.Zero || len == 0) return;
        Received++;
        virtualMIDISendData(port, data, len);
    }
    public static IntPtr Open(string name) { return virtualMIDICreatePortEx2(name, keep, IntPtr.Zero, 65535, 1 /* PARSE_RX */); }
    public static void Close(IntPtr p) { virtualMIDIClosePort(p); }
}
'@
Add-Type -TypeDefinition $src
$p = [TeLoop]::Open($Name)
if ($p -eq [IntPtr]::Zero) { "loopback: could not create '$Name' (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))"; exit 1 }
"loopback: $(Get-Date -Format HH:mm:ss.fff) '$Name' open for $Seconds s"
$t0 = Get-Date
while (((Get-Date) - $t0).TotalSeconds -lt $Seconds) {
    if ($StopFile -ne 'none' -and (Test-Path $StopFile)) { break }
    Start-Sleep -Milliseconds 200
}
if ($StopFile -ne 'none') { Remove-Item $StopFile -ErrorAction SilentlyContinue }
"loopback: $(Get-Date -Format HH:mm:ss.fff) closing after $([TeLoop]::Received) messages"
[TeLoop]::Close($p)
