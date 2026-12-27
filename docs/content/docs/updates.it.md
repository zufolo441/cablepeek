---
title: Aggiornamenti
weight: 5
---

**Gli aggiornamenti automatici sono attivi in partenza.** Poco dopo l'avvio e poi una volta al giorno, CablePeek controlla
le [release di questa edizione](https://github.com/zufolo441/cablepeek/releases), scarica la versione nuova se c'è
e si riavvia. Non si aggiorna mai durante un'espulsione o mentre stai usando una scheda.

- Li disattivi con **Aggiornamenti automatici** nel menu; **Cerca aggiornamenti** controlla subito.
- Ogni aggiornamento ha una **firma Ed25519** fatta con una chiave che non sta su GitHub: un aggiornamento che non
  corrisponde non viene installato.
- Non viene inviato nulla sul tuo Mac: GitHub vede la richiesta come qualsiasi altro download. Non c'è altro uso della rete.
- L'app deve stare in una cartella in cui puoi scrivere (per esempio **Applicazioni**). Se macOS la esegue da una
  posizione temporanea (subito dopo il download), spostala prima in Applicazioni.

{{< callout type="info" >}}
Questa edizione si aggiorna solo dalle sue release. Non installa mai gli aggiornamenti del CablePeek originale,
che sono solo per Apple Silicon.
{{< /callout >}}

Con Homebrew puoi aggiornare anche con `brew upgrade --cask cablepeek-universal`.
