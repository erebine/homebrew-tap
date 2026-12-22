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
      url "https://github.com/Erebine/binaries/releases/download/v4.1.0/erectl-Darwin-arm64"
      sha256 "a79ee73f0938884558ce515873a25441be8457584559d6ec6918feb0066d6d9a"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.1.0/erectl-Darwin-arm64"
      sha256 "a79ee73f0938884558ce515873a25441be8457584559d6ec6918feb0066d6d9a"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.1.0/erectl-Linux-x86_64"
      sha256 "4ab603f5d91d2292ea040302e7296b7c75e0a46ec57f4b4727861dd577477aea"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v4.1.0/erectl-Linux-aarch64"
      sha256 "5c8edf0b769e6b7d658a1941558eb1bc02f74588b9ef443d711353ea080b7f7c"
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
