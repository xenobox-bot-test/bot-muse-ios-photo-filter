import Foundation
import SwiftUI

public enum AlbumShareCheck: String, Codable, CaseIterable, Sendable {
    case captions
    case tags
    case privacy

    public var title: String {
        switch self {
        case .captions: return "설명 확인"
        case .tags: return "태그 확인"
        case .privacy: return "공개 범위 확인"
        }
    }
}

public struct AlbumShareChecklist: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var album: String
    public var minimumRating: Int
    public var completedChecks: [AlbumShareCheck]
    public var updatedAt: Date

    public init(id: UUID = UUID(), album: String, minimumRating: Int = 0, completedChecks: [AlbumShareCheck] = [], updatedAt: Date = Date()) {
        self.id = id
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.minimumRating = min(5, max(0, minimumRating))
        self.completedChecks = AlbumShareCheck.allCases.filter { completedChecks.contains($0) }
        self.updatedAt = updatedAt
    }

    public var isValid: Bool { !album.isEmpty }

    public func readiness(in library: PhotoLibrary) -> (photoCount: Int, belowRatingCount: Int, untaggedCount: Int, isReady: Bool) {
        let photos = library.photos(album: album, tag: nil, includeArchived: false)
        let below = photos.filter { $0.rating < minimumRating }.count
        let untagged = photos.filter { $0.tags.isEmpty }.count
        let ready = !photos.isEmpty && below == 0 && untagged == 0 && completedChecks.count == AlbumShareCheck.allCases.count
        return (photos.count, below, untagged, ready)
    }

    public func summaryText(in library: PhotoLibrary) -> String {
        let value = readiness(in: library)
        return "\(album) · \(value.photoCount)장 · 확인 \(completedChecks.count)/\(AlbumShareCheck.allCases.count)\(value.isReady ? " · 공유 준비 완료" : "")"
    }
}

public struct AlbumShareChecklistStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [AlbumShareChecklist] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumShareChecklist].self, from: data))
    }
    public func save(_ checklists: [AlbumShareChecklist]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(checklists)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ checklists: [AlbumShareChecklist]) -> [AlbumShareChecklist] {
        var seenIDs: Set<UUID> = []
        var seenAlbums: Set<String> = []
        let clean = checklists.map { AlbumShareChecklist(id: $0.id, album: $0.album, minimumRating: $0.minimumRating, completedChecks: $0.completedChecks, updatedAt: $0.updatedAt) }
        return Array(clean.filter { $0.isValid && seenIDs.insert($0.id).inserted && seenAlbums.insert($0.album.lowercased()).inserted }.prefix(100))
    }
}

@MainActor
public final class AlbumShareChecklistModel: ObservableObject {
    @Published public private(set) var checklists: [AlbumShareChecklist]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumShareChecklistStore
    public init(store: AlbumShareChecklistStore) {
        self.store = store
        do { checklists = try store.load(); errorMessage = nil }
        catch { checklists = []; errorMessage = "공유 체크리스트를 읽을 수 없어요" }
    }
    public var summaryText: String { "공유 체크리스트 \(checklists.count)개" }

    @discardableResult
    public func add(album: String, minimumRating: Int) -> Bool {
        let checklist = AlbumShareChecklist(album: album, minimumRating: minimumRating)
        guard checklist.isValid else { errorMessage = "앨범을 입력해 주세요"; return false }
        guard checklists.count < 100 else { errorMessage = "공유 체크리스트는 최대 100개까지 만들 수 있어요"; return false }
        guard !checklists.contains(where: { $0.album.localizedCaseInsensitiveCompare(checklist.album) == .orderedSame }) else {
            errorMessage = "이 앨범의 체크리스트가 이미 있어요"; return false
        }
        return persist(checklists + [checklist])
    }

    @discardableResult
    public func toggle(_ id: UUID, check: AlbumShareCheck, at date: Date = Date()) -> Bool {
        guard let index = checklists.firstIndex(where: { $0.id == id }) else { errorMessage = "체크리스트를 찾을 수 없어요"; return false }
        var next = checklists
        if next[index].completedChecks.contains(check) {
            next[index].completedChecks.removeAll { $0 == check }
        } else {
            next[index].completedChecks = AlbumShareCheck.allCases.filter { next[index].completedChecks.contains($0) || $0 == check }
        }
        next[index].updatedAt = date
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = checklists.filter { $0.id != id }
        guard next.count < checklists.count else { errorMessage = "지울 체크리스트를 찾을 수 없어요"; return false }
        return persist(next)
    }

    private func persist(_ next: [AlbumShareChecklist]) -> Bool {
        do { try store.save(next); checklists = AlbumShareChecklistStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "공유 체크리스트를 저장할 수 없어요"; return false }
    }
}

public struct AlbumShareChecklistView: View {
    @ObservedObject private var model: AlbumShareChecklistModel
    public let library: PhotoLibrary
    @State private var album = ""
    @State private var minimumRating = 0
    public init(model: AlbumShareChecklistModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("앨범 공유 체크리스트").font(.headline)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            Stepper("별점 \(minimumRating) 이상만 공유", value: $minimumRating, in: 0...5)
            Button("체크리스트 만들기") { model.add(album: album, minimumRating: minimumRating) }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.checklists.isEmpty {
                Text("아직 공유 체크리스트가 없어요").foregroundStyle(.secondary)
            } else {
                List(model.checklists) { checklist in
                    let readiness = checklist.readiness(in: library)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(checklist.summaryText(in: library))
                        Text("기준 미달 \(readiness.belowRatingCount)장 · 태그 없음 \(readiness.untaggedCount)장")
                            .font(.caption).foregroundStyle(.secondary)
                        ForEach(AlbumShareCheck.allCases, id: \.self) { check in
                            Toggle(check.title, isOn: Binding(
                                get: { checklist.completedChecks.contains(check) },
                                set: { _ in model.toggle(checklist.id, check: check) }
                            ))
                            .font(.caption)
                        }
                        Button("삭제", role: .destructive) { model.delete(checklist.id) }.font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(checklist.summaryText(in: library)))
                }
            }
        }
    }
}
