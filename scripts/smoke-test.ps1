[CmdletBinding()]
param(
    [string]$Profile = "headless",
    [string]$DshCommand = "dsh",
    [string]$ObscuraPath = "C:\Program Files\0_my_progs\OBSCURA\obscura-x86_64-windows\obscura.exe",
    [int]$TimeoutSeconds = 30
)

$ErrorActionPreference = "Stop"

function Fail {
    param([string]$Message)
    throw $Message
}

function Read-McpResponse {
    param(
        [System.IO.StreamReader]$Reader,
        [string]$Id,
        [int]$TimeoutMilliseconds
    )

    $deadline = [DateTime]::UtcNow.AddMilliseconds($TimeoutMilliseconds)
    while ($true) {
        $remaining = [int]$deadline.Subtract([DateTime]::UtcNow).TotalMilliseconds
        if ($remaining -le 0) {
            throw "Timed out waiting for MCP response $Id."
        }

        $readTask = $Reader.ReadLineAsync()
        if (-not $readTask.Wait($remaining)) {
            throw "Timed out waiting for MCP response $Id."
        }

        $line = $readTask.Result
        if ($null -eq $line) {
            throw "Obscura closed stdout before MCP response $Id."
        }
        if ([string]::IsNullOrWhiteSpace($line)) {
            continue
        }

        try {
            $message = $line | ConvertFrom-Json
        } catch {
            continue
        }

        $idProperty = $message.PSObject.Properties["id"]
        if ($null -ne $idProperty -and [string]($idProperty.Value) -eq $Id) {
            return $message
        }
    }
}

if ($env:OS -ne "Windows_NT") {
    Fail "This smoke test must run on Windows."
}
if ($TimeoutSeconds -lt 1) {
    Fail "TimeoutSeconds must be at least 1."
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$patchPath = Join-Path $repoRoot "cordis.patch.yml"
if (-not (Test-Path -LiteralPath $patchPath -PathType Leaf)) {
    Fail "Plugin manifest not found: $patchPath"
}
if (-not (Test-Path -LiteralPath $ObscuraPath -PathType Leaf)) {
    Fail "Obscura executable not found: $ObscuraPath"
}
$dsh = Get-Command $DshCommand -ErrorAction SilentlyContinue
if ($null -eq $dsh) {
    Fail "DSH CLI '$DshCommand' was not found on PATH."
}

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("dsh-obscura-smoke-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
$originalDshHome = $env:DSH_HOME
$originalTelemetryMode = $env:DSH_TELEMETRY_MODE
$locationPushed = $false
$processStarted = $false
$process = $null

try {
    $env:DSH_HOME = Join-Path $tempRoot "dsh-home"
    $env:DSH_TELEMETRY_MODE = "DISABLED"
    New-Item -ItemType Directory -Path $env:DSH_HOME -Force | Out-Null
    Push-Location $tempRoot
    $locationPushed = $true

    Write-Host "[1/2] Checking DSH plugin composition..."
    $configOutput = & $DshCommand --profile $Profile --patch $patchPath --dump-config 2>&1
    $configExitCode = $LASTEXITCODE
    $configText = $configOutput -join "`n"
    if ($configExitCode -ne 0) {
        Fail "DSH config dump failed with exit code $configExitCode:`n$configText"
    }
    if ($configText -notmatch "serverName:\s*obscura") {
        Fail "DSH config does not contain the obscura MCP server.`n$configText"
    }
    if ($configText -match "OBSCURA_ALLOW_PRIVATE_NETWORK") {
        Fail "Composed DSH config still enables OBSCURA_ALLOW_PRIVATE_NETWORK.`n$configText"
    }
    Write-Host "      DSH config OK; private-network access is not enabled."

    Write-Host "[2/2] Checking Obscura MCP stdio handshake..."
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $ObscuraPath
    $startInfo.Arguments = "mcp --stealth"
    $startInfo.WorkingDirectory = $tempRoot
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardInput = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    [void]$startInfo.EnvironmentVariables.Remove("OBSCURA_ALLOW_PRIVATE_NETWORK")
    $startInfo.EnvironmentVariables["OBSCURA_WEB_SEARCH"] = "keenable"

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $startInfo
    if (-not $process.Start()) {
        Fail "Failed to start Obscura."
    }
    $processStarted = $true
    $stderrTask = $process.StandardError.ReadToEndAsync()
    $writer = $process.StandardInput
    $reader = $process.StandardOutput
    $timeoutMilliseconds = $TimeoutSeconds * 1000

    try {
        $writer.WriteLine('{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"dsh-obscura-smoke","version":"1.0.0"}}}')
        $writer.Flush()
        $initializeResponse = Read-McpResponse -Reader $reader -Id "1" -TimeoutMilliseconds $timeoutMilliseconds
        if ($null -eq $initializeResponse.result -or $null -ne $initializeResponse.error) {
            Fail "Obscura returned an unsuccessful initialize response."
        }

        $writer.WriteLine('{"jsonrpc":"2.0","method":"notifications/initialized","params":{}}')
        $writer.WriteLine('{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}')
        $writer.Flush()
        $toolsResponse = Read-McpResponse -Reader $reader -Id "2" -TimeoutMilliseconds $timeoutMilliseconds
        if ($null -eq $toolsResponse.result -or $null -ne $toolsResponse.error) {
            Fail "Obscura returned an unsuccessful tools/list response."
        }

        $toolNames = @($toolsResponse.result.tools.name)
        if ($toolNames -notcontains "browser_navigate") {
            Fail "Obscura tools/list did not include browser_navigate."
        }
    } catch {
        $stderr = ""
        if ($null -ne $stderrTask -and $stderrTask.IsCompleted) {
            $stderr = $stderrTask.Result
        }
        throw "Obscura MCP handshake failed: $($_.Exception.Message)`n$stderr"
    }

    $writer.Close()
    if (-not $process.WaitForExit(2000)) {
        $process.Kill()
        $process.WaitForExit()
    }
    Write-Host "      Obscura MCP handshake OK; browser_navigate is available."
    Write-Host "Smoke test passed."
}
finally {
    if ($processStarted -and -not $process.HasExited) {
        $process.Kill()
        $process.WaitForExit()
    }
    if ($null -ne $process) {
        $process.Dispose()
    }
    if ($locationPushed) {
        Pop-Location
    }
    $env:DSH_HOME = $originalDshHome
    $env:DSH_TELEMETRY_MODE = $originalTelemetryMode
    Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}
