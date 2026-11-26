import SwiftUI

/// Екран 2. Деталі тварини: інформація, журнали годувань і щеплень (що розгортаються з анімацією),
/// доступ до довідника порід та редагування. Дані оновлюються автоматично після закриття sheet'ів.
@MainActor
struct PetDetailView: View {
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel: PetDetailViewModel
    @State private var showingDeleteConfirmation = false

    init(petID: Pet.ID, factory: ViewModelFactory) {
        _viewModel = StateObject(wrappedValue: factory.makePetDetailViewModel(petID: petID))
    }

    var body: some View {
        Group {
            if let pet = viewModel.pet {
                detailList(for: pet)
            } else {
                ContentUnavailableView("Тварину видалено", systemImage: "pawprint")
            }
        }
        // Якщо тварину видалили (тут чи деінде) — повертаємося назад через роутер.
        .onChange(of: viewModel.isMissing) { _, isMissing in
            if isMissing { router.pop() }
        }
    }

    // MARK: - Основний вміст

    private func detailList(for pet: Pet) -> some View {
        List {
            infoSection(for: pet)
            breedInfoSection(for: pet)
            feedingsSection(for: pet)
            vaccinationsSection(for: pet)
            deleteSection
        }
        .navigationTitle("\(pet.species.icon) \(pet.name)")
        .largeNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Редагувати") {
                    router.present(.editPet(pet.id))
                }
            }
        }
        .confirmationDialog(
            "Видалити «\(pet.name)»?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Видалити", role: .destructive) {
                viewModel.deletePet()
                router.popToRoot()
            }
            Button("Скасувати", role: .cancel) {}
        } message: {
            Text("Усі записи про годування та щеплення буде втрачено.")
        }
    }

    private func infoSection(for pet: Pet) -> some View {
        Section("Інформація") {
            InfoRow(label: "Вид", value: "\(pet.species.icon) \(pet.species.rawValue)")
            if let breed = pet.breed {
                InfoRow(label: "Порода", value: breed)
            }
            InfoRow(label: "Вік", value: pet.ageString)
            InfoRow(label: "Дата народження", value: DateFormats.date(pet.birthDate))
            if let next = pet.nextVaccinationDate {
                InfoRow(label: "Найближче щеплення", value: DateFormats.date(next))
            }
        }
    }

    private func breedInfoSection(for pet: Pet) -> some View {
        Section {
            Button {
                router.push(.breedInfo(pet.id))
            } label: {
                Label("Довідник порід і догляд", systemImage: "book")
            }
        } footer: {
            Text(pet.species.supportsBreedLookup
                 ? "Дані завантажуються з відкритого API."
                 : "Для цього виду відкритого API немає — екран покаже стан «немає даних».")
        }
    }

    // MARK: - Годування

    private func feedingsSection(for pet: Pet) -> some View {
        Section {
            if viewModel.isFeedingsExpanded {
                if pet.feedings.isEmpty {
                    emptyRecordsText
                } else {
                    ForEach(pet.sortedFeedings) { feeding in
                        FeedingRowView(feeding: feeding)
                    }
                    .onDelete { offsets in
                        viewModel.deleteFeedings(at: offsets)
                    }
                }
            }
        } header: {
            collapsibleHeader(
                title: "Годування 🍽️",
                count: pet.feedings.count,
                isExpanded: viewModel.isFeedingsExpanded,
                toggle: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                        viewModel.isFeedingsExpanded.toggle()
                    }
                },
                add: { router.present(.addFeeding(pet.id)) }
            )
        }
    }

    // MARK: - Вакцинації

    private func vaccinationsSection(for pet: Pet) -> some View {
        Section {
            if viewModel.isVaccinationsExpanded {
                if pet.vaccinations.isEmpty {
                    emptyRecordsText
                } else {
                    ForEach(pet.sortedVaccinations) { vaccination in
                        VaccinationRowView(vaccination: vaccination)
                    }
                    .onDelete { offsets in
                        viewModel.deleteVaccinations(at: offsets)
                    }
                }
            }
        } header: {
            collapsibleHeader(
                title: "Вакцинації 💉",
                count: pet.vaccinations.count,
                isExpanded: viewModel.isVaccinationsExpanded,
                toggle: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                        viewModel.isVaccinationsExpanded.toggle()
                    }
                },
                add: { router.present(.addVaccination(pet.id)) }
            )
        }
    }

    private var deleteSection: some View {
        Section {
            Button("Видалити тварину", role: .destructive) {
                showingDeleteConfirmation = true
            }
        }
    }

    // MARK: - Допоміжне

    private var emptyRecordsText: some View {
        Text("Записів немає")
            .foregroundStyle(.secondary)
            .italic()
    }

    /// Заголовок секції: кнопка розгортання (шеврон обертається анімовано) і кнопка «+ Додати».
    private func collapsibleHeader(
        title: String,
        count: Int,
        isExpanded: Bool,
        toggle: @escaping () -> Void,
        add: @escaping () -> Void
    ) -> some View {
        HStack {
            Button(action: toggle) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                    Text("\(title) (\(count))")
                        .font(.subheadline.weight(.semibold))
                }
            }
            .buttonStyle(.plain)
            .accessibilityHint(isExpanded ? "Згорнути розділ" : "Розгорнути розділ")

            Spacer()

            Button("+ Додати", action: add)
                .font(.caption)
                .buttonStyle(.borderless)
        }
        .textCase(nil)
    }
}
