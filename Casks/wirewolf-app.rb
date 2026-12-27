cask "wirewolf-app" do
  version "0.4.1"
  sha256 "d17af427ab7b298fa4729663e5c0fa1d1d748bc0e14889492de5aaec84d33c6e"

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
