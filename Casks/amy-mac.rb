cask "amy-mac" do
  version "0.4.0"
  sha256 "2e70e6a93be27ebf399e3c1a0f0a461ca28ed330f1f658fbeb4e2183aac6322d"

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
