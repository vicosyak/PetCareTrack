import Foundation

/// ViewModel форми годування. Валідація: порція — ціле число від 1 до 5000 г.
@MainActor
final class FeedingFormViewModel: ObservableObject {

    @Published var date = Date()
    @Published var gramsText = ""
    @Published var note = ""

    let petID: Pet.ID
    private let repository: PetRepository

    init(petID: Pet.ID, repository: PetRepository) {
        self.petID = petID
        self.repository = repository
    }

    /// Optional: nil, якщо введено не число або значення поза межами.
    var gramsValue: Int? {
        guard let value = Int(gramsText.trimmingCharacters(in: .whitespaces)),
              (1...5000).contains(value) else { return nil }
        return value
    }

    var isValid: Bool { gramsValue != nil }

    @discardableResult
    func save() -> Bool {
        guard let grams = gramsValue else { return false }
        let feeding = Feeding(
            date: date,
            grams: grams,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        repository.addFeeding(feeding, to: petID)
        return true
    }
}
