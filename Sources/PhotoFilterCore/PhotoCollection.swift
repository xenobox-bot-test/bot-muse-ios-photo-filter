import Foundation
import SwiftUI

public struct PhotoCollection: Codable, Equatable, Identifiable, Sendable {
    public static let maxPhotoCount = 500
    public let id: UUID
    public var name: String
    public var note: String
    public var photoIDs: [UUID]
    public var isPinned: Bool
    public var createdAt: Date
    public var updatedAt: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case note
        case photoIDs
        case isPinned
        case createdAt
        case updatedAt
    }

    public init(
        id: UUID = UUID(),
        name: String,
        note: String = "",
        photoIDs: [UUID] = [],
        isPinned: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.name = Self.normalized(name, limit: 80)
        self.note = Self.normalized(note, limit: 200)
        self.photoIDs = Self.normalizedPhotoIDs(photoIDs)
        self.isPinned = isPinned
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date(timeIntervalSince1970: 0)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            name: try container.decode(String.self, forKey: .name),
            note: try container.decodeIfPresent(String.self, forKey: .note) ?? "",
            photoIDs: try container.decodeIfPresent([UUID].self, forKey: .photoIDs) ?? [],
            isPinned: try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false,
            createdAt: createdAt,
            updatedAt: try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? createdAt
        )
    }

    public var isValid: Bool { !name.isEmpty }
    public var photoCount: Int { photoIDs.count }
    public var remainingPhotoCount: Int { max(0, Self.maxPhotoCount - photoIDs.count) }
    public var isFull: Bool { photoIDs.count >= Self.maxPhotoCount }
    public var summaryText: String {
        note.isEmpty ? "\(name) · 사진 \(photoCount)개" : "\(name) · 사진 \(photoCount)개 · \(note)"
    }
    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(isPinned ? "고정된 컬렉션, \(summaryText)" : "컬렉션, \(summaryText)")
    }

    public func contains(_ photoID: UUID) -> Bool {
        photoIDs.contains(photoID)
    }

    public func photos(in library: PhotoLibrary) -> [PhotoItem] {
        let byID = Dictionary(uniqueKeysWithValues: library.photos.map { ($0.id, $0) })
        return photoIDs.compactMap { byID[$0] }
    }

    public func missingPhotoCount(in library: PhotoLibrary) -> Int {
        max(0, photoCount - photos(in: library).count)
    }

    static func normalized(_ value: String, limit: Int) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
    }

    static func normalizedPhotoIDs(_ photoIDs: [UUID]) -> [UUID] {
        var seen: Set<UUID> = []
        return Array(photoIDs.filter { seen.insert($0).inserted }.prefix(maxPhotoCount))
    }
}

public struct PhotoCollectionStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [PhotoCollection] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([PhotoCollection].self, from: data))
    }

    public func save(_ collections: [PhotoCollection]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(collections)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ collections: [PhotoCollection]) -> [PhotoCollection] {
        var seenIDs: Set<UUID> = []
        var seenNames: Set<String> = []
        return Array(
            collections.filter {
                $0.isValid
                    && seenIDs.insert($0.id).inserted
                    && seenNames.insert($0.name.lowercased()).inserted
            }.prefix(50)
        )
    }
}

@MainActor
public final class PhotoCollectionModel: ObservableObject {
    @Published public private(set) var collections: [PhotoCollection]
    @Published public private(set) var errorMessage: String?
    private let store: PhotoCollectionStore
    public let maxCollectionCount: Int

    public init(store: PhotoCollectionStore, maxCollectionCount: Int = 50) {
        self.store = store
        self.maxCollectionCount = min(50, max(1, maxCollectionCount))
        do {
            collections = Array(try store.load().prefix(self.maxCollectionCount))
            errorMessage = nil
        } catch {
            collections = []
            errorMessage = "컬렉션을 읽을 수 없어요"
        }
    }

