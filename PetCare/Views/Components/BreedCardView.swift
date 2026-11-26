import SwiftUI

/// Картка породи з відповіді API (фото завантажується асинхронно через AsyncImage).
struct BreedCardView: View {
    let breed: BreedInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                thumbnail
                VStack(alignment: .leading, spacing: 4) {
                    Text(breed.name)
                        .font(.headline)
                    if let origin = breed.origin {
                        Text("Походження: \(origin)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let lifeSpan = breed.lifeSpan {
                        Text("Тривалість життя: \(lifeSpan)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let weight = breed.weightMetric {
                        Text("Вага: \(weight) кг")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if let summary = breed.summary, !summary.isEmpty {
                Text(summary)
                    .font(.subheadline)
            }

            if !breed.traits.isEmpty {
                Text(breed.traits.joined(separator: " • "))
                    .font(.caption)
                    .foregroundStyle(.tint)
            }

            if !breed.careNotes.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Догляд")
                        .font(.caption.bold())
                    ForEach(breed.careNotes, id: \.self) { note in
                        Text("• \(note)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var thumbnail: some View {
        Group {
            if let url = breed.imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        placeholder
                    default:
                        ProgressView()
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: 72, height: 72)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.secondary.opacity(0.12))
        )
    }

    private var placeholder: some View {
        Image(systemName: "pawprint.fill")
            .font(.title2)
            .foregroundStyle(.secondary)
    }
}
