---
title: Updates
weight: 5
---

**Automatic updates are on by default.** Shortly after launch and then once a day, CablePeek checks the
[releases of this edition](https://github.com/zufolo441/cablepeek/releases) for a newer version, downloads it and
restarts. It never updates during an eject or while you're using a card.

- Turn it off with **Automatic updates** in the menu; **Check for updates** checks right away.
- Every update carries an **Ed25519 signature** made with a key that is not on GitHub: an update that doesn't
  match is not installed.
- Nothing about your Mac is sent: GitHub sees the request like any other download. There is no other network use.
- The update must be in a folder you can write to (for example **Applications**). If macOS runs the app from a
  temporary location (right after download), move it to Applications first.

{{< callout type="info" >}}
This edition updates only from its own releases. It never installs the original CablePeek's updates, which
are for Apple Silicon only.
{{< /callout >}}

With Homebrew you can also update with `brew upgrade --cask cablepeek-universal`.
