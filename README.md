# @teddy-filho1905/dsh-obscura

**Community (non-official) DSH plugin** — Obscura stealth browser integration for DeepSeek Harness.

<p align="center"><img src="icon.svg" width="128" alt="dsh-obscura logo"></p>
<p align="center"><b>Stealth browser automation via MCP</b></p>

## Installation (Windows)

Install the plugin, run one PowerShell command, and let setup detect or install Obscura and configure DSH.

### 1. Install the plugin

In the DSH desktop application's plugin manager, install this repository:

~~~text
https://github.com/TeddyFilho1905/dsh-obscura
~~~

The desktop profile is managed by the DSH GUI. Use its plugin manager rather than attempting CLI installation into that profile.

### 2. Run automatic setup

Open PowerShell from any directory and paste this **single-line command**:

~~~powershell
$dshHome = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE '.dsh' }; $profiles = Join-Path $dshHome 'profiles'; $setup = Get-ChildItem -LiteralPath $profiles -Filter 'setup.ps1' -File -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.FullName -match '\\node_modules\\@teddy-filho1905\\dsh-obscura\\scripts\\setup.ps1$' } | Select-Object -First 1 -ExpandProperty FullName; if (-not $setup) { throw 'dsh-obscura was not found. Install it through the DSH plugin manager first.' }; & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $setup
~~~

Setup automatically:
- Locates the installed plugin and DSH profile.
- Reuses an existing Obscura executable when found.
- Otherwise downloads the latest Windows x64 archive from [upstream Obscura releases](https://github.com/h4ckf0r0day/obscura/releases).
- Extracts Obscura and companion runtime files to the standard LocalAppData Programs directory.
- Updates only the Obscura entry in the selected profile.
- Creates a timestamped backup before changing the profile and verifies the result.

No manual directory navigation, YAML editing, environment-variable setup, or executable-path argument is required in the normal flow.

### Optional overrides

Use these only when automatic profile selection is ambiguous or Obscura is installed somewhere non-standard:

~~~powershell
& 'C:\path\to\dsh-obscura\scripts\setup.ps1' -Profile desktop
& 'C:\path\to\dsh-obscura\scripts\setup.ps1' -ObscuraPath 'D:\Apps\Obscura\obscura.exe'
~~~

Use the SkipDownload switch to detect and configure an existing executable without downloading one.

## Verify

Restart DSH after setup, then call:

~~~javascript
mcp__obscura__browser_navigate({ url: 'https://example.com' })
~~~

## Available tools

- browser_navigate — open a URL
- browser_snapshot — page URL, title, readable text, and actionable element references
- browser_screenshot — viewport as PNG
- browser_pdf — page as embedded PDF
- browser_click, browser_fill, browser_type, browser_press_key, browser_select_option — form interaction
- browser_evaluate — run JavaScript in the page
- browser_wait_for, browser_wait_for_text, browser_wait_for_function — wait for page conditions
- browser_network_requests, browser_console_messages — diagnostics
- browser_get_cookies, browser_set_cookie, browser_clear_cookies, browser_storage_state — browser storage
- browser_tab_new, browser_tab_list, browser_tab_switch, browser_tab_close — tabs
- web_search (optional) — Keenable web search

## Configuration

| Setting | Description | Default |
|---|---|---|
| OBSCURA_BIN_PATH | Optional explicit executable path | Auto-detected |
| OBSCURA_ALLOW_PRIVATE_NETWORK | Allow localhost/LAN access | Not set (blocked) |
| OBSCURA_WEB_SEARCH | Web search provider | Not set (disabled) |
| failOnStartupError | Fail DSH startup if Obscura is missing | false |

## Troubleshooting

- **Plugin not found:** install this repository through the DSH plugin manager, then rerun the setup command.
- **No profile found:** launch DSH at least once and confirm the DSH profiles directory exists. For a custom location, set DSH_HOME in the PowerShell session.
- **Multiple profiles:** rerun the setup script with the Profile parameter.
- **Download failed:** check access to GitHub Releases and rerun. Setup is safe to retry.
- **Duplicate Obscura entries:** setup stops without editing the file. Resolve duplicates in DSH, then retry.
- **Restore configuration:** restore the timestamped backup beside cordis.patch.yml.

## Features and caveats

- **Stealth mode** enables fingerprint randomization, tracker blocking, and anti-detection transport. It may reduce CAPTCHA triggers but cannot eliminate them.
- **Rendering** supports screenshots, PDF, CSS layout, and JavaScript execution.
- **Web search** is optional and disabled by default.
- **Third-party binary:** Obscura is maintained separately by [h4ckf0r0day/obscura](https://github.com/h4ckf0r0day/obscura).
- Automated setup described here is Windows-only.
- This is a community plugin, not an official DSH component.

## License

MIT. The Obscura binary is licensed separately by its upstream author.

## Contributing

1. Fork this repository.
2. Make changes on a feature branch.
3. Open a pull request against master.

Changes to master should go through a merged pull request.
