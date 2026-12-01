import Foundation

/// Запис про вакцинацію.
struct Vaccination: Identifiable, Equatable, Codable {
    let id: UUID
    var name: String          // назва вакцини / щеплення
    var date: Date            // дата проведення
    var veterinarian: String  // ім'я лікаря
    var nextDueDate: Date?    // дата наступного щеплення (Optional — може бути не вказана)

    init(
        id: UUID = UUID(),
        name: String,
        date: Date = Date(),
        veterinarian: String = "",
        nextDueDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.veterinarian = veterinarian
        self.nextDueDate = nextDueDate
    }

    var formattedDate: String {
        DateFormats.date(date)
    }

/// Чи настав час наступного щеплення (порівняння початків дня).
    var isDue: Bool {
        guard let next = nextDueDate else { return false }
        let calendar = Calendar.current
        return calendar.startOfDay(for: next) <= calendar.startOfDay(for: Date())
    }

    /// Скільки днів до наступного щеплення (від'ємне — прострочено); nil, якщо дату не вказано.
    var daysUntilNext: Int? {
        guard let next = nextDueDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: next).day
    }
}
