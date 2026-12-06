class Kaban < Formula
  include Language::Python::Virtualenv

  desc "Local-first kanban board server, Web UI, CLI, and MCP server for AI workflows"
  homepage "https://github.com/databeets/kaban"
  license "MIT"
  head "https://github.com/databeets/kaban.git", branch: "main"

  stable do
    url "https://github.com/databeets/kaban/archive/refs/tags/v0.6.0.tar.gz"
    sha256 "641446a8d585b6d4377aaee42d3307d447cbb68682448217ec742af95172f9c0"

    resource "web-dist" do
      url "https://github.com/databeets/kaban/releases/download/v0.6.0/kaban-web-v0.6.0.tar.gz"
      sha256 "f397cbab8990ed5b7f517c8765aa34896bd8695572f6853acbaca2c677fdd481"
    end
  end

  depends_on "python@3.14"

  # BEGIN PYTHON RESOURCES
  # Runtime Python wheels locked from kaban/server/uv.lock (15 packages).
  # Regenerate via `scripts/bump.py kaban --sync-resources /path/to/kaban/server/uv.lock`.
  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/cd/f5/3dd85d583e55be76cd02b1fc9bbec771b12d63124b01661d9535ccf8721f/annotated_doc-0.0.6-py3-none-any.whl",
        using: :nounzip
    sha256 "361ca0950cc7082f53fa69e9328409f40a62c61e57e0a47e1825a08078a58a53"
  end

  resource "annotated-types" do
    url "https://files.pythonhosted.org/packages/99/91/8acff4f5e50511b911bbccb72b8628a49c68ce14148cd9f6431094859a90/annotated_types-0.8.0-py3-none-any.whl",
        using: :nounzip
    sha256 "f072f4d804ea359e4eaf198b1af7a8b0943881a87f31bb764f8bf219bb9419e0"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a9/16/7757fb84c819accc7d7e9af5291b261e4abb8627ee040f99e7d35ef2457a/anyio-4.16.0-py3-none-any.whl",
        using: :nounzip
    sha256 "c66ae634e0b8228396b801741beb3294326d4b6102f7bba4041c0dfb58c29026"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/31/7d/164b7ffc8624fe9efb4221bf9af485d5c1e41b9ae118045d2b6dc5457d8b/click-8.5.1-py3-none-any.whl",
        using: :nounzip
    sha256 "8bb5376d2006950386f8c6427613334a2acadc5f559cb80e638d00b4df957e37"
  end

  resource "fastapi" do
    url "https://files.pythonhosted.org/packages/10/19/5b9abfa67a29b862e509911eef40f4901f78aa48de32ad1f939b5c2b165e/fastapi-0.162.5-py3-none-any.whl",
        using: :nounzip
    sha256 "5303c67415fde762889ca337db79d27b755b8bd09cef314fa7a4340bb30bfd2b"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/04/4b/29cac41a4d98d144bf5f6d33995617b185d14b22401f75ca86f384e87ff1/h11-0.16.0-py3-none-any.whl",
        using: :nounzip
    sha256 "63cf8bbe7522de3bf65932fda1d9c2772064ffb3dae62d55932da54b31cb6c86"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/58/a2/bb081bab032533a855d44de1d56f8e8426114ff1ba5d1f07a438a0a654f8/idna-3.20-py3-none-any.whl",
        using: :nounzip
    sha256 "ab7ae7122974553370f0bdb919e1a960b2cd1bc1ef0276416d896db81c14582c"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/a9/2d/610db864d7513158cebb8f36cc88e67e73bd6c7aa1905ef18d89e1281c81/opentelemetry_api-1.45.2-py3-none-any.whl",
        using: :nounzip
    sha256 "2cbd737377e710ee740d261c94e93fa0f08e6d037c18f17513cc0a2d94479a34"
  end

  resource "pydantic" do
    url "https://files.pythonhosted.org/packages/72/b8/b864503789ef5c58597d2a7b4adbee62c26440ab1e682581fc6838df8947/pydantic-2.14.3-py3-none-any.whl",
        using: :nounzip
    sha256 "3f7b347782ab7e4cf4c798496ae3a82787d9f21ec12676a9c564355eeef8daa8"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/88/2e/947cfe02def9371c07cd5bf5b6b61c829e9aecb9904db02a66cfafbc1eec/starlette-1.10.0-py3-none-any.whl",
        using: :nounzip
    sha256 "478c0ab3b4ced6e82719849c118fa406f0278a3499c1a898cd15cd31bdc38ce4"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/49/d3/b8441a820a491ddfc024b0b0cf0393375b75ea13866d9c66727e54c2fc80/typing_extensions-4.16.0-py3-none-any.whl",
        using: :nounzip
    sha256 "481caa481374e813c1b176ada14e97f1f67a4539ce9cfeb3f350d78d6370c2e8"
  end

  resource "typing-inspection" do
    url "https://files.pythonhosted.org/packages/de/0c/ea2544850a7c135e15033a5c7a8e7211136184b7ae63e2239d557c2b3019/typing_inspection-0.4.5-py3-none-any.whl",
        using: :nounzip
    sha256 "bc210535442b39e1bf2805e0c7a17dfd6a4ace760c84c7f7d16245d23a6b1c39"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/38/0c/b54a4fdd7f90a3af8b02ebc9ce6712c2c208b7926a2f7bad95c33ebbe943/uvicorn-0.54.0-py3-none-any.whl",
        using: :nounzip
    sha256 "505bdb0f318731d45f1f712071fc781a8981f6847a31c902c9f5e652d4f67faf"
  end

  on_macos do
    on_arm do
      resource "pydantic-core" do
        url "https://files.pythonhosted.org/packages/56/32/92c174c17bfc5fc52d0c064e6a7969a727731e25829ede752fba8bacce0f/pydantic_core-2.50.4-cp314-cp314-macosx_11_0_arm64.whl",
            using: :nounzip
        sha256 "a4bb174bd65f795c39ad6642d9d5bdc43351b306b7d0a654ab0d0abb38be245f"
      end

      resource "pyyaml" do
        url "https://files.pythonhosted.org/packages/bd/9c/4d95bb87eb2063d20db7b60faa3840c1b18025517ae857371c4dd55a6b3a/pyyaml-6.0.3-cp314-cp314-macosx_11_0_arm64.whl",
            using: :nounzip
        sha256 "34d5fcd24b8445fadc33f9cf348c1047101756fd760b4dacb5c3e99755703310"
      end
    end

    on_intel do
      resource "pydantic-core" do
        url "https://files.pythonhosted.org/packages/ee/ed/c9a4982ac3bbc78f27498d9efb85b3dabd739a1724db53c35cc4c018e1de/pydantic_core-2.50.4-cp314-cp314-macosx_10_12_x86_64.whl",
            using: :nounzip
        sha256 "5c074454dc6d4f6f4ba6561a56bf33a14db7651d882a5a5321ba3ae8868e082d"
      end

      resource "pyyaml" do
        url "https://files.pythonhosted.org/packages/9d/8c/f4bd7f6465179953d3ac9bc44ac1a8a3e6122cf8ada906b4f96c60172d43/pyyaml-6.0.3-cp314-cp314-macosx_10_13_x86_64.whl",
            using: :nounzip
        sha256 "8d1fab6bb153a416f9aeb4b8763bc0f22a5586065f86f7664fc23339fc1c1fac"
      end
    end
  end

  on_linux do
    on_arm do
      resource "pydantic-core" do
        url "https://files.pythonhosted.org/packages/91/ff/1117a3cccabb67305bd98d992a84eaf275939a9a043b4f14126ed7252e4f/pydantic_core-2.50.4-cp314-cp314-manylinux2014_aarch64.manylinux_2_17_aarch64.whl",
            using: :nounzip
        sha256 "70dbc9f83c41f37a4faa62dae5203853847223a891da446f48ef2efcfd5df806"
      end

      resource "pyyaml" do
        url "https://files.pythonhosted.org/packages/92/b5/47e807c2623074914e29dabd16cbbdd4bf5e9b2db9f8090fa64411fc5382/pyyaml-6.0.3-cp314-cp314-manylinux2014_aarch64.manylinux_2_17_aarch64.manylinux_2_28_aarch64.whl",
            using: :nounzip
        sha256 "501a031947e3a9025ed4405a168e6ef5ae3126c59f90ce0cd6f2bfc477be31b7"
      end
    end

    on_intel do
      resource "pydantic-core" do
        url "https://files.pythonhosted.org/packages/56/9c/621ad8f88590a92a086b1168dce09369d9c5e079e2e635e6646d248af55b/pydantic_core-2.50.4-cp314-cp314-manylinux2014_x86_64.manylinux_2_17_x86_64.whl",
            using: :nounzip
        sha256 "f1d62fb172db35c6478c9323da34ff37d1f3d37d7d44337a9d94ba8c583e5730"
      end

      resource "pyyaml" do
        url "https://files.pythonhosted.org/packages/88/f9/16491d7ed2a919954993e48aa941b200f38040928474c9e85ea9e64222c3/pyyaml-6.0.3-cp314-cp314-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl",
            using: :nounzip
        sha256 "c458b6d084f9b935061bc36216e8a69a7e293a2f1e68bf956dcd9e6cbcd143f5"
      end
    end
  end
  # END PYTHON RESOURCES

  def install
    python3 = Formula["python@3.14"].opt_bin/"python3.14"
    venv = virtualenv_create(libexec, python3)

    wheels_dir = buildpath/"wheels"
    wheels_dir.mkpath
    resources.each do |r|
      next if r.name == "web-dist"

      r.stage(wheels_dir)
    end

    system python3, "-m", "pip", "--python=#{libexec}/bin/python",
           "install", "--verbose", "--no-deps", "--no-index", "--ignore-installed",
           *Dir[wheels_dir/"*.whl"]

    site_packages = venv.site_packages
    site_packages.install "server/src/kaban"
    site_packages.install "cli/src/kaban_cli"
    site_packages.install "cli/src/kaban_client"
    site_packages.install "cli/src/kaban_mcp"

    # Write minimal PEP 376 distribution metadata so importlib.metadata.version()
    # reports the installed version for both kaban-server and kaban-cli.
    write_dist_info(site_packages, "kaban-server", read_pyproject_version(buildpath/"server/pyproject.toml"))
    write_dist_info(site_packages, "kaban-cli", read_pyproject_version(buildpath/"cli/pyproject.toml"))

    write_python_entrypoint(libexec/"bin/kaban-server", "kaban.__main__", "command")
    write_python_entrypoint(libexec/"bin/kaban", "kaban_cli.__main__", "main")

    (libexec/"bin/kaban-morning-brief").write(
      (buildpath/"scripts/morning_brief.py").read.sub(/\A#!.*\n/, "#!#{libexec}/bin/python\n"),
    )
    chmod 0755, libexec/"bin/kaban-morning-brief"

    bin.install_symlink libexec/"bin/kaban-server"
    bin.install_symlink libexec/"bin/kaban"
    bin.install_symlink libexec/"bin/kaban-morning-brief"

    (pkgshare/"workflows").install Dir["examples/workflows/*.yaml"]

    if build.stable?
      resource("web-dist").stage(pkgshare/"web")
    elsif (buildpath/"web/dist/index.html").exist?
      (pkgshare/"web").install Dir[buildpath/"web/dist/*"]
    end
  end

  def caveats
    s = <<~EOS
      Create the XDG user directories before starting the service so launchd
      can open the log file cleanly:
        mkdir -p ~/.config/databeets ~/.local/share/databeets/kaban ~/.local/state/databeets/logs

      Start the Kaban server as a background service:
        brew services start databeets/tap/kaban

      By default the service listens on http://127.0.0.1:4180, reads optional
      shared configuration from:
        ~/.config/databeets/config.toml
      stores SQLite data in:
        ~/.local/share/databeets/kaban
      and writes logs to:
        ~/.local/state/databeets/logs/kaban.log

      Example workflow definitions are installed in:
        #{opt_pkgshare}/workflows
    EOS

    unless (opt_pkgshare/"web/index.html").exist?
      s += <<~EOS

        Note: --HEAD installs do not bundle the pre-built Web UI. To serve the
        Web UI, build `web/dist` and set KABAN_WEB_DIR.
      EOS
    end

    s
  end

  service do
    data_dir = Pathname.new(Dir.home)/".local/share/databeets/kaban"
    log_dir = Pathname.new(Dir.home)/".local/state/databeets/logs"

    env = {
      KABAN_DATA_DIR: data_dir,
      KABAN_PORT:     "4180",
      KABAN_STORAGE:  "sqlite",
    }
    env[:KABAN_WEB_DIR] = opt_pkgshare/"web" if (opt_pkgshare/"web/index.html").exist?

    run [opt_bin/"kaban-server"]
    keep_alive true
    working_dir data_dir
    log_path log_dir/"kaban.log"
    error_log_path log_dir/"kaban.log"
    environment_variables env
  end

  test do
    assert_match "commands:", shell_output("#{bin}/kaban --help")
    assert_match "usage: kaban-server", shell_output("#{bin}/kaban-server --help 2>&1", 2)
    assert_match "morning briefing", shell_output("#{bin}/kaban-morning-brief --help")

    ENV["KABAN_TOKENS_FILE"] = (testpath/"tokens.json").to_s
    assert_equal "", shell_output("#{bin}/kaban-server token list")

    python_check = <<~PYTHON
      from importlib.metadata import version
      from kaban_client import workflow_file
      assert version("kaban-cli")
      assert version("kaban-server")
      assert "lanes" in workflow_file.example("factory")
    PYTHON
    system libexec/"bin/python", "-c", python_check
  end

  private

  def read_pyproject_version(pyproject_path)
    match = pyproject_path.read.match(/^version\s*=\s*"([^"]+)"/)
    match ? match[1] : version.to_s
  end

  def write_dist_info(site_packages, dist_name, dist_version)
    dir_name = "#{dist_name.tr("-", "_")}-#{dist_version}.dist-info"
    dist_info = site_packages/dir_name
    dist_info.mkpath
    (dist_info/"METADATA").write <<~META
      Metadata-Version: 2.1
      Name: #{dist_name}
      Version: #{dist_version}
    META
  end

  def write_python_entrypoint(path, module_name, func_name)
    path.write <<~PYTHON
      #!#{libexec}/bin/python
      import sys
      from #{module_name} import #{func_name}

      if __name__ == "__main__":
          sys.exit(#{func_name}())
    PYTHON
    chmod 0755, path
  end
end
