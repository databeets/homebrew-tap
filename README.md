# Databeets Homebrew Tap

Official [Homebrew](https://brew.sh) tap for **Kaban**, **Kaban Dispatcher**, **Amy Inlets**, **Kaban.app**, and **Amy.app**.

## Install

```sh
brew tap databeets/tap
brew trust databeets/tap   # required by Homebrew 7 for third-party taps

# Kaban server, Web UI (with Timeline/Gantt & 7 workflow templates), CLI (`kaban`), MCP (`kaban mcp`)
brew install databeets/tap/kaban

# Event-driven agent dispatcher (`kaban-dispatcher`)
brew install databeets/tap/kaban-dispatcher

# Read-only signal ingestion (`amy-inlets`), document package CLI (`amy-docs`), Org Brain template & 21 Amy skills
brew install databeets/tap/amy-inlets

# Native macOS board app, menu bar item, and Dock badge (macOS 26 Tahoe or newer)
brew install --cask databeets/tap/kaban-mac

# Native macOS Amy menu-bar + Studio Chief of Staff app (macOS 15 Sequoia or newer)
brew install --cask databeets/tap/amy-mac
```

> **Gatekeeper note (`kaban-mac`, `amy-mac`):** Both apps are currently **ad-hoc signed (not Apple notarized)**, so macOS Gatekeeper may block the first launch. If blocked, run `xattr -dr com.apple.quarantine /Applications/Kaban.app` (or `/Applications/Amy.app`) or right-click the app in Finder → **Open**.

### Installing from `main` (`--HEAD`)

Before a tagged release is cut (or to track `main`), install the CLI/server formulae from `HEAD`:

```sh
brew install --HEAD databeets/tap/kaban
brew install --HEAD databeets/tap/kaban-dispatcher
brew install --HEAD databeets/tap/amy-inlets
```

> Note: `--HEAD` installs of `kaban` skip the pre-built `web-dist` release asset. To serve the Web UI from a `--HEAD` build, build `web/dist` and set `KABAN_WEB_DIR`.

## Running as background services

### Kaban server

```sh
brew services start databeets/tap/kaban
```

Default service settings:

| Setting | Value |
|---|---|
| Bind address | `http://127.0.0.1:4180` |
| Storage backend | `sqlite` |
| Data directory | `$(brew --prefix)/var/kaban` |
| Web UI bundle | `$(brew --prefix)/opt/kaban/share/kaban/web` |
| Example workflows | `$(brew --prefix)/opt/kaban/share/kaban/workflows` |
| Log file | `$(brew --prefix)/var/log/kaban.log` |

> **Port note (`4180` vs. `4100`):** `brew services start databeets/tap/kaban` binds to `http://127.0.0.1:4180`, whereas `Kaban.app` and `kaban-dispatcher` default to `4100`. Point `Kaban.app` (**Settings** → **Server address**), `kaban-dispatcher.toml` (`[server] url`), and `KABAN_URL` at `http://127.0.0.1:4180` when connecting to the Homebrew service (`Amy.app` defaults to `4180`).

### Kaban dispatcher

1. Create your configuration at `$(brew --prefix)/etc/kaban-dispatcher/kaban-dispatcher.toml` with `[server]` `url = "http://127.0.0.1:4180"`.
2. Verify connectivity and profiles against the running Kaban server:
   ```sh
   kaban-dispatcher --config "$(brew --prefix)/etc/kaban-dispatcher/kaban-dispatcher.toml" --check
   ```
3. Start the service:
   ```sh
   brew services start databeets/tap/kaban-dispatcher
   ```

Logs are written to `$(brew --prefix)/var/log/kaban-dispatcher.log`.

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
