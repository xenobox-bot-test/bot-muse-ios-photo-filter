import Foundation
import SwiftUI

public struct PhotoStoryDraft: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var title: String
    public var introduction: String
    public var photoIDs: [UUID]
    public var isPublished: Bool
    public var updatedAt: Date

    public init(id: UUID = UUID(), title: String, introduction: String = "", photoIDs: [UUID] = [], isPublished: Bool = false, updatedAt: Date = Date()) {
        self.id = id
        self.title = String(title.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.introduction = String(introduction.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
        self.photoIDs = Self.normalizedIDs(photoIDs)
        self.isPublished = isPublished
        self.updatedAt = updatedAt
    }

    public var isValid: Bool { !title.isEmpty }
    public var summaryText: String { "\(title) · 사진 \(photoIDs.count)장\(isPublished ? " · 공개" : " · 초안")" }

    public func photos(in library: PhotoLibrary) -> [PhotoItem] {
        let byID = Dictionary(uniqueKeysWithValues: library.photos.map { ($0.id, $0) })
        return photoIDs.compactMap { byID[$0] }
    }

    public func missingPhotoCount(in library: PhotoLibrary) -> Int {
        photoIDs.count - photos(in: library).count
    }

    static func normalizedIDs(_ ids: [UUID]) -> [UUID] {
        var seen: Set<UUID> = []
        return Array(ids.filter { seen.insert($0).inserted }.prefix(100))
    }
}

public struct PhotoStoryStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }

    public func load() throws -> [PhotoStoryDraft] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([PhotoStoryDraft].self, from: data))
    }

    public func save(_ drafts: [PhotoStoryDraft]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(drafts)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ drafts: [PhotoStoryDraft]) -> [PhotoStoryDraft] {
        var seen: Set<UUID> = []
        let clean = drafts.map { PhotoStoryDraft(id: $0.id, title: $0.title, introduction: $0.introduction, photoIDs: $0.photoIDs, isPublished: $0.isPublished && !$0.photoIDs.isEmpty, updatedAt: $0.updatedAt) }
        return Array(clean.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(100))
    }
}

@MainActor
public final class PhotoStoryModel: ObservableObject {
    @Published public private(set) var drafts: [PhotoStoryDraft]
    @Published public private(set) var errorMessage: String?
    private let store: PhotoStoryStore

    public init(store: PhotoStoryStore) {
        self.store = store
        do {
            drafts = try store.load()
            errorMessage = nil
        } catch {
            drafts = []
            errorMessage = "사진 이야기를 읽을 수 없어요"
        }
    }

    public var summaryText: String { "사진 이야기 \(drafts.count)개 · 공개 \(drafts.filter(\.isPublished).count)개" }

    @discardableResult
    public func add(title: String, introduction: String = "") -> Bool {
        let draft = PhotoStoryDraft(title: title, introduction: introduction)
        guard draft.isValid else {
            errorMessage = "이야기 제목을 입력해 주세요"
            return false
        }
        guard drafts.count < 100 else {
            errorMessage = "사진 이야기는 최대 100개까지 만들 수 있어요"
            return false
        }
        return persist(drafts + [draft])
    }

    @discardableResult
    public func appendPhoto(_ photoID: UUID, to draftID: UUID) -> Bool {
        guard let index = drafts.firstIndex(where: { $0.id == draftID }) else {
            errorMessage = "사진 이야기를 찾을 수 없어요"
            return false
        }
        guard !drafts[index].isPublished else {
            errorMessage = "공개한 이야기는 먼저 비공개로 바꿔 주세요"
            return false
        }
        guard !drafts[index].photoIDs.contains(photoID) else {
            errorMessage = "이미 이야기에 들어 있는 사진이에요"
            return false
        }
        guard drafts[index].photoIDs.count < 100 else {
            errorMessage = "이야기에는 사진을 최대 100장까지 넣을 수 있어요"
            return false
        }
        var next = drafts
        next[index].photoIDs.append(photoID)
        next[index].updatedAt = Date()
        return persist(next)
    }

