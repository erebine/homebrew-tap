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
      url "https://github.com/Erebine/binaries/releases/download/v3.8.0/erectl-Darwin-arm64"
      sha256 "5c881a3fd15d6b8684b08477b5605ae8e78a1ba235e283354e76831f5ecab054"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.8.0/erectl-Darwin-arm64"
      sha256 "5c881a3fd15d6b8684b08477b5605ae8e78a1ba235e283354e76831f5ecab054"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.8.0/erectl-Linux-x86_64"
      sha256 "d760200c6a5685d4cc0235647d716daf45d13ab36f8bc1f15c09e27fcc9a2787"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v3.8.0/erectl-Linux-aarch64"
      sha256 "e0d948948ef939c5a69e88b6fe74617e8fba3796ed1b45544fedde44ab7366fc"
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
