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
      url "https://github.com/Erebine/binaries/releases/download/v3.9.1/erectl-Darwin-arm64"
      sha256 "8e56e8f43f060bdab901f7c8f1a950d64b5b407294167daadeaaa93e4850fb41"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.9.1/erectl-Darwin-arm64"
      sha256 "8e56e8f43f060bdab901f7c8f1a950d64b5b407294167daadeaaa93e4850fb41"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.9.1/erectl-Linux-x86_64"
      sha256 "3307c7940cbf57f130442d9e9f99d3e4f09e0771bce9be65bf0d380ac5c631cd"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v3.9.1/erectl-Linux-aarch64"
      sha256 "7db62836f68dd7b5a5bef29d59b2311c238a93e61217a639ef1c385d48d85c6e"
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
