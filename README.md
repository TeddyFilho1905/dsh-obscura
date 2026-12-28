# @teddy-filho1905/dsh-obscura

**Community (non-official) DSH plugin** — Obscura stealth browser integration for DeepSeek Harness. Once installed, the DSH agent can browse the web through Obscura with anti-detection features enabled.

<p align="center">
  <img src="icon.svg" width="128" alt="dsh-obscura logo">
</p>

<p align="center">
  <b>Stealth browser automation via MCP</b>
</p>

<p align="center">
  <a href="https://github.com/TeddyFilho1905/dsh-obscura/releases"><b>Release assets</b></a>
  &nbsp;·&nbsp; <a href="#quick-test">Quick Test</a>
  &nbsp;·&nbsp; <a href="#what-you-get">What You Get</a>
  &nbsp;·&nbsp; <a href="#configuration">Configuration</a>
  &nbsp;·&nbsp; <a href="#caveats">Caveats</a>
</p>

## Quick Test

```powershell
mcp__obscura__browser_navigate({ url: 'https://example.com' })
```

## What You Get

After enabling, these MCP tools become available:

- `mcp__obscura__browser_navigate` — open a URL (`waitUntil`: `load`, `domcontentloaded`, `networkidle0`)
- `mcp__obscura__browser_snapshot` — page URL, title, readable text, and actionable element references
- `mcp__obscura__browser_screenshot` — viewport as PNG (render build)
- `mcp__obscura__browser_pdf` — page as embedded PDF (render build)
- `mcp__obscura__browser_click`, `mcp__obscura__browser_fill`, `mcp__obscura__browser_type`, `mcp__obscura__browser_press_key`, `mcp__obscura__browser_select_option` — form and UI interaction
- `mcp__obscura__browser_evaluate` — run JavaScript in the page
- `mcp__obscura__browser_wait_for` / `mcp__obscura__browser_wait_for_text` / `mcp__obscura__browser_wait_for_function` — wait for DOM or JS conditions
- `mcp__obscura__browser_network_requests`, `mcp__obscura__browser_console_messages` — diagnostics
- `mcp__obscura__browser_get_cookies`, `mcp__obscura__browser_set_cookie`, `mcp__obscura__browser_clear_cookies`, `mcp__obscura__browser_storage_state` — session state
- `mcp__obscura__browser_tab_new`, `mcp__obscura__browser_tab_list`, `mcp__obscura__browser_tab_switch`, `mcp__obscura__browser_tab_close` — multi-tab
- `mcp__obscura__web_search` (optional) — find pages via Keenable search API

## Features enabled

- **Stealth mode** (`--stealth`): fingerprint randomization, tracker blocking, anti-detection transport — reduces CAPTCHA/bot triggers
- **Web search** (`OBSCURA_WEB_SEARCH=keenable`, opt-in): agent can search for pages before navigating. Disabled by default — set `OBSCURA_WEB_SEARCH=keenable` in your DSH profile env to enable.
- **Render**: screenshots, PDF, CSS layout, JavaScript execution

## Binary

Obscura is a standalone Rust binary (not built by DSH). Download it from https://github.com/h4ckf0r0day/obscura/releases (the `obscura-x86_64-windows.zip` archive) and extract it to a location of your choice.

The archive's default build includes rendering; stealth runtime behavior requires the `-stealth` build variant. `obscura-worker.exe` beside it enables parallel `scrape` (not used by the MCP server).

## Installation

### Prerequisites (in order)

1. **DSH** `>=0.3.0-rc.5`

### Step 1: Install the Plugin

Open DSH's plugin manager and paste:

```
https://github.com/TeddyFilho1905/dsh-obscura
```

> **Note:** The `desktop` profile is managed exclusively by the DSH GUI (Electron application).
> The `--profile desktop` flag does not work from the CLI — install through the plugin manager UI instead.

Or from the DSH CLI (if your profile supports CLI installation):

```powershell
dsh plugin add https://github.com/TeddyFilho1905/dsh-obscura --profile <your-profile>
```

Or via npm package name:

```powershell
dsh plugin add @teddy-filho1905/dsh-obscura --profile <your-profile>
```

> **Do NOT use `npm install` directly** — DSH plugins are installed through DSH's plugin manager, not npm directly.

### Step 2: Change to plugin folder

After installing, change to the plugin folder in your DSH profile:

```powershell
cd $env:DSH_HOME\profiles\desktop\node_modules\_teddy-filho1905\dsh-obscura\
```

Or, from the DSH command line:

```powershell
cd .\node_modules\_teddy-filho1905\dsh-obscura\
```

### Option 3: Auto-Detect and Change (Recommended)

If you don't know your `DSH_HOME` path, run this script automatically:

```powershell
.\scripts\find-plugin-folder.ps1
```

This script will:
- Detect your DSH_HOME environment variable
- Try common default locations
- Automatically change to the plugin folder if found
- Show you the manual path if automatic detection fails

After running this script, you'll be in the plugin folder ready to run setup.
```

### Step 3: Run setup (optional — configures Obscura)

To download and configure Obscura binary automatically:

```powershell
.\scripts\setup.ps1 -Profile desktop -AutoDownload
```

Or specify your Obscura path manually:

```powershell
.\scripts\setup.ps1 -Profile desktop -ObscuraPath 'C:\Your\Path\to\obscura.exe'
```

## Configuration

| Setting | Description | Default |
|---------|-------------|---------|
| `OBSCURA_BIN_PATH` | Path to your `obscura.exe` binary | Required |
| `OBSCURA_ALLOW_PRIVATE_NETWORK` | Allow localhost/LAN access | Not set (blocked) |
| `OBSCURA_WEB_SEARCH` | Web search provider | Not set (disabled) |
| `failOnStartupError` | Fail DSH if Obscura missing | `false` (non-fatal) |

## Caveats

- **Obscura is a third-party binary** — download from https://github.com/h4ckf0r0day/obscura/releases
- **Stealth mode reduces CAPTCHAs** but doesn't eliminate them
- **Non-official** — community plugin, not maintained by DSH core team
- **Windows only**

## License

MIT. Obscura binary licensed separately by its upstream author.

## Contributing

1. Fork this repo
2. Make your changes
3. Open a pull request against `main`

All changes to `main` must come through a merged pull request. Do not push directly to `main`, and do not merge PR branches locally outside of GitHub's merge workflow.

## Still stuck?

Open an issue at: https://github.com/TeddyFilho1905/dsh-obscura/issues