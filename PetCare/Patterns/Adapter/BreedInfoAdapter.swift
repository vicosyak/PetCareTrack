import Foundation

/// СТРУКТУРНИЙ ПАТЕРН: Adapter.
/// Два різні API повертають різні DTO (id: Int vs String, різний набір полів).
/// Адаптери приводять їх до єдиного доменного типу `BreedInfo`, який знає UI.
protocol BreedInfoAdapter {
    associatedtype DTO: Decodable
    func makeBreedInfo(from dto: DTO) -> BreedInfo
}

struct DogBreedAdapter: BreedInfoAdapter {
    func makeBreedInfo(from dto: DogBreedDTO) -> BreedInfo {
        let careNotes: [String] = [
            dto.breedGroup.flatMap { $0.isEmpty ? nil : "Група: \($0)" }
        ].compactMap { $0 }

        let summary: String? = dto.bredFor.flatMap { $0.isEmpty ? nil : "Призначення: \($0)" }

        return BreedInfo(
            id: "dog-\(dto.id)",
            name: dto.name,
            origin: dto.origin.flatMap { $0.isEmpty ? nil : $0 },
            temperament: dto.temperament,
            lifeSpan: dto.lifeSpan,
            weightMetric: dto.weight?.metric,
            summary: summary,
            careNotes: careNotes,
            imageURL: Self.imageURL(from: dto.image?.url, referenceID: dto.referenceImageId, host: "cdn2.thedogapi.com"),
            sourceName: "The Dog API"
        )
    }

    static func imageURL(from url: String?, referenceID: String?, host: String) -> URL? {
        if let url, let parsed = URL(string: url) {
            return parsed
        }
        guard let referenceID, !referenceID.isEmpty else { return nil }
        return URL(string: "https://\(host)/images/\(referenceID).jpg")
    }
}

struct CatBreedAdapter: BreedInfoAdapter {
    func makeBreedInfo(from dto: CatBreedDTO) -> BreedInfo {
        // Оцінки 1...5 з API перетворюємо на зрозумілі підказки з догляду.
        let careNotes: [String] = [
            dto.grooming.map { "Догляд за шерстю: \($0)/5" },
            dto.sheddingLevel.map { "Линька: \($0)/5" },
            dto.energyLevel.map { "Рівень енергії: \($0)/5" },
            dto.healthIssues.map { "Схильність до хвороб: \($0)/5" }
        ].compactMap { $0 }

        return BreedInfo(
            id: "cat-\(dto.id)",
            name: dto.name,
            origin: dto.origin.flatMap { $0.isEmpty ? nil : $0 },
            temperament: dto.temperament,
            lifeSpan: dto.lifeSpan,
            weightMetric: dto.weight?.metric,
            summary: dto.description,
            careNotes: careNotes,
            imageURL: DogBreedAdapter.imageURL(from: dto.image?.url, referenceID: dto.referenceImageId, host: "cdn2.thecatapi.com"),
            sourceName: "The Cat API"
        )
    }
}
