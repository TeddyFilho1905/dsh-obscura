<# Find and change to the DSH plugin folder automatically #>
<#
.SYNOPSIS
Finds and changes to the DSH plugin folder without needing DSH_HOME set manually.

.DESCRIPTION
This script automatically locates the DSH plugin folder (_teddy-filho1905\dsh-obscura)
within the user's DSH profile and changes the PowerShell location to it.
If DSH_HOME environment variable is not set, it tries common default locations.

.EXAMPLE
.\find-plugin-folder.ps1
# Changes location to the plugin folder automatically

.EXAMPLE
.\find-plugin-folder.ps1 -AutoDetect
# Uses AutoDetect mode (default behavior)
#>
function Find-DSHPluginFolder {
    switch -Wildcard ($env:DSH_HOME) {
        "*" { return Join-Path $env:DSH_HOME "profiles\desktop\node_modules\_teddy-filho1905\dsh-obscura\" }
        default { }
    }

    # Common default locations if DSH_HOME is not set
    $locations = @(
        "C:\Users\<YourUsername>\.dsh\profiles\desktop\node_modules\_teddy-filho1905\dsh-obscura\"
    )

    foreach ($path in $locations) {
        if (Test-Path -Path $path -PathType Leaf) {
            return $path
        }
    }

    # Try locating via DSH profile path
    $appData = $env:APPDATA
    if ($appData) {
        $path = Join-Path $appData "..\.dsh\profiles\desktop\node_modules\_teddy-filho1905\dsh-obscura\"
        if (Test-Path $path) {
            return $path
        }
    }

    return $null
}

# Execute the function and change location
$folder = Find-DSHPluginFolder

if ($folder) {
    Write-Host "Found plugin folder: $folder" -ForegroundColor Green
    Set-Location $folder
    Write-Host "Changed to plugin folder successfully!" -ForegroundColor Green
} else {
    Write-Host "Could not find plugin folder automatically." -ForegroundColor Red
    Write-Host "Please run: cd \"C:\Users\<YourUsername>\.dsh\profiles\desktop\node_modules\_teddy-filho1905\dsh-obscura\"" -ForegroundColor Yellow
}