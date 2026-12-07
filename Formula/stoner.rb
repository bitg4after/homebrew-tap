class Stoner < Formula
  include Language::Python::Virtualenv

  desc "Track coding agent sessions, worktrees, and pull requests"
  homepage "https://github.com/bitg4after/stoner"
  url "https://github.com/bitg4after/stoner/releases/download/v0.2.0/stoner-0.2.0-homebrew.tar.gz"
  version "0.2.0"
  sha256 "974407bd2e143ee0e55048d259bed15dcf46bc973036759aff4d52315d3d2635"
  license "Apache-2.0"

  depends_on "python@3.14"
  uses_from_macos "git"

  def install
    venv = virtualenv_create(libexec, "python3.14", system_site_packages: false)
    venv.pip_install_and_link(buildpath/"stoner-#{version}-py3-none-any.whl", build_isolation: false)
    pkgshare.install Dir["share/*"]
    (libexec/".stoner-homebrew").write("#{opt_prefix}\n")
  end

  def caveats
    <<~EOS
      Run stoner setup to configure agent integrations.
    EOS
  end

  test do
    ENV["HOME"] = testpath
    ENV["CODEX_HOME"] = testpath/".codex"
    ENV["STONER_DB"] = testpath/"stoner.db"
    ENV["STONER_LANG"] = "en"
    ENV["PATH"] = "#{bin}:/usr/bin:/bin"
    (testpath/"work").mkpath
    (testpath/".claude").mkpath

    assert_match "work folder:", shell_output("#{bin}/stoner setup --dry-run --no-import --root #{testpath}/work")
    assert_path_exists pkgshare/"skills/stoner/SKILL.md"
    refute_path_exists testpath/".claude/skills/stoner"
    assert_match "brew upgrade bitg4after/tap/stoner", shell_output("#{bin}/stoner update")
    assert_match "practice environment ready", shell_output("#{bin}/stoner practice start")
  end
end
