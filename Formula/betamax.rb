class Betamax < Formula
  desc "Rust-first VHS-style terminal capture CLI"
  homepage "https://www.joshka.net/betamax/"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    regex(/^betamax-v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.1/betamax-0.7.1-aarch64-apple-darwin.tgz"
      sha256 "92bbbd514cfef6d2f4ee17aeb27f2606b55a1a27b85c0b0662a490a82ca6b989"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.1/betamax-0.7.1-x86_64-apple-darwin.tgz"
      sha256 "aeefbe99fd0b47f0178052e7447e6f1faf33ff1d8e0bfce3afb359fba75b4148"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.1/betamax-0.7.1-aarch64-unknown-linux-gnu.tgz"
      sha256 "e6d9e1304a9f3848586b57980262331b9f1492bdaafb7b7dd9ace3d38059f20c"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.1/betamax-0.7.1-x86_64-unknown-linux-gnu.tgz"
      sha256 "cafab0af7769d188b778170426e4c912d72d0f52de220adb5a3132ff0dea6bb1"
    end
  end

  def install
    bin.install "betamax"
    generate_completions_from_executable(bin/"betamax", "completion")
    system bin/"betamax", "man", "--output-dir", man1
  end

  def caveats
    <<~EOS
      Betamax's video output requires ffmpeg:
        brew install ffmpeg

      This formula installs Betamax's upstream binary release archive. Source builds
      require zig@0.15 because Betamax's vendored libghostty-vt build requires Zig
      0.15.2.
    EOS
  end

  test do
    assert_match "betamax #{version}", shell_output("#{bin}/betamax --version")
    assert_match "Usage: betamax", shell_output("#{bin}/betamax --help")
    assert_path_exists man1/"betamax-run.1"
    assert_match "validate", (zsh_completion/"_betamax").read
  end
end
