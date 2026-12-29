<# Legacy helper; normal setup no longer requires changing directories. #>
[CmdletBinding()]
param([string]$Profile = "desktop")
$ErrorActionPreference = "Stop"
$dshHome = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE ".dsh" }
$root = Join-Path $dshHome "profiles"
if (-not (Test-Path -LiteralPath $root -PathType Container)) { throw "DSH profiles not found: $root" }
$folders = @(Get-ChildItem -LiteralPath $root -Directory | ForEach-Object { Join-Path $_.FullName "node_modules\@teddy-filho1905\dsh-obscura" } | Where-Object { Test-Path -LiteralPath $_ -PathType Container })
$folder = $folders | Select-Object -First 1
if (-not $folder) { throw "Plugin folder not found. Install @teddy-filho1905/dsh-obscura through the DSH plugin manager first." }
Write-Host "Plugin folder: $folder" -ForegroundColor Green
Write-Host "Run setup directly from any directory: & '$folder\scripts\setup.ps1'" -ForegroundColor Cyan
