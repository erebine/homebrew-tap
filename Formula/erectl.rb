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
      url "https://github.com/Erebine/binaries/releases/download/v3.7.2/erectl-Darwin-arm64"
      sha256 "89971ba1c01f296b330690245b0a4b09097e327d9e5ff5899412e3d7049ac60c"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.7.2/erectl-Darwin-arm64"
      sha256 "89971ba1c01f296b330690245b0a4b09097e327d9e5ff5899412e3d7049ac60c"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.7.2/erectl-Linux-x86_64"
      sha256 "44af30bc960986b0b054f2d67590d5d0aed0425e69da6d41e5a5afba19843cb5"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v3.7.2/erectl-Linux-aarch64"
      sha256 "27d3b28fa257744cee63776ef5a751735bf8a8efd817834b0c72c2cd75008ec6"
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
