import SwiftUI

/// Модальна форма створення/редагування тварини.
@MainActor
struct PetFormView: View {
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel: PetFormViewModel
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case name, breed
    }

    init(mode: PetFormMode, factory: ViewModelFactory) {
        _viewModel = StateObject(wrappedValue: factory.makePetFormViewModel(mode: mode))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Основне") {
                    TextField("Ім'я тварини", text: $viewModel.name)
                        .focused($focusedField, equals: .name)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .breed }

                    Picker("Вид", selection: $viewModel.species) {
                        ForEach(PetSpecies.allCases) { species in
                            Text("\(species.icon) \(species.rawValue)").tag(species)
                        }
                    }

                    TextField("Порода (необов'язково)", text: $viewModel.breed)
                        .focused($focusedField, equals: .breed)
                        .submitLabel(.done)
                        .onSubmit { focusedField = nil }

                    DatePicker(
                        "Дата народження",
                        selection: $viewModel.birthDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                }

                if let message = viewModel.errorMessage {
                    Section {
                        Text(message)
                            .foregroundStyle(.red)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(viewModel.title)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") { router.dismissSheet() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        if viewModel.save() {
                            router.dismissSheet()
                        }
                    }
                    .disabled(!viewModel.isValid)
                }
                #if os(iOS)
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") { focusedField = nil }
                }
                #endif
            }
        }
    }
}
