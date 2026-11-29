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
      url "https://github.com/Erebine/binaries/releases/download/v3.7.1/erectl-Darwin-arm64"
      sha256 "ae2bd9c212e124207d5d9dbb7794f16856b7aee73a051d141c4140f457a3d1c7"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.7.1/erectl-Darwin-arm64"
      sha256 "ae2bd9c212e124207d5d9dbb7794f16856b7aee73a051d141c4140f457a3d1c7"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.7.1/erectl-Linux-x86_64"
      sha256 "bde7efd20540d75a7da077cc522cb27212dbc150fffb52d1ece476f2e06aea53"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v3.7.1/erectl-Linux-aarch64"
      sha256 "34612ce2d000cd3ed0f03c0bd2e5185868cdebdf8de3a40d16856c3887305be0"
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
