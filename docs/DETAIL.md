# Obscura stealth browser

Registers Obscura's MCP server (`obscura mcp`, stdio) as a DSH plugin so the agent can browse the web through a stealth headless browser.

## What it does

Once installed, the agent gains MCP tools prefixed `mcp__obscura__` for browser automation:

- `browser_navigate` — open a URL (`waitUntil`: `load`, `domcontentloaded`, `networkidle0`)
- `browser_snapshot` — page URL, title, readable text, and actionable element references
- `browser_screenshot` — viewport as PNG (render build)
- `browser_pdf` — page as embedded PDF (render build)
- `browser_click`, `browser_fill`, `browser_type`, `browser_press_key`, `browser_select_option` — form and UI interaction
- `browser_evaluate` — run JavaScript in the page
- `browser_wait_for` / `browser_wait_for_text` / `browser_wait_for_function` — wait for DOM or JS conditions
- `browser_network_requests`, `browser_console_messages` — diagnostics
- `browser_get_cookies`, `browser_set_cookie`, `browser_clear_cookies`, `browser_storage_state` — session state
- `browser_tab_new`, `browser_tab_list`, `browser_tab_switch`, `browser_tab_close` — multi-tab
- `web_search` (optional) — find pages via Keenable search API

## Features enabled

- **Stealth mode** (`--stealth`): fingerprint randomization, tracker blocking, anti-detection transport — reduces CAPTCHA/bot triggers
- **Web search** (`OBSCURA_WEB_SEARCH=keenable`, opt-in): agent can search for pages before navigating. Disabled by default — set `OBSCURA_WEB_SEARCH=keenable` in your DSH profile env to enable.
- **Render**: screenshots, PDF, CSS layout, JavaScript execution

## Binary

Obscura is a standalone Rust binary (not built by DSH). Download it from https://github.com/h4ckf0r0day/obscura/releases (the `obscura-x86_64-windows.zip` archive) and extract it to a location of your choice.

The archive's default build includes rendering; stealth runtime behavior requires the `-stealth` build variant. `obscura-worker.exe` beside it enables parallel `scrape` (not used by the MCP server).

### Configure the binary path

Set the `OBSCURA_BIN_PATH` environment variable to point to your `obscura.exe` before installing the plugin:

**Windows (PowerShell):**
```powershell
$env:OBSCURA_BIN_PATH='C:\\Program Files\\OBSCURA\\obscura-x86_64-windows\\obscura.exe'
```

**Linux/macOS:**
```bash
export OBSCURA_BIN_PATH=/path/to/obscura
```

The `cordis.patch.yml` template ships with a placeholder command path. Run `scripts\setup.ps1` (or the root `install.ps1` bootstrap) to resolve your Obscura binary and write the real path into your DSH profile's `cordis.patch.yml`. Set `OBSCURA_BIN_PATH` beforehand to have setup pick it up automatically, or pass `-ObscuraPath` explicitly.

## Security notes

- HTTP transport is not used; stdio only, launched per session by DSH's MCP manager
- Loopback/RFC1918 fetches are blocked by default. Set `OBSCURA_ALLOW_PRIVATE_NETWORK=1` only if you explicitly need access to `localhost` or LAN dev servers
- The MCP server exposes a privileged browser session; only the DSH agent can drive it
- License: Apache 2.0 (Obscura, upstream)
