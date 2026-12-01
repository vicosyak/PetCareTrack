import Combine
import Foundation

protocol PetRepository: AnyObject {
    var petsPublisher: AnyPublisher<[Pet], Never> { get }
    var currentPets: [Pet] { get }

    func addPet(_ pet: Pet)
    func updatePet(_ pet: Pet)
    func deletePet(id: UUID)
    func addFeeding(_ feeding: Feeding, to petID: UUID)
    func deleteFeedings(ids: Set<UUID>, from petID: UUID)
    func addVaccination(_ vaccination: Vaccination, to petID: UUID)
    func deleteVaccinations(ids: Set<UUID>, from petID: UUID)
    func resetToSampleData()
}

final class FilePetRepository: PetRepository {
    private let subject: CurrentValueSubject<[Pet], Never>
    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    
    var petsPublisher: AnyPublisher<[Pet], Never> {
        subject.eraseToAnyPublisher()
    }
    
    var currentPets: [Pet] {
        subject.value
    }
    
    init(
        fileURL: URL? = nil,
        initialPets: @autoclosure () -> [Pet] = SampleDataFactory().makeDemoPets()
    ) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let baseDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
            let folderURL = baseDir.appendingPathComponent("PetCare", isDirectory: true)
            try? FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
            self.fileURL = folderURL.appendingPathComponent("pets.json")
        }
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
        
        if let loaded = Self.loadPets(from: self.fileURL, decoder: decoder) {
            self.subject = CurrentValueSubject(loaded)
        } else {
            let seeded = initialPets()
            self.subject = CurrentValueSubject(seeded)
            Self.savePets(seeded, to: self.fileURL, encoder: encoder)
        }
    }
    
    func addPet(_ pet: Pet) {
        var updated = subject.value
        updated.append(pet)
        commit(updated)
    }
    
    func updatePet(_ pet: Pet) {
        mutatePet(id: pet.id) { current in
            current = pet
        }
    }
    
    func deletePet(id: UUID) {
        let updated = subject.value.filter { $0.id != id }
        commit(updated)
    }
    
    func addFeeding(_ feeding: Feeding, to petID: UUID) {
        mutatePet(id: petID) { pet in
            pet.feedings.append(feeding)
        }
    }
    
    func deleteFeedings(ids: Set<UUID>, from petID: UUID) {
        mutatePet(id: petID) { pet in
            pet.feedings.removeAll { ids.contains($0.id) }
        }
    }
    
    func addVaccination(_ vaccination: Vaccination, to petID: UUID) {
        mutatePet(id: petID) { pet in
            pet.vaccinations.append(vaccination)
        }
    }
    
    func deleteVaccinations(ids: Set<UUID>, from petID: UUID) {
        mutatePet(id: petID) { pet in
            pet.vaccinations.removeAll { ids.contains($0.id) }
        }
    }
    
    func resetToSampleData() {
        commit(SampleDataFactory().makeDemoPets())
    }
    
    private func mutatePet(id: UUID, transform: (inout Pet) -> Void) {
        guard let index = subject.value.firstIndex(where: { $0.id == id }) else { return }
        var updated = subject.value
        transform(&updated[index])
        commit(updated)
    }
    
    private func commit(_ pets: [Pet]) {
        subject.send(pets)
        Self.savePets(pets, to: fileURL, encoder: encoder)
    }
    
    private static func loadPets(from url: URL, decoder: JSONDecoder) -> [Pet]? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        do {
            let data = try Data(contentsOf: url)
            return try decoder.decode([Pet].self, from: data)
        } catch {
            return nil
        }
    }
    private static func savePets(_ pets: [Pet], to url: URL, encoder: JSONEncoder) {
        do {
            let folder = url.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let data = try encoder.encode(pets)
            try data.write(to: url, options: Data.WritingOptions.atomic)
        } catch {
            #if DEBUG
            print("Failed to save pets to \(url.path): \(error)")
            #endif
        }
    }
    }
