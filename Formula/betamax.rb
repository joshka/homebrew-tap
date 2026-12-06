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
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.4.2/betamax-0.4.2-aarch64-apple-darwin.tgz"
      sha256 "0299b8fbde0bc1a4e0e050338adad4d772df48e0aee25a8cc0ceb13d25adecd4"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.4.2/betamax-0.4.2-x86_64-apple-darwin.tgz"
      sha256 "bb51b823ff5ac6428ca6e9bd91fb384b160e6b896d8eaae499576f0389a9df61"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.4.2/betamax-0.4.2-aarch64-unknown-linux-gnu.tgz"
      sha256 "971641945fe59781c65b24bc629169eda1af031ce0942020a13f3273ce37c703"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.4.2/betamax-0.4.2-x86_64-unknown-linux-gnu.tgz"
      sha256 "13b0bc00adbad8aa1fe592e5acfa7bb76c40cb75f6e12a646726211b51ecb303"
    end
  end

  def install
    bin.install "betamax"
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
    assert_match "Rust-first VHS-style terminal capture CLI", shell_output("#{bin}/betamax --help")
  end
end
