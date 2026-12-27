---
title: What the card shows
linkTitle: Readings
weight: 3
---

## Link speed

The speed the port and the device **negotiated**: 480 Mb/s (USB 2), 5 or 10 Gb/s (USB 3), 40 Gb/s (Thunderbolt/USB4)…
It depends on the cable, the plug and the device: the slowest of the three wins.

- If the cable has a readable chip, CablePeek uses it to tell **what** is slow:
  *"Cable can do more. Check plug or device"*, or that the cable itself is the limit.
- If it can't tell, it says *"Bottleneck: cable, plug or device"*.
- Copy times are best-case estimates from the link speed, not measurements.

{{< callout type="info" >}}
A USB 2 port on a hub is a bottleneck too. For example, a stick in a hub's USB-A socket that only does USB 2
shows 480 Mb/s even if it does 5 Gb/s when plugged straight into the Mac.
{{< /callout >}}

## Hubs and docks

Hover the card to see every device behind it, each with its own speed.
A device is never shown faster than the hub link in front of it.

## Charging

The negotiated power, for example **96 W · 20 V**. If the cable's chip allows less than the charger offers,
the card says the cable limits it (for example to 60 W). On Apple Silicon Macs that support it, a port that
supplies power to a device shows how many watts it delivers, updated once a second.

## Thunderbolt, SD card, displays

- **Thunderbolt**: the negotiated link speed (for example 40 Gb/s) when macOS reports it; otherwise just "Thunderbolt".
- **SD card slot**: the speed of the card's bus mode (for example 100 MB/s for UHS-I SDR104), with a card icon.
  That's the limit of the slot, a slow card can be slower.
- **Displays**: the refresh rate, for example 60 Hz. If the display can do more at the same resolution, the card
  turns orange and tells you where to change it.

USB-A ports are not shown, except on Intel Macs without USB-C (see [Intel Macs](../intel)).

{{< callout type="warning" >}}
On Intel Macs not all of this is available: see [Intel Macs](../intel).
{{< /callout >}}
