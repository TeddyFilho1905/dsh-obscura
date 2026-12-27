# One-stop setup for @teddy-filho1905/dsh-obscura
# Checks for Obscura, optionally auto-downloads it, runs post-install, and validates configuration.

param(
    [string]$Profile = "desktop",
    [string]$ObscuraPath = $null,
    [switch]$AutoDownload = $false
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $PSScriptRoot
$postInstall = Join-Path $scriptDir "scripts\post-install.ps1"
$patchPath = Join-Path $scriptDir "cordis.patch.yml"

$obscuraRepo = "h4ckf0r0day/obscura"
$obscuraAssetName = "obscura-x86_64-windows.zip"
$defaultInstallDir = Join-Path $env:LOCALAPPDATA "Programs\OBSCURA\obscura-x86_64-windows"

Write-Host "=== @teddy-filho1905/dsh-obscura Setup ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Resolve Obscura binary path
if ($ObscuraPath) {
    if (-not (Test-Path -LiteralPath $ObscuraPath -PathType Leaf)) {
        Write-Error "Obscura binary not found at: $ObscuraPath"
        exit 1
    }
    Write-Host "Using Obscura at: $ObscuraPath" -ForegroundColor Green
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
    }
    Write-Host "Using Obscura from OBSCURA_BIN_PATH: $ObscuraPath" -ForegroundColor Green
} else {
    $commonPaths = @(
        "C:\Program Files\OBSCURA\obscura-x86_64-windows\obscura.exe",
        "C:\Program Files\obscura\obscura-x86_64-windows\obscura.exe",
        "C:\Tools\obscura\obscura-x86_64-windows\obscura.exe",
        "$env:LOCALAPPDATA\Programs\OBSCURA\obscura-x86_64-windows\obscura.exe",
        "$env:USERPROFILE\.dsh\obscura\obscura.exe"
    )
    $found = $commonPaths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if ($found) {
        $ObscuraPath = $found
        Write-Host "Found Obscura at: $ObscuraPath" -ForegroundColor Green
    }
}

# Step 1b: Auto-download if not found and -AutoDownload is set
if (-not $ObscuraPath) {
    if (-not $AutoDownload) {
        Write-Host "Obscura binary not found." -ForegroundColor Yellow
        Write-Host "Options:"
        Write-Host "  1. Download manually from: https://github.com/$obscuraRepo/releases"
        Write-Host "     Extract the zip, then re-run with -ObscuraPath 'C:\path\to\obscura.exe'"
        Write-Host "  2. Or re-run with -AutoDownload to fetch the latest release automatically:"
        Write-Host "     .\scripts\setup.ps1 -Profile $Profile -AutoDownload"
        exit 1
    }

    Write-Host "Obscura not found locally. Auto-downloading latest release from GitHub..." -ForegroundColor Cyan

    try {
        $apiUrl = "https://api.github.com/repos/$obscuraRepo/releases/latest"
        Write-Host "Querying GitHub API: $apiUrl"
        $release = Invoke-RestMethod -Uri $apiUrl

        $asset = $release.assets | Where-Object { $_.name -eq $obscuraAssetName } | Select-Object -First 1
        if (-not $asset) {
            Write-Error "Could not find '$obscuraAssetName' in the latest release of $obscuraRepo."
            Write-Host "Available assets: $($release.assets.name -join ', ')"
            exit 1
        }

        $downloadUrl = $asset.browser_download_url
        Write-Host "Found asset: $obscuraAssetName" -ForegroundColor Green
        Write-Host "Download URL: $downloadUrl"

        New-Item -ItemType Directory -Path $defaultInstallDir -Force | Out-Null
        $zipPath = Join-Path $defaultInstallDir "$obscuraAssetName"

        Write-Host "Downloading to: $zipPath"

        $webClient = New-Object System.Net.WebClient
        $script:dlProgress = @{ percent = 0; received = 0; total = 0 }

        $job = Register-ObjectEvent -InputObject $webClient -EventName DownloadProgressChanged -SourceIdentifier DownloadProgress -Action {
            $script:dlProgress.percent = $e.ProgressPercentage
            $script:dlProgress.received = $e.BytesReceived
            $script:dlProgress.total = $e.TotalBytesToReceive
        }

        $webClient.DownloadFileAsync($downloadUrl, $zipPath)

        while ($webClient.IsBusy) {
            $receivedMB = [math]::Round($script:dlProgress.received / 1MB, 2)
            $totalMB = [math]::Round($script:dlProgress.total / 1MB, 2)
            Write-Progress -Activity "Downloading Obscura" -Status "$($script:dlProgress.percent)% ($receivedMB MB / $totalMB MB)" -PercentComplete $script:dlProgress.percent
            Start-Sleep -Milliseconds 200
        }

        Unregister-Event -SourceIdentifier DownloadProgress -ErrorAction SilentlyContinue
        Remove-Event -SourceIdentifier DownloadProgress -ErrorAction SilentlyContinue
        $webClient.Dispose()
        Write-Progress -Activity "Downloading Obscura" -Completed

        Write-Host "Extracting archive..."
        Expand-Archive -Path $zipPath -DestinationPath $defaultInstallDir -Force

        $ObscuraPath = Join-Path $defaultInstallDir "obscura.exe"
        if (-not (Test-Path -LiteralPath $ObscuraPath -PathType Leaf)) {
            Write-Error "Expected obscura.exe not found after extraction at: $ObscuraPath"
            exit 1
        }

        Write-Host "Obscura downloaded and extracted to: $ObscuraPath" -ForegroundColor Green
    } catch {
        Write-Error "Auto-download failed: $($_.Exception.Message)"
        exit 1
    }
}

# Step 2: Run post-install to wire the path into cordis.patch.yml
Write-Host ""
Write-Host "[1/2] Configuring cordis.patch.yml..."
& $postInstall -Profile $Profile -ObscuraPath $ObscuraPath

# Step 3: Validate the patch file contains the obscura server entry
Write-Host ""
Write-Host "[2/2] Validating plugin manifest..."
$content = Get-Content -LiteralPath $patchPath -Raw
if ($content -match "serverName:\s*obscura") {
    Write-Host "Plugin manifest looks good." -ForegroundColor Green
} else {
    Write-Error "cordis.patch.yml does not define the obscura MCP server."
}

Write-Host ""
Write-Host "=== Setup complete ===" -ForegroundColor Green
Write-Host "Next: enable the obscura entry in DSH plugin manager, then restart DSH."
Write-Host "Test with: mcp__obscura__browser_navigate({ url: 'https://example.com' })"
