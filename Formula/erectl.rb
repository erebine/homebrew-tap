# SPDX-License-Identifier: MIT
# Prebuilt erectl binary from Erebine/binaries releases.
# Pin to the latest stable release with scripts/update-formulas.sh.
class Erectl < Formula
  desc "Erebine command-line client"
  homepage "https://erebine.ai"
  license "MIT"

  depends_on "zstd"

  uses_from_macos "curl"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v4.3.0/erectl-Darwin-arm64"
      sha256 "0b6ef379f7ba49dc53bec1dd581a9b7769d59bd056c86d1ab69485e9d5635859"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.3.0/erectl-Darwin-arm64"
      sha256 "0b6ef379f7ba49dc53bec1dd581a9b7769d59bd056c86d1ab69485e9d5635859"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.3.0/erectl-Linux-x86_64"
      sha256 "22766fbde7771f48ff2cd70ffeaf2cd43c83f6a77e3c4a0aa04ec8e19ec5f69e"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v4.3.0/erectl-Linux-aarch64"
      sha256 "49c5ea18e7c6463afabdb89a576a32d7d7eb956305e39ab935c8e12db6400334"
    end
  end

  def install
    binary = Dir["erectl-*"].first
    # The Linux build finds libzstd and libcurl by soname in the loader's
    # default path, where Homebrew's are not: add their opt directories to
    # its RUNPATH, after the $ORIGIN the build set.
    if OS.linux?
      rpath = %w[zstd curl].map { |dep| formula_opt_lib(dep) }.join(":")
      system "patchelf", "--add-rpath", rpath, binary
    end
    bin.install binary => "erectl"
  end

  test do
    system bin/"erectl", "--help"
  end
end
