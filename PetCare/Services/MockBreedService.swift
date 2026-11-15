import Foundation

/// Mock/stub-реалізація сервісу для демонстрації станів екрана та для тестів.
struct MockBreedService: BreedServicing {

    enum Scenario {
        case success([BreedInfo])
        case empty
        case failure(NetworkError)
    }

    let scenario: Scenario
    /// Штучна затримка, щоб було видно стан завантаження.
    let delayNanoseconds: UInt64

    init(scenario: Scenario, delayNanoseconds: UInt64 = 1_200_000_000) {
        self.scenario = scenario
        self.delayNanoseconds = delayNanoseconds
    }

    func fetchBreeds(for species: PetSpecies, matching query: String?) async throws -> [BreedInfo] {
        if delayNanoseconds > 0 {
            try await Task.sleep(nanoseconds: delayNanoseconds)
        }
        switch scenario {
        case .success(let breeds): return breeds
        case .empty:               return []
        case .failure(let error):  throw error
        }
    }
}
