import Foundation

/// Абстракція сервісу довідника порід. UI/ViewModel залежать тільки від неї
/// (можна підставити реальний, кешований або mock-сервіс).
protocol BreedServicing: Sendable {
    /// - Parameters:
    ///   - species: вид тварини (визначає, який API викликати).
    ///   - query: необов'язковий пошуковий запит за назвою породи.
    /// - Returns: масив порід; порожній масив означає «даних немає».
    func fetchBreeds(for species: PetSpecies, matching query: String?) async throws -> [BreedInfo]
}

/// Реальний сервіс: The Dog API для псів, The Cat API для котів.
/// Для інших видів відкритого API немає — повертаємо порожній результат (стан «немає даних»).
struct RemoteBreedService: BreedServicing {
    private let client: NetworkClient
    private let configuration: APIConfiguration

    init(client: NetworkClient, configuration: APIConfiguration = APIConfiguration()) {
        self.client = client
        self.configuration = configuration
    }

    func fetchBreeds(for species: PetSpecies, matching query: String?) async throws -> [BreedInfo] {
        switch species {
        case .dog:
            return try await fetch(.dogBreeds(query: query, configuration: configuration), adapter: DogBreedAdapter())
        case .cat:
            return try await fetch(.catBreeds(query: query, configuration: configuration), adapter: CatBreedAdapter())
        case .rabbit, .bird, .other:
            return []
        }
    }

    /// Узагальнений запит: DTO декодується клієнтом, потім адаптер перетворює його на `BreedInfo`.
    private func fetch<A: BreedInfoAdapter>(_ endpoint: Endpoint, adapter: A) async throws -> [BreedInfo] {
        let dtos = try await client.send(endpoint, as: [A.DTO].self)
        return dtos.map { adapter.makeBreedInfo(from: $0) }
    }
}
