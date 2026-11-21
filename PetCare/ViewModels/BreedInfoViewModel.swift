import Foundation

/// ViewModel екрана «Довідник порід». Керує 4 станами екрана та вибором джерела даних.
/// Усе виконується на головному акторі; мережева робота — в async-сервісі, тож UI не блокується.
@MainActor
final class BreedInfoViewModel: ObservableObject {

    @Published private(set) var state: LoadState<[BreedInfo]> = .idle
    @Published var query: String
    @Published private(set) var dataSource: DataSourceMode

    let species: PetSpecies
    let petName: String

    private var service: BreedServicing
    private let serviceFactory: BreedServiceMaking
    private var loadTask: Task<Void, Never>?

    init(
        species: PetSpecies,
        petName: String,
        initialQuery: String?,
        dataSource: DataSourceMode,
        serviceFactory: BreedServiceMaking
    ) {
        self.species = species
        self.petName = petName
        self.query = initialQuery ?? ""
        self.dataSource = dataSource
        self.serviceFactory = serviceFactory
        self.service = serviceFactory.makeService(for: dataSource)
    }

    // MARK: - Публічне API для View

    /// Перше завантаження при появі екрана.
    func loadIfNeeded() {
        if case .idle = state {
            reload()
        }
    }

    /// Перезапуск завантаження (кнопка «Повторити», пошук, зміна джерела).
    /// Попередній запит скасовується, щоб застаріла відповідь не перезаписала новий стан.
    func reload() {
        loadTask?.cancel()
        loadTask = Task { [weak self] in
            await self?.load()
        }
    }

    /// Скасувати запит при виході з екрана.
    func cancelLoading() {
        loadTask?.cancel()
        loadTask = nil
        if case .loading = state {
            state = .idle
        }
    }

    func selectDataSource(_ mode: DataSourceMode) {
        guard mode != dataSource else { return }
        dataSource = mode
        service = serviceFactory.makeService(for: mode)
        reload()
    }

    // MARK: - Завантаження

    /// Асинхронне завантаження. Доступне напряму, щоб його можна було `await`-ити у тестах.
    func load() async {
        state = .loading
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            let breeds = try await service.fetchBreeds(
                for: species,
                matching: trimmedQuery.isEmpty ? nil : trimmedQuery
            )
            guard !Task.isCancelled else { return }
            state = breeds.isEmpty ? .empty : .loaded(breeds)
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(Self.viewError(from: error))
        }
    }

    /// Перетворює помилку на читабельний вигляд, розрізняючи категорії мережевих помилок.
    private static func viewError(from error: Error) -> ViewError {
        if let networkError = error as? NetworkError {
            return ViewError(
                title: networkError.title,
                message: networkError.errorDescription ?? "Невідома помилка."
            )
        }
        return ViewError(title: "Щось пішло не так", message: error.localizedDescription)
    }
}
