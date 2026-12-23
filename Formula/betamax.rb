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
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.4.3/betamax-0.4.3-aarch64-apple-darwin.tgz"
      sha256 "919d6a05a0fd6588c45eb69990cfa4a8323ec2199589a58fb8d57b0cad08496b"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.4.3/betamax-0.4.3-x86_64-apple-darwin.tgz"
      sha256 "af1d6cc5565654442861c747772cc191bc6f8d9dbaeaffb3c94a9dc5ff811e5e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.4.3/betamax-0.4.3-aarch64-unknown-linux-gnu.tgz"
      sha256 "0c74155b02e5a326642c80db4fbf761a1055d0451918df5ae6ae87a546af3996"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.4.3/betamax-0.4.3-x86_64-unknown-linux-gnu.tgz"
      sha256 "7055c1c61a1710d9c09d0aaa1214f539e146f271a64ab312e561b8ef4f80f1ae"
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
