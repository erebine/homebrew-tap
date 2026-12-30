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
      url "https://github.com/Erebine/binaries/releases/download/v4.3.3/erectl-Darwin-arm64"
      sha256 "edb87f51e55b0e3e1fd1513c7359277e6745f7ed7a6786beaf9fff6b86919b06"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.3.3/erectl-Darwin-arm64"
      sha256 "edb87f51e55b0e3e1fd1513c7359277e6745f7ed7a6786beaf9fff6b86919b06"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v4.3.3/erectl-Linux-x86_64"
      sha256 "c4fe3422371ca4c4352b20aabc79d573913ee04db760761bc98fd7cdb403f6c2"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v4.3.3/erectl-Linux-aarch64"
      sha256 "393b4d8159cd8b2d18eaa1ba342a65513d197b4ec25355af205ec3c0ffe4e2d2"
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
