# GMRtMidi on HTML5 (Web MIDI): builds the demo's HTML5 zip with Igor, serves it on localhost, opens it in headless
# Edge with MIDI + sysex allowed (DevTools protocol), with loopback ports "RtMidi Loop" (and "RtMidi Plug" when the
# test asks for it), and prints the autotest's console log. Needs loopMIDI's teVirtualMIDI driver.
# Run inside the desktop session: rtm_task.ps1 -Script rtm_web_run.ps1. Results: $Work\web_out.
param([string]$Repo = 'C:\gmx\rtmidi\repo', [string]$Work = 'C:\gmx\rtmidi\work', [int]$Port = 18765, [switch]$NoBuild, [int]$Seconds = 400)
$ErrorActionPreference = 'Continue'
$out = "$Work\web_out"; $site = "$Work\web"
New-Item -ItemType Directory -Force $Work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force

if (-not $NoBuild) {
    $rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
    $rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
    $igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
    $uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
    Remove-Item -Recurse -Force "$Work\wcache", "$Work\wtemp", $site -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $site | Out-Null
    Push-Location "$Repo\source\GMRtMidi_gml"
    # HTML5 zip needs both /of and /tf. Igor writes the site beside /of and then zips that folder: keep the folder
    # for the site alone (no cache in it) and serve it as it is.
    & $igor -j=8 "/project=$Repo\source\GMRtMidi_gml\GMRtMidi.yyp" "/rp=$rt" "/uf=$($uf.FullName)" "/cache=$Work\wcache" "/temp=$Work\wtemp" "/of=$site\web.zip" "/tf=$site\web.zip" /runtime=VM -- HTML5 zip *> "$out\igor.log"
    Pop-Location
    if (-not (Test-Path "$site\index.html")) {
        'HTML5 BUILD FAILED'
        Select-String -Path "$out\igor.log" -Pattern 'Error|error' | ForEach-Object { $_.Line } | Select-Object -Unique -First 30
        Get-Content "$out\igor.log" -Tail 20
        exit 1
    }
    Remove-Item "$site\web.zip" -ErrorAction SilentlyContinue
    'html5 build ok: ' + ((Get-ChildItem $site -Recurse -File | Measure-Object Length -Sum).Sum / 1KB).ToString('0') + ' KB'
}
$index = Get-ChildItem $site -Recurse -Filter index.html | Select-Object -First 1
$rel = $index.FullName.Substring($site.Length + 1).Replace('\', '/')

$server = Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\web_serve.ps1`" -Root `"$site`" -Port $Port -Seconds $($Seconds + 60)" -WindowStyle Hidden -PassThru
# other sessions serve their games on common ports: make sure this port serves this build
Start-Sleep -Seconds 1
try { $probe = Invoke-WebRequest "http://localhost:$Port/$rel" -UseBasicParsing -TimeoutSec 20 } catch { $probe = $null }
if (-not $probe -or $probe.Content -notmatch 'GMRtMidi') {
    "PORT $Port DOES NOT SERVE THIS BUILD (in use by something else?)"
    Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue
    exit 1
}
$stop = "$env:TEMP\rtmidi_loop.stop"; Remove-Item $stop -ErrorAction SilentlyContinue
$loop = Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\loopback_port.ps1`" -Seconds $($Seconds + 20)" -WindowStyle Hidden -RedirectStandardOutput "$out\loopback.log" -PassThru
Start-Sleep -Seconds 2

$edgeExe = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
$dbg = 19335     # not 9333/9334: other sessions' headless browsers use those
$edge = Start-Process $edgeExe -ArgumentList "--headless=new --remote-debugging-port=$dbg --user-data-dir=`"$Work\edge_profile`" --no-first-run --use-angle=swiftshader --enable-unsafe-swiftshader --autoplay-policy=no-user-gesture-required --mute-audio --window-size=1280,720 about:blank" -PassThru
$target = $null
for ($i = 0; $i -lt 50 -and -not $target; $i++) {
    Start-Sleep -Milliseconds 300
    try { $target = (Invoke-RestMethod "http://127.0.0.1:$dbg/json") | Where-Object { $_.type -eq 'page' } | Select-Object -First 1 } catch {}
}
if (-not $target) { 'EDGE DID NOT START'; exit 1 }

# ---- a minimal DevTools client ----
$ws = New-Object System.Net.WebSockets.ClientWebSocket
$ws.Options.KeepAliveInterval = [TimeSpan]::FromSeconds(20)
$ws.ConnectAsync([Uri]$target.webSocketDebuggerUrl, [Threading.CancellationToken]::None).Wait()
$script:id = 0
$script:replies = @{}
$script:logs = New-Object System.Collections.ArrayList
$script:rx = $null
$script:ms = New-Object IO.MemoryStream
$seg = New-Object 'System.ArraySegment[byte]' -ArgumentList (, (New-Object byte[] 65536))
function Send-Cdp($method, $params = @{}) {
    $script:id++
    $json = @{ id = $script:id; method = $method; params = $params } | ConvertTo-Json -Depth 10 -Compress
    $b = [Text.Encoding]::UTF8.GetBytes($json)
    $ws.SendAsync((New-Object 'System.ArraySegment[byte]' -ArgumentList (, $b)), 'Text', $true, [Threading.CancellationToken]::None).Wait()
    return $script:id
}
function Read-Cdp([int]$ms) {
    $until = (Get-Date).AddMilliseconds($ms)
    while ((Get-Date) -lt $until) {
        if (-not $script:rx) { $script:rx = $ws.ReceiveAsync($seg, [Threading.CancellationToken]::None) }
        if (-not $script:rx.Wait(50)) { continue }
        $r = $script:rx.Result; $script:rx = $null
        $script:ms.Write($seg.Array, 0, $r.Count)
        if (-not $r.EndOfMessage) { continue }
        $msg = [Text.Encoding]::UTF8.GetString($script:ms.ToArray()) | ConvertFrom-Json
        $script:ms.SetLength(0)
        if ($msg.id) { $script:replies[[int]$msg.id] = $msg }
        elseif ($msg.method -eq 'Runtime.consoleAPICalled') {
            $line = ($msg.params.args | ForEach-Object { if ($null -ne $_.value) { $_.value } else { $_.description } }) -join ' '
            [void]$script:logs.Add("[$($msg.params.type)] $line")
        } elseif ($msg.method -eq 'Runtime.exceptionThrown') {
            [void]$script:logs.Add("[exception] " + $msg.params.exceptionDetails.exception.description + $msg.params.exceptionDetails.text)
        }
    }
}
function Wait-Reply($i, [int]$ms = 5000) {
    $until = (Get-Date).AddMilliseconds($ms)
    while (-not $script:replies.ContainsKey($i) -and (Get-Date) -lt $until) { Read-Cdp 100 }
    return $script:replies[$i]
}
function Save-Shot($name) {
    $r = Wait-Reply (Send-Cdp 'Page.captureScreenshot' @{ format = 'png' }) 8000
    if ($r.result.data) { [IO.File]::WriteAllBytes("$out\$name.png", [Convert]::FromBase64String($r.result.data)) }
}

$origin = "http://localhost:$Port"
$g = Wait-Reply (Send-Cdp 'Browser.grantPermissions' @{ origin = $origin; permissions = @('midi', 'midiSysex') })
if ($g.error) { "grantPermissions: $($g.error.message)" }
Wait-Reply (Send-Cdp 'Runtime.enable') | Out-Null
Wait-Reply (Send-Cdp 'Page.enable') | Out-Null
Wait-Reply (Send-Cdp 'Emulation.setDeviceMetricsOverride' @{ width = 1280; height = 720; deviceScaleFactor = 1; mobile = $false }) | Out-Null
Wait-Reply (Send-Cdp 'Page.navigate' @{ url = "$origin/$rel`?rtmidi-autotest=1" }) | Out-Null
"page: $origin/$rel`?rtmidi-autotest=1"

$t0 = Get-Date; $seen = 0; $plugged = $false; $pagesAt = $null; $shots = 0
while (((Get-Date) - $t0).TotalSeconds -lt $Seconds) {
    Read-Cdp 200
    for (; $seen -lt $script:logs.Count; $seen++) {
        $line = $script:logs[$seen]
        if (-not $plugged -and $line -match 'plug request: RtMidi Plug') {
            $plugged = $true
            Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\loopback_port.ps1`" -Name `"RtMidi Plug`" -Seconds 8 -StopFile none" -WindowStyle Hidden -RedirectStandardOutput "$out\plug.log" | Out-Null
        }
        if (-not $pagesAt -and $line -match 'PASS in_close$|PASS out_close') { $pagesAt = Get-Date }
    }
    # the test shows each demo page for 45 frames once the ports are closed
    if ($pagesAt -and $shots -lt 6 -and ((Get-Date) - $pagesAt).TotalMilliseconds -gt (500 + 750 * $shots)) { Save-Shot "web_page$shots"; $shots++ }
    if ($script:logs -match 'done pass=') { Read-Cdp 500; break }
}
Save-Shot 'web_end'
$r = Wait-Reply (Send-Cdp 'Runtime.evaluate' @{ expression = 'navigator.userAgent'; returnByValue = $true })
"browser: $($r.result.result.value)"
$ws.Dispose()
Stop-Process -Id $edge.Id -Force -ErrorAction SilentlyContinue
# only the Edge processes of our own profile (never the user's browser)
Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { $_.CommandLine -like "*$Work\edge_profile*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Set-Content $stop '1'
$loop.WaitForExit(5000) | Out-Null
Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue
$script:logs | Set-Content "$out\console.txt" -Encoding utf8
'--- autotest (console) ---'
$script:logs | Where-Object { $_ -match 'RtMidi autotest|exception|error|Error' } | ForEach-Object { $_ -replace '^\[log\] \[RtMidi autotest\] ', '' }
if (Test-Path "$out\plug.log") { '--- plug helper ---'; Get-Content "$out\plug.log" }
