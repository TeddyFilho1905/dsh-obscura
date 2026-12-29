[CmdletBinding()]
param([string]$Profile = "", [string]$ObscuraPath = "", [switch]$SkipDownload)
$ErrorActionPreference = "Stop"
$upstream = "h4ckf0r0day/obscura"
$assetName = "obscura-x86_64-windows.zip"
$pluginRoot = Split-Path -Parent $PSScriptRoot
function Get-DshHome { if ($env:DSH_HOME) { return [IO.Path]::GetFullPath($env:DSH_HOME) }; if ($env:USERPROFILE) { return Join-Path $env:USERPROFILE ".dsh" }; throw "Cannot determine DSH home. Set DSH_HOME and retry." }
function Resolve-Profile([string]$dshRoot, [string]$requested) {
    $root = Join-Path $dshRoot "profiles"
    if (-not (Test-Path -LiteralPath $root -PathType Container)) { throw "DSH profiles not found at $root. Install the plugin first." }
    if ($requested) { $p = Join-Path $root $requested; if (Test-Path -LiteralPath (Join-Path $p "cordis.patch.yml") -PathType Leaf) { return $p }; throw "Profile '$requested' was not found or has no cordis.patch.yml." }
    $profiles = @(Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue)
    foreach ($p in $profiles) {
        $installed = Join-Path $p.FullName "node_modules\@teddy-filho1905\dsh-obscura"
        if ((Test-Path -LiteralPath $installed -PathType Container) -and ([IO.Path]::GetFullPath($installed).TrimEnd('\') -ieq [IO.Path]::GetFullPath($pluginRoot).TrimEnd('\'))) { return $p.FullName }
    }
    $desktop = Join-Path $root "desktop"
    if (Test-Path -LiteralPath (Join-Path $desktop "cordis.patch.yml") -PathType Leaf) { return $desktop }
    $configured = @($profiles | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName "cordis.patch.yml") -PathType Leaf })
    if ($configured.Count -eq 1) { return $configured[0].FullName }
    if ($configured.Count -gt 1) { throw "Multiple DSH profiles found. Re-run with -Profile <name>." }
    throw "No configured DSH profile found."
}
function Test-Obscura([string]$path) { return $path -and (Test-Path -LiteralPath $path -PathType Leaf) -and ((Get-Item -LiteralPath $path).Length -gt 1MB) }
function Find-Obscura {
    $paths = @()
    if ($env:OBSCURA_BIN_PATH) { $paths += $env:OBSCURA_BIN_PATH }
    $paths += @((Join-Path $env:LOCALAPPDATA "Programs\OBSCURA\obscura-x86_64-windows\obscura.exe"),(Join-Path $env:LOCALAPPDATA "Programs\OBSCURA\obscura.exe"),"C:\Program Files\OBSCURA\obscura-x86_64-windows\obscura.exe","C:\Program Files\obscura\obscura-x86_64-windows\obscura.exe","C:\Tools\obscura\obscura-x86_64-windows\obscura.exe")
    foreach ($p in ($paths | Select-Object -Unique)) { if (Test-Obscura $p) { return (Resolve-Path -LiteralPath $p).Path } }
    $roots = @((Join-Path $env:LOCALAPPDATA "Programs\OBSCURA"),(Join-Path $env:USERPROFILE ".dsh\obscura")) | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Container) }
    foreach ($root in $roots) { $found = Get-ChildItem -LiteralPath $root -Filter obscura.exe -File -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.Length -gt 1MB } | Select-Object -First 1; if ($found) { return $found.FullName } }
    return $null
}
function Install-Obscura {
    $installDir = Join-Path $env:LOCALAPPDATA "Programs\OBSCURA\obscura-x86_64-windows"
    $stage = Join-Path $env:TEMP ("dsh-obscura-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $stage -Force | Out-Null
    try {
        $headers = @{ "User-Agent" = "dsh-obscura-setup"; "Accept" = "application/vnd.github+json" }
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$upstream/releases/latest" -Headers $headers
        $asset = $release.assets | Where-Object { $_.name -eq $assetName } | Select-Object -First 1
        if (-not $asset) { throw "Latest upstream release has no $assetName asset." }
        $zip = Join-Path $stage $assetName
        Write-Host "Downloading Obscura $($release.tag_name) from upstream..." -ForegroundColor Cyan
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip -Headers @{ "User-Agent" = "dsh-obscura-setup" } -UseBasicParsing
        if (-not (Test-Path -LiteralPath $zip -PathType Leaf) -or (Get-Item -LiteralPath $zip).Length -lt 1MB) { throw "Downloaded archive is missing or unexpectedly small." }
        $extract = Join-Path $stage "extracted"
        Expand-Archive -LiteralPath $zip -DestinationPath $extract -Force
        $exe = Get-ChildItem -LiteralPath $extract -Filter obscura.exe -File -Recurse | Select-Object -First 1
        if (-not $exe -or $exe.Length -lt 1MB) { throw "Archive does not contain a valid obscura.exe." }
        New-Item -ItemType Directory -Path $installDir -Force | Out-Null
        Get-ChildItem -LiteralPath $exe.Directory.FullName -Force | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $installDir -Recurse -Force }
        $target = Join-Path $installDir "obscura.exe"
        if (-not (Test-Obscura $target)) { throw "Post-install verification failed: $target" }
        return $target
    } finally { Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue }
}
function Set-ObscuraCommand([string]$config, [string]$exe) {
    $original = Get-Content -LiteralPath $config -Raw
    $nl = [string][char]10
    if ($original.Contains(([string][char]13) + ([string][char]10))) { $nl = ([string][char]13) + ([string][char]10) }
    $lines = [regex]::Split($original, "\r?\n")
    $found = @()
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^(?<indent>\s*)-\s*id:\s*["'']?obscura["'']?\s*(#.*)?$') { $found += $i } }
    if ($found.Count -eq 0) { throw "No id: obscura entry found in $config. Install/enable the plugin through DSH first." }
    if ($found.Count -gt 1) { throw "Multiple id: obscura entries found. No changes made; resolve duplicates first." }
    $start = $found[0]
    $indent = ([regex]::Match($lines[$start], '^\s*')).Value.Length
    $end = $lines.Count
    for ($i = $start + 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^(?<space> *)-\s+(?:id|insert):' -and $Matches.space.Length -le $indent) { $end = $i; break } }
    $block = @($lines[$start..($end - 1)])
    $configIndex = -1
    $commandIndex = -1
    for ($i = 0; $i -lt $block.Count; $i++) { if ($block[$i] -match '^\s*config:\s*(#.*)?$') { $configIndex = $i }; if ($block[$i] -match '^(?<space>\s*)command:\s*.*$') { $commandIndex = $i } }
    if ($configIndex -lt 0) { throw "Obscura entry has no config: section. No changes made." }
    $yaml = "'" + $exe.Replace("'", "''") + "'"
    if ($commandIndex -ge 0) { $pad = ([regex]::Match($block[$commandIndex], '^\s*')).Value; $block[$commandIndex] = $pad + "command: " + $yaml }
    else {
        $pad = ([regex]::Match($block[$configIndex], '^\s*')).Value
        $before = @($block[0..$configIndex])
        $after = @()
        if (($configIndex + 1) -lt $block.Count) { $after = @($block[($configIndex + 1)..($block.Count - 1)]) }
        $block = $before + @($pad + "  command: " + $yaml) + $after
    }
    $newLines = @()
    if ($start -gt 0) { $newLines += @($lines[0..($start - 1)]) }
    $newLines += $block
    if ($end -lt $lines.Count) { $newLines += @($lines[$end..($lines.Count - 1)]) }
    $updated = $newLines -join $nl
    if ($original.EndsWith([string][char]10) -and -not $updated.EndsWith([string][char]10)) { $updated += $nl }
    if ($updated -ceq $original) { Write-Host "Obscura is already configured. No changes needed." -ForegroundColor Green; return }
    $backup = "$config.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item -LiteralPath $config -Destination $backup
    Set-Content -LiteralPath $config -Value $updated -NoNewline -Encoding UTF8
    $check = Get-Content -LiteralPath $config -Raw
    if (-not $check.Contains($yaml)) { Copy-Item -LiteralPath $backup -Destination $config -Force; throw "Verification failed; original configuration restored from $backup." }
    Write-Host "Updated only the Obscura entry. Backup: $backup" -ForegroundColor Green
}
try {
    Write-Host "=== DSH Obscura automatic setup ===" -ForegroundColor Cyan
    $dshRoot = Get-DshHome
    $profileDir = Resolve-Profile -dshRoot $dshRoot -requested $Profile
    $configPath = Join-Path $profileDir "cordis.patch.yml"
    Write-Host "DSH profile: $(Split-Path -Leaf $profileDir)"
    if ($ObscuraPath) { if (-not (Test-Obscura $ObscuraPath)) { throw "Provided executable is missing or invalid: $ObscuraPath" }; $binary = (Resolve-Path -LiteralPath $ObscuraPath).Path }
    else { $binary = Find-Obscura }
    if ($binary) { Write-Host "Using existing Obscura: $binary" -ForegroundColor Green }
    elseif ($SkipDownload) { throw "Obscura was not found. Rerun without -SkipDownload to install it automatically." }
    else { $binary = Install-Obscura; Write-Host "Installed Obscura: $binary" -ForegroundColor Green }
    Set-ObscuraCommand -config $configPath -exe $binary
    Write-Host "Setup complete. Restart DSH to load the MCP configuration." -ForegroundColor Green
    Write-Host "Test: mcp__obscura__browser_navigate({ url: 'https://example.com' })"
} catch { Write-Error ("Setup failed: " + $_.Exception.Message); exit 1 }
