class AmyInlets < Formula
  desc "Amy CLIs (amy-inlets + amy-docs), Org Brain template, and 24 portable Agent Skills"
  homepage "https://github.com/databeets/amy"
  url "https://github.com/databeets/amy/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "f18cfdf03596e586e9ef99403b16e23fcb46465f28d21dc32134c815ce4d74a0"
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

  def caveats
    <<~EOS
      Installs both `amy-inlets` and `amy-docs` CLIs.
      Bundled read-only skills payload, example configuration, and Org Brain starter live under:
        #{opt_share}/amy/skills/
        #{opt_share}/amy/inlets-examples/inlets.toml
        #{opt_share}/amy/org-brain-template/

      Install the bundled skills into ~/.config/databeets/skills/:
        sh #{opt_share}/amy/scripts/install-skills.sh
      (Pass `--link-agents` to also symlink each skill into ~/.agents/skills/.)

      Verify `amy-docs` environment & adapters:
        amy-docs doctor

      Copy and customize your inlets config at:
        ~/.config/databeets/inlets.toml

      Validate and dry-run before enabling the inlets service:
        amy-inlets validate
        amy-inlets run --once --dry-run

      Create runtime and log directories before starting the service:
        mkdir -p ~/.local/share/databeets/inlets ~/.local/state/databeets/logs

      Start the inlets background service:
        brew services start databeets/tap/amy-inlets

      Logs are written to:
        ~/.local/state/databeets/logs/amy-inlets.log
    EOS
  end

  service do
    run [opt_bin/"amy-inlets", "run"]
    keep_alive true
    working_dir Pathname.new(Dir.home)/".local/share/databeets/inlets"
    log_path Pathname.new(Dir.home)/".local/state/databeets/logs/amy-inlets.log"
    error_log_path Pathname.new(Dir.home)/".local/state/databeets/logs/amy-inlets.log"
  end

  test do
    assert_match "valid", shell_output("#{bin}/amy-inlets validate --config #{share}/amy/inlets-examples/inlets.toml")
    assert_match "amy-inlets 0.8.0", shell_output("#{bin}/amy-inlets --version")
    assert_match "amy-docs 0.8.0", shell_output("#{bin}/amy-docs --version")
  end
end
