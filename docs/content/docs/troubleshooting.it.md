---
title: Diagnostica e segnalazioni
linkTitle: Diagnostica
weight: 6
---

## Copia diagnostica

Scegli **Copia diagnostica** nel menu e incolla il testo in una
[segnalazione](https://github.com/zufolo441/cablepeek/issues). Elenca porte, dispositivi, modello del Mac e versione di macOS,
compresi i nomi dei dischi ma nessun numero di serie. Lo stesso rapporto dal Terminale:

```sh
/Applications/CablePeek.app/Contents/MacOS/CablePeek --dump
```

Per esempio, su un MacBook 12" con un hub:

```text
CablePeek 0.16.1 · macOS Version 14.8.9 · MacBook10,1 · screens 1440x900
Sinistra #1 2,160 active 480 Mb/s | Install macOS Ventura · 100 GB in circa 42 min · in carica a 39 W | Collo di bottiglia: cavo, spina o dispositivo | …
    14100000 hub USB2.1 Hub 480 Mb/s
    14500000 hub USB3.1 Hub 5 Gb/s
    14130000 Flash Disk 480 Mb/s
```

## Situazioni comuni

{{% details title="Collego qualcosa e non compare niente" closed="true" %}}
Controlla che CablePeek sia avviata (la sua icona è nella barra dei menu). Un dispositivo che non trasporta dati,
come una presa di un hub che serve solo per l'alimentazione, non compare proprio in macOS: nemmeno CablePeek può vederlo.
{{% /details %}}

{{% details title="La scheda compare dal lato sbagliato" closed="true" %}}
Sui Mac Intel la posizione della porta è nota solo per i [modelli verificati](../intel#modelli-verificati);
sugli altri la scheda compare a sinistra. Manda un rapporto di diagnostica indicando la porta che hai usato.
{{% /details %}}

{{% details title="Dice 480 Mb/s ma il mio disco è più veloce" closed="true" %}}
Qualcosa in mezzo va solo in USB 2: il cavo, una presa dell'hub, oppure la spina non è entrata del tutto.
Prova un altro cavo o un'altra presa, e inserisci la spina con decisione.
{{% /details %}}

{{% details title="\"Aggiornamento non riuscito\"" closed="true" %}}
Sposta CablePeek in **Applicazioni** (non può sostituirsi da una posizione di sola lettura o temporanea) e riprova
**Cerca aggiornamenti**, oppure aggiorna con Homebrew.
{{% /details %}}
