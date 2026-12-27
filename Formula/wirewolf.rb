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
      url "https://github.com/joshka/wirewolf/releases/download/v0.4.1/wirewolf-v0.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "d9d976bf5b1de4629881f9d6c3c9a642b76a0ec92674013762185df2b37d6312"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.4.1/wirewolf-v0.4.1-x86_64-apple-darwin.tar.gz"
      sha256 "d67de8f31a302502bcc944f76cbf5d8c27864fc86413848036cf73e042e8a5c8"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/wirewolf/releases/download/v0.4.1/wirewolf-v0.4.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "41afd9aed18515a4bfda15716ade023cd9f6684879c332351ca95b13636e9589"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.4.1/wirewolf-v0.4.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "936348ffe92bfec99a3425f6e54a43918496ae39dcb09b72e23f9cbde11df2c1"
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
