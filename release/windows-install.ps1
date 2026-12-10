# Installs @NAME@ for the current user: the program in %LOCALAPPDATA%\Programs\@NAME@, that
# folder on the user PATH, and a Start menu shortcut.
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$dir = Join-Path $env:LOCALAPPDATA "Programs\@NAME@"
New-Item -ItemType Directory -Force $dir | Out-Null
Copy-Item (Join-Path $here "@BIN@.exe") $dir -Force

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$parts = @($userPath -split ";" | Where-Object { $_ })
if ($parts -notcontains $dir) {
    [Environment]::SetEnvironmentVariable("Path", (($parts + $dir) -join ";"), "User")
    Write-Host "Added $dir to your PATH (new terminals pick it up)."
}

$shortcut = Join-Path ([Environment]::GetFolderPath("Programs")) "@NAME@.lnk"
$shell = New-Object -ComObject WScript.Shell
$link = $shell.CreateShortcut($shortcut)
$link.TargetPath = Join-Path $dir "@BIN@.exe"
$link.WorkingDirectory = $dir
$link.Save()
Write-Host "Installed @NAME@: $(Join-Path $dir '@BIN@.exe')"
