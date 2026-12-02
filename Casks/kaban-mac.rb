cask "kaban-mac" do
  version "0.1.0"
  sha256 "de79627a60e4c948cf2d0c8b866e44d2a5b44fb5ad9ea3c07fdda72485e24b76"

  url "https://github.com/databeets/kaban-mac/releases/download/v#{version}/Kaban-v#{version}.zip"
  name "Kaban"
  desc "Native macOS app, menu bar item, and Dock badge for Kaban"
  homepage "https://github.com/databeets/kaban-mac"

  depends_on macos: :tahoe

  app "Kaban.app"

  zap trash: [
    "~/Library/Caches/xyz.databeets.kaban",
    "~/Library/Containers/xyz.databeets.kaban",
    "~/Library/HTTPStorages/xyz.databeets.kaban",
    "~/Library/Preferences/xyz.databeets.kaban.plist",
    "~/Library/Saved Application State/xyz.databeets.kaban.savedState",
  ]

  caveats <<~EOS
    If you run the Kaban server via Homebrew (`brew services start databeets/tap/kaban`),
    it listens on http://127.0.0.1:4180. Kaban.app defaults to port 4100, so open
    Settings (Cmd-,) and set Server address to http://127.0.0.1:4180.

    Kaban.app is currently ad-hoc signed and not Apple notarized, so macOS Gatekeeper may block the first launch.
    If macOS warns that the app cannot be opened or verified, clear the quarantine attribute or use Finder:
      xattr -dr com.apple.quarantine /Applications/Kaban.app
    Or right-click /Applications/Kaban.app in Finder and choose Open.
  EOS
end
