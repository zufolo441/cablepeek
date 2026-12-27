# Changelog

🇬🇧 English · [🇮🇹 Italiano](CHANGELOG.it.md)

Changes of this fork. For the original app's history, see the
[releases of CablePeek](https://github.com/diegobruegger-prog/cablepeek/releases).

### 0.16.2 (2026-12-27) - USB-A on Intel Macs without USB-C
- On Intel Macs that have no USB-C (for example the Mac mini 2014), the USB-A ports are shown as "USB-A 1", "USB-A 2"…
  with the speed of the device plugged in; before, they appeared as unnamed ports.
  Verified on the Mac mini 2014 (Macmini7,1): USB-A 1 to 4 are the sockets from left to right, seen from behind
- A device that reports an empty name (for example some USB 2 sticks) is shown with its vendor name, or as "USB device",
  instead of a blank line
- Intel support moved to its own file (Sources/Intel.swift), to make merging new versions of the original easier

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
