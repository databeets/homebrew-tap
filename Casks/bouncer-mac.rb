cask "bouncer-mac" do
  version "0.1.1"
  sha256 "5cc44c6d494c2d19659c9a8edb223ef3ad9038119362e808c92438b8c73063ab"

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
