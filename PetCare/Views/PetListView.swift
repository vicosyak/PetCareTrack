import SwiftUI

/// Екран 1. Список тварин: статистика, пошук, фільтр за видом, сортування (Strategy).
@MainActor
struct PetListView: View {
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel: PetListViewModel

    init(factory: ViewModelFactory) {
        _viewModel = StateObject(wrappedValue: factory.makePetListViewModel())
    }

    var body: some View {
        content
            .navigationTitle("Мої улюбленці 🐾")
            .searchable(text: $viewModel.searchText, prompt: "Ім'я або порода")
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    sortAndFilterMenu
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        router.present(.addPet)
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Додати тварину")
                }
            }
    }

    // MARK: - Вміст

    @ViewBuilder
    private var content: some View {
        if viewModel.hasNoPets {
            ContentUnavailableView {
                Label("Немає тварин", systemImage: "pawprint.circle")
            } description: {
                Text("Додайте першого улюбленця, щоб вести облік годувань і щеплень.")
            } actions: {
                Button("Додати улюбленця") {
                    router.present(.addPet)
                }
                .buttonStyle(.borderedProminent)
            }
        } else {
            petList
        }
    }

    private var petList: some View {
        let pets = viewModel.visiblePets
        return List {
            Section {
                PetStatisticsView(statistics: viewModel.statistics)
            } footer: {
                Text(viewModel.statistics.speciesSummary)
            }

            Section {
                if pets.isEmpty {
                    ContentUnavailableView.search(text: viewModel.searchText)
                } else {
                    ForEach(pets) { pet in
                        Button {
                            router.push(.petDetail(pet.id))
                        } label: {
                            HStack {
                                PetRowView(pet: pet)
                                Image(systemName: "chevron.right")
                                    .font(.footnote.bold())
                                    .foregroundStyle(.tertiary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete { offsets in
                        viewModel.deletePets(at: offsets)
                    }
                }
            } header: {
                Text("Сортування: \(viewModel.sortOption.rawValue)")
            }
        }
        // Анімація перестановки рядків при зміні сортування/фільтра.
        .animation(.default, value: pets)
    }

    private var sortAndFilterMenu: some View {
        Menu {
            Picker("Сортування", selection: $viewModel.sortOption) {
                ForEach(PetSortOption.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }

            Picker("Вид", selection: $viewModel.speciesFilter) {
                Text("Усі види").tag(PetSpecies?.none)
                ForEach(PetSpecies.allCases) { species in
                    Text("\(species.icon) \(species.rawValue)").tag(PetSpecies?.some(species))
                }
            }
        } label: {
            Image(systemName: viewModel.isFilterActive
                  ? "line.3.horizontal.decrease.circle.fill"
                  : "line.3.horizontal.decrease.circle")
        }
        .accessibilityLabel("Сортування і фільтр")
    }
}

#Preview {
    let previewURL = FileManager.default.temporaryDirectory
        .appendingPathComponent("petcare-preview.json")
    let container = AppContainer(
        petRepository: FilePetRepository(initialPets: SampleDataFactory().makeDemoPets()),
        breedServiceFactory: DefaultBreedServiceFactory(liveService: MockBreedService(scenario: .success(BreedInfo.samples), delayNanoseconds: 0))
    )
    return NavigationStack {
        PetListView(factory: container)
    }
    .environmentObject(AppRouter())
}
