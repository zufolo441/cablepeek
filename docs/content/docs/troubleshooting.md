---
title: Diagnostics and bug reports
linkTitle: Diagnostics
weight: 6
---

## Copy diagnostics

Choose **Copy diagnostics** in the menu and paste the text into an
[issue](https://github.com/zufolo441/cablepeek/issues). It lists your ports, devices, Mac model and macOS version,
including drive names but no serial numbers. The same report from the Terminal:

```sh
/Applications/CablePeek.app/Contents/MacOS/CablePeek --dump
```

For example, on a MacBook 12" with a hub:

```text
CablePeek 0.16.1 · macOS Version 14.8.9 · MacBook10,1 · screens 1440x900
Left #1 2,160 active 480 Mb/s | Install macOS Ventura · 100 GB in about 42 min · charging at 39 W | Bottleneck: cable, plug or device | …
    14100000 hub USB2.1 Hub 480 Mb/s
    14500000 hub USB3.1 Hub 5 Gb/s
    14130000 Flash Disk 480 Mb/s
```

## Common situations

{{% details title="Nothing appears when I plug something in" closed="true" %}}
Check that CablePeek is running (its icon is in the menu bar). A device that doesn't carry data, like a
charger-only port on a hub, doesn't show up in macOS at all: CablePeek can't see it either.
{{% /details %}}

{{% details title="The card appears on the wrong side" closed="true" %}}
On Intel Macs the port position is known only for [verified models](../intel#verified-models);
on the others the card appears on the left. Send a diagnostics report with the port you used.
{{% /details %}}

{{% details title="It says 480 Mb/s but my drive is faster" closed="true" %}}
Something in between does only USB 2: the cable, a hub socket, or the plug wasn't pushed in fully.
Try another cable or socket, and plug in firmly.
{{% /details %}}

{{% details title="\"Could not update\"" closed="true" %}}
Move CablePeek to **Applications** (it can't replace itself from a read-only or temporary location) and try
**Check for updates** again, or update with Homebrew.
{{% /details %}}
