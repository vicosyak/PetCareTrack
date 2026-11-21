import Foundation

/// ViewModel форми вакцинації.
@MainActor
final class VaccinationFormViewModel: ObservableObject {

    @Published var name = ""
    @Published var date = Date()
    @Published var veterinarian = ""
    @Published var hasNextDate = false
    @Published var nextDueDate: Date

    let petID: Pet.ID
    private let repository: PetRepository

    init(petID: Pet.ID, repository: PetRepository, now: Date = Date()) {
        self.petID = petID
        self.repository = repository
        self.nextDueDate = Calendar.current.date(byAdding: .year, value: 1, to: now) ?? now
    }

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    @discardableResult
    func save() -> Bool {
        guard isValid else { return false }
        let vaccination = Vaccination(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            date: date,
            veterinarian: veterinarian.trimmingCharacters(in: .whitespacesAndNewlines),
            nextDueDate: hasNextDate ? nextDueDate : nil
        )
        repository.addVaccination(vaccination, to: petID)
        return true
    }
}
