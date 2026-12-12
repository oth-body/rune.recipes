# Usage: pwsh release/windows.ps1 <slug>
# Builds the Windows release ZIP for a recipe app: the release EXE, an install script and a
# README, in dist/release/<slug>/<version>/<Name>-<version>-windows-<arch>.zip with SHA256SUMS
# beside it. The recipe supplies name and path; Cargo.toml the version and binary.
param([Parameter(Mandatory = $true)][string]$Slug)
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
if (-not (Test-Path "recipes/$Slug.toml")) { throw "no recipe for $Slug" }

# The first `key = "value"` line in a TOML file (enough for the recipe's and the package's).
function Field([string]$Text, [string]$Key) {
    $m = [regex]::Match($Text, "(?m)^$Key = `"([^`"]+)`"")
    if (-not $m.Success) { throw "no $Key in the file" }
    $m.Groups[1].Value
}
$recipe = Get-Content "recipes/$Slug.toml" -Raw
$name = Field $recipe "name"
$project = Field $recipe "path"
$manifestPath = Join-Path $project "Cargo.toml"
$manifest = Get-Content $manifestPath -Raw
$version = Field $manifest "version"
$binary = Field $manifest "name"

Push-Location $project
try {
    if (Get-Command cargo-gc -ErrorAction SilentlyContinue) { cargo gc build --release } else { cargo build --release }
} finally { Pop-Location }
$exe = Join-Path $project "target/release/$binary.exe"
if (-not (Test-Path $exe)) { throw "cargo did not leave $exe" }

$arch = switch ($env:PROCESSOR_ARCHITECTURE) { "ARM64" { "aarch64" } default { "x86_64" } }
$out = Join-Path $root "dist/release/$Slug/$version"
New-Item -ItemType Directory -Force $out | Out-Null
$dirName = "$name-$version-windows-$arch"
$stage = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$dir = Join-Path $stage $dirName
New-Item -ItemType Directory -Force $dir | Out-Null
try {
    Copy-Item $exe (Join-Path $dir "$binary.exe")
    $install = (Get-Content "release/windows-install.ps1" -Raw).Replace("@NAME@", $name).Replace("@BIN@", $binary)
    Set-Content (Join-Path $dir "install.ps1") $install
    @"
$name $version for Windows

Run $binary.exe, or install it for the current user:

  powershell -ExecutionPolicy Bypass -File install.ps1

That copies it to %LOCALAPPDATA%\Programs\$name, adds that folder to your PATH
and makes a Start menu shortcut.
"@ | Set-Content (Join-Path $dir "README.txt")
    $zip = Join-Path $out "$dirName.zip"
    Remove-Item $zip -ErrorAction SilentlyContinue
    Compress-Archive -Path $dir -DestinationPath $zip
} finally { Remove-Item -Recurse -Force $stage }
$hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
"$hash  $dirName.zip" | Set-Content (Join-Path $out "SHA256SUMS")
Write-Host "Built $zip"
