import Foundation

/// Помилки валідації під час побудови тварини.
enum PetBuilderError: LocalizedError, Equatable {
    case emptyName
    case futureBirthDate

    var errorDescription: String? {
        switch self {
        case .emptyName:       return "Вкажіть ім'я тварини."
        case .futureBirthDate: return "Дата народження не може бути в майбутньому."
        }
    }
}

/// ПОРОДЖУВАЛЬНИЙ ПАТЕРН: Builder.
/// Покроково збирає `Pet`, валідує дані та нормалізує рядки (trim, порожня порода → nil).
/// Використовується у формі створення/редагування і у фабриці демо-даних.
struct PetBuilder {
    private var id = UUID()
    private var name = ""
    private var species: PetSpecies = .other
    private var breed: String?
    private var birthDate = Date()
    private var feedings: [Feeding] = []
    private var vaccinations: [Vaccination] = []

    init() {}

    /// Builder, ініціалізований наявною твариною (для редагування: зберігає id та журнали).
    init(from pet: Pet) {
        id = pet.id
        name = pet.name
        species = pet.species
        breed = pet.breed
        birthDate = pet.birthDate
        feedings = pet.feedings
        vaccinations = pet.vaccinations
    }

    func withName(_ name: String) -> PetBuilder {
        var copy = self
        copy.name = name
        return copy
    }

    func withSpecies(_ species: PetSpecies) -> PetBuilder {
        var copy = self
        copy.species = species
        return copy
    }

    func withBreed(_ breed: String?) -> PetBuilder {
        var copy = self
        copy.breed = breed
        return copy
    }

    func withBirthDate(_ date: Date) -> PetBuilder {
        var copy = self
        copy.birthDate = date
        return copy
    }

    func withFeedings(_ feedings: [Feeding]) -> PetBuilder {
        var copy = self
        copy.feedings = feedings
        return copy
    }

    func withVaccinations(_ vaccinations: [Vaccination]) -> PetBuilder {
        var copy = self
        copy.vaccinations = vaccinations
        return copy
    }

    /// Фінальний крок: валідація та створення `Pet`.
    func build() throws -> Pet {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { throw PetBuilderError.emptyName }
        guard birthDate <= Date() else { throw PetBuilderError.futureBirthDate }

        let trimmedBreed = breed?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedBreed: String? = (trimmedBreed?.isEmpty ?? true) ? nil : trimmedBreed

        return Pet(
            id: id,
            name: trimmedName,
            species: species,
            breed: normalizedBreed,
            birthDate: birthDate,
            feedings: feedings,
            vaccinations: vaccinations
        )
    }
}
