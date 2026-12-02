import XCTest
@testable import PetCare


@MainActor
private final class StubBreedServiceFactory: BreedServiceMaking {
    let service: BreedServicing
    init(service: BreedServicing) { self.service = service }
    func makeService(for mode: DataSourceMode) -> BreedServicing { service }
}

/// Стаб URLProtocol: підміняє відповіді сервера без реальної мережі.
final class StubURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = StubURLProtocol.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

@MainActor
final class PatternTests: XCTestCase {

    func testBuilderTrimsNameAndNormalizesBreed() throws {
        let pet = try PetBuilder()
            .withName("  Мурка  ")
            .withSpecies(.cat)
            .withBreed("   ")
            .build()
        XCTAssertEqual(pet.name, "Мурка")
        XCTAssertNil(pet.breed)
    }

    func testBuilderRejectsEmptyNameAndFutureDate() {
        XCTAssertThrowsError(try PetBuilder().withName("  ").build()) { error in
            XCTAssertEqual(error as? PetBuilderError, .emptyName)
        }
        let future = Date().addingTimeInterval(86_400)
        XCTAssertThrowsError(try PetBuilder().withName("Рекс").withBirthDate(future).build()) { error in
            XCTAssertEqual(error as? PetBuilderError, .futureBirthDate)
        }
    }

    func testBuilderFromExistingKeepsIdAndRecords() throws {
        let original = Pet(name: "Барсик", species: .cat, feedings: [Feeding(grams: 50)])
        let edited = try PetBuilder(from: original).withName("Барсик II").build()
        XCTAssertEqual(edited.id, original.id)
        XCTAssertEqual(edited.feedings.count, 1)
    }

    func testSampleDataFactoryProducesThreePets() {
        let pets = SampleDataFactory().makeDemoPets()
        XCTAssertEqual(pets.count, 3)
        XCTAssertTrue(pets.contains { $0.hasOverdueVaccination })
    }

    func testSortStrategies() {
        let now = Date()
        let old = Pet(name: "Бета", species: .dog, birthDate: now.addingTimeInterval(-1_000_000))
        let young = Pet(name: "Альфа", species: .cat, birthDate: now.addingTimeInterval(-1_000))
        let pets = [old, young]

        XCTAssertEqual(NameSortStrategy().sorted(pets).map(\.name), ["Альфа", "Бета"])
        XCTAssertEqual(AgeSortStrategy().sorted(pets).map(\.name), ["Бета", "Альфа"])
    }

    func testVaccinationUrgencyPutsNearestDueFirstAndNilLast() {
        let soon = Pet(name: "Soon", species: .cat, vaccinations: [
            Vaccination(name: "A", nextDueDate: Date().addingTimeInterval(1_000))
        ])
        let later = Pet(name: "Later", species: .cat, vaccinations: [
            Vaccination(name: "B", nextDueDate: Date().addingTimeInterval(100_000))
        ])
        let none = Pet(name: "None", species: .cat)

        let sorted = VaccinationUrgencySortStrategy().sorted([none, later, soon])
        XCTAssertEqual(sorted.map(\.name), ["Soon", "Later", "None"])
    }

    func testAdaptersMapDifferentDTOsToBreedInfo() {
        let dog = DogBreedDTO(
            id: 7, name: "Beagle", bredFor: "Hare hunting", breedGroup: "Hound",
            lifeSpan: "12 - 15 years", temperament: "Curious, Merry", origin: "England",
            weight: MeasureDTO(imperial: "20 - 30", metric: "9 - 14"),
            referenceImageId: "abc", image: nil
        )
        let dogInfo = DogBreedAdapter().makeBreedInfo(from: dog)
        XCTAssertEqual(dogInfo.id, "dog-7")
        XCTAssertEqual(dogInfo.traits, ["Curious", "Merry"])
        XCTAssertEqual(dogInfo.imageURL?.absoluteString, "https://cdn2.thedogapi.com/images/abc.jpg")

        let cat = CatBreedDTO(
            id: "abys", name: "Abyssinian", description: "Active cat", temperament: nil,
            origin: "Egypt", lifeSpan: "14 - 15", weight: nil, referenceImageId: nil, image: nil,
            energyLevel: 5, grooming: 1, healthIssues: nil, sheddingLevel: nil
        )
        let catInfo = CatBreedAdapter().makeBreedInfo(from: cat)
        XCTAssertEqual(catInfo.id, "cat-abys")
        XCTAssertEqual(catInfo.careNotes.count, 2)
        XCTAssertNil(catInfo.imageURL)
    }

    func testCachingDecoratorCallsWrappedServiceOnce() async throws {
        let counter = CallCounter()
        let cached = CachingBreedService(wrapping: CountingService(counter: counter))
        _ = try await cached.fetchBreeds(for: .dog, matching: "Husky")
        _ = try await cached.fetchBreeds(for: .dog, matching: " husky ")
        let calls = await counter.value
        XCTAssertEqual(calls, 1)
    }
}

private actor CallCounter {
    private(set) var value = 0
    func increment() { value += 1 }
}

