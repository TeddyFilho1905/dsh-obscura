# Post-install script for @teddy-filho1905/dsh-obscura
# Run this once after installing the plugin via Git URL or npm
# It auto-detects your Obscura binary and updates cordis.patch.yml

param(
    [string]$Profile = "desktop",
    [string]$ObscuraPath = $null,
    [switch]$AutoDownload = $false
)

$ErrorActionPreference = "Stop"

$dshHome = $env:DSH_HOME
if (-not $dshHome) { $dshHome = "$env:USERPROFILE\.dsh" }
$profileDir = "$dshHome\profiles\$Profile"
$patchPath = Join-Path $profileDir "cordis.patch.yml"

if (-not (Test-Path -LiteralPath $patchPath -PathType Leaf)) {
    Write-Error "cordis.patch.yml not found at: $patchPath"
    Write-Host "Make sure you've installed the @teddy-filho1905/dsh-obscura plugin first."
    exit 1
}

# Resolve Obscura binary path
if ($ObscuraPath) {
    if (-not (Test-Path -LiteralPath $ObscuraPath -PathType Leaf)) {
        Write-Error "Obscura binary not found at: $ObscuraPath"
        exit 1
    }
    Write-Host "Using Obscura at: $ObscuraPath"
} elseif ($env:OBSCURA_BIN_PATH) {
    $ObscuraPath = $env:OBSCURA_BIN_PATH
    if (-not (Test-Path -LiteralPath $ObscuraPath -PathType Leaf)) {
        Write-Host "OBSCURA_BIN_PATH is set but binary not found at: $ObscuraPath" -ForegroundColor Yellow
        if ($AutoDownload) {
            Write-Host "Falling back to auto-download..." -ForegroundColor Cyan
            $ObscuraPath = $null
        } else {
            Write-Error "Please set OBSCURA_BIN_PATH to a valid obscura.exe path, or re-run with -AutoDownload"
            exit 1
        }
    } else {
        Write-Host "Using Obscura from OBSCURA_BIN_PATH: $ObscuraPath" -ForegroundColor Green
    }
} else {
    $candidatePaths = @(
        "C:\Program Files\OBSCURA\obscura-x86_64-windows\obscura.exe",
        "C:\Program Files\obscura\obscura-x86_64-windows\obscura.exe",
        "C:\Tools\obscura\obscura-x86_64-windows\obscura.exe",
        "$env:LOCALAPPDATA\Programs\OBSCURA\obscura-x86_64-windows\obscura.exe",
        "$env:USERPROFILE\.dsh\obscura\obscura.exe"
    )

    $ObscuraPath = $candidatePaths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1

    if (-not $ObscuraPath) {
        Write-Error "Could not find obscura.exe automatically."
        Write-Host "Checked the following locations:"
        $candidatePaths | ForEach-Object { Write-Host "  - $_" }
        Write-Host ""
        Write-Host "Please specify the path manually:"
        Write-Host "  .\scripts\post-install.ps1 -ObscuraPath 'C:\path\to\obscura.exe'"
        Write-Host "Or set the environment variable:"
        Write-Host "  $env:OBSCURA_BIN_PATH='C:\path\to\obscura.exe'"
        exit 1
    }

    Write-Host "Auto-detected Obscura at: $ObscuraPath"
}

# Read and update cordis.patch.yml - always set the correct command path
$patchContent = Get-Content -LiteralPath $patchPath -Raw

# Replace whatever path is on the command: line (placeholder or previous value)
$newContent = $patchContent -replace "(command:\s*\')[^\x27]*(\')", "`$1$ObscuraPath`$2"

if ($newContent -ne $patchContent) {
    Set-Content -LiteralPath $patchPath -Value $newContent
    Write-Host "Updated cordis.patch.yml with Obscura path: $ObscuraPath"
} else {
    # Content did not change - check if correct path is already present
    if ($patchContent -match "command:\s*'$([regex]::Escape($ObscuraPath))'") {
        Write-Host "cordis.patch.yml already has the correct Obscura path."
    } elseif ($patchContent -match "serverName:\s*obscura") {
        # No command: line found; append one under serverName
        $newContent = $patchContent -replace "(serverName:\s*obscura)", "`$1`r`n        command: \'$ObscuraPath\'"
        Set-Content -LiteralPath $patchPath -Value $newContent
        Write-Host "Added command: line to cordis.patch.yml with Obscura path: $ObscuraPath"
    } else {
        Write-Error "cordis.patch.yml does not contain serverName: obscura."
        exit 1
    }
}

Write-Host ""
Write-Host "=== Next steps ==="
Write-Host "1. Enable the obscura plugin entry in DSH plugin manager"
Write-Host "2. Restart DSH to load the new configuration"
Write-Host "3. Test with: mcp__obscura__browser_navigate({ url: 'https://example.com' })"