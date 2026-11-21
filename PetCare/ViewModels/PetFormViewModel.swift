import Foundation

enum PetFormMode: Equatable {
    case create
    case edit(Pet.ID)
}

@MainActor
final class PetFormViewModel: ObservableObject {

    @Published var name = ""
    @Published var species: PetSpecies = .cat
    @Published var breed = ""
    @Published var birthDate = Date()
    @Published private(set) var errorMessage: String?

    let mode: PetFormMode
    private let repository: PetRepository

    init(mode: PetFormMode, repository: PetRepository) {
        self.mode = mode
        self.repository = repository

        if case .edit(let id) = mode, let pet = repository.currentPets.first(where: { $0.id == id}) {
            name = pet.name
            species = pet.species
            breed = pet.breed ?? ""
            birthDate = pet.birthDate
        }
    }

    var title: String {
        switch mode {
        case .create: return "Нова тварина"
        case .edit:   return "Редагування"
        }
    }

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// - Returns: `true`, якщо збережено і форму можна закрити.
    @discardableResult
    func save() -> Bool {
        do {
            let builder = try makeBuilder()
            let pet = try builder
                .withName(name)
                .withSpecies(species)
                .withBreed(breed)
                .withBirthDate(birthDate)
                .build()

            switch mode {
            case .create: repository.addPet(pet)
            case .edit:   repository.updatePet(pet)
            }
            errorMessage = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func makeBuilder() throws -> PetBuilder {
        switch mode {
        case .create:
            return PetBuilder()
        case .edit(let id):
            guard let existing = repository.currentPets.first(where: { $0.id == id}) else {
                throw PetFormError.petNotFound
            }
            return PetBuilder(from: existing)
        }
    }
}

enum PetFormError: LocalizedError {
    case petNotFound

    var errorDescription: String? {
        "Тварину не знайдено — можливо, її вже видалено."
    }
}
