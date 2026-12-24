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
- **Private network access** (`OBSCURA_ALLOW_PRIVATE_NETWORK=1`): reach `localhost` and LAN dev servers
- **Web search** (`OBSCURA_WEB_SEARCH=keenable`): agent can search for pages before navigating
- **Render**: screenshots, PDF, CSS layout, JavaScript execution

## Binary

Obscura is a standalone Rust binary (not built by DSH). It must already be present at:

```
C:\Program Files\0_my_progs\OBSCURA\obscura-x86_64-windows\obscura.exe
```

Download it from https://github.com/h4ckf0r0day/obscura/releases (the `obscura-x86_64-windows.zip` archive). The archive's default build includes rendering; stealth runtime behavior requires the `-stealth` build variant. `obscura-worker.exe` beside it enables parallel `scrape` (not used by the MCP server).

## Security notes

- HTTP transport is not used; stdio only, launched per session by DSH's MCP manager
- Loopback/RFC1918 fetches are blocked by default unless `OBSCURA_ALLOW_PRIVATE_NETWORK=1` is set
- The MCP server exposes a privileged browser session; only the DSH agent can drive it
- License: Apache 2.0 (Obscura, upstream)
