class AmyInlets < Formula
  desc "Read-only signal ingestion, recurrence scheduler, Org Brain template, and skills for Amy + Kaban"
  homepage "https://github.com/databeets/amy"
  url "https://github.com/databeets/amy/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "ecbe3398118f0fcd50a1805d082eb2935a1d58e86140dddd5c2d82fabc8916aa"
  license "MIT"
  head "https://github.com/databeets/amy.git", branch: "main"

  depends_on "python@3.14"

  def install
    # Pure Python 3.14 stdlib package (zero external runtime dependencies),
    # so this installs 100% offline inside Homebrew's build sandbox.
    (libexec/"lib").install "inlets/src/amy_inlets"

    python3 = Formula["python@3.14"].opt_bin/"python3.14"
    (bin/"amy-inlets").write <<~SH
      #!/bin/sh
      export PYTHONPATH="#{libexec}/lib${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{python3}" -m amy_inlets "$@"
    SH
    chmod 0755, bin/"amy-inlets"

    (share/"amy").install "skills", "org-brain-template", "examples", "scripts"
    (share/"amy/inlets-examples").install Dir["inlets/examples/*"]
  end

  def post_install
    (etc/"amy-inlets").mkpath
    (var/"amy-inlets").mkpath
    (var/"log").mkpath
  end

  def caveats
    <<~EOS
      Example configuration and assets are installed under:
        #{opt_share}/amy/inlets-examples/inlets.toml
        #{opt_share}/amy/skills/
        #{opt_share}/amy/org-brain-template/

      Copy and customize your config at:
        #{etc}/amy-inlets/inlets.toml

      Validate and dry-run before enabling the service:
        amy-inlets validate --config #{etc}/amy-inlets/inlets.toml
        amy-inlets run --once --dry-run --config #{etc}/amy-inlets/inlets.toml

      Start the background service:
        brew services start databeets/tap/amy-inlets
    EOS
  end

  service do
    run [opt_bin/"amy-inlets", "run", "--config", etc/"amy-inlets/inlets.toml"]
    keep_alive true
    working_dir var/"amy-inlets"
    log_path var/"log/amy-inlets.log"
    error_log_path var/"log/amy-inlets.log"
  end

  test do
    assert_match "valid", shell_output("#{bin}/amy-inlets validate --config #{share}/amy/inlets-examples/inlets.toml")
  end
end
