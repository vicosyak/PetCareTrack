import Foundation

/// СТРУКТУРНИЙ ПАТЕРН: Decorator.
/// Додає кешування (TTL) до будь-якого `BreedServicing`, не змінюючи сам сервіс.
/// Корисна роль: повторне відкриття екрана не робить зайвих запитів до API з обмеженнями.
/// Це actor — кеш безпечний при конкурентних викликах. Помилки не кешуються.
actor CachingBreedService: BreedServicing {

    private struct Key: Hashable {
        let species: PetSpecies
        let query: String
    }

    private struct Entry {
        let breeds: [BreedInfo]
        let storedAt: Date
    }

    private let wrapped: BreedServicing
    private let timeToLive: TimeInterval
    private let now: @Sendable () -> Date
    private var storage: [Key: Entry] = [:]

    init(
        wrapping wrapped: BreedServicing,
        timeToLive: TimeInterval = 300,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.wrapped = wrapped
        self.timeToLive = timeToLive
        self.now = now
    }

    func fetchBreeds(for species: PetSpecies, matching query: String?) async throws -> [BreedInfo] {
        let normalizedQuery = (query ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        let key = Key(species: species, query: normalizedQuery)

        if let entry = storage[key], now().timeIntervalSince(entry.storedAt) < timeToLive {
            return entry.breeds
        }

        let breeds = try await wrapped.fetchBreeds(for: species, matching: query)
        storage[key] = Entry(breeds: breeds, storedAt: now())
        return breeds
    }
}
