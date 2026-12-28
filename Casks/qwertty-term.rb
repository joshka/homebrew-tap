cask "qwertty-term" do
  version "0.5.1"
  sha256 "e0a3036c44de45bab8ed206a77d839465c8097f95ee98e1869382d4523ff2747"

  url "https://github.com/joshka/qwertty-term/releases/download/qwertty-term-v#{version}/qwertty-term-#{version}-aarch64-apple-darwin.zip"
  name "qwertty-term"
  desc "Terminal emulator, a Rust rewrite of Ghostty"
  homepage "https://github.com/joshka/qwertty-term"

  livecheck do
    url :url
    regex(/^qwertty-term-v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on macos: :ventura

  app "qwertty-term.app"
  binary "#{appdir}/qwertty-term.app/Contents/MacOS/qwertty-term"

  zap trash: [
    "~/.config/qwertty-term",
    "~/Library/Preferences/net.joshka.qwertty-term.plist",
    "~/Library/Saved Application State/net.joshka.qwertty-term.savedState",
  ]

  caveats <<~EOS
    qwertty-term is not notarized by Apple, so macOS blocks it the first time.
    To allow it:
      1. Open qwertty-term, and close the warning.
      2. In System Settings > Privacy & Security, scroll down and click Open Anyway.

    After an upgrade, quit and reopen the app to use the new version.
  EOS
end
