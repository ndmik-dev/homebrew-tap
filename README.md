# ndmik-dev / tap

Requires macOS 14+, Homebrew and Swift 6. Check your toolchain with `swift --version`.

## Wend

[Wend](https://github.com/ndmik-dev/wend) routes links to browser profiles and native apps.

```sh
brew install ndmik-dev/tap/wend
wend-install
```

Choose your profiles in setup and set Wend as your default browser. To update, run `brew upgrade wend` and then `wend-install`. Before removing Wend, switch the default browser back, quit Wend and move Wend.app to the Trash. Then run `brew uninstall wend`. Your config stays on disk.

## Skywave

[Skywave](https://github.com/ndmik-dev/skywave) plays independent radio in the macOS menu bar and keeps the last minute you heard.

```sh
brew install ndmik-dev/tap/skywave
skywave-install
```

To update, run `brew upgrade skywave` and then `skywave-install`. To remove it, quit Skywave, move Skywave.app to the Trash and run `brew uninstall skywave`. Saved clips stay in `~/Music/Skywave`.

## WaneBar

[WaneBar](https://github.com/ndmik-dev/wanebar) shows AI coding limits in the macOS menu bar.

### Install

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

## Releasing an app

Set the version in `Bundling/Info.plist` (WaneBar also has `Sources/WaneCore/Version.swift`), add its section to `CHANGELOG.md`, push `main`, then push the tag:

```sh
git tag v1.2.3 && git push origin v1.2.3
```

The app's `release` workflow runs its tests, checks that the tag, the versions and the changelog agree, and publishes the GitHub release. The hourly [`bump`](.github/workflows/bump.yml) workflow here then builds and tests the formula with Homebrew and pushes it. `gh workflow run bump.yml -R ndmik-dev/homebrew-tap` does it at once, and `./bump.sh <formula> <version>` does it by hand.

GitHub switches the hourly schedule off after 60 days without commits in this repository. Turn it back on with `gh workflow enable bump.yml -R ndmik-dev/homebrew-tap`.
