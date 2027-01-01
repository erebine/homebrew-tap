# SPDX-License-Identifier: MIT
# Prebuilt Erebine app (Erebine.app) from Erebine/binaries releases. The app
# has releases of its own there, tagged desktop-macos-vX.Y.Z.
# Pin to the newest of them with scripts/update-formulas.sh.
cask "erebine-desktop" do
  version "2027.1.3"
  sha256 "9f2eab5f1dc04544a0f45839b315cf115034d2850ab1798c9e7f78f5f006d0ce"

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