private struct CountingService: BreedServicing {
    let counter: CallCounter
    func fetchBreeds(for species: PetSpecies, matching query: String?) async throws -> [BreedInfo] {
        await counter.increment()
        return BreedInfo.samples
    }
}

@MainActor
final class RepositoryAndViewModelTests: XCTestCase {

    private var tempFileURLs: [URL] = []

    override func tearDown() {
        for url in tempFileURLs {
            try? FileManager.default.removeItem(at: url)
        }
        tempFileURLs.removeAll()
        super.tearDown()
    }

    private func makeTempRepository(initialPets: [Pet] = []) -> FilePetRepository {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("petcare-test-\(UUID().uuidString).json")
        tempFileURLs.append(url)
        return FilePetRepository(fileURL: url, initialPets: initialPets)
    }

    func testRepositoryAddsAndDeletesRecordsAndNotifiesObservers() {
        let repository = makeTempRepository()
        var received: [[Pet]] = []
        let cancellable = repository.petsPublisher.sink { received.append($0) }

        let pet = Pet(name: "Рекс", species: .dog)
        repository.addPet(pet)
        let feeding = Feeding(grams: 200)
        repository.addFeeding(feeding, to: pet.id)
        XCTAssertEqual(repository.currentPets.first(where: { $0.id == pet.id })?.feedings.count, 1)

        repository.deleteFeedings(ids: [feeding.id], from: pet.id)
        XCTAssertEqual(repository.currentPets.first(where: { $0.id == pet.id })?.feedings.count, 0)

        repository.deletePet(id: pet.id)
        XCTAssertTrue(repository.currentPets.isEmpty)
        XCTAssertGreaterThanOrEqual(received.count, 4)
        cancellable.cancel()
    }

    func testFileRepositoryPersistsDataAcrossReloads() {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("petcare-persist-\(UUID().uuidString).json")
        tempFileURLs.append(url)

        let pet = Pet(
            name: "Мурка",
            species: .cat,
            breed: "Sphynx",
            feedings: [Feeding(grams: 90, note: "Ранок")],
            vaccinations: [Vaccination(name: "Сказ", veterinarian: "Коваленко")]
        )

        let firstRepo = FilePetRepository(fileURL: url, initialPets: [])
        firstRepo.addPet(pet)

        // Імітуємо перезапуск застосунку: створюємо новий репозиторій за тим самим шляхом
        let reloadedRepo = FilePetRepository(fileURL: url, initialPets: [])
        XCTAssertEqual(reloadedRepo.currentPets.count, 1)
        XCTAssertEqual(reloadedRepo.currentPets.first?.name, "Мурка")
        XCTAssertEqual(reloadedRepo.currentPets.first?.feedings.first?.grams, 90)
        XCTAssertEqual(reloadedRepo.currentPets.first?.vaccinations.first?.name, "Сказ")
    }

    func testDetailViewModelDeletesCorrectFeedingFromSortedList() {
        let old = Feeding(date: Date().addingTimeInterval(-10_000), grams: 10, note: "old")
        let new = Feeding(date: Date(), grams: 20, note: "new")
        let pet = Pet(name: "Барсик", species: .cat, feedings: [old, new])
        let repository = makeTempRepository(initialPets: [pet])
        let viewModel = PetDetailViewModel(petID: pet.id, repository: repository)

        // У відсортованому масиві (новіші першими) індекс 0 — це «new».
        viewModel.deleteFeedings(at: IndexSet(integer: 0))
        XCTAssertEqual(repository.currentPets.first(where: { $0.id == pet.id })?.feedings.map(\.note), ["old"])
    }

    func testListViewModelFiltersAndSorts() {
        let repository = makeTempRepository(initialPets: SampleDataFactory().makeDemoPets())
        let viewModel = PetListViewModel(repository: repository)

        viewModel.speciesFilter = .dog
        XCTAssertEqual(viewModel.visiblePets.map(\.name), ["Рекс"])

        viewModel.speciesFilter = nil
        viewModel.searchText = "british"            // пошук за породою
        XCTAssertEqual(viewModel.visiblePets.map(\.name), ["Барсик"])
    }
    
    func testStatistics() {
            let pets = SampleDataFactory().makeDemoPets()
            let stats = PetStatistics(pets: pets)
            XCTAssertEqual(stats.totalPets, 3)
            XCTAssertEqual(stats.totalFeedings, 3)
            XCTAssertEqual(stats.overdueVaccinations, 1)
            XCTAssertEqual(stats.uniqueSpecies, [.cat, .dog, .rabbit])
        }

        func testFeedingFormValidation() {
            let viewModel = FeedingFormViewModel(petID: UUID(), repository: makeTempRepository())
            viewModel.gramsText = "abc"
            XCTAssertFalse(viewModel.isValid)
            viewModel.gramsText = "0"
            XCTAssertFalse(viewModel.isValid)
            viewModel.gramsText = "150"
            XCTAssertEqual(viewModel.gramsValue, 150)
        }

