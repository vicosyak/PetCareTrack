import Foundation

/// Запис про годування (значущий тип — struct).
struct Feeding: Identifiable, Equatable, Codable {
    let id: UUID
    var date: Date       // дата і час годування
    var grams: Int       // порція в грамах
    var note: String     // необов'язкова нотатка

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        grams: Int,
        note: String = ""
    ) {
        self.id = id
        self.date = date
        self.grams = grams
        self.note = note
    }

    /// Форматований рядок дати
    var formattedDate: String {
        DateFormats.dateTime(date)
    }
}
