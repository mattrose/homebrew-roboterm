# homebrew-roboterm

A [Homebrew tap](https://docs.brew.sh/Taps) for
[roboterm](https://github.com/mattrose/roboterm), a GTK4/VTE terminal emulator
with tabs and pane splitting.

## Install

```sh
brew tap mattrose/roboterm
brew trust mattrose/roboterm
brew install roboterm
```

Then run `roboterm` from a graphical session.

`brew trust` is required by Homebrew 6 and later, which refuses to load a
formula from a third-party tap until you have explicitly trusted it. Without
it the install fails with "Refusing to load formula ... from untrusted tap".

## What this installs

A **source formula**, not a cask: it installs roboterm against the GTK4, VTE,
libadwaita and PyGObject that Homebrew manages, so the stack is shared with the
rest of your Homebrew install and upgrades with it. It does not ship its own
copy of Python or GTK.

If you would rather have a self-contained `Roboterm.app` that needs no Homebrew
at all, download the notarization-free bundle from the
[releases page](https://github.com/mattrose/roboterm/releases) instead.

## Upgrading

```sh
brew update && brew upgrade roboterm
```

To track the development branch instead of the latest tag:

```sh
brew install --HEAD roboterm
```

## Uninstalling

```sh
brew uninstall roboterm
brew untap mattrose/roboterm
```
