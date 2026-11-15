import Foundation

@MainActor
protocol BreedServiceMaking {
    func makeService(for mode: DataSourceMode) -> BreedServicing
}

@MainActor
final class DefaultBreedServiceFactory: BreedServiceMaking {

    private let liveService: BreedServicing
    private let mockDelay: UInt64

    	
    init(liveService: BreedServicing, mockDelay: UInt64 = 1_200_000_000) {
        self.liveService = liveService
        self.mockDelay = mockDelay
    }

    func makeService(for mode: DataSourceMode) -> BreedServicing {
        switch mode {
        case .live:
            return liveService
        case .mockSuccess:
            return MockBreedService(scenario: .success(BreedInfo.samples), delayNanoseconds: mockDelay)
        case .mockEmpty:
            return MockBreedService(scenario: .empty, delayNanoseconds: mockDelay)
        case .mockTransportError:
            return MockBreedService(scenario: .failure(.transport(.notConnectedToInternet)), delayNanoseconds: mockDelay)
        case .mockHTTPError:
            return MockBreedService(scenario: .failure(.httpStatus(500)), delayNanoseconds: mockDelay)
        case .mockDecodingError:
            return MockBreedService(scenario: .failure(.decoding("mock")), delayNanoseconds: mockDelay)
        }
    }
}
