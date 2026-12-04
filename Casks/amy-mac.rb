cask "amy-mac" do
  version "0.2.0"
  sha256 "aa7617ed554b3e1a69db075837f5db398370f42ae8b16786158882e10f057d77"

  url "https://github.com/databeets/amy-mac/releases/download/v#{version}/Amy-v#{version}.zip"
  name "Amy"
  desc "Native macOS menu-bar and Studio Chief of Staff client for Amy and Kaban"
  homepage "https://github.com/databeets/amy-mac"

  depends_on macos: ">= :sequoia"

  app "Amy.app"

  zap trash: [
    "~/Library/Application Support/Amy",
    "~/Library/Caches/xyz.databeets.amy.mac",
    "~/Library/Preferences/xyz.databeets.amy.mac.plist",
    "~/Library/Saved Application State/xyz.databeets.amy.mac.savedState",
  ]

  caveats <<~EOS
    Amy.app is currently ad-hoc signed and not Apple notarized, so macOS Gatekeeper may block the first launch.
    If macOS warns that the app cannot be opened or verified, clear the quarantine attribute or use Finder:
      xattr -dr com.apple.quarantine /Applications/Amy.app
    Or right-click /Applications/Amy.app in Finder and choose Open.
  EOS
end
