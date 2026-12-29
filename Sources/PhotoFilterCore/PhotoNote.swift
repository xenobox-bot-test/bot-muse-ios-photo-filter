import Foundation
import SwiftUI

public struct PhotoNote: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var photoID: UUID
    public var text: String
    public var isPinned: Bool
    public var createdAt: Date
    public var updatedAt: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case photoID
        case text
        case isPinned
        case createdAt
        case updatedAt
    }

    public init(id: UUID = UUID(), photoID: UUID, text: String, isPinned: Bool = false, createdAt: Date = Date(), updatedAt: Date? = nil) {
        self.id = id
        self.photoID = photoID
        self.text = Self.normalizedText(text)
        self.isPinned = isPinned
        self.createdAt = createdAt
        self.updatedAt = max(createdAt, updatedAt ?? createdAt)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date(timeIntervalSince1970: 0)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            photoID: try container.decode(UUID.self, forKey: .photoID),
            text: try container.decode(String.self, forKey: .text),
            isPinned: try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false,
            createdAt: createdAt,
            updatedAt: try container.decodeIfPresent(Date.self, forKey: .updatedAt)
        )
    }

    public var isValid: Bool { !text.isEmpty }

    public var summaryText: String {
        isPinned ? "고정 메모 · \(text)" : text
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(summaryText)
    }

    static func normalizedText(_ text: String) -> String {
        String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
    }
}

public struct PhotoNoteSearchResult: Equatable, Identifiable, Sendable {
    public let photo: PhotoItem
    public let note: PhotoNote
    public var id: UUID { note.id }

    public init(photo: PhotoItem, note: PhotoNote) {
        self.photo = photo
        self.note = note
    }
}

public struct PhotoNoteStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [PhotoNote] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([PhotoNote].self, from: data))
    }

    public func save(_ notes: [PhotoNote]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(notes)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ notes: [PhotoNote]) -> [PhotoNote] {
        var seen: Set<UUID> = []
        return Array(notes.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(1000))
    }
}

@MainActor
public final class PhotoNoteModel: ObservableObject {
    @Published public private(set) var notes: [PhotoNote]
    @Published public private(set) var errorMessage: String?
    private let store: PhotoNoteStore
    public let maxNoteCount: Int

    public init(store: PhotoNoteStore, maxNoteCount: Int = 1000) {
        self.store = store
        self.maxNoteCount = min(1000, max(1, maxNoteCount))
        do {
            notes = Array(try store.load().prefix(self.maxNoteCount))
            errorMessage = nil
        } catch {
            notes = []
            errorMessage = "사진 메모를 읽을 수 없어요"
        }
    }

    public var summaryText: String {
        "사진 메모 \(notes.count)개 · 고정 \(notes.filter(\.isPinned).count)개"
    }

    public func notes(for photoID: UUID) -> [PhotoNote] {
        sorted(notes.filter { $0.photoID == photoID })
    }

    public func search(_ query: String, in library: PhotoLibrary) -> [PhotoNoteSearchResult] {
        let clean = String(query.trimmingCharacters(in: .whitespacesAndNewlines).prefix(120))
        let photosByID = Dictionary(uniqueKeysWithValues: library.photos.map { ($0.id, $0) })
        return sorted(notes).compactMap { note in
            guard let photo = photosByID[note.photoID] else { return nil }
            guard clean.isEmpty
                || note.text.localizedCaseInsensitiveContains(clean)
                || photo.title.localizedCaseInsensitiveContains(clean)
                || photo.album.localizedCaseInsensitiveContains(clean) else { return nil }
            return PhotoNoteSearchResult(photo: photo, note: note)
        }
    }

    public func orphanedNoteCount(in library: PhotoLibrary) -> Int {
        let photoIDs = Set(library.photos.map(\.id))
        return notes.filter { !photoIDs.contains($0.photoID) }.count
    }

