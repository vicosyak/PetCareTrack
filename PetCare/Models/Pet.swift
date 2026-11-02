import Foundation

/// Вид тварини (enum з raw-значеннями та обчислюваними властивостями).
enum PetSpecies: String, CaseIterable, Identifiable, Codable {
    case cat    = "Кіт"
    case dog    = "Пес"
    case rabbit = "Кролик"
    case bird   = "Птах"
    case other  = "Інше"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .cat:    return "🐱"
        case .dog:    return "🐶"
        case .rabbit: return "🐰"
        case .bird:   return "🐦"
        case .other:  return "🐾"
        }
    }

    /// Для яких видів є відкритий API з породами (The Cat API / The Dog API).
    var supportsBreedLookup: Bool {
        self == .cat || self == .dog
    }
}

/// Модель тварини.
struct Pet: Identifiable, Equatable, Codable {
    let id: UUID
    var name: String
    var species: PetSpecies
    var breed: String?            // Optional: порода може бути невідомою
    var birthDate: Date
    var feedings: [Feeding]
    var vaccinations: [Vaccination]

    init(
        id: UUID = UUID(),
        name: String,
        species: PetSpecies,
        breed: String? = nil,
        birthDate: Date = Date(),
        feedings: [Feeding] = [],
        vaccinations: [Vaccination] = []
    ) {
        self.id = id
        self.name = name
        self.species = species
        self.breed = breed
        self.birthDate = birthDate
        self.feedings = feedings
        self.vaccinations = vaccinations
    }

    // MARK: - Обчислювані властивості

    /// Вік у роках та місяцях (рядок для відображення)
    var ageString: String {
        let components = Calendar.current.dateComponents([.year, .month], from: birthDate, to: Date())
        let years = components.year ?? 0
        let months = components.month ?? 0
        if years > 0 {
            return "\(years) р. \(months) міс."
        } else {
            return "\(months) міс."
        }
    }

    /// Годування, відсортовані від найновішого до найстарішого.
    var sortedFeedings: [Feeding] {
        feedings.sorted { $0.date > $1.date }
    }

    /// Вакцинації, відсортовані від найновішої до найстарішої.
    var sortedVaccinations: [Vaccination] {
        vaccinations.sorted { $0.date > $1.date }
    }

    /// Останнє годування (Optional — записів може не бути).
    var lastFeeding: Feeding? {
        feedings.max { $0.date < $1.date }
    }

    /// Найближча дата наступного щеплення серед усіх записів.
    var nextVaccinationDate: Date? {
        vaccinations.compactMap { $0.nextDueDate }.min()
    }

    /// Чи є прострочене щеплення.
    var hasOverdueVaccination: Bool {
        vaccinations.contains { $0.isDue }
    }
}
