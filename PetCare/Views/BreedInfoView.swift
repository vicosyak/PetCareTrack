import SwiftUI

/// Екран 3. Довідник порід з відкритого API. Має 4 стани: завантаження, успіх, немає даних, помилка.
@MainActor
struct BreedInfoView: View {
    @StateObject private var viewModel: BreedInfoViewModel

    init(petID: Pet.ID, factory: ViewModelFactory) {
        _viewModel = StateObject(wrappedValue: factory.makeBreedInfoViewModel(petID: petID))
    }

    var body: some View {
        content
            .navigationTitle("Довідник порід")
            .inlineNavigationTitle()
            .searchable(text: $viewModel.query, prompt: "Назва породи (англ.)")
            .onSubmit(of: .search) {
                viewModel.reload()
            }
            .onChange(of: viewModel.query) { _, newValue in
                // Очищення пошуку повертає повний список.
                if newValue.isEmpty { viewModel.reload() }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    dataSourceMenu
                }
            }
            .onAppear { viewModel.loadIfNeeded() }
            .onDisappear { viewModel.cancelLoading() }
    }

    // MARK: - Стани

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            loadingView
        case .loaded(let breeds):
            breedList(breeds)
        case .empty:
            emptyView
        case .failed(let error):
            errorView(error)
        }
    }

    /// Стан 1: завантаження. Екран інтерактивний — можна повернутися назад або змінити джерело.
    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
                .controlSize(.large)
            Text("Завантаження довідника…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if viewModel.dataSource.isMock {
                Text(viewModel.dataSource.title)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// Стан 2: успіх.
    private func breedList(_ breeds: [BreedInfo]) -> some View {
        List {
            Section {
                ForEach(breeds) { breed in
                    BreedCardView(breed: breed)
                }
            } footer: {
                Text("Джерело: \(breeds.first?.sourceName ?? "—") · \(viewModel.dataSource.title)")
            }
        }
    }

    /// Стан 3: немає даних.
    private var emptyView: some View {
        ContentUnavailableView {
            Label("Немає даних", systemImage: "tray")
        } description: {
            Text(emptyMessage)
        } actions: {
            if !viewModel.query.isEmpty {
                Button("Показати всі породи") {
                    viewModel.query = ""
                }
            }
        }
    }

    private var emptyMessage: String {
        if !viewModel.species.supportsBreedLookup {
            return "Для виду «\(viewModel.species.rawValue)» відкритого довідника порід немає."
        }
        if viewModel.query.isEmpty {
            return "Сервіс повернув порожній список."
        }
        return "За запитом «\(viewModel.query)» нічого не знайдено."
    }

    /// Стан 4: помилка з кнопкою повтору.
    private func errorView(_ error: ViewError) -> some View {
        ContentUnavailableView {
            Label(error.title, systemImage: "exclamationmark.triangle")
        } description: {
            Text(error.message)
        } actions: {
            Button("Повторити") {
                viewModel.reload()
            }
            .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - Вибір джерела даних (для демонстрації станів)

    private var dataSourceMenu: some View {
        Menu {
            Picker(
                "Джерело даних",
                selection: Binding(
                    get: { viewModel.dataSource },
                    set: { viewModel.selectDataSource($0) }
                )
            ) {
                ForEach(DataSourceMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
        } label: {
            Image(systemName: "switch.2")
        }
        .accessibilityLabel("Джерело даних")
    }
}
