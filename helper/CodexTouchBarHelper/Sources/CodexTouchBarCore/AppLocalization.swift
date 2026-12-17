import Foundation

public enum AppLanguage: String, Codable, Equatable, CaseIterable {
    case auto
    case en
    case zh
}

public enum ResolvedLanguage: String, Equatable {
    case zh
    case en
}

public enum AppLocalization {
    private static let lock = NSLock()
    private static var _preference: AppLanguage = .auto

    public static var preference: AppLanguage {
        lock.lock()
        defer { lock.unlock() }
        return _preference
    }

    public static func setPreference(_ language: AppLanguage) {
        lock.lock()
        _preference = language
        lock.unlock()
    }

    public static func resolve(
        _ preference: AppLanguage,
        preferredLanguages: [String] = Locale.preferredLanguages
    ) -> ResolvedLanguage {
        switch preference {
        case .zh:
            return .zh
        case .en:
            return .en
        case .auto:
            let primary = preferredLanguages.first?.lowercased() ?? ""
            return primary.hasPrefix("zh") ? .zh : .en
        }
    }

    public static var resolved: ResolvedLanguage {
        resolve(preference)
    }

    public static var isEnglish: Bool {
        resolved == .en
    }

    public static func text(zh: String, en: String) -> String {
        isEnglish ? en : zh
    }

    public static func withLanguage<T>(_ language: AppLanguage, _ body: () throws -> T) rethrows -> T {
        let previous = preference
        setPreference(language)
        defer { setPreference(previous) }
        return try body()
    }

    static func stripTodayPrefix(_ summary: String) -> String {
        for prefix in ["Today ", "今日 "] where summary.hasPrefix(prefix) {
            return String(summary.dropFirst(prefix.count))
        }
        return summary
    }
}
