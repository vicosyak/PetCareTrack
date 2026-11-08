import Foundation

/// ПОРОДЖУВАЛЬНИЙ ПАТЕРН: Factory.
/// Створює демонстраційні сутності, ховаючи деталі їх конструювання (через PetBuilder).
/// Час і календар передаються ззовні, тому фабрика детермінована у тестах.
struct SampleDataFactory {
    let now: Date
    let calendar: Calendar

    init(now: Date = Date(), calendar: Calendar = .current) {
        self.now = now
        self.calendar = calendar
    }

    func makeDemoPets() -> [Pet] {
        let barsik = try? PetBuilder()
            .withName("Барсик")
            .withSpecies(.cat)
            .withBreed("British Shorthair")
            .withBirthDate(date(.year, -3))
            .withFeedings([
                Feeding(date: date(.hour, -2), grams: 120, note: "Сухий корм"),
                Feeding(date: date(.hour, -8), grams: 100, note: "Вологий корм")
            ])
            .withVaccinations([
                Vaccination(
                    name: "Сказ",
                    date: date(.month, -6),
                    veterinarian: "Іванченко О.М.",
                    nextDueDate: date(.month, 6)
                ),
                Vaccination(
                    name: "Комплексна (FVRCP)",
                    date: date(.month, -13),
                    veterinarian: "Іванченко О.М.",
                    nextDueDate: date(.day, -10) 
                )
            ])
            .build()

        let rex = try? PetBuilder()
            .withName("Рекс")
            .withSpecies(.dog)
            .withBreed("German Shepherd Dog")
            .withBirthDate(date(.year, -5))
            .withFeedings([
                Feeding(date: date(.hour, -1), grams: 300, note: "Гречка з м'ясом")
            ])
            .build()

        // Кролик: для цього виду API порід даних не має — зручно перевіряти стан «немає даних».
        let fluffy = try? PetBuilder()
            .withName("Пухнастик")
            .withSpecies(.rabbit)
            .withBirthDate(date(.month, -10))
            .build()

        return [barsik, rex, fluffy].compactMap { $0 }
    }

    private func date(_ component: Calendar.Component, _ value: Int) -> Date {
        calendar.date(byAdding: component, value: value, to: now) ?? now
    }
}
