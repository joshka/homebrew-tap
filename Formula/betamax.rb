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
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.0/betamax-0.7.0-aarch64-apple-darwin.tgz"
      sha256 "ff7a8dd88f4daa480a08b3276b27d1f3af6dabbe0a82ce0f14177aeee562aa3e"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.0/betamax-0.7.0-x86_64-apple-darwin.tgz"
      sha256 "93fab035afd172790825b61b698de086feca0421b9e46f69c1988dbb144e1684"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.0/betamax-0.7.0-aarch64-unknown-linux-gnu.tgz"
      sha256 "4857f0dbdc5dc0799ce5d45ace0ee4ff7c9f939170f01702154c31b89f951ba3"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.0/betamax-0.7.0-x86_64-unknown-linux-gnu.tgz"
      sha256 "a49d5f0f8c1c410fb75dc01c9f3fec336cdb5b1dc1a5d065642cba643b27bdac"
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
