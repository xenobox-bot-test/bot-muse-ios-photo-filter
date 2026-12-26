import Foundation
import SwiftUI

public enum SmartAlbumMatchMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case all
    case any

    public var id: String { rawValue }
    public var displayName: String { self == .all ? "모두 만족" : "하나라도 만족" }
}

public struct SmartAlbumRule: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var name: String
    public var album: String?
    public var tag: String?
    public var query: String?
    public var matchMode: SmartAlbumMatchMode
    public var isPinned: Bool
    public var createdAt: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case album
        case tag
        case query
        case matchMode
        case isPinned
        case createdAt
    }

    public init(
        id: UUID = UUID(),
        name: String,
        album: String? = nil,
        tag: String? = nil,
        query: String? = nil,
        matchMode: SmartAlbumMatchMode = .all,
        isPinned: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = Self.normalized(name, limit: 80)
        self.album = Self.optionalNormalized(album, limit: 80)
        self.tag = Self.optionalTag(tag)
        self.query = Self.optionalNormalized(query, limit: 120)
        self.matchMode = matchMode
        self.isPinned = isPinned
        self.createdAt = createdAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            name: try container.decode(String.self, forKey: .name),
            album: try container.decodeIfPresent(String.self, forKey: .album),
            tag: try container.decodeIfPresent(String.self, forKey: .tag),
            query: try container.decodeIfPresent(String.self, forKey: .query),
            matchMode: try container.decodeIfPresent(SmartAlbumMatchMode.self, forKey: .matchMode) ?? .all,
            isPinned: try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false,
            createdAt: try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date(timeIntervalSince1970: 0)
        )
    }

    public var criteriaCount: Int {
        [album, tag, query].compactMap { $0 }.count
    }

    public var isValid: Bool {
        !name.isEmpty && criteriaCount > 0
    }

    public var criteriaSummaryText: String {
        var parts: [String] = []
        if let album { parts.append("앨범 \(album)") }
        if let tag { parts.append("태그 #\(tag)") }
        if let query { parts.append("검색어 \(query)") }
        return parts.isEmpty ? "조건 없음" : parts.joined(separator: " · ")
    }

    public var summaryText: String {
        "\(name) · \(criteriaSummaryText) · \(matchMode.displayName)"
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(isPinned ? "고정된 스마트 앨범, \(summaryText)" : "스마트 앨범, \(summaryText)")
    }

    public func matches(_ photo: PhotoItem) -> Bool {
        var results: [Bool] = []
        if let album {
            results.append(photo.album.localizedCaseInsensitiveCompare(album) == .orderedSame)
        }
        if let tag {
            results.append(photo.tags.contains(tag))
        }
        if let query {
            results.append(
                photo.title.localizedCaseInsensitiveContains(query)
                    || photo.album.localizedCaseInsensitiveContains(query)
                    || photo.tags.contains { $0.localizedCaseInsensitiveContains(query) }
            )
        }
        guard !results.isEmpty else { return false }
        return matchMode == .all ? results.allSatisfy { $0 } : results.contains(true)
    }

    public func photos(in library: PhotoLibrary) -> [PhotoItem] {
        library.photos.filter(matches)
    }

    static func normalized(_ value: String, limit: Int) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
    }

    static func optionalNormalized(_ value: String?, limit: Int) -> String? {
        guard let value else { return nil }
        let clean = normalized(value, limit: limit)
        return clean.isEmpty ? nil : clean
    }

    static func optionalTag(_ value: String?) -> String? {
        guard let value else { return nil }
        let clean = String(
            value.trimmingCharacters(in: .whitespacesAndNewlines)
                .trimmingCharacters(in: CharacterSet(charactersIn: "#"))
                .lowercased()
                .prefix(40)
        )
        return clean.isEmpty ? nil : clean
    }
}

public struct SmartAlbumStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [SmartAlbumRule] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([SmartAlbumRule].self, from: data))
    }

    public func save(_ rules: [SmartAlbumRule]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(rules)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ rules: [SmartAlbumRule]) -> [SmartAlbumRule] {
        var seenIDs: Set<UUID> = []
        var seenNames: Set<String> = []
        return Array(
            rules.filter {
                $0.isValid
                    && seenIDs.insert($0.id).inserted
                    && seenNames.insert($0.name.lowercased()).inserted
            }.prefix(50)
        )
    }
}

@MainActor
public final class SmartAlbumModel: ObservableObject {
    @Published public private(set) var rules: [SmartAlbumRule]
    @Published public private(set) var errorMessage: String?
    private let store: SmartAlbumStore
    public let maxRuleCount: Int

    public init(store: SmartAlbumStore, maxRuleCount: Int = 50) {
        self.store = store
        self.maxRuleCount = min(50, max(1, maxRuleCount))
        do {
            rules = Array(try store.load().prefix(self.maxRuleCount))
            errorMessage = nil
        } catch {
            rules = []
            errorMessage = "스마트 앨범을 읽을 수 없어요"
        }
    }

