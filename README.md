# @teddy-filho1905/dsh-obscura

**Community (non-official) DSH plugin** — Obscura stealth browser integration for DeepSeek Harness.

## What it does

Registers [Obscura](https://github.com/h4ckf0r0day/obscura), a stealth headless browser, as an MCP server inside DeepSeek Harness. Once installed, the DSH agent can browse the web through Obscura with anti-detection features enabled.

## Why this exists

DSH doesn't ship a stealth browser by default. This plugin lets the community add one manually, without waiting for official support.

## Requirements

Before installing this plugin, you must install Obscura separately:

1. Download `obscura-x86_64-windows.zip` from:
   https://github.com/h4ckf0r0day/obscura/releases

2. Extract it to a location of your choice. Common locations:
   - C:\\Program Files\\OBSCURA\\obscura-x86_64-windows\\obscura.exe
   - C:\\Tools\\obscura\\obscura-x86_64-windows\\obscura.exe
   - %LOCALAPPDATA%\\Programs\\OBSCURA\\obscura-x86_64-windows\\obscura.exe

3. Make sure `obscura.exe` runs on its own before installing the plugin.

## Install in DSH

### Option A: Install from GitHub (recommended)

1. Open DSH's plugin manager in the Web GUI or desktop app
2. Click **"Add plugin"**
3. Enter this Git URL:
   ```
   https://github.com/TeddyFilho1905/dsh-obscura
   ```
4. Click **Install**
5. **Edit `cordis.patch.yml`** — change the `command` path to match where you extracted Obscura:
   ```yaml
   command: 'C:\\Path\\To\\Your\\obscura-x86_64-windows\\obscura.exe'
   ```
6. Enable the `obscura` entry in your DSH profile

### Option B: Install from npm

```
npm install @teddy-filho1905/dsh-obscura
```

Then enable the `obscura` entry in your DSH profile and edit `cordis.patch.yml` with your Obscura path.

## Smoke test (Windows)

Run the smoke test script to verify the plugin is properly configured:

```powershell
# Set the path to your Obscura binary
$env:OBSCURA_BIN_PATH='C:\\Program Files\\OBSCURA\\obscura-x86_64-windows\\obscura.exe'

# Run from the repository root
powershell -NoProfile -File .\scripts\smoke-test.ps1
```

**Note:** The smoke test requires the DSH CLI (`dsh` command). If you're using the desktop Electron app, the profile is managed by the app and the CLI may not work with it. In that case, test directly in DSH using the MCP tools listed below.

## What you get

After enabling, these MCP tools become available to the DSH agent:

- `mcp__obscura__browser_navigate` — open a URL
- `mcp__obscura__browser_snapshot` — read page text and elements
- `mcp__obscura__browser_screenshot` — capture page as PNG
- `mcp__obscura__browser_fill`, `mcp__obscura__browser_click` — interact with pages
- `mcp__obscura__web_search` — search the web (Keenable API)
- ...and more (see `docs/DETAIL.md`)

## Features

| Feature | Setting |
|---------|---------|
| Stealth mode | `--stealth` flag |
| Private network access (opt-in) | `OBSCURA_ALLOW_PRIVATE_NETWORK=1`; disabled by default |
| Web search | `OBSCURA_WEB_SEARCH=keenable` (opt-in — disabled by default) |

## Best practices

- **Don't hardcode paths** — always update `cordis.patch.yml` to match your Obscura installation location
- **Keep Obscura updated** — check the releases page for new versions
- **Test manually first** — run `obscura.exe` directly to confirm it works before connecting through DSH

## Configuration

| Setting | Description | Default |
|---------|-------------|---------|
| `OBSCURA_BIN_PATH` | Path to your `obscura.exe` binary | *(required — set before installing)* |
| `OBSCURA_ALLOW_PRIVATE_NETWORK` | Allow Obscura to reach localhost/LAN | *not set (blocked by default)* |
| `OBSCURA_WEB_SEARCH` | Web search provider (`keenable`) | *not set (disabled by default — opt-in)* |
| `failOnStartupError` | Fail DSH startup if `obscura.exe` cannot launch | `false` — Obscura failure is **non-fatal**; DSH starts but the MCP server is unavailable |

### Windows setup example

```powershell
$env:OBSCURA_BIN_PATH='C:\\Program Files\\OBSCURA\\obscura-x86_64-windows\\obscura.exe'
```

Then install the plugin in DSH with the `OBSCURA_BIN_PATH` environment variable set.

---

## Privacy & Third-Party Services

### Web Search (Keenable API)

Web search is **disabled by default**. When `OBSCURA_WEB_SEARCH=keenable` is set, the DSH agent can search for pages before navigating. Search queries are sent to the Keenable search API, a third-party service operated independently of this plugin.

- To enable, set `OBSCURA_WEB_SEARCH: keenable` in `cordis.patch.yml` env (or your DSH profile env).
- Search queries may include user input — avoid entering sensitive data (passwords, PII, credentials) in search terms.
- Keenable logs are governed by their own privacy policy — review it before enabling web search.
- To disable, unset `OBSCURA_WEB_SEARCH` or remove it from `cordis.patch.yml` env.

### Third-Party Binary (Obscura)

This plugin does not bundle the Obscura binary. You download it separately from https://github.com/h4ckf0r0day/obscura/releases.
Obscura is licensed separately (Apache 2.0) by its upstream author.

---

## Caveats (read before using)

- **Non-fatal startup.** `failOnStartupError` is `false`, so if `obscura.exe` is missing or misconfigured, DSH still starts — the Obscura MCP server simply won't be available. Verify `obscura.exe` runs standalone before installing, and check DSH plugin status if browser tools are missing.
- **Obscura is a third-party binary.** This plugin does not bundle it. You download it yourself.
- **Stealth mode reduces CAPTCHAs but doesn't eliminate them.** Some sites (like Google search) may still block automated traffic.
- **Non-official.** This is a community plugin, not maintained by the DSH core team.
- **Windows only.** The configured binary path is Windows-specific.

## File structure

```
dsh-obscura/
├── package.json        # npm package manifest
├── cordis.patch.yml    # DSH plugin manifest (registers obscura MCP server)
├── README.md           # this file
├── LICENSE             # MIT license
├── CONTRIBUTING.md     # how to contribute
├── .gitignore          # git ignore rules
├── scripts/            # Windows smoke test
├── docs/               # Obscura documentation
├── locale/en.json      # UI strings for DSH plugin manager
├── icon.svg            # Plugin icon for DSH UI
└── .github/            # CI workflow
```

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md).

## License

MIT. Obscura binary itself is licensed separately by its upstream author.