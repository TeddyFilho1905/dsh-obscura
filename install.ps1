# One-stop setup for @teddy-filho1905/dsh-obscura
# Prerequisite: install the plugin first via DSH GUI (paste URL in plugin manager).
# Then run this script to wire up Obscura:
#   .\install.ps1 -Profile desktop -AutoDownload

param(
    [string]$Profile = "desktop",
    [string]$ObscuraPath = $null,
    [switch]$AutoDownload = $false
)

$ErrorActionPreference = "Stop"

$pluginName = "@teddy-filho1905/dsh-obscura"
$pluginUrl = "https://github.com/TeddyFilho1905/dsh-obscura"

Write-Host "=== @teddy-filho1905/dsh-obscura One-Stop Setup ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Verify plugin is installed (DSH GUI manages desktop profile)
Write-Host "[1/2] Checking plugin installation..."

# Determine DSH home
$dshHome = $env:DSH_HOME
if (-not $dshHome) { $dshHome = "$env:USERPROFILE\.dsh" }

$pluginDir = Join-Path $dshHome "profiles\$Profile\node_modules\$pluginName"
$setupScript = Join-Path $pluginDir "scripts\setup.ps1"

if (-not (Test-Path -LiteralPath $setupScript -PathType Leaf)) {
    Write-Error "Plugin not found at $pluginDir" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Please install the plugin first via DSH GUI:"
    Write-Host "  1. Open DSH plugin manager"
    Write-Host "  2. Paste: $pluginUrl"
    Write-Host "  3. Install, then re-run this script"
    exit 1
}

Write-Host "Plugin found at: $pluginDir" -ForegroundColor Green

# Step 2: Run setup.ps1
Write-Host ""
Write-Host "[2/2] Configuring Obscura binary..."

if ($ObscuraPath) {
    Write-Host "Running: $setupScript -Profile $Profile -ObscuraPath $ObscuraPath -AutoDownload:$AutoDownload"
    & $setupScript -Profile $Profile -ObscuraPath $ObscuraPath -AutoDownload:$AutoDownload
} else {
    Write-Host "Running: $setupScript -Profile $Profile -AutoDownload:$AutoDownload"
    & $setupScript -Profile $Profile -AutoDownload:$AutoDownload
}

if (-not $?) {
    Write-Error "setup.ps1 failed with exit code $LASTEXITCODE."
    exit 1
}

Write-Host ""
Write-Host "=== Install complete ===" -ForegroundColor Green
Write-Host "Next: enable the obscura entry in DSH plugin manager, then restart DSH."
Write-Host 'Test with: mcp__obscura__browser_navigate({ url: ''https://example.com'' })'
