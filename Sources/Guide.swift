import AppKit

/// "User guide" menu item (fork zufolo441/cablepeek): opens the online guide in English or Italian.
/// Everything lives here, including the translations, so that App.swift and Strings.swift keep only
/// one added line (the call in the menu) and upstream changes merge cleanly.
@MainActor enum Guide {
    static let base = "https://zufolo441.github.io/cablepeek/"

    private static var language: String {
        Locale(identifier: Locale.preferredLanguages.first ?? "en").language.languageCode?.identifier ?? "en"
    }
    /// The guide exists in English and Italian.
    static var url: URL { URL(string: base + (language == "it" ? "it/docs/" : "docs/"))! }

    static var title: String {
        switch language {
        case "it": return "Guida utente"
        case "de": return "Anleitung"
        case "fr": return "Guide d’utilisation"
        case "es": return "Guía de uso"
        case "ja": return "ユーザガイド"
        case "ko": return "사용 설명서"
        case "zh": return "使用指南"
        default: return "User guide"
        }
    }

    static func addItem(to menu: NSMenu, target: Delegate) {
        menu.addItem(withTitle: title, action: #selector(Delegate.openGuide), keyEquivalent: "").target = target
    }
}

extension Delegate {
    @objc func openGuide() { NSWorkspace.shared.open(Guide.url) }
}
