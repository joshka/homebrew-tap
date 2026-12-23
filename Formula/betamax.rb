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
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.5.0/betamax-0.5.0-aarch64-apple-darwin.tgz"
      sha256 "9bcc81d223cf393028d137c457755d9e8c89f4a03c9651b730d79d0d568ddf91"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.5.0/betamax-0.5.0-x86_64-apple-darwin.tgz"
      sha256 "3bd9df24a746989390e54701d0c87834bca7382594c78afabed426362972c119"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.5.0/betamax-0.5.0-aarch64-unknown-linux-gnu.tgz"
      sha256 "fa610ad6f8cdeadfc8f843c9e7f23f4a6218618b8d8bad3f37d4ebc82d26b10a"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.5.0/betamax-0.5.0-x86_64-unknown-linux-gnu.tgz"
      sha256 "cbfc43ffdef1a3ceb7b50db2b3e734f3ecd5e8a87771197ed736c556448524df"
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
