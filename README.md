# ndmik-dev / tap

[WaneBar](https://github.com/ndmik-dev/wanebar) shows AI coding limits in the macOS menu bar.

### Install

Requires macOS 14+, Homebrew and Swift 6. Check your toolchain with `swift --version`.

```sh
brew install ndmik-dev/tap/wanebar
wanebar-install
```

Homebrew builds the app locally and puts `wane` on your PATH. The installer copies WaneBar to Applications and opens it. The build uses a local ad-hoc signature.

### Update

```sh
brew update
brew upgrade wanebar
wanebar-install
```

### Remove

Quit WaneBar, move WaneBar.app from Applications to the Trash, then run `brew uninstall wanebar`. Preferences and CLI logins stay on your Mac.
