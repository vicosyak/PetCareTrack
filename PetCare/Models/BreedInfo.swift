import Foundation

/// Доменна модель породи — єдиний формат для UI незалежно від API (Cat/Dog).
struct BreedInfo: Identifiable, Equatable {
    let id: String
    let name: String
    let origin: String?
    let temperament: String?
    let lifeSpan: String?
    let weightMetric: String?
    let summary: String?
    let careNotes: [String]
    let imageURL: URL?
    let sourceName: String

    /// Риси характеру як окремі теги.
    var traits: [String] {
        guard let temperament else { return [] }
        return temperament
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}

extension BreedInfo {
    /// Приклади для mock-сервісу та превʼю.
    static let samples: [BreedInfo] = [
        BreedInfo(
            id: "sample-1",
            name: "British Shorthair",
            origin: "United Kingdom",
            temperament: "Affectionate, Easy Going, Gentle, Loyal, Patient, Calm",
            lifeSpan: "12 - 17",
            weightMetric: "4 - 8",
            summary: "Спокійна й врівноважена порода, добре почувається у квартирі.",
            careNotes: ["Догляд за шерстю: 2/5", "Рівень енергії: 2/5"],
            imageURL: nil,
            sourceName: "Mock"
        ),
        BreedInfo(
            id: "sample-2",
            name: "German Shepherd Dog",
            origin: "Germany",
            temperament: "Alert, Loyal, Obedient, Curious, Confident, Intelligent",
            lifeSpan: "10 - 13 years",
            weightMetric: "22 - 40",
            summary: "Призначення: Herding",
            careNotes: ["Група: Herding"],
            imageURL: nil,
            sourceName: "Mock"
        )
    ]
}
