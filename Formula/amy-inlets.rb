class AmyInlets < Formula
  desc "Amy CLIs (amy-inlets + amy-docs), Org Brain template, and 21 portable Agent Skills"
  homepage "https://github.com/databeets/amy"
  url "https://github.com/databeets/amy/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "a2f53155c48e9d78fd4397e5fa014491ad31036517b821cbce82bc1686cbcbac"
  license "MIT"
  head "https://github.com/databeets/amy.git", branch: "main"

  depends_on "python@3.14"

  def install
    # Pure Python 3.14 stdlib packages (zero external runtime dependencies),
    # so both CLIs install 100% offline inside Homebrew's build sandbox.
    (libexec/"lib").install "inlets/src/amy_inlets"
    (libexec/"lib").install "docs-cli/src/amy_docs"

    python3 = Formula["python@3.14"].opt_bin/"python3.14"
    (bin/"amy-inlets").write <<~SH
      #!/bin/sh
      export PYTHONPATH="#{libexec}/lib${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{python3}" -m amy_inlets "$@"
    SH
    chmod 0755, bin/"amy-inlets"

    (bin/"amy-docs").write <<~SH
      #!/bin/sh
      export PYTHONPATH="#{libexec}/lib${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{python3}" -m amy_docs "$@"
    SH
    chmod 0755, bin/"amy-docs"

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
      Installs both `amy-inlets` and `amy-docs` CLIs.
      Example configuration, skills, and Org Brain starter live under:
        #{opt_share}/amy/inlets-examples/inlets.toml
        #{opt_share}/amy/skills/
        #{opt_share}/amy/org-brain-template/

      Verify `amy-docs` environment & adapters:
        amy-docs doctor

      Copy and customize your inlets config at:
        #{etc}/amy-inlets/inlets.toml

      Validate and dry-run before enabling the inlets service:
        amy-inlets validate --config #{etc}/amy-inlets/inlets.toml
        amy-inlets run --once --dry-run --config #{etc}/amy-inlets/inlets.toml

      Start the inlets background service:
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
    assert_match "amy-inlets 0.4.0", shell_output("#{bin}/amy-inlets --version")
    assert_match "amy-docs 0.4.0", shell_output("#{bin}/amy-docs --version")
  end
end
