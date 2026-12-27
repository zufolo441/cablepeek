// Chiave Ed25519 per gli aggiornamenti automatici di CablePeek.
// La chiave privata sta nel Portachiavi di macOS (mai nel repository); la pubblica va in Sources/Update.swift.
//
// Uso:
//   swift scripts/firma-aggiornamento.swift genera         crea la coppia di chiavi (una volta sola)
//   swift scripts/firma-aggiornamento.swift pubblica       stampa la chiave pubblica
//   swift scripts/firma-aggiornamento.swift firma FILE     stampa la firma base64 di FILE
//
// Copia di sicurezza della chiave privata (da custodire, per esempio in un gestore di password):
//   security find-generic-password -s cablepeek-update-key -w
// Se la perdi non puoi più firmare aggiornamenti: chi ha l'app dovrà reinstallarla a mano o con brew.
import CryptoKit
import Foundation

let service = "cablepeek-update-key"

func security(_ args: [String]) -> (Int32, String) {
    let p = Process(), out = Pipe()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/security")
    p.arguments = args
    p.standardOutput = out
    p.standardError = FileHandle.nullDevice
    try! p.run()
    let data = out.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    return (p.terminationStatus, String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines))
}

func fail(_ s: String) -> Never { FileHandle.standardError.write((s + "\n").data(using: .utf8)!); exit(1) }

func privateKey() -> Curve25519.Signing.PrivateKey {
    let (status, b64) = security(["find-generic-password", "-s", service, "-w"])
    // 36 = errSecInteractionNotAllowed: la voce c'è ma il Portachiavi è bloccato e non si può chiedere la password
    // (sessione SSH, tmux, processo senza interfaccia grafica).
    if status == 36 {
        fail("Portachiavi bloccato: sbloccalo con  security unlock-keychain ~/Library/Keychains/login.keychain-db  e riprova.")
    }
    guard status == 0, let raw = Data(base64Encoded: b64) else {
        fail("Chiave non trovata nel Portachiavi (servizio \(service)). Creala con:  swift scripts/firma-aggiornamento.swift genera")
    }
    guard let key = try? Curve25519.Signing.PrivateKey(rawRepresentation: raw) else { fail("La chiave nel Portachiavi non è valida.") }
    return key
}

let args = CommandLine.arguments.dropFirst()
switch args.first {
case "genera":
    if security(["find-generic-password", "-s", service]).0 == 0 {
        fail("Esiste già una chiave nel Portachiavi (servizio \(service)): non la sovrascrivo.")
    }
    let key = Curve25519.Signing.PrivateKey()
    let (status, _) = security(["add-generic-password", "-s", service, "-a", NSUserName(),
                                "-l", "CablePeek – chiave di firma degli aggiornamenti",
                                "-w", key.rawRepresentation.base64EncodedString()])
    guard status == 0 else { fail("Impossibile salvare la chiave nel Portachiavi.") }
    print(key.publicKey.rawRepresentation.base64EncodedString())
case "pubblica":
    print(privateKey().publicKey.rawRepresentation.base64EncodedString())
case "firma":
    guard let path = args.dropFirst().first, let data = FileManager.default.contents(atPath: path) else { fail("File da firmare mancante o illeggibile.") }
    let key = privateKey()
    let sig = try key.signature(for: data)
    guard key.publicKey.isValidSignature(sig, for: data) else { fail("Firma non valida.") }
    print(sig.base64EncodedString())
default:
    fail("Uso: swift scripts/firma-aggiornamento.swift genera | pubblica | firma FILE")
}
