---
title: Installazione
weight: 1
---

## Requisiti

- **macOS 14 Sonoma** o successivo, su Mac **Intel** o **Apple Silicon**.
- Sui Mac Intel alcune informazioni non sono disponibili: vedi [Mac Intel](../intel).

## Con Homebrew (consigliato)

```sh
brew install --cask zufolo441/tap/cablepeek-universal
```

L'app si aggiorna da sola (vedi [Aggiornamenti](../updates)); funziona anche `brew upgrade --cask cablepeek-universal`.

{{< callout type="warning" >}}
Se hai installato il CablePeek originale (`brew install --cask diegobruegger-prog/tap/cablepeek`),
disinstallalo prima: entrambi si chiamano **CablePeek.app** e si sovrascriverebbero.
{{< /callout >}}

## A mano

1. Scarica l'ultimo `CablePeek-<versione>.dmg` (o `.pkg`) dalla pagina
   [Release](https://github.com/zufolo441/cablepeek/releases).
2. Trascina **CablePeek** nella cartella **Applicazioni** (o esegui il PKG) e aprilo.

{{< callout type="warning" >}}
CablePeek non è firmata con un Developer ID. Se macOS la blocca al primo avvio, apri
**Impostazioni di Sistema › Privacy e sicurezza** e fai clic su **Apri comunque**.
{{< /callout >}}

CablePeek non ha l'icona nel Dock: cerca la piccola icona a forma di porta nella **barra dei menu**, in alto a destra.
Per avviarla automaticamente, attiva **Avvia all’accesso** nel suo menu.

## Compilarla da sé

Serve Xcode: basta **Xcode 16** (funziona su Sonoma); con Xcode 26 hai anche il Liquid Glass su macOS 26.

```sh
git clone https://github.com/zufolo441/cablepeek.git
cd cablepeek
./build.sh
open CablePeek.app
```

`build.sh` crea un'app universale; `ARCH=x86_64 ./build.sh` compila solo per Intel.

## Disinstallazione

Esci da CablePeek dal suo menu e trascinala nel Cestino (oppure `brew uninstall --cask cablepeek-universal`).
