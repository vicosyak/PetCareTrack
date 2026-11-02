import Foundation

/// Єдине місце форматування дат (замість створення DateFormatter у кожній моделі).
enum DateFormats {
    static let locale = Locale(identifier: "uk_UA")

    /// Наприклад: «1 груд. 2026 р., 14:30»
    static func dateTime(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: locale))
    }

    /// Наприклад: «1 груд. 2026 р.»
    static func date(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, locale: locale))
    }
}
