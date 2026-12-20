class Bouncer < Formula
  desc "Local capability-enforcing MCP gateway for AI coding agents"
  homepage "https://github.com/databeets/bouncer"
  url "https://github.com/databeets/bouncer/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "fa7be99b6f521ecc9d303eb0f9a46c15b41272bfa39a472b9d07f25ee498fb4b"
  license "MIT"
  head "https://github.com/databeets/bouncer.git", branch: "main"

  depends_on "python@3.14"

  def install
    # Pure Python 3.11+ stdlib package (zero external runtime dependencies),
    # so this installs 100% offline inside Homebrew's build sandbox.
    (libexec/"lib").install "src/bouncer"

    python3 = Formula["python@3.14"].opt_bin/"python3.14"
    (libexec/"bin").mkpath
    (libexec/"bin/bouncer-entry.py").write <<~PY
      import sys

      sys.path.insert(0, #{(libexec/"lib").to_s.inspect})
      from bouncer.cli import main

      raise SystemExit(main())
    PY
    (bin/"bouncer").write <<~SH
      #!/bin/sh
      exec "#{python3}" -I "#{libexec}/bin/bouncer-entry.py" "$@"
    SH
    chmod 0755, bin/"bouncer"
  end

  def caveats
    <<~EOS
      Add an upstream MCP provider and sign in via OAuth 2.1:
        bouncer provider add linear --url https://mcp.linear.app/mcp --login

      Create a named persistent grant for each coding harness:
        bouncer grant add claude-code --mode shadow --allow "linear__list_*,linear__get_*"

      Create the log directory before starting the background service:
        mkdir -p ~/.local/state/databeets/logs

      Start the background service (listens on http://127.0.0.1:8090 and ~/.local/state/databeets/bouncer.sock):
        brew services start databeets/tap/bouncer

      Check live status or open the authenticated Web UI:
        bouncer status
        bouncer ui

      Logs are written to:
        ~/.local/state/databeets/logs/bouncer.log
    EOS
  end

  service do
    run [opt_bin/"bouncer", "serve"]
    keep_alive true
    working_dir Pathname.new(Dir.home)/".local/state/databeets"
    log_path Pathname.new(Dir.home)/".local/state/databeets/logs/bouncer.log"
    error_log_path Pathname.new(Dir.home)/".local/state/databeets/logs/bouncer.log"
  end

  test do
    assert_match "bouncer 0.1.1", shell_output("#{bin}/bouncer --version")
    assert_match "usage: bouncer", shell_output("#{bin}/bouncer --help").downcase

    # Verify isolated mode (-I) blocks CWD shadowing and hostile PYTHONPATH injection.
    (testpath/"bouncer").mkpath
    (testpath/"bouncer/__init__.py").write("raise RuntimeError('cwd bouncer shadowed')\n")
    (testpath/"json.py").write("raise RuntimeError('cwd json shadowed')\n")
    evil = testpath/"evil"
    evil.mkpath
    (evil/"bouncer.py").write("raise RuntimeError('PYTHONPATH shadowed')\n")
    assert_match "bouncer 0.1.1", shell_output("PYTHONPATH='#{evil}' #{bin}/bouncer --version")
  end
end
