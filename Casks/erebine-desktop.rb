# SPDX-License-Identifier: MIT
# Prebuilt Erebine app (Erebine.app) from Erebine/binaries releases. The app
# has releases of its own there, tagged desktop-macos-vX.Y.Z.
# Pin to the newest of them with scripts/update-formulas.sh.
cask "erebine-desktop" do
  version "4.3.2"
  sha256 "38a50bea27d1785cb1d412e5332d65f5c77c4b70f997402c153673ed623d4012"

  url "https://github.com/Erebine/binaries/releases/download/desktop-macos-v#{version}/Erebine-Desktop-v#{version}.dmg"
  name "Erebine"
  desc "Desktop app for the Erebine platform"
  homepage "https://erebine.ai/"

  livecheck do
    url :url
    regex(/^desktop-macos-v(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Erebine.app"

  zap trash: [
    "~/.config/erebine",
    "~/.local/lib/erebine",
    "~/Library/Preferences/com.erebine.agent.plist",
  ]
end
