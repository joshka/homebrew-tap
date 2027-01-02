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
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.2/betamax-0.7.2-aarch64-apple-darwin.tgz"
      sha256 "8bec11d490208daea511a63be37ce7fac1897bb2c740204c51913da3e370850c"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.2/betamax-0.7.2-x86_64-apple-darwin.tgz"
      sha256 "dcbacbdcdfd7894ed7e20a8a5fef2fc349b4a18f5532018fc5de7bc43852d1f9"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.2/betamax-0.7.2-aarch64-unknown-linux-gnu.tgz"
      sha256 "7aa77f4bc761bb39aed33425b22b059b11fc83d003b76c73c637fe70835a18f5"
    else
      url "https://github.com/joshka/betamax/releases/download/betamax-v0.7.2/betamax-0.7.2-x86_64-unknown-linux-gnu.tgz"
      sha256 "ccdbe6cf136306521ed273e3f04e061a99664ec31a8f4b0e8341af077df16a17"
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
