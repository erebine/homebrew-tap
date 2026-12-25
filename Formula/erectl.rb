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
      url "https://github.com/Erebine/binaries/releases/download/v4.2.0/erectl-Darwin-arm64"
      sha256 "b732b1907ce4f11c826282e98a5137c1d6a3371542b86e776b1bfd3d86ce6dc9"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.2.0/erectl-Darwin-arm64"
      sha256 "b732b1907ce4f11c826282e98a5137c1d6a3371542b86e776b1bfd3d86ce6dc9"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.2.0/erectl-Linux-x86_64"
      sha256 "0b70eb886f155c4cb833dab132a7e24a3258839572cd30dc1403f768e1039533"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v4.2.0/erectl-Linux-aarch64"
      sha256 "a94980333b5ae684f5a58d33142084482f1baf83d11fb7e537ead3cf86480e49"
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
