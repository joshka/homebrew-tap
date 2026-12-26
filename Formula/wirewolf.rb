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
      url "https://github.com/joshka/wirewolf/releases/download/v0.3.0/wirewolf-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "ab904a2d27ee4e28e93949940b0ec2dd34a17f3da0fea2612a5df877d97c2137"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.3.0/wirewolf-v0.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "a7675a6c31cec95cd86f3d9aa16ee07db0043d2dad896d4f4c51dd8f6163aace"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/joshka/wirewolf/releases/download/v0.3.0/wirewolf-v0.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "703b68126b11fc1fb77d8bccfeb214c0669795137055774588860289e1c67d0d"
    else
      url "https://github.com/joshka/wirewolf/releases/download/v0.3.0/wirewolf-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a2fa7f0a25b5fe6ba1b273a8c28eb73987d8dd9835ae6b489519560bc437c269"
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
