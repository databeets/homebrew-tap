cask "bouncer-mac" do
  version "0.1.0"
  sha256 "6c65cb5ac6c3c2ed074fd63142ebdcfb9da7fec72ff5ae0f8d5af490270f6de5"

  url "https://github.com/databeets/bouncer-mac/releases/download/v#{version}/Bouncer-v#{version}.zip"
  name "Bouncer"
  desc "Native macOS menubar companion for bouncer MCP gateway"
  homepage "https://github.com/databeets/bouncer-mac"

  depends_on macos: ">= :sonoma"

  app "Bouncer.app"

  zap trash: [
    "~/Library/Application Support/Bouncer",
    "~/Library/Caches/xyz.databeets.bouncer.mac",
    "~/Library/Preferences/xyz.databeets.bouncer.mac.plist",
    "~/Library/Saved Application State/xyz.databeets.bouncer.mac.savedState",
  ]

  caveats <<~EOS
    Bouncer.app connects to bouncer over ~/.local/state/databeets/bouncer.sock.
    Install and start the background gateway if you have not already:
      brew install databeets/tap/bouncer && brew services start databeets/tap/bouncer

    Bouncer.app is currently ad-hoc signed and not Apple notarized, so macOS Gatekeeper may block the first launch.
    If macOS warns that the app cannot be opened or verified, clear the quarantine attribute or use Finder:
      xattr -dr com.apple.quarantine /Applications/Bouncer.app
    Or right-click /Applications/Bouncer.app in Finder and choose Open.
  EOS
end
