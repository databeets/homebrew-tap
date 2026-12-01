cask "kaban-mac" do
  version "0.1.0"
  # Replace :no_check with the release SHA-256 via `scripts/bump.py` once v0.1.0 is published.
  sha256 :no_check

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
end
