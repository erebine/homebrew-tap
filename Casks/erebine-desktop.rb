# SPDX-License-Identifier: MIT
# Prebuilt Erebine app (Erebine.app) from Erebine/binaries releases. The app
# has releases of its own there, tagged desktop-macos-vX.Y.Z.
# Pin to the newest of them with scripts/update-formulas.sh.
cask "erebine-desktop" do
  version "4.3.0"
  sha256 "ef292c684a25493e7607f2c5c4518409a4c36d3d4aa6d186c99ab9a587bb10ee"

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
