import Foundation

/// ПОВЕДІНКОВИЙ ПАТЕРН: Strategy.
/// Взаємозамінні алгоритми сортування списку тварин. ViewModel залежить лише від протоколу.
protocol PetSortStrategy {
    func sorted(_ pets: [Pet]) -> [Pet]
}

/// За іменем (А → Я, без урахування регістру).
struct NameSortStrategy: PetSortStrategy {
    func sorted(_ pets: [Pet]) -> [Pet] {
        pets.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}

/// Від найстаршої до наймолодшої.
struct AgeSortStrategy: PetSortStrategy {
    func sorted(_ pets: [Pet]) -> [Pet] {
        pets.sorted { $0.birthDate < $1.birthDate }
    }
}

/// Спочатку ті, кому найближче (або вже прострочено) наступне щеплення; без дати — в кінці.
struct VaccinationUrgencySortStrategy: PetSortStrategy {
    func sorted(_ pets: [Pet]) -> [Pet] {
        pets.sorted { lhs, rhs in
            switch (lhs.nextVaccinationDate, rhs.nextVaccinationDate) {
            case let (left?, right?):
                return left < right
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            case (nil, nil):
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        }
    }
}

/// Спочатку ті, кого найдавніше годували (або ще не годували).
struct LeastRecentlyFedSortStrategy: PetSortStrategy {
    func sorted(_ pets: [Pet]) -> [Pet] {
        pets.sorted { lhs, rhs in
            let left = lhs.lastFeeding?.date ?? .distantPast
            let right = rhs.lastFeeding?.date ?? .distantPast
            return left < right
        }
    }
}

/// Варіанти сортування для UI; кожен варіант створює відповідну стратегію.
enum PetSortOption: String, CaseIterable, Identifiable {
    case name        = "За іменем"
    case age         = "За віком"
    case vaccination = "За щепленням"
    case feeding     = "Кого давно не годували"

    var id: String { rawValue }

    var strategy: PetSortStrategy {
        switch self {
        case .name:        return NameSortStrategy()
        case .age:         return AgeSortStrategy()
        case .vaccination: return VaccinationUrgencySortStrategy()
        case .feeding:     return LeastRecentlyFedSortStrategy()
        }
    }
}
