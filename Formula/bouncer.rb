class Bouncer < Formula
  desc "Local capability-enforcing MCP gateway for AI coding agents"
  homepage "https://github.com/databeets/bouncer"
  url "https://github.com/databeets/bouncer/archive/refs/tags/v0.1.2.tar.gz"
  sha256 "10d23f22b01a748e76f7304b8f9570b6df3b75dcbd51c938240667f6fdd3c66c"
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

      Or pass static tokens/secrets via clipboard (never CLI args or browser):
        bouncer provider add linear --url https://mcp.linear.app/mcp --auth static --token-clipboard --clear-clipboard
        bouncer auth set linear --from-clipboard --clear-clipboard

      Create a named persistent grant for each coding harness:
        bouncer grant add claude-code --mode shadow --allow "linear__list_*,linear__get_*"

      Bouncer creates ~/.local/state/databeets at 0700 automatically (do not pre-create a logs/ dir).

      Start the background service (listens on http://127.0.0.1:8090 and ~/.local/state/databeets/bouncer.sock):
        brew services start databeets/tap/bouncer
      Or install the hardened LaunchAgent directly (Umask 077, 0600 rotating log in ~/.local/state/databeets/bouncer.log):
        bouncer service install --load

      Check live status or open the authenticated Web UI:
        bouncer status
        bouncer ui

      Logs for `brew services` are written to:
        #{var}/log/bouncer.log
    EOS
  end

  service do
    run [opt_bin/"bouncer", "serve"]
    keep_alive true
    environment_variables PATH: "#{HOMEBREW_PREFIX}/bin:/usr/local/bin:/usr/bin:/bin"
    working_dir var
    log_path var/"log/bouncer.log"
    error_log_path var/"log/bouncer.log"
  end

  test do
    assert_match "bouncer 0.1.2", shell_output("#{bin}/bouncer --version")
    assert_match "usage: bouncer", shell_output("#{bin}/bouncer --help").downcase

    # Verify isolated mode (-I) blocks CWD shadowing and hostile PYTHONPATH injection.
    (testpath/"bouncer").mkpath
    (testpath/"bouncer/__init__.py").write("raise RuntimeError('cwd bouncer shadowed')\n")
    (testpath/"json.py").write("raise RuntimeError('cwd json shadowed')\n")
    evil = testpath/"evil"
    evil.mkpath
    (evil/"bouncer.py").write("raise RuntimeError('PYTHONPATH shadowed')\n")
    assert_match "bouncer 0.1.2", shell_output("PYTHONPATH='#{evil}' #{bin}/bouncer --version")
  end
end
