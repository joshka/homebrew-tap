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
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.6.0/betamax-0.6.0-aarch64-apple-darwin.tgz"
      sha256 "c170747d6f7309f968f49f4563f45ed1cda737ff1ee872e42a5cb06ec0252e40"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.6.0/betamax-0.6.0-x86_64-apple-darwin.tgz"
      sha256 "88d4b39cbcabdc7786277de55dffd5aea865ada7e6932b3941d77870d7b27f92"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.6.0/betamax-0.6.0-aarch64-unknown-linux-gnu.tgz"
      sha256 "3b52e29299f71f7145a8fab677e27f7d0895fa0998daa84808d5f5188c0387cc"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.6.0/betamax-0.6.0-x86_64-unknown-linux-gnu.tgz"
      sha256 "faed79e438d485ebd808733972c482769911fe59708738ff71a4ff7ad9e47328"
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
