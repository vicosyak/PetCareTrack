import SwiftUI

struct FeedingRowView: View {
    let feeding: Feeding

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("\(feeding.grams) г")
                    .font(.headline)
                    .foregroundStyle(.orange)
                Spacer()
                Text(feeding.formattedDate)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !feeding.note.isEmpty {
                Text(feeding.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

struct VaccinationRowView: View {
    let vaccination: Vaccination

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(vaccination.name)
                    .font(.headline)
                Spacer()
                if vaccination.isDue {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                        .accessibilityLabel("Час наступного щеплення настав")
                }
            }
            Text(vaccination.formattedDate)
                .font(.caption)
                .foregroundStyle(.secondary)
            if !vaccination.veterinarian.isEmpty {
                Text("Лікар: \(vaccination.veterinarian)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if let next = vaccination.nextDueDate {
                Text("Наступне: \(DateFormats.date(next))")
                    .font(.caption)
                    .foregroundStyle(vaccination.isDue ? .red : .blue)
            }
        }
        .padding(.vertical, 2)
    }
}
