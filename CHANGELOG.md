# Changelog

🇬🇧 English · [🇮🇹 Italiano](CHANGELOG.it.md)

Changes of this fork. For the original app's history, see the
[releases of CablePeek](https://github.com/diegobruegger-prog/cablepeek/releases).

### 0.16.1 (2026-12-26) - Intel Macs, Italian interface
Based on CablePeek 0.16.
- Runs on Intel Macs with macOS 14 Sonoma or later: link speed (480 Mb/s, 5 or 10 Gb/s), hubs and docks,
  drives with copy time and eject, displays; charging power on Macs with a single USB-C port.
  Port position known for the MacBook 12" 2017 (MacBook10,1); on other models the card appears on the left
- Universal app (Intel + Apple Silicon); on Apple Silicon nothing changes
- Italian interface
- Automatic updates from this fork's releases, signed with its own key; bundle identifier `eu.zacware.CablePeek`
- Builds with Xcode 16 (Liquid Glass only when built with Xcode 26)
- New menu item "User guide" that opens the online guide (in Italian when macOS is set to Italian)
- "Copy diagnostics" opens issues on this repository; "Buy me a coffee" supports this fork
- User guide in English and Italian at <https://zufolo441.github.io/cablepeek/>, Homebrew cask `zufolo441/tap/cablepeek-universal`
