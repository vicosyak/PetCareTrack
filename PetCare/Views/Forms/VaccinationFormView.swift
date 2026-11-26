import SwiftUI

/// Модальна форма додавання запису про вакцинацію.
@MainActor
struct VaccinationFormView: View {
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel: VaccinationFormViewModel
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case name, veterinarian
    }

    init(petID: Pet.ID, factory: ViewModelFactory) {
        _viewModel = StateObject(wrappedValue: factory.makeVaccinationFormViewModel(petID: petID))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Щеплення") {
                    TextField("Назва вакцини", text: $viewModel.name)
                        .focused($focusedField, equals: .name)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .veterinarian }

                    DatePicker(
                        "Дата",
                        selection: $viewModel.date,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                }

                Section("Лікар") {
                    TextField("ПІБ лікаря (необов'язково)", text: $viewModel.veterinarian)
                        .focused($focusedField, equals: .veterinarian)
                        .submitLabel(.done)
                        .onSubmit { focusedField = nil }
                }

                Section("Нагадування") {
                    Toggle("Вказати наступну дату", isOn: $viewModel.hasNextDate.animation())

                    if viewModel.hasNextDate {
                        DatePicker(
                            "Наступне щеплення",
                            selection: $viewModel.nextDueDate,
                            in: Date()...,
                            displayedComponents: .date
                        )
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Нова вакцинація")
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