    public var sortedRules: [SmartAlbumRule] {
        rules.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
            return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    public var pinnedCount: Int { rules.filter(\.isPinned).count }
    public var summaryText: String { "스마트 앨범 \(rules.count)개 · 고정 \(pinnedCount)개" }

    public func matchingPhotos(for rule: SmartAlbumRule, in library: PhotoLibrary) -> [PhotoItem] {
        rule.photos(in: library)
    }

    public func matchingCount(for rule: SmartAlbumRule, in library: PhotoLibrary) -> Int {
        matchingPhotos(for: rule, in: library).count
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            rules = Array(try store.load().prefix(maxRuleCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "스마트 앨범을 읽을 수 없어요"
            return false
        }
    }

    @discardableResult
    public func add(name: String, album: String? = nil, tag: String? = nil, query: String? = nil, matchMode: SmartAlbumMatchMode = .all, isPinned: Bool = false) -> Bool {
        let rule = SmartAlbumRule(name: name, album: album, tag: tag, query: query, matchMode: matchMode, isPinned: isPinned)
        guard !rule.name.isEmpty else {
            errorMessage = "스마트 앨범 이름을 입력해 주세요"
            return false
        }
        guard rule.criteriaCount > 0 else {
            errorMessage = "앨범, 태그, 검색어 중 하나는 입력해 주세요"
            return false
        }
        guard rules.count < maxRuleCount else {
            errorMessage = "스마트 앨범은 최대 \(maxRuleCount)개까지 만들 수 있어요"
            return false
        }
        guard !rules.contains(where: { $0.name.localizedCaseInsensitiveCompare(rule.name) == .orderedSame }) else {
            errorMessage = "같은 이름의 스마트 앨범이 이미 있어요"
            return false
        }
        return persist(rules + [rule])
    }

    @discardableResult
    public func update(_ id: UUID, name: String, album: String? = nil, tag: String? = nil, query: String? = nil, matchMode: SmartAlbumMatchMode = .all) -> Bool {
        guard let index = rules.firstIndex(where: { $0.id == id }) else {
            errorMessage = "스마트 앨범을 찾을 수 없어요"
            return false
        }
        var next = rules
        next[index] = SmartAlbumRule(
            id: id,
            name: name,
            album: album,
            tag: tag,
            query: query,
            matchMode: matchMode,
            isPinned: rules[index].isPinned,
            createdAt: rules[index].createdAt
        )
        guard next[index].isValid else {
            errorMessage = "이름과 조건을 확인해 주세요"
            return false
        }
        guard !next.contains(where: { $0.id != id && $0.name.localizedCaseInsensitiveCompare(next[index].name) == .orderedSame }) else {
            errorMessage = "같은 이름의 스마트 앨범이 이미 있어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func togglePinned(_ id: UUID) -> Bool {
        guard let index = rules.firstIndex(where: { $0.id == id }) else {
            errorMessage = "스마트 앨범을 찾을 수 없어요"
            return false
        }
        var next = rules
        next[index].isPinned.toggle()
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = rules.filter { $0.id != id }
        guard next.count < rules.count else {
            errorMessage = "지울 스마트 앨범을 찾을 수 없어요"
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

    private func persist(_ next: [SmartAlbumRule]) -> Bool {
        do {
            try store.save(next)
            rules = SmartAlbumStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "스마트 앨범을 저장할 수 없어요"
            return false
        }
    }
}

public struct SmartAlbumView: View {
    @ObservedObject private var model: SmartAlbumModel
    public let library: PhotoLibrary
    @State private var name = ""
    @State private var album = ""
    @State private var tag = ""
    @State private var query = ""
    @State private var matchMode: SmartAlbumMatchMode = .all
    @State private var isPinned = false

    public init(model: SmartAlbumModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("스마트 앨범").font(.headline)
            TextField("이름", text: $name)
            TextField("앨범 조건", text: $album)
            TextField("태그 조건", text: $tag)
            TextField("검색어 조건", text: $query)
            Picker("조건 방식", selection: $matchMode) {
                ForEach(SmartAlbumMatchMode.allCases) { mode in
                    Text(mode.displayName).tag(mode)
                }
            }
            Toggle("맨 위에 고정", isOn: $isPinned)
            Button("스마트 앨범 만들기") {
                if model.add(name: name, album: album, tag: tag, query: query, matchMode: matchMode, isPinned: isPinned) {
                    name = ""
                    album = ""
                    tag = ""
                    query = ""
                    isPinned = false
                }
            }
            Text(model.summaryText)
                .font(.caption)
                .foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            if model.sortedRules.isEmpty {
                Text("아직 스마트 앨범이 없어요")
                    .foregroundStyle(.secondary)
            } else {
                List(model.sortedRules) { rule in
                    let photos = model.matchingPhotos(for: rule, in: library)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(rule.isPinned ? "고정 · \(rule.name)" : rule.name)
                        Text("\(rule.criteriaSummaryText) · \(rule.matchMode.displayName) · 사진 \(photos.count)개")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if photos.isEmpty {
                            Text("조건에 맞는 사진이 없어요")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            Text(photos.prefix(5).map(\.title).joined(separator: ", "))
                                .font(.caption)
                        }
                        HStack {
                            Button(rule.isPinned ? "고정 해제" : "고정") { model.togglePinned(rule.id) }
                            Button("삭제", role: .destructive) { model.delete(rule.id) }
                        }
                        .font(.caption)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(rule.accessibilitySummaryText)
                }
            }
        }
    }
}
