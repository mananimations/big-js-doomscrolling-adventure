@echo off
set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ((Get-Content -Raw -LiteralPath $env:SELF) -split '#PSSTART')[-1]"
pause
exit /b
#PSSTART
$page = Join-Path ([IO.Path]::GetDirectoryName($env:SELF)) 'special-strike-doomscroll.html'
if (!(Test-Path -LiteralPath $page)) {
  Write-Host 'Put special-strike-doomscroll.html in the same folder as this launcher.'
  return
}
$server = New-Object Net.HttpListener
$server.Prefixes.Add('http://localhost:8765/')
try { $server.Start() } catch { Write-Host "Could not start. Is the launcher already open? $_"; return }
Start-Process 'http://localhost:8765/'
Write-Host 'Special Strike is running. Keep this window open. Close it to stop.'
while ($server.IsListening) {
  $ctx = $server.GetContext()
  try {
    $bytes = [IO.File]::ReadAllBytes($page)
    $ctx.Response.ContentType = 'text/html; charset=utf-8'
    $ctx.Response.ContentLength64 = $bytes.Length
    $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $ctx.Response.Close()
  } catch { }
}
