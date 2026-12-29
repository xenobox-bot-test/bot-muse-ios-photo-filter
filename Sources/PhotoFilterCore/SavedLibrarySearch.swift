import Foundation
import SwiftUI

public struct SavedLibrarySearch: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var name: String
    public var query: String
    public var album: String?
    public var minimumRating: Int
    public var includesArchived: Bool
    public var isPinned: Bool
    public var lastUsedAt: Date?

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case query
        case album
        case minimumRating
        case includesArchived
        case isPinned
        case lastUsedAt
    }

    public init(id: UUID = UUID(), name: String, query: String, album: String? = nil, minimumRating: Int = 0, includesArchived: Bool = false, isPinned: Bool = false, lastUsedAt: Date? = nil) {
        self.id = id
        self.name = Self.normalized(name, limit: 60)
        self.query = Self.normalized(query, limit: 120)
        self.album = Self.optionalNormalized(album, limit: 80)
        self.minimumRating = PhotoItem.normalizedRating(minimumRating)
        self.includesArchived = includesArchived
        self.isPinned = isPinned
        self.lastUsedAt = lastUsedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            name: try container.decode(String.self, forKey: .name),
            query: try container.decodeIfPresent(String.self, forKey: .query) ?? "",
            album: try container.decodeIfPresent(String.self, forKey: .album),
            minimumRating: try container.decodeIfPresent(Int.self, forKey: .minimumRating) ?? 0,
            includesArchived: try container.decodeIfPresent(Bool.self, forKey: .includesArchived) ?? false,
            isPinned: try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false,
            lastUsedAt: try container.decodeIfPresent(Date.self, forKey: .lastUsedAt)
        )
    }

    public var isValid: Bool {
        !name.isEmpty && (!query.isEmpty || album != nil || minimumRating > 0)
    }

    public var criteriaSummaryText: String {
        var parts: [String] = []
        if !query.isEmpty { parts.append("검색어 \(query)") }
        if let album { parts.append("앨범 \(album)") }
        if minimumRating > 0 { parts.append("별점 \(minimumRating)점 이상") }
        if includesArchived { parts.append("보관 사진 포함") }
        return parts.isEmpty ? "조건 없음" : parts.joined(separator: " · ")
    }

    public var summaryText: String {
        "\(name) · \(criteriaSummaryText)"
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(isPinned ? "고정된 저장 검색, \(summaryText)" : "저장 검색, \(summaryText)")
    }

    public func photos(in library: PhotoLibrary) -> [PhotoItem] {
        library.search(query, includeArchived: includesArchived).filter { photo in
            (album == nil || photo.album.localizedCaseInsensitiveCompare(album!) == .orderedSame)
                && photo.rating >= minimumRating
        }
    }

    static func normalized(_ value: String, limit: Int) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
    }

    static func optionalNormalized(_ value: String?, limit: Int) -> String? {
        guard let value else { return nil }
        let clean = normalized(value, limit: limit)
        return clean.isEmpty ? nil : clean
    }
}

public struct SavedLibrarySearchStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [SavedLibrarySearch] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([SavedLibrarySearch].self, from: data))
    }

    public func save(_ searches: [SavedLibrarySearch]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(searches)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ searches: [SavedLibrarySearch]) -> [SavedLibrarySearch] {
        var seenIDs: Set<UUID> = []
        var seenNames: Set<String> = []
        return Array(searches.filter { $0.isValid && seenIDs.insert($0.id).inserted && seenNames.insert($0.name.lowercased()).inserted }.prefix(30))
    }
}

@MainActor
public final class SavedLibrarySearchModel: ObservableObject {
    @Published public private(set) var searches: [SavedLibrarySearch]
    @Published public private(set) var errorMessage: String?
    private let store: SavedLibrarySearchStore
    public let maxSearchCount: Int

    public init(store: SavedLibrarySearchStore, maxSearchCount: Int = 30) {
        self.store = store
        self.maxSearchCount = min(30, max(1, maxSearchCount))
        do {
            searches = Array(try store.load().prefix(self.maxSearchCount))
            errorMessage = nil
        } catch {
            searches = []
            errorMessage = "저장한 검색을 읽을 수 없어요"
        }
    }

