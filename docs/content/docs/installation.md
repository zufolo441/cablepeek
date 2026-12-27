---
title: Installation
weight: 1
---

## Requirements

- **macOS 14 Sonoma** or later, on an **Intel** or **Apple Silicon** Mac.
- On Intel Macs some readings are not available: see [Intel Macs](../intel).

## With Homebrew (recommended)

```sh
brew install --cask zufolo441/tap/cablepeek-universal
```

The app updates itself (see [Updates](../updates)); `brew upgrade --cask cablepeek-universal` works too.

{{< callout type="warning" >}}
If you have the original CablePeek installed (`brew install --cask diegobruegger-prog/tap/cablepeek`),
uninstall it first: both are called **CablePeek.app** and would overwrite each other.
{{< /callout >}}

## By hand

1. Download the latest `CablePeek-<version>.dmg` (or `.pkg`) from the
   [Releases](https://github.com/zufolo441/cablepeek/releases) page.
2. Drag **CablePeek** to the **Applications** folder (or run the PKG installer) and open it.

{{< callout type="warning" >}}
CablePeek is not signed with a Developer ID. If macOS blocks it on first launch, open
**System Settings › Privacy & Security** and click **Open Anyway**.
{{< /callout >}}

CablePeek has no Dock icon: look for the small port icon in the **menu bar**, at the top right of the screen.
To start it automatically, turn on **Launch at login** in its menu.

## Build it yourself

You need Xcode: **Xcode 16** is enough (it runs on Sonoma); with Xcode 26 you also get Liquid Glass on macOS 26.

```sh
git clone https://github.com/zufolo441/cablepeek.git
cd cablepeek
./build.sh
open CablePeek.app
```

`build.sh` makes a universal app; `ARCH=x86_64 ./build.sh` builds for Intel only.

## Uninstall

Quit CablePeek from its menu and drag it to the Trash (or `brew uninstall --cask cablepeek-universal`).