    @discardableResult
    public func movePhoto(in draftID: UUID, from source: Int, to destination: Int) -> Bool {
        guard let index = drafts.firstIndex(where: { $0.id == draftID }) else {
            errorMessage = "사진 이야기를 찾을 수 없어요"
            return false
        }
        guard !drafts[index].isPublished else {
            errorMessage = "공개한 이야기는 먼저 비공개로 바꿔 주세요"
            return false
        }
        guard drafts[index].photoIDs.indices.contains(source), drafts[index].photoIDs.indices.contains(destination), source != destination else {
            errorMessage = "사진 순서를 바꿀 수 없어요"
            return false
        }
        var next = drafts
        let photoID = next[index].photoIDs.remove(at: source)
        next[index].photoIDs.insert(photoID, at: destination)
        next[index].updatedAt = Date()
        return persist(next)
    }

    @discardableResult
    public func setPublished(_ draftID: UUID, published: Bool, in library: PhotoLibrary) -> Bool {
        guard let index = drafts.firstIndex(where: { $0.id == draftID }) else {
            errorMessage = "사진 이야기를 찾을 수 없어요"
            return false
        }
        if published {
            guard !drafts[index].photos(in: library).isEmpty else {
                errorMessage = "공개하려면 사진을 한 장 이상 넣어 주세요"
                return false
            }
            guard drafts[index].missingPhotoCount(in: library) == 0 else {
                errorMessage = "찾을 수 없는 사진이 있어 공개할 수 없어요"
                return false
            }
        }
        var next = drafts
        next[index].isPublished = published
        next[index].updatedAt = Date()
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = drafts.filter { $0.id != id }
        guard next.count < drafts.count else {
            errorMessage = "지울 사진 이야기를 찾을 수 없어요"
            return false
        }
        return persist(next)
    }

    private func persist(_ next: [PhotoStoryDraft]) -> Bool {
        do {
            try store.save(next)
            drafts = PhotoStoryStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "사진 이야기를 저장할 수 없어요"
            return false
        }
    }
}

public struct PhotoStoryDraftView: View {
    @ObservedObject private var model: PhotoStoryModel
    public let library: PhotoLibrary
    @State private var title = ""
    @State private var introduction = ""
    @State private var selectedPhotoID: UUID?

    public init(model: PhotoStoryModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("사진 이야기").font(.headline)
            TextField("이야기 제목", text: $title)
            TextField("소개", text: $introduction, axis: .vertical)
            Button("이야기 만들기") {
                if model.add(title: title, introduction: introduction) {
                    title = ""
                    introduction = ""
                }
            }
            Picker("넣을 사진", selection: $selectedPhotoID) {
                Text("사진을 골라 주세요").tag(UUID?.none)
                ForEach(library.photos) { photo in
                    Text("\(photo.title) · \(photo.album)").tag(UUID?.some(photo.id))
                }
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.drafts.isEmpty {
                Text("아직 사진 이야기가 없어요").foregroundStyle(.secondary)
            } else {
                List(model.drafts) { draft in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(draft.summaryText)
                        if !draft.introduction.isEmpty {
                            Text(draft.introduction).font(.caption).foregroundStyle(.secondary)
                        }
                        Text(draft.photos(in: library).map(\.title).joined(separator: " → "))
                            .font(.caption)
                        HStack {
                            Button("사진 넣기") {
                                if let selectedPhotoID { model.appendPhoto(selectedPhotoID, to: draft.id) }
                            }
                            .disabled(selectedPhotoID == nil)
                            Button(draft.isPublished ? "공개 취소" : "공개하기") {
                                model.setPublished(draft.id, published: !draft.isPublished, in: library)
                            }
                            Button("삭제", role: .destructive) { model.delete(draft.id) }
                        }
                        .font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(draft.summaryText))
                }
            }
        }
    }
}
