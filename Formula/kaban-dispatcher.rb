class KabanDispatcher < Formula
  desc "Event-driven agent dispatcher for Kaban boards"
  homepage "https://github.com/databeets/kaban-dispatcher"
  # Placeholder SHA-256; update via `scripts/bump.py` once the v0.1.0 tag is published.
  url "https://github.com/databeets/kaban-dispatcher/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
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

  def post_install
    (etc/"kaban-dispatcher").mkpath
    (var/"kaban-dispatcher").mkpath
    (var/"log").mkpath
  end

  def caveats
    <<~EOS
      Place your dispatcher configuration at:
        #{etc}/kaban-dispatcher/kaban-dispatcher.toml

      Validate your configuration against a running Kaban server:
        kaban-dispatcher --config #{etc}/kaban-dispatcher/kaban-dispatcher.toml --check

      Start the background service:
        brew services start databeets/tap/kaban-dispatcher
    EOS
  end

  service do
    run [opt_bin/"kaban-dispatcher", "--config", etc/"kaban-dispatcher/kaban-dispatcher.toml"]
    keep_alive true
    working_dir var/"kaban-dispatcher"
    log_path var/"log/kaban-dispatcher.log"
    error_log_path var/"log/kaban-dispatcher.log"
  end

  test do
    assert_match "kaban-dispatcher", shell_output("#{bin}/kaban-dispatcher --version")
    assert_match "Usage: kaban-dispatcher", shell_output("#{bin}/kaban-dispatcher --help")
  end
end
