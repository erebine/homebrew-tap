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
      url "https://github.com/Erebine/binaries/releases/download/v4.0.0/erectl-Darwin-arm64"
      sha256 "e6600a6e378a8fac2a52e8dd507f3351d52bd48206e3b815badead71a9fddc3f"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.0.0/erectl-Darwin-arm64"
      sha256 "e6600a6e378a8fac2a52e8dd507f3351d52bd48206e3b815badead71a9fddc3f"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.0.0/erectl-Linux-x86_64"
      sha256 "e214123c75228426cc0dcdd1a08f52568c1cce1f72d2649984c458ccce4cc553"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v4.0.0/erectl-Linux-aarch64"
      sha256 "3260842e854299faee80780a2d3074e1261b36f78abc9bf788447ea6a2836898"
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
