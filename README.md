# CablePeek for Intel and Apple Silicon

🇬🇧 English · [🇮🇹 Italiano](README.it.md)

A fork of **[CablePeek](https://github.com/diegobruegger-prog/cablepeek)** by diegobruegger-prog, the menu bar app
that shows the USB-C link speed or the charging power at the screen edge, next to the port.
For what CablePeek does and how it works, see the [original project](https://github.com/diegobruegger-prog/cablepeek).

This fork adds **Intel Mac support** (macOS 14 Sonoma or later) and ships a universal app.

**📖 User guide: <https://zufolo441.github.io/cablepeek/>**

![A slow cable shows 480 Mb/s, a fast one 10 Gb/s, a charger 96 W, then the drive is ejected](docs/cablepeek.gif)

## What's different from the original

- **Intel Macs**: a separate path reads the ports from the USB controller, where the original relies on data that
  macOS provides only on Apple Silicon. Link speed, hubs, drives, eject and displays work; the cable chip, per-port
  charging on Macs with several ports and port power output are not available on Intel; Thunderbolt link speed
  is not wired up yet. Details and verified models: [Intel Macs](https://zufolo441.github.io/cablepeek/docs/intel/).
- **Universal app** (Intel + Apple Silicon). On Apple Silicon it behaves like the original.
- **Italian interface**, in addition to the original languages.
- **Own releases and updates**: automatic updates come only from this repository's releases, signed with this
  fork's Ed25519 key, so the original's Apple Silicon-only builds are never installed over it.
  Bundle identifier `eu.zacware.CablePeek`.
- **Builds with Xcode 16**, so also on Intel Macs with Sonoma; Liquid Glass needs Xcode 26.

## Installation

```sh
brew install --cask zufolo441/tap/cablepeek-universal
```

Or download the DMG or PKG from the [releases](https://github.com/zufolo441/cablepeek/releases).
Uninstall the original CablePeek first: both are called `CablePeek.app`.
The app is not signed with a Developer ID: if macOS blocks it on first launch, go to
**System Settings › Privacy & Security** and click **Open Anyway**.

## Building from source

```sh
./build.sh            # universal; ARCH=x86_64 or ARCH=arm64 for one architecture
open CablePeek.app
```

Releases: `./scripts/pubblica.sh` (DMG, PKG, signed update, Homebrew cask; `--prova` for a dry run).
The update signing key is in the maintainer's Keychain, not in the repository (see `scripts/firma-aggiornamento.swift`).

## Keeping up with the original

`./scripts/aggiorna-da-originale.sh` brings in new versions of the original: `main` stays an exact copy of it,
`intel-support` gets it merged in, then it checks this fork's parts, the Italian translation and the build.
On conflicts it says what to keep in each file; after resolving them, run it again with `--controlli`.

## Help wanted: Intel Macs

Port positions are known only for the MacBook 12" 2017 (MacBook10,1). If you have another Intel Mac with Sonoma,
plug in a drive, choose **Copy diagnostics** in the menu, write which physical port you used and
[open an issue](https://github.com/zufolo441/cablepeek/issues).

## Credits and license

CablePeek is by [diegobruegger-prog](https://github.com/diegobruegger-prog/cablepeek), MIT license (see [LICENSE](LICENSE)).
Intel support, Italian translation and releases of this fork: Francesco Consumi.
If this fork helps you, you can [buy me a coffee](https://buymeacoffee.com/zufolo441);
to support the original app, [buy its author one](https://buymeacoffee.com/diegoespresso).

Not affiliated with Apple.