    @discardableResult
    public func add(photoID: UUID, text: String, isPinned: Bool = false, at date: Date = Date()) -> Bool {
        let note = PhotoNote(photoID: photoID, text: text, isPinned: isPinned, createdAt: date)
        guard note.isValid else {
            errorMessage = "메모 내용을 입력해 주세요"
            return false
        }
        guard notes.count < maxNoteCount else {
            errorMessage = "사진 메모는 최대 \(maxNoteCount)개까지 만들 수 있어요"
            return false
        }
        return persist(notes + [note])
    }

    @discardableResult
    public func update(_ id: UUID, text: String, at date: Date = Date()) -> Bool {
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            errorMessage = "메모를 찾을 수 없어요"
            return false
        }
        let clean = PhotoNote.normalizedText(text)
        guard !clean.isEmpty else {
            errorMessage = "메모 내용을 입력해 주세요"
            return false
        }
        var next = notes
        next[index].text = clean
        next[index].updatedAt = max(next[index].createdAt, date)
        return persist(next)
    }

    @discardableResult
    public func togglePinned(_ id: UUID) -> Bool {
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            errorMessage = "메모를 찾을 수 없어요"
            return false
        }
        var next = notes
        next[index].isPinned.toggle()
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = notes.filter { $0.id != id }
        guard next.count < notes.count else {
            errorMessage = "지울 메모를 찾을 수 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func deleteNotes(for photoID: UUID) -> Bool {
        let next = notes.filter { $0.photoID != photoID }
        guard next.count < notes.count else {
            errorMessage = "이 사진에 지울 메모가 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func pruneOrphanedNotes(in library: PhotoLibrary) -> Bool {
        let photoIDs = Set(library.photos.map(\.id))
        let next = notes.filter { photoIDs.contains($0.photoID) }
        guard next.count < notes.count else {
            errorMessage = "정리할 오래된 메모가 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            notes = Array(try store.load().prefix(maxNoteCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "사진 메모를 읽을 수 없어요"
            return false
        }
    }

    private func sorted(_ values: [PhotoNote]) -> [PhotoNote] {
        values.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
            if $0.updatedAt != $1.updatedAt { return $0.updatedAt > $1.updatedAt }
            return $0.id.uuidString < $1.id.uuidString
        }
    }

    private func persist(_ next: [PhotoNote]) -> Bool {
        do {
            try store.save(next)
            notes = PhotoNoteStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "사진 메모를 저장할 수 없어요"
            return false
        }
    }
}

public struct PhotoNoteView: View {
    @ObservedObject private var model: PhotoNoteModel
    public let library: PhotoLibrary
    @State private var selectedPhotoID: UUID?
    @State private var draft = ""
    @State private var searchText = ""

    public init(model: PhotoNoteModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("사진 메모").font(.headline)
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            Picker("사진", selection: $selectedPhotoID) {
                Text("사진을 골라 주세요").tag(UUID?.none)
                ForEach(library.photos) { photo in
                    Text("\(photo.title) · \(photo.album)").tag(UUID?.some(photo.id))
                }
            }
            TextField("메모", text: $draft, axis: .vertical)
            Button("메모 추가하기") {
                guard let selectedPhotoID else { return }
                if model.add(photoID: selectedPhotoID, text: draft) {
                    draft = ""
                }
            }
            .disabled(selectedPhotoID == nil)
            TextField("메모 검색", text: $searchText)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            let results = model.search(searchText, in: library)
            if results.isEmpty {
                Text("보여 줄 메모가 없어요").foregroundStyle(.secondary)
            } else {
                List(results) { result in
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(result.photo.title) · \(result.photo.album)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(result.note.summaryText)
                        HStack {
                            Button(result.note.isPinned ? "고정 해제" : "고정") { model.togglePinned(result.note.id) }
                            Button("삭제", role: .destructive) { model.delete(result.note.id) }
                        }
                        .font(.caption)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(result.note.accessibilitySummaryText)
                }
            }
            if model.orphanedNoteCount(in: library) > 0 {
                Button("사진이 없는 메모 \(model.orphanedNoteCount(in: library))개 정리하기") {
                    model.pruneOrphanedNotes(in: library)
                }
                .font(.caption)
            }
        }
    }
}
