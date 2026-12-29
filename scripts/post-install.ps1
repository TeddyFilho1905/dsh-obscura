<# Backward-compatible wrapper; all setup logic lives in setup.ps1. #>
[CmdletBinding()]
param([string]$Profile = "", [string]$ObscuraPath = "", [switch]$SkipDownload)
$setup = Join-Path $PSScriptRoot "setup.ps1"
if (-not (Test-Path -LiteralPath $setup -PathType Leaf)) { throw "setup.ps1 not found: $setup" }
$params = @{}
if ($Profile) { $params.Profile = $Profile }
if ($ObscuraPath) { $params.ObscuraPath = $ObscuraPath }
if ($SkipDownload) { $params.SkipDownload = $true }
& $setup @params
exit $LASTEXITCODE
