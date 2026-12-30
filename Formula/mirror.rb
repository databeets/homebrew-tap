class Mirror < Formula
  desc "Read-only local mirror of GitHub organisations with a status API"
  homepage "https://github.com/databeets/mirror"
  url "https://github.com/databeets/mirror/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "8927dab9711c4bdf7f952f06ad9a8191d2f46aa84713f814cd23bf0441a0a35b"
  license "MIT"
  head "https://github.com/databeets/mirror.git", branch: "main"

  depends_on "gh"
  depends_on "python@3.14"

  def install
    # Pure Python 3.11+ stdlib package (zero external runtime dependencies),
    # so this installs 100% offline inside Homebrew's build sandbox.
    (libexec/"lib").install "src/mirror"

    python3 = Formula["python@3.14"].opt_bin/"python3.14"
    (libexec/"bin").mkpath
    (libexec/"bin/mirror-entry.py").write <<~PY
      import sys

      sys.path.insert(0, #{(libexec/"lib").to_s.inspect})
      from mirror.cli import main

      raise SystemExit(main())
    PY
    # MIRROR_EXECUTABLE names the stable command, so a LaunchAgent written by
    # `mirror launchagent` keeps working after an upgrade.
    (bin/"mirror").write <<~SH
      #!/bin/sh
      MIRROR_EXECUTABLE="#{opt_bin}/mirror" exec "#{python3}" -I "#{libexec}/bin/mirror-entry.py" "$@"
    SH
    chmod 0755, bin/"mirror"
    pkgshare.install "mirror-github.example.toml"
  end

  def caveats
    <<~EOS
      Create the config and set where the mirror lives:
        mkdir -p ~/.config/databeets
        cp #{opt_pkgshare}/mirror-github.example.toml ~/.config/databeets/mirror-github.toml

      `gh` must be signed in (gh auth login). Then check the scope and run a first sync:
        mirror github plan
        mirror github sync
        mirror github status

      Start the daemon (scheduled syncs and the status API on http://127.0.0.1:4280):
        brew services start databeets/tap/mirror
      Or print a LaunchAgent that pins your config path:
        mirror launchagent

      Logs for `brew services` are written to:
        #{var}/log/mirror.log
    EOS
  end

  service do
    run [opt_bin/"mirror", "serve"]
    keep_alive true
    environment_variables PATH: "#{HOMEBREW_PREFIX}/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
    working_dir var
    log_path var/"log/mirror.log"
    error_log_path var/"log/mirror.log"
  end

  test do
    assert_match "mirror 0.1.0", shell_output("#{bin}/mirror --version")
    assert_match "github", shell_output("#{bin}/mirror sources")

    # Verify isolated mode (-I) blocks CWD shadowing and hostile PYTHONPATH injection.
    (testpath/"mirror").mkpath
    (testpath/"mirror/__init__.py").write("raise RuntimeError('cwd mirror shadowed')\n")
    evil = testpath/"evil"
    evil.mkpath
    (evil/"mirror.py").write("raise RuntimeError('PYTHONPATH shadowed')\n")
    assert_match "mirror 0.1.0", shell_output("PYTHONPATH='#{evil}' #{bin}/mirror --version")
  end
end
