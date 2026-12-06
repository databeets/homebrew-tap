cask "kaban-mac" do
  version "0.2.0"
  sha256 "51955fa6db6d46bc2b270a5d2525855c0357c270dab6ad7e53a3f579c072730a"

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
    Kaban.app connects to http://127.0.0.1:4180 by default, matching
    `brew services start databeets/tap/kaban`. You can change the server address
    in Settings (Cmd-,).

    Kaban.app is currently ad-hoc signed and not Apple notarized, so macOS Gatekeeper may block the first launch.
    If macOS warns that the app cannot be opened or verified, clear the quarantine attribute or use Finder:
      xattr -dr com.apple.quarantine /Applications/Kaban.app
    Or right-click /Applications/Kaban.app in Finder and choose Open.
  EOS
end
