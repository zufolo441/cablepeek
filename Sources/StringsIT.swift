import Foundation

/// Italian texts (fork zufolo441/cablepeek), looked up by the English text like Extra in Strings.swift.
/// Kept in a separate file so that upstream changes to Strings.swift merge cleanly.
/// Texts with values use %@ for each value, in the order they appear in English.
/// A text that is missing here stays English.
enum Italian {
    // English: Italian. Order matters for texts with values: the first matching pattern wins.
    private static let table: [(String, String)] = [
        ("Eject: ", "Espelli: "),
        ("Eject", "Espelli"),
        ("Ejecting …", "Espulsione …"),
        ("Ejected, safe to unplug", "Espulso, puoi scollegarlo"),
        ("In use, not ejected", "In uso, non espulso"),
        ("No data", "Nessun dato"),
        ("Detecting …", "Rilevamento …"),
        (", ", ", "),
        ("active", "attivo"),
        ("passive", "passivo"),
        ("about %@ m", "circa %@ m"),
        ("over 7 m", "oltre 7 m"),
        ("Can do %@ Hz. Change it in System Settings > Displays", "Arriva a %@ Hz. Cambialo in Impostazioni di Sistema > Monitor"),
        ("Display", "Monitor"),
        ("Glad CablePeek caught that.", "Meno male che CablePeek se n’è accorto."),
        ("CablePeek is free, with no ads and no tracking. If it helps, you can buy me a coffee. I'll only ask this once.",
         "CablePeek è gratuito, senza pubblicità e senza tracciamento. Se ti è utile, puoi offrirmi un caffè. Te lo chiedo solo questa volta."),
        ("and %@ more", "e altri %@"),
        ("CablePeek: slow connection", "CablePeek: collegamento lento"),
        ("You've been using CablePeek for a week.", "Usi CablePeek da una settimana."),
        ("Buy me a coffee", "Offrimi un caffè"),
        ("No thanks", "No, grazie"),
        ("Diagnostics copied", "Diagnostica copiata"),
        ("Paste it into a GitHub issue. It contains the ports, device names and your Mac model, no serial numbers.",
         "Incollala in una segnalazione su GitHub. Contiene le porte, i nomi dei dispositivi e il modello del Mac, nessun numero di serie."),
        ("Open issue", "Apri segnalazione"),
        ("OK", "OK"),
        ("CablePeek %@ is up to date.", "CablePeek %@ è aggiornato."),
        ("Could not update.", "Aggiornamento non riuscito."),
        ("You can get the latest version from the website.", "Puoi scaricare l’ultima versione dal sito."),
        ("Open page", "Apri pagina"),
        ("Cancel", "Annulla"),
        (": ", ": "),
        ("no data", "nessun dato"),
        ("empty", "libera"),
        (", charger up to %@ W", ", caricatore fino a %@ W"),
        ("Port output", "Uscita della porta"),
        ("Charging", "Ricarica"),
        ("Cable chip", "Chip del cavo"),
        ("No cable chip found", "Nessun chip nel cavo"),
        ("Show now", "Mostra ora"),
        ("Launch at login", "Avvia all’accesso"),
        ("Automatic updates", "Aggiornamenti automatici"),
        ("Show edge markers", "Mostra segni sul bordo"),
        ("Check for updates (you have %@)", "Cerca aggiornamenti (hai la %@)"),
        ("Copy diagnostics", "Copia diagnostica"),
        ("Quit", "Esci"),
        ("SD card · %@ · 100 GB in about %@", "Scheda SD · %@ · 100 GB in circa %@"),
        ("SD card", "Scheda SD"),
        ("Port %@", "Porta %@"),
        ("left", "sinistra"),
        ("right", "destra"),
        ("back", "dietro"),
        ("front", "davanti"),
        ("middle", "centro"),
        (" ", " "),
        ("s", "s"),
        ("min", "min"),
        ("h", "h"),
        (" · charging at %@ W", " · in carica a %@ W"),
        ("%@ · 100 GB in about %@", "%@ · 100 GB in circa %@"),
        ("Thunderbolt / USB4 connected", "Thunderbolt / USB4 collegato"),
        ("PD charger", "Caricatore PD"),
        ("Slow charger", "Caricatore lento"),
        (" · cable limits it to %@ W", " · il cavo la limita a %@ W"),
        ("Cable or power only · cable up to %@", "Solo cavo o alimentazione · cavo fino a %@"),
        ("No data device detected", "Nessun dispositivo dati rilevato"),
        ("This cable is USB 2 only", "Questo cavo è solo USB 2"),
        ("Cable can do more. Check plug or device", "Il cavo può fare di più. Controlla spina o dispositivo"),
        ("Bottleneck: cable, plug or device", "Collo di bottiglia: cavo, spina o dispositivo"),
        ("USB device", "Dispositivo USB"),
    ]

    private static let exact: [String: String] = Dictionary(table.filter { !$0.0.contains("%@") }, uniquingKeysWith: { a, _ in a })
    private static let patterns: [(NSRegularExpression, String)] = table.filter { $0.0.contains("%@") }.compactMap { key, t in
        let parts = key.components(separatedBy: "%@").map(NSRegularExpression.escapedPattern(for:))
        guard let re = try? NSRegularExpression(pattern: "^" + parts.joined(separator: "(.*?)") + "$", options: [.dotMatchesLineSeparators]) else { return nil }
        return (re, t)
    }

    static func translate(_ en: String) -> String {
        if let t = exact[en] { return t }
        let range = NSRange(en.startIndex..., in: en)
        for (re, t) in patterns {
            guard let m = re.firstMatch(in: en, range: range) else { continue }
            var out = t
            for g in 1..<m.numberOfRanges {
                guard let r = Range(m.range(at: g), in: en), let p = out.range(of: "%@") else { break }
                out.replaceSubrange(p, with: en[r])
            }
            return out
        }
        return en
    }
}
