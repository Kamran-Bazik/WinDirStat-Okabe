# Start test for the built exe: portable mode, a silent scan, and what it leaves behind.
param([Parameter(Mandatory)][string] $Exe)
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:RUNNER_TEMP 'wds-start'
$app = Join-Path $dir 'app'; $data = Join-Path $dir 'data'; $csv = Join-Path $dir 'out.csv'
New-Item -ItemType Directory -Force $app, (Join-Path $data 'sub') | Out-Null
Copy-Item $Exe (Join-Path $app 'WinDirStat.exe')
New-Item -ItemType File (Join-Path $app 'WinDirStat.ini') | Out-Null
[IO.File]::WriteAllBytes((Join-Path $data 'sub\okabe-known-file.bin'), [byte[]]::new(123456))

$key = 'HKCU:\Software\WinDirStat'
if (Test-Path $key) { throw "$key exists before the test" }

$p = Start-Process (Join-Path $app 'WinDirStat.exe') -ArgumentList '/saveto', "`"$csv`"", "`"$data`"" -PassThru
if (-not $p.WaitForExit(120000)) {
    $net = @(Get-NetTCPConnection -OwningProcess $p.Id -ErrorAction SilentlyContinue)
    Stop-Process -Id $p.Id -Force
    throw "WinDirStat did not finish in 120 s (TCP connections: $($net.Count))"
}
"exit code $($p.ExitCode)"
if ($p.ExitCode -ne 0) { throw 'exit code is not 0' }
$text = Get-Content $csv -Raw
if ($text -notmatch 'okabe-known-file\.bin' -or $text -notmatch '123456') { $text; throw 'the scan result lacks the known file or its size' }
'ok: silent scan wrote the known file and its size'
if (Test-Path $key) { throw "$key was created in portable mode" }
'ok: nothing written to HKCU\Software\WinDirStat'

# The window opens, stays open, and opens no connection.
$p = Start-Process (Join-Path $app 'WinDirStat.exe') -ArgumentList "`"$data`"" -PassThru
Start-Sleep 15
$p.Refresh()
if ($p.HasExited) { throw "the window closed by itself, exit code $($p.ExitCode)" }
$net = @(Get-NetTCPConnection -OwningProcess $p.Id -ErrorAction SilentlyContinue)
"window title: '$($p.MainWindowTitle)', TCP connections: $($net.Count)"
$p.CloseMainWindow() | Out-Null
if (-not $p.WaitForExit(10000)) { Stop-Process -Id $p.Id -Force; 'note: had to stop the window by process id' }
if ($net.Count) { throw 'the program opened a network connection' }
'ok: window ran 15 s without a TCP connection'
$ini = Get-Item (Join-Path $app 'WinDirStat.ini')
if ($ini.Length -eq 0) { throw 'settings were not written to WinDirStat.ini' }
"ok: settings are in WinDirStat.ini ($($ini.Length) bytes)"
if (Test-Path $key) { throw "$key was created by the window run" }
'ok: still nothing in HKCU\Software\WinDirStat'
