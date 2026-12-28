class Jk < Formula
  desc "Jj-native terminal UI for Jujutsu"
  homepage "https://github.com/joshka/jk"
  url "https://static.crates.io/crates/jk/jk-0.4.0.crate"
  sha256 "8d630ed48c896db3fe90c70bd3e00c478f56bdd0a3bfadb57af3716c5573ec40"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url "https://crates.io/api/v1/crates/jk"
    strategy :json do |json|
      json.dig("crate", "max_stable_version")
    end
  end

  depends_on "rust" => :build
  depends_on "jj"

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "jk #{version}", shell_output("#{bin}/jk --version")
    assert_match "A jj-native terminal UI for Jujutsu", shell_output("#{bin}/jk --help")
  end
end
