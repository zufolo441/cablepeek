# ChangeLog

[🇬🇧 English](CHANGELOG.md) · 🇮🇹 Italiano

Modifiche di questo fork. Per la storia dell'app originale, vedi le
[release di CablePeek](https://github.com/diegobruegger-prog/cablepeek/releases).

### 0.16.2 (27/12/2026) - USB-A sui Mac Intel senza USB-C
- Sui Mac Intel senza porte USB-C (per esempio il Mac mini 2014) le porte USB-A compaiono come "USB-A 1", "USB-A 2"…
  con la velocità del dispositivo collegato; prima comparivano come porte senza nome.
  Verificato sul Mac mini 2014 (Macmini7,1): USB-A 1–4 sono le prese da sinistra a destra, viste da dietro
- Un dispositivo che dichiara un nome vuoto (per esempio alcune chiavette USB 2) compare col nome del produttore,
  o come "Dispositivo USB", invece che con una riga vuota
- Il supporto Intel è ora in un file a parte (Sources/Intel.swift), per riallineare più facilmente le nuove versioni dell'originale

### 0.16.1 (26/12/2026) - Mac Intel, interfaccia in italiano
Basata su CablePeek 0.16.
- Funziona sui Mac Intel con macOS 14 Sonoma o successivo: velocità del collegamento (480 Mb/s, 5 o 10 Gb/s), hub e dock,
  dischi con tempo di copia ed espulsione, monitor; potenza di ricarica sui Mac con una sola porta USB-C.
  Posizione della porta nota per il MacBook 12" 2017 (MacBook10,1); sugli altri modelli la scheda compare a sinistra
- App universale (Intel + Apple Silicon); su Apple Silicon non cambia nulla
- Interfaccia in italiano
- Aggiornamenti automatici dalle release di questo fork, firmati con una chiave propria; identificativo del bundle `eu.zacware.CablePeek`
- Si compila con Xcode 16 (Liquid Glass solo se compilata con Xcode 26)
- Nuova voce di menu "Guida utente" che apre la guida online (in italiano se macOS è in italiano)
- "Copia diagnostica" apre le segnalazioni su questo repository; "Offrimi un caffè" sostiene questo fork
- Guida utente in inglese e italiano su <https://zufolo441.github.io/cablepeek/>, cask Homebrew `zufolo441/tap/cablepeek-universal`
