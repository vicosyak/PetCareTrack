import Foundation

/// Вузька абстракція «як створити ViewModel». Views отримують саме її,
/// а не весь контейнер залежностей — це запобігає антипатерну Service Locator.
@MainActor
protocol ViewModelFactory {
    func makePetListViewModel() -> PetListViewModel
    func makePetDetailViewModel(petID: Pet.ID) -> PetDetailViewModel
    func makePetFormViewModel(mode: PetFormMode) -> PetFormViewModel
    func makeFeedingFormViewModel(petID: Pet.ID) -> FeedingFormViewModel
    func makeVaccinationFormViewModel(petID: Pet.ID) -> VaccinationFormViewModel
    func makeBreedInfoViewModel(petID: Pet.ID) -> BreedInfoViewModel
}
