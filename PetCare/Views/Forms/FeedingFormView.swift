import SwiftUI

/// Модальна форма додавання запису про годування.
@MainActor
struct FeedingFormView: View {
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel: FeedingFormViewModel
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case grams, note
    }

    init(petID: Pet.ID, factory: ViewModelFactory) {
        _viewModel = StateObject(wrappedValue: factory.makeFeedingFormViewModel(petID: petID))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Час годування") {
                    DatePicker(
                        "Дата і час",
                        selection: $viewModel.date,
                        in: ...Date(),
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }

                Section {
                    HStack {
                        TextField("Кількість", text: $viewModel.gramsText)
                            .numericKeyboard()
                            .focused($focusedField, equals: .grams)
                        Text("г")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Порція")
                } footer: {
                    if !viewModel.gramsText.isEmpty && !viewModel.isValid {
                        Text("Введіть ціле число від 1 до 5000.")
                            .foregroundStyle(.red)
                    }
                }

                Section("Нотатка (необов'язково)") {
                    TextField("Наприклад: сухий корм", text: $viewModel.note)
                        .focused($focusedField, equals: .note)
                        .submitLabel(.done)
                        .onSubmit { focusedField = nil }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Нове годування")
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
