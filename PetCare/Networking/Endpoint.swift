import Foundation

/// Опис HTTP-запиту (значущий тип без залежностей від URLSession).
struct Endpoint {
    var baseURL: String
    var path: String
    var queryItems: [URLQueryItem] = []
    var headers: [String: String] = [:]
    var method: String = "GET"

    /// Збирає `URLRequest`. Некоректна адреса → `NetworkError.invalidURL` (без force unwrap).
    func makeRequest(timeout: TimeInterval = 15) throws -> URLRequest {
        guard var components = URLComponents(string: baseURL) else {
            throw NetworkError.invalidURL
        }
        components.path = path
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        for (field, value) in headers {
            request.setValue(value, forHTTPHeaderField: field)
        }
        return request
    }
}
