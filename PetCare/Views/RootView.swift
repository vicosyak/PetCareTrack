import SwiftUI

/// Кореневий екран-координатор: володіє NavigationStack та sheet-презентаціями,
/// стан яких зберігається в AppRouter. Екрани нижче не знають один про одного.
@MainActor
struct RootView: View {
    let factory: ViewModelFactory
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        NavigationStack(path: $router.path) {
            PetListView(factory: factory)
                .navigationDestination(for: AppRoute.self) { route in
                    destination(for: route)
                }
        }
        .sheet(item: $router.activeSheet) { sheet in
            sheetContent(for: sheet)
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .petDetail(let id):
            PetDetailView(petID: id, factory: factory)
        case .breedInfo(let id):
            BreedInfoView(petID: id, factory: factory)
        }
    }

    @ViewBuilder
    private func sheetContent(for sheet: AppSheet) -> some View {
        switch sheet {
        case .addPet:
            PetFormView(mode: .create, factory: factory)
        case .editPet(let id):
            PetFormView(mode: .edit(id), factory: factory)
        case .addFeeding(let id):
            FeedingFormView(petID: id, factory: factory)
        case .addVaccination(let id):
            VaccinationFormView(petID: id, factory: factory)
        }
    }
}
