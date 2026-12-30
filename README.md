# Databeets Homebrew Tap

Official [Homebrew](https://brew.sh) tap for **Kaban**, **Kaban Dispatcher**, **Amy Inlets**, **Bouncer**, **Mirror**, **Kaban.app**, **Amy.app**, and **Bouncer.app**.

## Install

```sh
brew tap databeets/tap
brew trust databeets/tap   # required by Homebrew 7 for third-party taps

# Kaban server, Web UI (with Timeline/Gantt & 8 workflow templates), CLI (`kaban`), MCP (`kaban mcp`)
brew install databeets/tap/kaban

# Event-driven agent dispatcher (`kaban-dispatcher`)
brew install databeets/tap/kaban-dispatcher

# Read-only signal ingestion (`amy-inlets`), document package CLI (`amy-docs`), Org Brain template & 24 Amy skills
brew install databeets/tap/amy-inlets

# Local capability-enforcing MCP gateway for AI coding agents (`bouncer`)
brew install databeets/tap/bouncer

# Read-only local mirror of GitHub organisations with a scheduling daemon and status API (`mirror`)
brew install databeets/tap/mirror

# Native macOS board app, menu bar item, and Dock badge (macOS 26 Tahoe or newer)
brew install --cask databeets/tap/kaban-mac

# Native macOS Amy menu-bar + Studio Chief of Staff app (macOS 15 Sequoia or newer)
brew install --cask databeets/tap/amy-mac

# Native macOS menubar companion for bouncer MCP gateway (macOS 14 Sonoma or newer)
brew install --cask databeets/tap/bouncer-mac
```

> **Gatekeeper note (`kaban-mac`, `amy-mac`, `bouncer-mac`):** These apps are currently **ad-hoc signed (not Apple notarized)**, so macOS Gatekeeper may block the first launch. If blocked, run `xattr -dr com.apple.quarantine /Applications/Kaban.app` (or `/Applications/Amy.app`, `/Applications/Bouncer.app`) or right-click the app in Finder → **Open**.

### Installing from `main` (`--HEAD`)

Before a tagged release is cut (or to track `main`), install the CLI/server formulae from `HEAD`:

```sh
brew install --HEAD databeets/tap/kaban
brew install --HEAD databeets/tap/kaban-dispatcher
brew install --HEAD databeets/tap/amy-inlets
brew install --HEAD databeets/tap/bouncer
```

> Note: `--HEAD` installs of `kaban` skip the pre-built `web-dist` release asset. To serve the Web UI from a `--HEAD` build, build `web/dist` and set `KABAN_WEB_DIR`.

## Running as background services

### Kaban server

Create the XDG user directories before starting the service so `launchd` can open the log file cleanly:

```sh
mkdir -p ~/.config/databeets ~/.local/share/databeets/kaban ~/.local/state/databeets/logs
brew services start databeets/tap/kaban
```

Default service settings:

| Setting | Value |
|---|---|
| Bind address | `http://127.0.0.1:4180` |
| Storage backend | `sqlite` |
| Optional shared config | `~/.config/databeets/config.toml` |
| Data directory | `~/.local/share/databeets/kaban` |
| Web UI bundle | `$(brew --prefix)/opt/kaban/share/kaban/web` |
| Example workflows | `$(brew --prefix)/opt/kaban/share/kaban/workflows` |
| Log file | `~/.local/state/databeets/logs/kaban.log` |

> **Port note (`4180`):** `kaban`, `kaban-dispatcher`, `amy-inlets`, `Kaban.app`, and `Amy.app` all default to `http://127.0.0.1:4180`.

### Kaban dispatcher

1. Configure your dispatcher in the unified `~/.config/databeets/config.toml` (`[agents]` / `[runners.*]`, optionally `[dispatcher]`; an optional standalone `~/.config/databeets/dispatcher.toml` is also supported) and place agent skills in `~/.config/databeets/skills/`.
2. Verify connectivity and profiles against the running Kaban server:
   ```sh
   kaban-dispatcher --check
   ```
3. Create runtime/log directories and start the service:
   ```sh
   mkdir -p ~/.local/share/databeets/dispatcher ~/.local/state/databeets/logs
   brew services start databeets/tap/kaban-dispatcher
   ```

Logs are written to `~/.local/state/databeets/logs/kaban-dispatcher.log`.

### Amy Inlets & Skills

1. Install the bundled read-only skills from `$(brew --prefix)/opt/amy-inlets/share/amy/skills/` into `~/.config/databeets/skills/` (pass `--link-agents` to also symlink into `~/.agents/skills/`):
   ```sh
   sh "$(brew --prefix)/opt/amy-inlets/share/amy/scripts/install-skills.sh"
   ```
2. Copy and customize your inlets configuration at `~/.config/databeets/inlets.toml` (starter at `$(brew --prefix)/opt/amy-inlets/share/amy/inlets-examples/inlets.toml`; legacy `/opt/homebrew/etc/amy-inlets/inlets.toml` fallback is still supported).
3. Validate and dry-run:
   ```sh
   amy-inlets validate
   amy-inlets run --once --dry-run
   ```
4. Create runtime/log directories and start the service:
   ```sh
   mkdir -p ~/.local/share/databeets/inlets ~/.local/state/databeets/logs
   brew services start databeets/tap/amy-inlets
   ```

Logs are written to `~/.local/state/databeets/logs/amy-inlets.log`.

### Bouncer MCP gateway

1. Add an upstream MCP provider and sign in via OAuth 2.1 (or pass a static token via clipboard — e.g. `--auth static --token-clipboard --clear-clipboard`, or `bouncer auth set <provider> --from-clipboard`):
   ```sh
   bouncer provider add linear --url https://mcp.linear.app/mcp --login
   ```
2. Create a named persistent grant for each coding harness:
   ```sh
   bouncer grant add claude-code --mode shadow --allow "linear__list_*,linear__get_*"
   ```
3. Start the service (listens on `http://127.0.0.1:8090` and `~/.local/state/databeets/bouncer.sock`; Bouncer creates `~/.local/state/databeets` at `0700` automatically — do not pre-create a `logs/` dir):
   ```sh
   brew services start databeets/tap/bouncer
   # Or install the hardened LaunchAgent directly (Umask 077, 0600 rotating log):
   # bouncer service install --load
   ```
4. Open the authenticated Web UI:
   ```sh
   bouncer ui
   ```

Logs are written to `$(brew --prefix)/var/log/bouncer.log` (or `~/.local/state/databeets/bouncer.log` when using `bouncer service install`).

## Release maintenance

Use [`scripts/bump.py`](scripts/bump.py) to update versions, SHA-256 checksums, and locked Python wheel resources when cutting a release:

```sh
# 1. Update Formula/kaban.rb (source tag tarball + pre-built web-dist tarball + uv.lock wheels)
./scripts/bump.py kaban \
  --version 0.1.0 \
  --sha256 <source-tarball-sha256> \
  --web-file /path/to/kaban-web-v0.1.0.tar.gz \
  --sync-resources /path/to/kaban/server/uv.lock

# 2. Update Formula/kaban-dispatcher.rb
./scripts/bump.py kaban-dispatcher \
  --version 0.1.0 \
  --sha256 <source-tarball-sha256>

# 3. Update Casks/kaban-mac.rb
./scripts/bump.py kaban-mac \
  --version 0.1.0 \
  --file /path/to/Kaban-v0.1.0.zip
```

Pass `--dry-run` to preview a unified diff without modifying files.

### Packaging release assets

- **`kaban-web-vX.Y.Z.tar.gz`** (attached to `databeets/kaban` GitHub Release):
  ```sh
  (cd web && npm ci && npm run build)
  tar -czf kaban-web-v0.1.0.tar.gz -C web/dist .
  ```
- **`Kaban-vX.Y.Z.zip`** (attached to `databeets/kaban-mac` GitHub Release):
  ```sh
  ./scripts/build.sh
  ditto -c -k --sequesterRsrc --keepParent \
    build/DerivedData/Build/Products/Release/Kaban.app Kaban-v0.1.0.zip
  ```

## License

[MIT](LICENSE)