    public var sortedSearches: [SavedLibrarySearch] {
        searches.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
            let lhsDate = $0.lastUsedAt ?? .distantPast
            let rhsDate = $1.lastUsedAt ?? .distantPast
            if lhsDate != rhsDate { return lhsDate > rhsDate }
            return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    public var summaryText: String {
        "저장한 검색 \(searches.count)개 · 고정 \(searches.filter(\.isPinned).count)개"
    }

    @discardableResult
    public func add(name: String, query: String, album: String? = nil, minimumRating: Int = 0, includesArchived: Bool = false, isPinned: Bool = false) -> Bool {
        let search = SavedLibrarySearch(name: name, query: query, album: album, minimumRating: minimumRating, includesArchived: includesArchived, isPinned: isPinned)
        guard !search.name.isEmpty else {
            errorMessage = "저장할 검색 이름을 입력해 주세요"
            return false
        }
        guard search.isValid else {
            errorMessage = "검색어, 앨범, 별점 중 하나는 입력해 주세요"
            return false
        }
        guard searches.count < maxSearchCount else {
            errorMessage = "저장한 검색은 최대 \(maxSearchCount)개까지 만들 수 있어요"
            return false
        }
        guard !searches.contains(where: { $0.name.localizedCaseInsensitiveCompare(search.name) == .orderedSame }) else {
            errorMessage = "같은 이름의 저장한 검색이 이미 있어요"
            return false
        }
        return persist(searches + [search])
    }

    @discardableResult
    public func markUsed(_ id: UUID, at date: Date = Date()) -> Bool {
        guard let index = searches.firstIndex(where: { $0.id == id }) else {
            errorMessage = "저장한 검색을 찾을 수 없어요"
            return false
        }
        var next = searches
        next[index].lastUsedAt = date
        return persist(next)
    }

    @discardableResult
    public func togglePinned(_ id: UUID) -> Bool {
        guard let index = searches.firstIndex(where: { $0.id == id }) else {
            errorMessage = "저장한 검색을 찾을 수 없어요"
            return false
        }
        var next = searches
        next[index].isPinned.toggle()
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = searches.filter { $0.id != id }
        guard next.count < searches.count else {
            errorMessage = "지울 저장한 검색을 찾을 수 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            searches = Array(try store.load().prefix(maxSearchCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "저장한 검색을 읽을 수 없어요"
            return false
        }
    }

    private func persist(_ next: [SavedLibrarySearch]) -> Bool {
        do {
            try store.save(next)
            searches = SavedLibrarySearchStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "저장한 검색을 저장할 수 없어요"
            return false
        }
    }
}

public struct SavedLibrarySearchView: View {
    @ObservedObject private var model: SavedLibrarySearchModel
    public let library: PhotoLibrary
    @State private var name = ""
    @State private var query = ""
    @State private var album = ""
    @State private var minimumRating = 0
    @State private var includesArchived = false

    public init(model: SavedLibrarySearchModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("저장한 검색").font(.headline)
            TextField("이름", text: $name)
            TextField("검색어", text: $query)
            TextField("앨범 (선택)", text: $album)
            Stepper("별점 \(minimumRating)점 이상", value: $minimumRating, in: 0...5)
            Toggle("보관된 사진 포함", isOn: $includesArchived)
            Button("검색 저장하기") {
                if model.add(name: name, query: query, album: album, minimumRating: minimumRating, includesArchived: includesArchived) {
                    name = ""
                    query = ""
                    album = ""
                    minimumRating = 0
                    includesArchived = false
                }
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            if model.sortedSearches.isEmpty {
                Text("아직 저장한 검색이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.sortedSearches) { search in
                    let photos = search.photos(in: library)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(search.isPinned ? "고정 · \(search.name)" : search.name)
                        Text("\(search.criteriaSummaryText) · 사진 \(photos.count)개")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(photos.isEmpty ? "조건에 맞는 사진이 없어요" : photos.prefix(5).map(\.title).joined(separator: ", "))
                            .font(.caption)
                        HStack {
                            Button("사용하기") { model.markUsed(search.id) }
                            Button(search.isPinned ? "고정 해제" : "고정") { model.togglePinned(search.id) }
                            Button("삭제", role: .destructive) { model.delete(search.id) }
                        }
                        .font(.caption)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(search.accessibilitySummaryText)
                }
            }
        }
    }
}
