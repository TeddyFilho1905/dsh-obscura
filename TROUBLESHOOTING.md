# Troubleshooting @teddy-filho1905/dsh-obscura

## Common Issues

### "mcp__obscura__browser_navigate" tool not found

The Obscura MCP server is not connected. This usually means:

1. **cordis.patch.yml is missing the obscura entry**
   Run: .\scripts\setup.ps1 -Profile desktop -AutoDownload
   Then: .\scripts\verify.ps1 -Profile desktop

2. **Obscura binary path is wrong**
   Run: .\scripts\setup.ps1 -Profile desktop -ObscuraPath 'C:\path\to\obscura.exe'

3. **Obscura entry not enabled in DSH plugin manager**
   Open DSH plugin manager, find `obscura`, enable it, then restart DSH.

### "Obscura binary not found"

Run setup with auto-download:
   .\scripts\setup.ps1 -Profile desktop -AutoDownload

Or specify the path manually:
   .\scripts\setup.ps1 -Profile desktop -ObscuraPath 'C:\path\to\obscura.exe'

### "cordis.patch.yml does not contain serverName: obscura"

Run post-install:
   .\scripts\post-install.ps1 -Profile desktop -ObscuraPath 'C:\path\to\obscura.exe'

### Server stays disconnected after enabling

1. Verify cordis.patch.yml has the correct command path:
   .\scripts\verify.ps1 -Profile desktop

2. Ensure Obscura binary exists at the configured path:
   Test-Path 'C:\path\to\obscura.exe'

3. Restart DSH completely (close and reopen).

### Web search not working

Set the environment variable before starting DSH:
   $env:OBSCURA_WEB_SEARCH='keenable'
   # Then restart DSH


## Still stuck?

Open an issue at: https://github.com/TeddyFilho1905/dsh-obscura/issues
