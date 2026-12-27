# CablePeek per Intel e Apple Silicon

[🇬🇧 English](README.md) · 🇮🇹 Italiano

Un fork di **[CablePeek](https://github.com/diegobruegger-prog/cablepeek)** di diegobruegger-prog, l'app per la barra
dei menu che mostra la velocità del collegamento USB-C o la potenza di ricarica sul bordo dello schermo, accanto alla porta.
Per cosa fa CablePeek e come funziona, vedi il [progetto originale](https://github.com/diegobruegger-prog/cablepeek).

Questo fork aggiunge il **supporto ai Mac Intel** (macOS 14 Sonoma o successivo) e distribuisce un'app universale.

**📖 Guida utente: <https://zufolo441.github.io/cablepeek/it/>**

![Un cavo lento mostra 480 Mb/s, uno veloce 10 Gb/s, un caricatore 96 W, poi il disco viene espulso](docs/cablepeek.gif)

## Cosa cambia rispetto all'originale

- **Mac Intel**: un percorso separato legge le porte dal controller USB, mentre l'originale usa dati che macOS fornisce
  solo su Apple Silicon. Funzionano velocità del collegamento, hub, dischi, espulsione e monitor; su Intel non sono
  disponibili il chip del cavo, la ricarica per porta sui Mac con più porte e la potenza fornita dalla porta; la velocità
  Thunderbolt non è ancora collegata. Dettagli e modelli verificati: [Mac Intel](https://zufolo441.github.io/cablepeek/it/docs/intel/).
- **App universale** (Intel + Apple Silicon). Su Apple Silicon si comporta come l'originale.
- **Interfaccia in italiano**, oltre alle lingue dell'originale.
- **Release e aggiornamenti propri**: gli aggiornamenti automatici arrivano solo dalle release di questo repository,
  firmati con la chiave Ed25519 di questo fork, così le build dell'originale (solo Apple Silicon) non vengono mai
  installate al suo posto. Identificativo del bundle `eu.zacware.CablePeek`.
- **Si compila con Xcode 16**, quindi anche sui Mac Intel con Sonoma; per il Liquid Glass serve Xcode 26.

## Installazione

```sh
brew install --cask zufolo441/tap/cablepeek-universal
```

Oppure scarica il DMG o il PKG dalle [release](https://github.com/zufolo441/cablepeek/releases).
Disinstalla prima il CablePeek originale: entrambi si chiamano `CablePeek.app`.
L'app non è firmata con un Developer ID: se macOS la blocca al primo avvio, vai in
**Impostazioni di Sistema › Privacy e sicurezza** e fai clic su **Apri comunque**.

## Compilazione

```sh
./build.sh            # universale; ARCH=x86_64 o ARCH=arm64 per una sola architettura
open CablePeek.app
```

Release: `./scripts/pubblica.sh` (DMG, PKG, aggiornamento firmato, cask Homebrew; `--prova` per una prova senza pubblicare).
La chiave di firma degli aggiornamenti sta nel Portachiavi di chi pubblica, non nel repository (vedi `scripts/firma-aggiornamento.swift`).

## Restare allineati all'originale

`./scripts/aggiorna-da-originale.sh` porta nel fork le nuove versioni dell'originale: `main` resta una copia esatta
dell'originale, `intel-support` le riceve con un merge, poi lo script controlla le parti del fork, la traduzione italiana
e la compilazione. In caso di conflitti dice cosa tenere in ogni file; dopo averli risolti, rilancialo con `--controlli`.

## Cerco aiuto: Mac Intel

La posizione delle porte è nota solo per il MacBook 12" 2017 (MacBook10,1). Se hai un altro Mac Intel con Sonoma,
collega un disco, scegli **Copia diagnostica** nel menu, scrivi quale porta fisica hai usato e
[apri una segnalazione](https://github.com/zufolo441/cablepeek/issues).

## Riconoscimenti e licenza

CablePeek è di [diegobruegger-prog](https://github.com/diegobruegger-prog/cablepeek), licenza MIT (vedi [LICENSE](LICENSE)).
Supporto Intel, traduzione italiana e release di questo fork: Francesco Consumi.
Se questo fork ti è utile, puoi [offrirmi un caffè](https://buymeacoffee.com/zufolo441);
per sostenere l'app originale, [offrilo al suo autore](https://buymeacoffee.com/diegoespresso).

Non affiliato ad Apple.
