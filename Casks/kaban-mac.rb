cask "kaban-mac" do
  version "0.1.0"
  # Replace :no_check with the release SHA-256 via `scripts/bump.py` once v0.1.0 is published.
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
    Kaban.app is currently ad-hoc signed and not Apple notarized, so macOS Gatekeeper may block the first launch.
    If macOS warns that the app cannot be opened or verified, clear the quarantine attribute or use Finder:
      xattr -dr com.apple.quarantine /Applications/Kaban.app
    Or right-click /Applications/Kaban.app in Finder and choose Open.
  EOS
end
