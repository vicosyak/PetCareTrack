import Foundation

/// Зведена статистика по всіх тваринах.
/// Демонструє колекції (Array, Dictionary, Set) та map / filter / reduce / flatMap.
struct PetStatistics: Equatable {
    let totalPets: Int
    let totalFeedings: Int
    let overdueVaccinations: Int
    let petsBySpecies: [PetSpecies: Int]   // Dictionary
    let uniqueSpecies: Set<PetSpecies>     // Set

    init(pets: [Pet]) {
        totalPets = pets.count
        totalFeedings = pets.reduce(0) { $0 + $1.feedings.count }
        overdueVaccinations = pets
            .flatMap { $0.vaccinations }
            .filter { $0.isDue }
            .count
        petsBySpecies = Dictionary(grouping: pets, by: { $0.species }).mapValues { $0.count }
        uniqueSpecies = Set(pets.map { $0.species })
    }

    /// Наприклад: «🐱 1  🐶 1  🐰 1»
    var speciesSummary: String {
        PetSpecies.allCases
            .compactMap { species in
                petsBySpecies[species].map { "\(species.icon) \($0)" }
            }
            .joined(separator: "  ")
    }
}
