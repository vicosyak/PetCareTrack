import Foundation

// DTO — «сирі» моделі відповіді API. Ключі snake_case перетворюються автоматично
// (keyDecodingStrategy = .convertFromSnakeCase), майже всі поля Optional — API не гарантує їх наявність.

struct MeasureDTO: Decodable {
    let imperial: String?
    let metric: String?
}

struct BreedImageDTO: Decodable {
    let url: String?
}

/// Відповідь The Dog API: GET /v1/breeds
struct DogBreedDTO: Decodable {
    let id: Int
    let name: String
    let bredFor: String?
    let breedGroup: String?
    let lifeSpan: String?
    let temperament: String?
    let origin: String?
    let weight: MeasureDTO?
    let referenceImageId: String?
    let image: BreedImageDTO?
}

/// Відповідь The Cat API: GET /v1/breeds
struct CatBreedDTO: Decodable {
    let id: String
    let name: String
    let description: String?
    let temperament: String?
    let origin: String?
    let lifeSpan: String?
    let weight: MeasureDTO?
    let referenceImageId: String?
    let image: BreedImageDTO?
    let energyLevel: Int?
    let grooming: Int?
    let healthIssues: Int?
    let sheddingLevel: Int?
}
