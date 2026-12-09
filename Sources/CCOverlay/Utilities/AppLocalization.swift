import Foundation

enum AppLocalization {
    private static let preferredBundle = bundle(for: Locale.preferredLanguages)

    static func bundle(for preferredLanguages: [String], resources: Bundle? = AppResources.bundle) -> Bundle? {
        let language = Bundle.preferredLocalizations(from: ["en", "ko"], forPreferences: preferredLanguages).first
        guard language == "ko", let url = resources?.url(forResource: language, withExtension: "lproj")
        else { return nil }
        return Bundle(url: url)
    }

    static func text(_ key: String, _ arguments: CVarArg...) -> String {
        let format = preferredBundle?.localizedString(forKey: key, value: key, table: nil) ?? key
        return arguments.isEmpty ? format : String(format: format, locale: Locale.current, arguments: arguments)
    }
}
