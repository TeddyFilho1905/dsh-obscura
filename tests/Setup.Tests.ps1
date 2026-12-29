Describe "dsh-obscura automatic setup" {
    BeforeEach {
        $script:root = Join-Path $TestDrive ([guid]::NewGuid().ToString("N"))
        $script:dsh = Join-Path $script:root "dsh"
        $script:profile = Join-Path $script:dsh "profiles\desktop"
        $script:plugin = Join-Path $script:profile "node_modules\@teddy-filho1905\dsh-obscura"
        $script:setup = Join-Path $script:plugin "scripts\setup.ps1"
        $script:config = Join-Path $script:profile "cordis.patch.yml"
        $script:exe = Join-Path $script:root "obscura.exe"
        New-Item -ItemType Directory -Path (Split-Path -Parent $script:setup) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot "..\scripts\setup.ps1") -Destination $script:setup
        New-Item -ItemType Directory -Path (Split-Path -Parent $script:config) -Force | Out-Null
        @"
- id: unrelated-server
  config:
    serverName: unrelated
    command: 'keep-this-command'
- id: obscura
  config:
    serverName: obscura
    transport: stdio
    command: 'old-obscura-path'
    args:
      - mcp
      - --stealth
"@ | Set-Content -LiteralPath $script:config -Encoding UTF8
        $bytes = New-Object byte[] (1MB + 16)
        [IO.File]::WriteAllBytes($script:exe, $bytes)
        $script:oldEnv = @{
            DSH_HOME = $env:DSH_HOME
            USERPROFILE = $env:USERPROFILE
            LOCALAPPDATA = $env:LOCALAPPDATA
            TEMP = $env:TEMP
            OBSCURA_BIN_PATH = $env:OBSCURA_BIN_PATH
        }
        $env:DSH_HOME = $script:dsh
        $env:USERPROFILE = $script:root
        $env:LOCALAPPDATA = Join-Path $script:root "local"
        $env:TEMP = Join-Path $script:root "temp"
        $env:OBSCURA_BIN_PATH = $script:exe
    }
    AfterEach {
        foreach ($name in @("DSH_HOME","USERPROFILE","LOCALAPPDATA","TEMP","OBSCURA_BIN_PATH")) {
            $value = $script:oldEnv[$name]
            if ($null -eq $value) { [Environment]::SetEnvironmentVariable($name, $null, "Process") }
            else { [Environment]::SetEnvironmentVariable($name, $value, "Process") }
        }
    }

    It "updates only the Obscura command and creates a backup" {
        & $script:setup
        $content = Get-Content -LiteralPath $script:config -Raw
        $content | Should -Match ([regex]::Escape("command: '" + $script:exe.Replace("\","/") + "'"))
        $content | Should -Match "keep-this-command"
        $backups = @(Get-ChildItem -LiteralPath $script:profile -Filter "cordis.patch.yml.bak.*")
        $backups.Count | Should -Be 1
    }

    It "is idempotent when run a second time" {
        & $script:setup
        $before = @(Get-ChildItem -LiteralPath $script:profile -Filter "cordis.patch.yml.bak.*").Count
        & $script:setup
        $after = @(Get-ChildItem -LiteralPath $script:profile -Filter "cordis.patch.yml.bak.*").Count
        $after | Should -Be $before
    }
}
