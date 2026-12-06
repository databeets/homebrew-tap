class KabanDispatcher < Formula
  desc "Event-driven agent dispatcher for Kaban boards"
  homepage "https://github.com/databeets/kaban-dispatcher"
  url "https://github.com/databeets/kaban-dispatcher/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "fd4e93d7f4d9caa0b7e2d4b22336dab0f4cb9852cfd66e2211dc980b58d0d8fc"
  license "MIT"
  head "https://github.com/databeets/kaban-dispatcher.git", branch: "main"

  depends_on "python@3.14"

  def install
    # Pure Python 3.14 stdlib package (zero external runtime dependencies),
    # so this installs 100% offline inside Homebrew's build sandbox.
    (libexec/"lib").install "src/kaban_dispatcher"

    python3 = Formula["python@3.14"].opt_bin/"python3.14"
    (bin/"kaban-dispatcher").write <<~SH
      #!/bin/sh
      export PYTHONPATH="#{libexec}/lib${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{python3}" -m kaban_dispatcher "$@"
    SH
    chmod 0755, bin/"kaban-dispatcher"
  end

  def caveats
    <<~EOS
      Configure your dispatcher in the unified config file:
        ~/.config/databeets/config.toml
      under `[agents]` / `[runners.*]` (optionally `[dispatcher]`;
      a standalone ~/.config/databeets/dispatcher.toml is also supported).

      Install or place agent skills in:
        ~/.config/databeets/skills/

      Validate your configuration against a running Kaban server:
        kaban-dispatcher --check

      Create runtime and log directories before starting the service:
        mkdir -p ~/.local/share/databeets/dispatcher ~/.local/state/databeets/logs

      Start the background service:
        brew services start databeets/tap/kaban-dispatcher

      Logs are written to:
        ~/.local/state/databeets/logs/kaban-dispatcher.log
    EOS
  end

  service do
    run [opt_bin/"kaban-dispatcher"]
    keep_alive true
    working_dir Pathname.new(Dir.home)/".local/share/databeets/dispatcher"
    log_path Pathname.new(Dir.home)/".local/state/databeets/logs/kaban-dispatcher.log"
    error_log_path Pathname.new(Dir.home)/".local/state/databeets/logs/kaban-dispatcher.log"
  end

  test do
    assert_match "kaban-dispatcher", shell_output("#{bin}/kaban-dispatcher --version")
    assert_match "Usage: kaban-dispatcher", shell_output("#{bin}/kaban-dispatcher --help")
  end
end
