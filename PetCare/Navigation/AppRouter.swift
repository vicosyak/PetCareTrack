import Foundation

/// Маршрути push-навігації (NavigationStack). Передаємо лише ідентифікатори — не копії моделей,
/// тому екрани завжди читають актуальні дані зі сховища.
enum AppRoute: Hashable {
    case petDetail(Pet.ID)
    case breedInfo(Pet.ID)
}

/// Модальні презентації (sheet).
enum AppSheet: Identifiable, Hashable {
    case addPet
    case editPet(Pet.ID)
    case addFeeding(Pet.ID)
    case addVaccination(Pet.ID)

    var id: String {
        switch self {
        case .addPet:                    return "addPet"
        case .editPet(let id):           return "editPet-\(id.uuidString)"
        case .addFeeding(let id):        return "addFeeding-\(id.uuidString)"
        case .addVaccination(let id):    return "addVaccination-\(id.uuidString)"
        }
    }
}

/// Router / Coordinator: єдине місце, що володіє станом навігації.
/// Екрани не створюють NavigationLink/sheet самостійно — вони просять роутер.
@MainActor
final class AppRouter: ObservableObject {
    @Published var path: [AppRoute] = []
    @Published var activeSheet: AppSheet?

    // MARK: Push

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }

    // MARK: Modal

    func present(_ sheet: AppSheet) {
        activeSheet = sheet
    }

    func dismissSheet() {
        activeSheet = nil
    }
}
