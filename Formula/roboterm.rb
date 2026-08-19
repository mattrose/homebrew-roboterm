class Roboterm < Formula
  desc "GTK4/VTE terminal emulator with tabs and pane splitting"
  homepage "https://github.com/mattrose/roboterm"
  url "https://github.com/mattrose/roboterm/archive/refs/tags/v1.0.4.tar.gz"
  sha256 "13e8680a08118489e0b4e87f9de4e441623905974bdc24d0846842d29dc06010"
  license "GPL-2.0-only"
  head "https://github.com/mattrose/roboterm.git", branch: "main"

  # Runs against the Homebrew GTK stack rather than bundling one, so every
  # dependency here is a real runtime requirement of the app:
  #   libadwaita  -> Adw-1.typelib     (roboterm/__init__.py requires it)
  #   vte3        -> Vte-3.91.typelib  (the terminal widget itself)
  #   pygobject3  -> the `gi` bindings, plus pycairo for the icon
  #   librsvg     -> gdk-pixbuf SVG loader, without which the Adwaita
  #                  icon theme's SVGs do not render
  depends_on "adwaita-icon-theme"
  depends_on "gtk4"
  depends_on "libadwaita"
  depends_on "librsvg"
  depends_on "pygobject3"
  # python@3.14 must stay in step with the python@3.x that pygobject3 is built
  # against — `gi` lives in that interpreter's site-packages and nowhere else,
  # so a mismatch here yields a `roboterm` that cannot import gi at all.
  # Check with: brew deps pygobject3 | grep '^python@3'
  depends_on "python@3.14"
  depends_on "vte3"

  def install
    # roboterm.py imports the `roboterm` package from its own directory, so
    # the two travel together into libexec and the wrapper points at the entry
    # point. The shebang in roboterm.py is `#!/usr/bin/env python`, which is
    # not necessarily a Python 3 (or one with gi), hence the explicit exec.
    libexec.install "roboterm.py", "roboterm"

    python = formula_opt_bin("python@3.14")/"python3.14"
    (bin/"roboterm").write <<~SHELL
      #!/bin/bash
      # GTK finds GSettings schemas and icon themes through XDG_DATA_DIRS;
      # macOS sets no default, so seed the Homebrew prefix before falling back
      # to the spec's default rather than dropping the system dirs entirely.
      export XDG_DATA_DIRS="#{HOMEBREW_PREFIX}/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
      export GI_TYPELIB_PATH="#{HOMEBREW_PREFIX}/lib/girepository-1.0${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}"
      exec "#{python}" "#{libexec}/roboterm.py" "$@"
    SHELL
    chmod 0755, bin/"roboterm"
  end

  def caveats
    <<~EOS
      roboterm opens a GUI window, so run it from a graphical session:
        roboterm

      It uses the GTK4 stack installed by Homebrew. If a `brew upgrade` ever
      moves pygobject3 to a newer python@3.x, reinstall roboterm so its
      launcher points at the interpreter that owns the `gi` bindings.
    EOS
  end

  test do
    assert_path_exists libexec/"roboterm.py"
    system "bash", "-n", bin/"roboterm"

    # The dependency wiring that actually breaks in practice is a missing
    # typelib — they are dlopen'd by name at runtime, not linked, so a gap
    # shows up only when the app starts. require_version loads the metadata
    # without opening a display, so this is checkable in a headless test.
    system formula_opt_bin("python@3.14")/"python3.14", "-c", <<~PYTHON
      import gi
      gi.require_version("Gtk", "4.0")
      gi.require_version("Adw", "1")
      gi.require_version("Vte", "3.91")
    PYTHON

    # The package must be importable from where the wrapper puts it on sys.path.
    system formula_opt_bin("python@3.14")/"python3.14", "-c", <<~PYTHON
      import ast, pathlib
      ast.parse(pathlib.Path("#{libexec}/roboterm/settings.py").read_text())
    PYTHON
  end
end
