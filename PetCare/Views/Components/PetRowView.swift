import SwiftUI

/// Рядок однієї тварини у списку.
struct PetRowView: View {
    let pet: Pet

    var body: some View {
        HStack(spacing: 12) {
            Text(pet.species.icon)
                .font(.system(size: 36))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(pet.name)
                        .font(.headline)
                    if pet.hasOverdueVaccination {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                            .accessibilityLabel("Є прострочене щеплення")
                    }
                }
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("Вік: \(pet.ageString)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Label("\(pet.feedings.count)", systemImage: "fork.knife")
                    .font(.caption)
                    .foregroundStyle(.orange)
                Label("\(pet.vaccinations.count)", systemImage: "syringe")
                    .font(.caption)
                    .foregroundStyle(.blue)
            }
        }
        .padding(.vertical, 4)
    }

    /// «Кіт · British Shorthair» або просто «Кіт», якщо породу не вказано.
    private var subtitle: String {
        if let breed = pet.breed {
            return "\(pet.species.rawValue) · \(breed)"
        }
        return pet.species.rawValue
    }
}
