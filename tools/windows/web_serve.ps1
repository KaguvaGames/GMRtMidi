# Serves a folder on http://localhost:<Port>/ (Web MIDI needs a secure context: localhost is one). Stops after Seconds.
param([Parameter(Mandatory)][string]$Root, [int]$Port = 18765, [int]$Seconds = 300)
$types = @{ '.html' = 'text/html'; '.js' = 'text/javascript'; '.json' = 'application/json'; '.png' = 'image/png';
    '.ogg' = 'audio/ogg'; '.mp3' = 'audio/mpeg'; '.wasm' = 'application/wasm'; '.css' = 'text/css'; '.ico' = 'image/x-icon' }
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
$until = (Get-Date).AddSeconds($Seconds)
$task = $l.GetContextAsync()
while ((Get-Date) -lt $until) {
    if (-not $task.Wait(250)) { continue }
    $c = $task.Result
    $task = $l.GetContextAsync()
    $rel = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath.TrimStart('/'))
    if ($rel -eq '') { $rel = 'index.html' }
    $f = Join-Path $Root $rel
    $full = [IO.Path]::GetFullPath($f)
    if ($full.StartsWith([IO.Path]::GetFullPath($Root)) -and (Test-Path $full -PathType Leaf)) {
        $b = [IO.File]::ReadAllBytes($full)
        $t = $types[[IO.Path]::GetExtension($full).ToLower()]
        if ($t) { $c.Response.ContentType = $t }
        $c.Response.ContentLength64 = $b.Length
        $c.Response.OutputStream.Write($b, 0, $b.Length)
    } else { $c.Response.StatusCode = 404 }
    $c.Response.Close()
}
$l.Stop()
