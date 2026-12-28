cask "wirewolf-app" do
  version "0.5.0"
  sha256 "f96b8c30957f24023e646b0c0c4b8c2a0ad78157427864f17a24b95c71c47252"

  url "https://github.com/joshka/wirewolf/releases/download/v#{version}/Wirewolf_#{version}_universal.dmg"
  name "Wirewolf"
  desc "Shows whether your network is broken, where, and since when"
  homepage "https://github.com/joshka/wirewolf"

  # The disk image is uploaded some time after the release, so look for it rather than the tag.
  livecheck do
    url :url
    regex(/^Wirewolf[._-]v?(\d+(?:\.\d+)+)[._-]universal\.dmg$/i)
    strategy :github_latest do |json, regex|
      json["assets"]&.map { |asset| asset["name"]&.[](regex, 1) }
    end
  end

  depends_on macos: :monterey

  app "Wirewolf.app"

  uninstall quit: "net.joshka.wirewolf"

  zap trash: [
    "~/Library/Application Support/net.joshka.wirewolf",
    "~/Library/Caches/net.joshka.wirewolf",
    "~/Library/LaunchAgents/Wirewolf.plist",
    "~/Library/Preferences/net.joshka.wirewolf.plist",
    "~/Library/Saved Application State/net.joshka.wirewolf.savedState",
    "~/Library/WebKit/net.joshka.wirewolf",
  ]

  caveats <<~EOS
    Wirewolf is not notarized by Apple, so macOS blocks it the first time.
    To allow it:
      1. Open Wirewolf, and close the warning.
      2. In System Settings > Privacy & Security, scroll down and click Open Anyway.

    After an upgrade, quit and reopen the app to use the new version. Closing the
    window doesn't quit it: choose Quit Wirewolf from the Wirewolf menu.
  EOS
end
