# Verify script for @teddy-filho1905/dsh-obscura
# Run this to check if your plugin setup is correct:
#   .\scripts\verify.ps1 -Profile desktop

param(
    [string]$Profile = "desktop"
)

$ErrorActionPreference = "Stop"

$errors = @()
$warnings = @()

function Check-Result($name, $pass, $message) {
    if ($pass) {
        Write-Host "  [OK] $name" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] $name" -ForegroundColor Red
        $errors += ($name + ': ' + $message)
    }
}

function Check-Warning($name, $message) {
    Write-Host "  [WARN] $name" -ForegroundColor Yellow
    $warnings += ($name + ': ' + $message)
}

Write-Host "=== @teddy-filho1905/dsh-obscura Setup Verification ===" -ForegroundColor Cyan
Write-Host ""

# Determine DSH home
$dshHome = $env:DSH_HOME
if (-not $dshHome) { $dshHome = "$env:USERPROFILE\.dsh" }

$profileDir = "$dshHome\profiles\$Profile"
$pluginDir = Join-Path $profileDir "node_modules\@teddy-filho1905\dsh-obscura"
$patchPath = Join-Path $profileDir "cordis.patch.yml"
$pluginPatchPath = Join-Path $pluginDir "cordis.patch.yml"

Write-Host "Profile directory: $profileDir"
Write-Host "Plugin directory:  $pluginDir"
Write-Host ""

# Check 1: Plugin is installed
$pluginExists = Test-Path -LiteralPath $pluginDir -PathType Container
Check-Result "Plugin installed" $pluginExists "Plugin not found at $pluginDir"

if ($pluginExists) {
    # Check 2: setup.ps1 exists
    $setupExists = Test-Path -LiteralPath (Join-Path $pluginDir "scripts\setup.ps1") -PathType Leaf
    Check-Result "setup.ps1 exists" $setupExists "Missing scripts/setup.ps1"
    
    # Check 3: post-install.ps1 exists
    $postInstallExists = Test-Path -LiteralPath (Join-Path $pluginDir "scripts\post-install.ps1") -PathType Leaf
    Check-Result "post-install.ps1 exists" $postInstallExists "Missing scripts/post-install.ps1"
    
    # Check 4: cordis.patch.yml exists in plugin
    $pluginPatchExists = Test-Path -LiteralPath $pluginPatchPath -PathType Leaf
    Check-Result "Plugin patch file exists" $pluginPatchExists "Missing cordis.patch.yml in plugin"
}

# Check 5: Profile patch file exists
$profilePatchExists = Test-Path -LiteralPath $patchPath -PathType Leaf
Check-Result "Profile cordis.patch.yml exists" $profilePatchExists "Missing cordis.patch.yml in profile"

if ($profilePatchExists) {
    $patchContent = Get-Content -LiteralPath $patchPath -Raw
    
    # Check 6: obscura server entry exists
    $hasObscuraEntry = $patchContent -match "serverName:\s*obscura"
    Check-Result "obscura server entry present" $hasObscuraEntry "No obscura server entry in cordis.patch.yml"
    
    # Check 7: command path is set (not placeholder)
    $hasValidCommand = $patchContent -match "command:\s*\'[^\x27]+\x27" -and $patchContent -notmatch "command:\s*\'C:\\Path\\To\\Your\\obscura-x86_64-windows\\obscura.exe\x27"
    Check-Result "command path configured (not placeholder)" $hasValidCommand "command: line still has placeholder path"
}

# Check 8: Obscura binary exists
$obscuraCandidatePaths = @(
    "C:\Program Files\OBSCURA\obscura-x86_64-windows\obscura.exe",
    "C:\Program Files\obscura\obscura-x86_64-windows\obscura.exe",
    "C:\Tools\obscura\obscura-x86_64-windows\obscura.exe",
    "$env:LOCALAPPDATA\Programs\OBSCURA\obscura-x86_64-windows\obscura.exe",
    "$env:USERPROFILE\.dsh\obscura\obscura.exe"
)
$obscuraFound = $false
$obscuraPathFound = $null
foreach ($p in $obscuraCandidatePaths) {
    if (Test-Path -LiteralPath $p -PathType Leaf) {
        $obscuraFound = $true
        $obscuraPathFound = $p
        break
    }
}
Check-Result "Obscura binary found" $obscuraFound "obscura.exe not found in common locations"

# Summary
Write-Host ""
Write-Host "=== Summary ===" -ForegroundColor Cyan

if ($errors.Count -eq 0) {
    Write-Host "All checks passed! Your setup is ready." -ForegroundColor Green
    Write-Host "Next: enable the obscura entry in DSH plugin manager, then restart DSH."
    exit 0
} else {
    Write-Host "$errors.Count error(s) found:" -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    Write-Host ""
    Write-Host "Fix the errors above, then re-run this verification script." -ForegroundColor Yellow
    exit 1
}
