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
      url "https://github.com/Erebine/binaries/releases/download/v4.2.1/erectl-Darwin-arm64"
      sha256 "cbe898a3e45db6d96bb98a195c099802ad344dcf724d6c71fce477391c01d1c2"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.2.1/erectl-Darwin-arm64"
      sha256 "cbe898a3e45db6d96bb98a195c099802ad344dcf724d6c71fce477391c01d1c2"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.2.1/erectl-Linux-x86_64"
      sha256 "a67888189ec869a426392ff363887f487f6ad3194623bdc8091ff8aaf757dad9"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v4.2.1/erectl-Linux-aarch64"
      sha256 "2728ddb65e64f67cbc838cb5db83d45cafdbc9bb9cc873ab60becd62de5fe520"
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
