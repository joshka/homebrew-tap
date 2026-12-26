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
      url "https://github.com/joshka/wirewolf/releases/download/v0.3.1/wirewolf-v0.3.1-aarch64-apple-darwin.tar.gz"
      sha256 "ba34072af6474e8e71bff024a7895ccad7b012d5f0190c491c37a23950a8c2f3"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.3.1/wirewolf-v0.3.1-x86_64-apple-darwin.tar.gz"
      sha256 "ec57d77e1b65f4a66b48ab5b38b7818b02f56a48659bdf8311de360cfe8584fc"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/wirewolf/releases/download/v0.3.1/wirewolf-v0.3.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ef54f69bd0244dfe748df8b0b9973572a75fea204d1779619c81178f5cb4a5eb"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.3.1/wirewolf-v0.3.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "16c6bc2c3ac5bd84e3b663ec8683a9528b2bcc30c131f8fbfa22f27a058332db"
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