    public var sortedCollections: [PhotoCollection] {
        collections.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
            let order = $0.name.localizedCaseInsensitiveCompare($1.name)
            if order != .orderedSame { return order == .orderedAscending }
            return $0.id.uuidString < $1.id.uuidString
        }
    }

    public var pinnedCount: Int { collections.filter(\.isPinned).count }
    public var totalPhotoCount: Int { collections.reduce(0) { $0 + $1.photoCount } }
    public var summaryText: String {
        "컬렉션 \(collections.count)개 · 고정 \(pinnedCount)개 · 담은 사진 \(totalPhotoCount)개"
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            collections = Array(try store.load().prefix(maxCollectionCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "컬렉션을 읽을 수 없어요"
            return false
        }
    }

    @discardableResult
    public func add(name: String, note: String = "", photoIDs: [UUID] = [], isPinned: Bool = false) -> Bool {
        let collection = PhotoCollection(name: name, note: note, photoIDs: photoIDs, isPinned: isPinned)
        guard collection.isValid else {
            errorMessage = "컬렉션 이름을 입력해 주세요"
            return false
        }
        guard collections.count < maxCollectionCount else {
            errorMessage = "컬렉션은 최대 \(maxCollectionCount)개까지 만들 수 있어요"
            return false
        }
        guard !collections.contains(where: { $0.name.localizedCaseInsensitiveCompare(collection.name) == .orderedSame }) else {
            errorMessage = "같은 이름의 컬렉션이 이미 있어요"
            return false
        }
        return persist(collections + [collection])
    }

    @discardableResult
    public func update(_ id: UUID, name: String, note: String) -> Bool {
        guard let index = collections.firstIndex(where: { $0.id == id }) else {
            errorMessage = "컬렉션을 찾을 수 없어요"
            return false
        }
        var next = collections
        next[index] = PhotoCollection(
            id: id,
            name: name,
            note: note,
            photoIDs: collections[index].photoIDs,
            isPinned: collections[index].isPinned,
            createdAt: collections[index].createdAt,
            updatedAt: Date()
        )
        guard next[index].isValid else {
            errorMessage = "컬렉션 이름을 입력해 주세요"
            return false
        }
        guard !next.contains(where: { $0.id != id && $0.name.localizedCaseInsensitiveCompare(next[index].name) == .orderedSame }) else {
            errorMessage = "같은 이름의 컬렉션이 이미 있어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func addPhoto(_ photoID: UUID, to collectionID: UUID) -> Bool {
        guard let index = collections.firstIndex(where: { $0.id == collectionID }) else {
            errorMessage = "컬렉션을 찾을 수 없어요"
            return false
        }
        guard !collections[index].contains(photoID) else {
            errorMessage = "이미 이 컬렉션에 담긴 사진이에요"
            return false
        }
        guard !collections[index].isFull else {
            errorMessage = "컬렉션에는 사진을 최대 \(PhotoCollection.maxPhotoCount)개까지 담을 수 있어요"
            return false
        }
        var next = collections
        next[index].photoIDs.append(photoID)
        next[index].updatedAt = Date()
        return persist(next)
    }

    @discardableResult
    public func removePhoto(_ photoID: UUID, from collectionID: UUID) -> Bool {
        guard let index = collections.firstIndex(where: { $0.id == collectionID }) else {
            errorMessage = "컬렉션을 찾을 수 없어요"
            return false
        }
        guard collections[index].contains(photoID) else {
            errorMessage = "이 컬렉션에 없는 사진이에요"
            return false
        }
        var next = collections
        next[index].photoIDs.removeAll { $0 == photoID }
        next[index].updatedAt = Date()
        return persist(next)
    }

    @discardableResult
    public func movePhoto(_ photoID: UUID, in collectionID: UUID, toOffset offset: Int) -> Bool {
        guard let index = collections.firstIndex(where: { $0.id == collectionID }) else {
            errorMessage = "컬렉션을 찾을 수 없어요"
            return false
        }
        guard let current = collections[index].photoIDs.firstIndex(of: photoID) else {
            errorMessage = "이 컬렉션에 없는 사진이에요"
            return false
        }
        let destination = min(max(0, offset), collections[index].photoIDs.count - 1)
        guard destination != current else { return false }
        var next = collections
        let moved = next[index].photoIDs.remove(at: current)
        next[index].photoIDs.insert(moved, at: destination)
        next[index].updatedAt = Date()
        return persist(next)
    }

    @discardableResult
    public func pruneMissingPhotos(from library: PhotoLibrary) -> Int {
        let known = Set(library.photos.map(\.id))
        let removed = collections.reduce(0) { $0 + $1.photoIDs.filter { !known.contains($0) }.count }
        guard removed > 0 else { return 0 }
        var next = collections
        for index in next.indices {
            next[index].photoIDs = next[index].photoIDs.filter { known.contains($0) }
            next[index].updatedAt = Date()
        }
        return persist(next) ? removed : 0
    }

    @discardableResult
    public func togglePinned(_ id: UUID) -> Bool {
        guard let index = collections.firstIndex(where: { $0.id == id }) else {
            errorMessage = "컬렉션을 찾을 수 없어요"
            return false
        }
        var next = collections
        next[index].isPinned.toggle()
        next[index].updatedAt = Date()
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = collections.filter { $0.id != id }
        guard next.count < collections.count else {
            errorMessage = "지울 컬렉션을 찾을 수 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func clearError() -> Bool {
        guard errorMessage != nil else { return false }
        errorMessage = nil
        return true
    }

    private func persist(_ next: [PhotoCollection]) -> Bool {
        do {
            try store.save(next)
            collections = PhotoCollectionStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "컬렉션을 저장할 수 없어요"
            return false
        }
    }
}

public struct PhotoCollectionView: View {
    @ObservedObject private var model: PhotoCollectionModel
    public let library: PhotoLibrary
    @State private var name = ""
    @State private var note = ""
    @State private var isPinned = false
    @State private var selectedPhotoID: UUID?

    public init(model: PhotoCollectionModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("컬렉션").font(.headline)
            TextField("컬렉션 이름", text: $name)
            TextField("메모", text: $note)
            Toggle("맨 위에 고정", isOn: $isPinned)
            Button("컬렉션 만들기") {
                if model.add(name: name, note: note, isPinned: isPinned) {
                    name = ""
                    note = ""
                    isPinned = false
                }
            }
            Picker("담을 사진", selection: $selectedPhotoID) {
                Text("사진 선택").tag(UUID?.none)
                ForEach(library.photos) { photo in
                    Text(photo.title).tag(UUID?.some(photo.id))
                }
            }
            Text(model.summaryText)
                .font(.caption)
                .foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            if model.sortedCollections.isEmpty {
                Text("아직 컬렉션이 없어요")
                    .foregroundStyle(.secondary)
            } else {
                List(model.sortedCollections) { collection in
                    let photos = collection.photos(in: library)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(collection.isPinned ? "고정 · \(collection.name)" : collection.name)
                        Text("사진 \(photos.count)개\(collection.note.isEmpty ? "" : " · \(collection.note)")")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if photos.isEmpty {
                            Text("담긴 사진이 없어요")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            Text(photos.prefix(5).map(\.title).joined(separator: ", "))
                                .font(.caption)
                        }
                        HStack {
                            Button("선택 사진 담기") {
                                if let selectedPhotoID {
                                    model.addPhoto(selectedPhotoID, to: collection.id)
                                }
                            }
                            .disabled(selectedPhotoID == nil)
                            Button("선택 사진 빼기") {
                                if let selectedPhotoID {
                                    model.removePhoto(selectedPhotoID, from: collection.id)
                                }
                            }
                            .disabled(selectedPhotoID == nil)
                            Button(collection.isPinned ? "고정 해제" : "고정") {
                                model.togglePinned(collection.id)
                            }
                            Button("삭제", role: .destructive) {
                                model.delete(collection.id)
                            }
                        }
                        .font(.caption)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(collection.accessibilitySummaryText)
                }
            }
        }
    }
}
