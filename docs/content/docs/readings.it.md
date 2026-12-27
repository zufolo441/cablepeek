---
title: Cosa mostra la scheda
linkTitle: Informazioni
weight: 3
---

## Velocità del collegamento

La velocità che porta e dispositivo hanno **negoziato**: 480 Mb/s (USB 2), 5 o 10 Gb/s (USB 3), 40 Gb/s (Thunderbolt/USB4)…
Dipende dal cavo, dalla presa e dal dispositivo: vince il più lento dei tre.

- Se il cavo ha un chip leggibile, CablePeek lo usa per dire **cosa** rallenta:
  *"Il cavo può fare di più. Controlla spina o dispositivo"*, oppure che il limite è il cavo.
- Se non può dirlo, scrive *"Collo di bottiglia: cavo, spina o dispositivo"*.
- I tempi di copia sono stime nel caso migliore, ricavate dalla velocità del collegamento, non misure.

{{< callout type="info" >}}
Anche una presa USB 2 di un hub è un collo di bottiglia. Per esempio, una chiavetta nella presa USB-A di un hub
che va solo in USB 2 mostra 480 Mb/s, anche se collegata direttamente al Mac va a 5 Gb/s.
{{< /callout >}}

## Hub e dock

Passa col mouse sulla scheda per vedere ogni dispositivo dietro l'hub, ciascuno con la sua velocità.
Un dispositivo non viene mai mostrato più veloce del collegamento dell'hub che ha davanti.

## Ricarica

La potenza negoziata, per esempio **96 W · 20 V**. Se il chip del cavo permette meno di quanto offre il caricatore,
la scheda dice che il cavo la limita (per esempio a 60 W). Sui Mac Apple Silicon che lo supportano, una porta che
alimenta un dispositivo mostra quanti watt fornisce, aggiornati ogni secondo.

## Thunderbolt, scheda SD, monitor

- **Thunderbolt**: la velocità negoziata (per esempio 40 Gb/s) quando macOS la riporta; altrimenti solo "Thunderbolt".
- **Slot per schede SD**: la velocità della modalità di bus della scheda (per esempio 100 MB/s per UHS-I SDR104), con l'icona di una scheda.
  È il limite dello slot: una scheda lenta può andare più piano.
- **Monitor**: la frequenza di aggiornamento, per esempio 60 Hz. Se il monitor può fare di più alla stessa risoluzione,
  la scheda diventa arancione e ti dice dove cambiarla.

Le porte USB-A non vengono mostrate, tranne sui Mac Intel senza USB-C (vedi [Mac Intel](../intel)).

{{< callout type="warning" >}}
Sui Mac Intel non tutto questo è disponibile: vedi [Mac Intel](../intel).
{{< /callout >}}
