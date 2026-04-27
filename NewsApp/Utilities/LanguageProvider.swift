import Foundation

enum LanguageProvider {
    static var current: String {
        let langCode = Locale.current.language.languageCode?.identifier ?? "en"
        let supported: Set<String> = ["ru", "en"]
        return supported.contains(langCode) ? langCode : "en"
    }
}
