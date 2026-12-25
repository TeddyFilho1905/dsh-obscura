# @teddy_filho1905/dsh-obscura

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
   - C:\Program Files\OBSCURA\obscura-x86_64-windows\obscura.exe
   - C:\Tools\obscura\obscura-x86_64-windows\obscura.exe
   - %LOCALAPPDATA%\Programs\OBSCURA\obscura-x86_64-windows\obscura.exe

3. Make sure `obscura.exe` runs on its own before installing the plugin.

## Configure the plugin path

The `cordis.patch.yml` file contains the path to your Obscura binary. You must edit it to match where you extracted Obscura:

```yaml
command: 'C:\Path\To\Your\obscura-x86_64-windows\obscura.exe'
```

Replace `C:\Path\To\Your\` with the actual folder where you extracted Obscura on your machine.

## Install in DSH

### Option A: Install from GitHub

In DSH's plugin manager, add this Git URL:

```
https://github.com/TeddyFilho1905/dsh-obscura
```

Then enable the `obscura` entry in your DSH profile.

### Option B: Install from npm

```
npm install @teddy_filho1905/dsh-obscura
```

Then enable the `obscura` entry in your DSH profile.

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
| Private network access | `OBSCURA_ALLOW_PRIVATE_NETWORK=1` |
| Web search | `OBSCURA_WEB_SEARCH=keenable` |

## Best practices

- **Don't hardcode paths** — always update `cordis.patch.yml` to match your Obscura installation location
- **Keep Obscura updated** — check the releases page for new versions
- **Test manually first** — run `obscura.exe` directly to confirm it works before connecting through DSH

## Caveats (read before using)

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
└── docs/               # Obscura documentation
```

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md).

## License

MIT. Obscura binary itself is licensed separately by its upstream author.
