import Foundation

@MainActor
final class AppContainer: ViewModelFactory {
    func makeBreedInfoViewModel(petID: Pet.ID) -> BreedInfoViewModel {
        let pet = petRepository.currentPets.first(where: { $0.id == petID})
        return BreedInfoViewModel(species: pet?.species ?? .other, petName: pet?.name ?? "", initialQuery: pet?.breed, dataSource: .live, serviceFactory: breedServiceFactory)
    }
    
    private let petRepository: any PetRepository
    private let breedServiceFactory: any BreedServiceMaking

    init(
        petRepository: any PetRepository = FilePetRepository(),
        breedServiceFactory: (any BreedServiceMaking)? = nil
    ) {
        self.petRepository = petRepository
        if let breedServiceFactory {
            self.breedServiceFactory = breedServiceFactory
        } else {
            let networkClient = URLSessionNetworkClient()
            let remoteService = RemoteBreedService(client: networkClient)
            let cachedService = CachingBreedService(wrapping: remoteService)
            self.breedServiceFactory = DefaultBreedServiceFactory(liveService: cachedService)
        }
    }	
	
    static func live() -> AppContainer {
        let configuration = APIConfiguration.fromEnvironment()
        let networkClient = URLSessionNetworkClient()
        let remoteService = RemoteBreedService(client: networkClient, configuration: configuration)
        let cachedService = CachingBreedService(wrapping: remoteService)
        return AppContainer(
            petRepository: FilePetRepository(),
            breedServiceFactory: DefaultBreedServiceFactory(liveService: cachedService)
        )
    }

    func makePetListViewModel() -> PetListViewModel {
        PetListViewModel(repository: petRepository)
    }

    func makePetDetailViewModel(petID: UUID) -> PetDetailViewModel {
        PetDetailViewModel(petID: petID, repository: petRepository)
    }

    func makePetFormViewModel(mode: PetFormMode) -> PetFormViewModel {
        PetFormViewModel(mode: mode, repository: petRepository)
    }

    func makeFeedingFormViewModel(petID: UUID) -> FeedingFormViewModel {
        FeedingFormViewModel(petID: petID, repository: petRepository)
    }

    func makeVaccinationFormViewModel(petID: UUID) -> VaccinationFormViewModel {
        VaccinationFormViewModel(petID: petID, repository: petRepository)
    }

}
