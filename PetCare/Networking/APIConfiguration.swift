import Foundation

/// Налаштування відкритих API. Ключі (необов'язкові) читаються із середовища, а не зашиваються в код.
struct APIConfiguration {
    var dogBaseURL = "https://api.thedogapi.com"
    var catBaseURL = "https://api.thecatapi.com"
    var dogAPIKey: String?
    var catAPIKey: String?
    /// Скільки порід запитувати для екрана довідника (параметр `limit`).
    var breedsLimit = 20

    /// Змінні середовища: DOG_API_KEY, CAT_API_KEY (Scheme → Run → Arguments → Environment Variables).
    static func fromEnvironment(_ environment: [String: String] = ProcessInfo.processInfo.environment) -> APIConfiguration {
        var configuration = APIConfiguration()
        configuration.dogAPIKey = environment["DOG_API_KEY"]
        configuration.catAPIKey = environment["CAT_API_KEY"]
        return configuration
    }
}

extension Endpoint {
    /// GET https://api.thedogapi.com/v1/breeds?limit=N&page=0
    /// або GET https://api.thedogapi.com/v1/breeds/search?q=<назва>
    static func dogBreeds(query: String?, configuration: APIConfiguration) -> Endpoint {
        breeds(baseURL: configuration.dogBaseURL, apiKey: configuration.dogAPIKey, query: query, limit: configuration.breedsLimit)
    }

    /// GET https://api.thecatapi.com/v1/breeds?limit=N&page=0
    /// або GET https://api.thecatapi.com/v1/breeds/search?q=<назва>
    static func catBreeds(query: String?, configuration: APIConfiguration) -> Endpoint {
        breeds(baseURL: configuration.catBaseURL, apiKey: configuration.catAPIKey, query: query, limit: configuration.breedsLimit)
    }

    private static func breeds(baseURL: String, apiKey: String?, query: String?, limit: Int) -> Endpoint {
        var headers: [String: String] = [:]
        if let apiKey, !apiKey.isEmpty {
            headers["x-api-key"] = apiKey
        }

        if let query, !query.isEmpty {
            return Endpoint(
                baseURL: baseURL,
                path: "/v1/breeds/search",
                queryItems: [URLQueryItem(name: "q", value: query)],
                headers: headers
            )
        }
        return Endpoint(
            baseURL: baseURL,
            path: "/v1/breeds",
            queryItems: [
                URLQueryItem(name: "limit", value: String(limit)),
                URLQueryItem(name: "page", value: "0")
            ],
            headers: headers
        )
    }
}
