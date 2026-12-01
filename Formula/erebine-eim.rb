# SPDX-License-Identifier: MIT
# Prebuilt erebine-eim binary, the Erebine Inference Microservice (EIM), from
# Erebine/binaries releases. Renamed from erebine-eim-agent in 2.10; see
# formula_renames.json.
# Pin to the latest stable release with scripts/update-formulas.sh.
class ErebineEim < Formula
  desc "Erebine Inference Microservice (EIM)"
  homepage "https://erebine.ai"
  license "MIT"

  depends_on "zeromq"
  depends_on "zstd"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v3.8.0/erebine-eim-Darwin-arm64"
      sha256 "f10375d1387c327c74814445c1b00c34562dd4df8f30f8c6f4a0fd7e8726473a"
    end
    # There is no Intel macOS build. Homebrew loads a formula only when
    # it has a url for the running system, so this repeats the arm64
    # block and an Intel Mac stops on the arm64 requirement above.
    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.8.0/erebine-eim-Darwin-arm64"
      sha256 "f10375d1387c327c74814445c1b00c34562dd4df8f30f8c6f4a0fd7e8726473a"
    end
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/Erebine/binaries/releases/download/v3.8.0/erebine-eim-Linux-x86_64"
      sha256 "9eafa8973497bd0dfd1f17c86c0b7f8386533c73d25ce1ea64183fbffbfb5f5e"
    end
    on_arm do
      url "https://github.com/Erebine/binaries/releases/download/v3.8.0/erebine-eim-Linux-aarch64"
      sha256 "54ff94f0906c85c1f0910d79c80fee0b9366e15981766b5ed87995c252fccee0"
    end
  end

  def install
    binary = Dir["erebine-eim-*"].first
    # The Linux build finds libzmq and libzstd by soname in the loader's
    # default path, where Homebrew's are not: add their opt directories to
    # its RUNPATH, after the $ORIGIN the build set.
    if OS.linux?
      rpath = %w[zeromq zstd].map { |dep| formula_opt_lib(dep) }.join(":")
      system "patchelf", "--add-rpath", rpath, binary
    end
    bin.install binary => "erebine-eim"
    # The pre-2.10 name, for the units and scripts that still call it.
    bin.install_symlink "erebine-eim" => "erebine-eim-agent"
  end

  test do
    system bin/"erebine-eim", "--help"
    assert_path_exists bin/"erebine-eim-agent"
  end
end
