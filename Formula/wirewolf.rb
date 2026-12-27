class Wirewolf < Formula
  desc "Shows whether your network is broken, where, and since when"
  homepage "https://github.com/joshka/wirewolf"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/wirewolf/releases/download/v0.4.0/wirewolf-v0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "31b2cbf67308bff37fd4f89037cd9b70a2ef64770d8e9d3d7b7e9cb0f02bcafe"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.4.0/wirewolf-v0.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "c5de9b05740133b8bfd179cf5d2c6e7f0688282e2912246a10019ea8ec1d11f3"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/wirewolf/releases/download/v0.4.0/wirewolf-v0.4.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "bc5f19bd626c4bd32230b29d5e13e8a91c5e20be07875605bd0b604150dd817a"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.4.0/wirewolf-v0.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4feb882bcf7b8977962d2469036f7a2c5f9ea74a0987436aa2fca8f54ff1b81b"
    end
  end

  def install
    bin.install "wirewolf"
  end

  # The service writes its config here when settings change, and its history to var.
  post_install_steps do
    mkdir_p "wirewolf", base: :etc
    mkdir_p "wirewolf", base: :var
  end

  def caveats
    <<~EOS
      The service listens on every network interface, so anyone on your network can open
      the dashboard at port 7465. To keep it to this computer, put this in
      #{etc}/wirewolf/wirewolf.toml and restart the service:
        [server]
        listen = "127.0.0.1:7465"

      The service keeps its history in #{var}/wirewolf.
    EOS
  end

  service do
    run [opt_bin/"wirewolf", "serve"]
    environment_variables WIREWOLF_CONFIG: etc/"wirewolf/wirewolf.toml",
                          WIREWOLF_DB:     var/"wirewolf/wirewolf.db"
    working_dir var/"wirewolf"
    keep_alive true
    log_path var/"log/wirewolf.log"
    error_log_path var/"log/wirewolf.log"
  end

  test do
    assert_match "wirewolf #{version}", shell_output("#{bin}/wirewolf --version")
    assert_match "[server]", shell_output("#{bin}/wirewolf config default")

    port = free_port
    pid = spawn bin/"wirewolf", "serve", "--demo", "--listen", "127.0.0.1:#{port}"
    begin
      output = shell_output("curl -fsS --retry 10 --retry-connrefused http://127.0.0.1:#{port}/")
      assert_match "<title>", output
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
