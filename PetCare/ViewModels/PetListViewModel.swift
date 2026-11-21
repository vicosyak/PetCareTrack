import Foundation
import Combine

/// ViewModel списку тварин: пошук, фільтр за видом, сортування (Strategy), статистика.
@MainActor
final class PetListViewModel: ObservableObject {

    @Published private(set) var allPets: [Pet]
    @Published var searchText = ""
    @Published var sortOption: PetSortOption = .name
    @Published var speciesFilter: PetSpecies?

    private let repository: PetRepository
    private var cancellables = Set<AnyCancellable>()

    init(repository: PetRepository) {
        self.repository = repository
        self.allPets = repository.currentPets

        // Observer: будь-яка зміна в сховищі автоматично оновлює список.
        repository.petsPublisher
            .sink { [weak self] pets in
                self?.allPets = pets
            }
            .store(in: &cancellables)
    }

    /// Відфільтровані та відсортовані тварини для відображення.
    var visiblePets: [Pet] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let filtered = allPets.filter { pet in
            let matchesSpecies = speciesFilter.map { $0 == pet.species } ?? true
            let matchesQuery = query.isEmpty
                || pet.name.localizedCaseInsensitiveContains(query)
                || (pet.breed?.localizedCaseInsensitiveContains(query) ?? false)
            return matchesSpecies && matchesQuery
        }
        return sortOption.strategy.sorted(filtered)
    }

    var statistics: PetStatistics {
        PetStatistics(pets: allPets)
    }

    var hasNoPets: Bool { allPets.isEmpty }

    var isFilterActive: Bool {
        speciesFilter != nil || !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Видалення за індексами *відображуваного* масиву (з урахуванням фільтра й сортування).
    func deletePets(at offsets: IndexSet) {
        let current = visiblePets
        let ids = offsets.compactMap { index in
            current.indices.contains(index) ? current[index].id : nil
        }
        for id in ids {
            repository.deletePet(id: id)
        }
    }
}
