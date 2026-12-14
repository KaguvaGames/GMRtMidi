# Lists the WinMM MIDI devices (what RtMidi sees on Windows)
$sig = @'
[DllImport("winmm.dll", CharSet=CharSet.Unicode)] public static extern uint midiInGetNumDevs();
[DllImport("winmm.dll", CharSet=CharSet.Unicode)] public static extern uint midiOutGetNumDevs();
[StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)] public struct CAPS { public ushort wMid; public ushort wPid; public uint ver; [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string name; public ushort t; public ushort v; public ushort n; public ushort m; public uint sup; }
[DllImport("winmm.dll", CharSet=CharSet.Unicode)] public static extern uint midiOutGetDevCapsW(UIntPtr id, ref CAPS c, uint sz);
[StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)] public struct ICAPS { public ushort wMid; public ushort wPid; public uint ver; [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string name; public uint sup; }
[DllImport("winmm.dll", CharSet=CharSet.Unicode)] public static extern uint midiInGetDevCapsW(UIntPtr id, ref ICAPS c, uint sz);
'@
$w = Add-Type -MemberDefinition $sig -Name W -Namespace M -PassThru
for ($i = 0; $i -lt [M.W]::midiInGetNumDevs(); $i++) { $c = New-Object M.W+ICAPS; [void][M.W]::midiInGetDevCapsW([UIntPtr][uint32]$i, [ref]$c, [Runtime.InteropServices.Marshal]::SizeOf($c)); "in  $i $($c.name)" }
for ($i = 0; $i -lt [M.W]::midiOutGetNumDevs(); $i++) { $c = New-Object M.W+CAPS; [void][M.W]::midiOutGetDevCapsW([UIntPtr][uint32]$i, [ref]$c, [Runtime.InteropServices.Marshal]::SizeOf($c)); "out $i $($c.name)" }
