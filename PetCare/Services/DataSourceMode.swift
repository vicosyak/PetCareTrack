import Foundation

/// Режим джерела даних довідника порід. rawValue — ключ для launch-аргументу `-PETCARE_API_MODE <ключ>`.
enum DataSourceMode: String, CaseIterable, Identifiable {
    case live
    case mockSuccess
    case mockEmpty
    case mockTransportError
    case mockHTTPError
    case mockDecodingError

    var id: String { rawValue }

    var title: String {
        switch self {
        case .live:               return "Реальний API"
        case .mockSuccess:        return "Mock: успішна відповідь"
        case .mockEmpty:          return "Mock: порожня відповідь"
        case .mockTransportError: return "Mock: немає мережі"
        case .mockHTTPError:      return "Mock: HTTP 500"
        case .mockDecodingError:  return "Mock: помилка декодування"
        }
    }

    var isMock: Bool { self != .live }
}
