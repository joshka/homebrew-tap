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
      url "https://github.com/joshka/wirewolf/releases/download/v0.5.0/wirewolf-v0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "de006f50640b8a980c415ef36e3572b2eac13ee4e1892d9d80ccfbb0670e1f32"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.5.0/wirewolf-v0.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "b8fd76ac718644fd4cbf623563a450f9d45478caeca6bc3ef9e4f04ffc5fbdf1"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/wirewolf/releases/download/v0.5.0/wirewolf-v0.5.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "51749403e39e1f23cca982acf7aca749bbadc9c1450636d3fe5604bfa4b6d126"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.5.0/wirewolf-v0.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "182c83756716b4071a358ffa541d389c3f25e00d34df874bf83c5bd6777afd58"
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
