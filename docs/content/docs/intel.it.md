---
title: Mac Intel
weight: 4
---

Il CablePeek originale funziona solo su Apple Silicon: legge dati sulle porte che macOS fornisce solo lì.
Questa edizione aggiunge un percorso separato per i **Mac Intel con macOS 14 Sonoma o successivo**. Su Apple Silicon funziona esattamente come l'originale.

## Cosa funziona su Intel

| Funzione | Intel | Note |
|---|---|---|
| Velocità del collegamento | ✅ | Dalla generazione USB che riporta macOS: 480 Mb/s, 5 Gb/s o 10 Gb/s |
| Dischi, tempo di copia, espulsione | ✅ | |
| Hub e dock | ✅ | Ogni dispositivo dietro l'hub, mai più veloce del collegamento dell'hub |
| Avviso "Collo di bottiglia" | ✅ | Senza chip del cavo non può dire se è lento il cavo o il dispositivo |
| Monitor | ✅ | Frequenza di aggiornamento e suggerimento |
| Potenza di ricarica | ⚠️ | Solo sui Mac con **una** porta USB-C (per esempio MacBook 12"); non per porta sui Mac che ne hanno di più |
| Posizione della porta | ⚠️ | Nota solo per i modelli verificati; altrimenti la scheda compare a sinistra |
| Porte USB-A | ✅ | Compaiono come "USB-A 1", "USB-A 2"… sui Mac Intel senza USB-C (non su Apple Silicon, come nell'originale) |
| Velocità Thunderbolt | ❌ | Non ancora: i dispositivi Thunderbolt compaiono come USB, o non compaiono |
| Chip del cavo (velocità, attivo/passivo, lunghezza) | ❌ | Su Intel macOS non lo rende disponibile |
| Potenza fornita dalla porta | ❌ | Non disponibile su Intel |

## Modelli verificati

| Modello | Porte | Posizione | Provato con |
|---|---|---|---|
| MacBook 12" 2017 (MacBook10,1) | 1 USB-C | sinistra | chiavetta, hub USB, caricatore tramite l'hub |
| Mac mini 2014 (Macmini7,1) | 4 USB-A | USB-A 1–4 da sinistra a destra, visto da dietro | chiavette USB 3 e USB 2 |

Gli altri Mac Intel con macOS 14 o successivo dovrebbero mostrare la velocità, ma la posizione delle porte non è ancora nota.
Sui Mac desktop che hanno sia USB-C sia USB-A (iMac dal 2017, iMac Pro, Mac mini 2018, Mac Pro 2019) la distinzione
tra le due non è ancora verificata: una porta potrebbe avere il nome sbagliato.

{{< callout type="info" >}}
Hai uno di questi Mac? Collega un disco, scegli **Copia diagnostica** nel menu, scrivi quale porta fisica
hai usato e [apri una segnalazione](https://github.com/zufolo441/cablepeek/issues). Basta questo per aggiungere il tuo modello.
{{< /callout >}}
