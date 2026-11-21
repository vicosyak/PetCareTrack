import Foundation
import Combine

/// ViewModel екрана деталей. Підписується на сховище й завжди показує актуальну тварину.
@MainActor
final class PetDetailViewModel: ObservableObject {

    @Published private(set) var pet: Pet?
    @Published var isFeedingsExpanded = true
    @Published var isVaccinationsExpanded = true

    let petID: Pet.ID
    private let repository: PetRepository
    private var cancellables = Set<AnyCancellable>()

    init(petID: Pet.ID, repository: PetRepository) {
        self.petID = petID
        self.repository = repository
        self.pet = repository.currentPets.first(where: { $0.id == petID})

        repository.petsPublisher
            .map { pets in pets.first { $0.id == petID } }
            .sink { [weak self] pet in
                self?.pet = pet
            }
            .store(in: &cancellables)
    }

    var isMissing: Bool { pet == nil }


    func deleteFeedings(at offsets: IndexSet) {
        guard let pet else { return }
        let sorted = pet.sortedFeedings
        let ids = Set(offsets.compactMap { sorted.indices.contains($0) ? sorted[$0].id : nil })
        guard !ids.isEmpty else { return }
        repository.deleteFeedings(ids: ids, from: petID)
    }

    func deleteVaccinations(at offsets: IndexSet) {
        guard let pet else { return }
        let sorted = pet.sortedVaccinations
        let ids = Set(offsets.compactMap { sorted.indices.contains($0) ? sorted[$0].id : nil })
        guard !ids.isEmpty else { return }
        repository.deleteVaccinations(ids: ids, from: petID)
    }
    

    func deletePet() {
        repository.deletePet(id: petID)
    }
}
