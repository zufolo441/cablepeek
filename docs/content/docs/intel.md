---
title: Intel Macs
weight: 4
---

The original CablePeek runs only on Apple Silicon: it reads port data that macOS provides only there.
This edition adds a separate path for **Intel Macs with macOS 14 Sonoma or later**. On Apple Silicon it works exactly like the original.

## What works on Intel

| Feature | Intel | Notes |
|---|---|---|
| Link speed | ✅ | From the USB generation macOS reports: 480 Mb/s, 5 Gb/s or 10 Gb/s |
| Drives, copy time, eject | ✅ | |
| Hubs and docks | ✅ | Every device behind the hub, never faster than the hub link |
| "Bottleneck" hint | ✅ | Without a cable chip, it can't say whether the cable or the device is slow |
| Displays | ✅ | Refresh rate and hint |
| Charging power | ⚠️ | Only on Macs with **one** USB-C port (for example MacBook 12"); not per port on Macs with more |
| Port position | ⚠️ | Known only for verified models; otherwise the card appears on the left |
| USB-A ports | ✅ | Shown as "USB-A 1", "USB-A 2"… on Intel Macs without USB-C (not shown on Apple Silicon, as in the original) |
| Thunderbolt link speed | ❌ | Not yet: Thunderbolt devices appear as USB, or not at all |
| Cable chip (speed, active/passive, length) | ❌ | macOS doesn't expose it on Intel |
| Power supplied by the port | ❌ | Not available on Intel |

## Verified models

| Model | Ports | Position | Tested |
|---|---|---|---|
| MacBook 12" 2017 (MacBook10,1) | 1 USB-C | left | stick, USB hub, charger through the hub |
| Mac mini 2014 (Macmini7,1) | 4 USB-A | USB-A 1 to 4 from left to right, seen from behind | USB 3 and USB 2 sticks |

Other Intel Macs with macOS 14 or later should show link speeds, but port positions are still unknown.
On desktops that have both USB-C and USB-A (iMac 2017 and later, iMac Pro, Mac mini 2018, Mac Pro 2019) telling the
two apart is not verified yet: a port might carry the wrong name.

{{< callout type="info" >}}
Have one of these Macs? Plug in a drive, choose **Copy diagnostics** in the menu, write which physical port
you used, and [open an issue](https://github.com/zufolo441/cablepeek/issues). That's all it takes to add your model.
{{< /callout >}}