        func testPetFormEditKeepsRecords() {
            let pet = Pet(name: "Барсик", species: .cat, feedings: [Feeding(grams: 50)])
            let repository = makeTempRepository(initialPets: [pet])
            let viewModel = PetFormViewModel(mode: .edit(pet.id), repository: repository)
            XCTAssertEqual(viewModel.name, "Барсик")

            viewModel.name = "Мурзик"
            XCTAssertTrue(viewModel.save())
            XCTAssertEqual(repository.currentPets.first(where: { $0.id == pet.id })?.name, "Мурзик")
            XCTAssertEqual(repository.currentPets.first(where: { $0.id == pet.id })?.feedings.count, 1)
        }
    }

@MainActor
final class NetworkingAndStateTests: XCTestCase {

    private func makeClient(
        status: Int = 200,
        body: String = "[]",
        error: Error? = nil
    ) -> URLSessionNetworkClient {
        StubURLProtocol.handler = { request in
            if let error { throw error }
            let response = HTTPURLResponse(
                url: request.url ?? URL(fileURLWithPath: "/"),
                statusCode: status, httpVersion: nil, headerFields: nil
            )!
            return (response, Data(body.utf8))
        }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return URLSessionNetworkClient(session: URLSession(configuration: configuration))
    }

    private let endpoint = Endpoint(baseURL: "https://example.com", path: "/v1/breeds")

    func testEndpointBuildsURLWithQuery() throws {
        let configuration = APIConfiguration()
        let list = try Endpoint.dogBreeds(query: nil, configuration: configuration).makeRequest()
        XCTAssertEqual(list.url?.absoluteString, "https://api.thedogapi.com/v1/breeds?limit=20&page=0")

        let search = try Endpoint.catBreeds(query: "abys", configuration: configuration).makeRequest()
        XCTAssertEqual(search.url?.absoluteString, "https://api.thecatapi.com/v1/breeds/search?q=abys")
    }

    func testSuccessfulDecoding() async throws {
        let json = #"[{"id":1,"name":"Affenpinscher","life_span":"10 - 12 years","bred_for":"Rodent hunting"}]"#
        let client = makeClient(body: json)
        let dtos = try await client.send(endpoint, as: [DogBreedDTO].self)
        XCTAssertEqual(dtos.first?.name, "Affenpinscher")
        XCTAssertEqual(dtos.first?.lifeSpan, "10 - 12 years")
        XCTAssertEqual(dtos.first?.bredFor, "Rodent hunting")
    }

    func testHTTPStatusError() async {
        let client = makeClient(status: 500)
        do {
            _ = try await client.send(endpoint, as: [DogBreedDTO].self)
            XCTFail("Очікувалась помилка")
        } catch {
            XCTAssertEqual(error as? NetworkError, .httpStatus(500))
        }
    }

    func testDecodingError() async {
        let client = makeClient(body: #"{"unexpected":true}"#)
        do {
            _ = try await client.send(endpoint, as: [DogBreedDTO].self)
            XCTFail("Очікувалась помилка")
        } catch {
            guard let networkError = error as? NetworkError, case .decoding = networkError else {
                return XCTFail("Очікувалась помилка декодування, отримано \(error)")
            }
        }
    }

    func testTransportError() async {
        let client = makeClient(error: URLError(.notConnectedToInternet))
        do {
            _ = try await client.send(endpoint, as: [DogBreedDTO].self)
            XCTFail("Очікувалась помилка")
        } catch {
            XCTAssertEqual(error as? NetworkError, .transport(.notConnectedToInternet))
        }
    }

    func testRemoteServiceReturnsEmptyForUnsupportedSpecies() async throws {
        let service = RemoteBreedService(client: makeClient())
        let breeds = try await service.fetchBreeds(for: .rabbit, matching: nil)
        XCTAssertTrue(breeds.isEmpty)
    }

    // MARK: Стани ViewModel

    private func makeViewModel(scenario: MockBreedService.Scenario) -> BreedInfoViewModel {
        let service = MockBreedService(scenario: scenario, delayNanoseconds: 0)
        return BreedInfoViewModel(
            species: .dog, petName: "Рекс", initialQuery: nil, dataSource: .mockSuccess,
            serviceFactory: StubBreedServiceFactory(service: service)
        )
    }

    func testViewModelLoadedState() async {
        let viewModel = makeViewModel(scenario: .success(BreedInfo.samples))
        XCTAssertEqual(viewModel.state, .idle)
        await viewModel.load()
        XCTAssertEqual(viewModel.state, .loaded(BreedInfo.samples))
    }

    func testViewModelEmptyState() async {
        let viewModel = makeViewModel(scenario: .empty)
        await viewModel.load()
        XCTAssertEqual(viewModel.state, .empty)
    }

    func testViewModelFailedStateForEachErrorCategory() async {
        let cases: [NetworkError] = [
            .transport(.timedOut), .httpStatus(503), .decoding("x")
        ]
        for error in cases {
            let viewModel = makeViewModel(scenario: .failure(error))
            await viewModel.load()
            guard case .failed(let viewError) = viewModel.state else {
                return XCTFail("Очікувався стан failed для \(error)")
            }
            XCTAssertFalse(viewError.message.isEmpty)
            XCTAssertEqual(viewError.title, error.title)
        }
    }
}
