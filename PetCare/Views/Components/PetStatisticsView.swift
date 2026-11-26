import SwiftUI

/// Картка зі зведеною статистикою (використовує PetStatistics).
struct PetStatisticsView: View {
    let statistics: PetStatistics

    var body: some View {
        HStack(spacing: 0) {
            statCell(value: "\(statistics.totalPets)", title: "Тварин", color: .primary)
            Divider()
            statCell(value: "\(statistics.totalFeedings)", title: "Годувань", color: .orange)
            Divider()
            statCell(
                value: "\(statistics.overdueVaccinations)",
                title: "Прострочено",
                color: statistics.overdueVaccinations > 0 ? .red : .green
            )
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func statCell(value: String, title: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
    }
}
