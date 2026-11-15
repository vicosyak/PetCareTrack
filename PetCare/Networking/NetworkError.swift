import Foundation

/// Помилки мережевого шару. Три принципово різні категорії:
/// 1) транспортна (немає мережі, таймаут) — `.transport`,
/// 2) невдалий HTTP-статус — `.httpStatus`,
/// 3) помилка декодування відповіді — `.decoding`.
enum NetworkError: LocalizedError, Equatable {
    case invalidURL
    case transport(URLError.Code)
    case invalidResponse
    case httpStatus(Int)
    case decoding(String)

    /// Короткий заголовок для екрана помилки.
    var title: String {
        switch self {
        case .invalidURL, .invalidResponse: return "Помилка запиту"
        case .transport:                    return "Проблема з мережею"
        case .httpStatus(let code):         return "Помилка сервера (HTTP \(code))"
        case .decoding:                     return "Некоректні дані"
        }
    }

    /// Читабельне повідомлення для користувача.
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Не вдалося сформувати адресу запиту."
        case .invalidResponse:
            return "Сервер повернув відповідь у невідомому форматі."
        case .transport(let code):
            return NetworkError.transportMessage(for: code)
        case .httpStatus(let code):
            return NetworkError.httpMessage(for: code)
        case .decoding:
            return "Не вдалося обробити відповідь сервера: формат даних відрізняється від очікуваного."
        }
    }

    private static func transportMessage(for code: URLError.Code) -> String {
        switch code {
        case .notConnectedToInternet, .dataNotAllowed, .networkConnectionLost:
            return "Немає підключення до інтернету. Перевірте мережу та спробуйте ще раз."
        case .timedOut:
            return "Сервер занадто довго не відповідає. Спробуйте пізніше."
        case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
            return "Не вдалося з'єднатися із сервером."
        default:
            return "Не вдалося виконати запит через проблему з мережею."
        }
    }

    private static func httpMessage(for status: Int) -> String {
        switch status {
        case 401, 403:
            return "Сервіс відмовив у доступі. Можливо, потрібен API-ключ (див. README)."
        case 404:
            return "Запитаний ресурс не знайдено."
        case 429:
            return "Забагато запитів до сервісу. Спробуйте через хвилину."
        case 500...599:
            return "Сервіс тимчасово недоступний. Спробуйте пізніше."
        default:
            return "Сервер повернув помилку."
        }
    }
}
