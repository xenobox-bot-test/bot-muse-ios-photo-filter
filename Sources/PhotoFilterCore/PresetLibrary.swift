import Foundation
import SwiftUI

extension FilterSettings: Codable {
    private enum CodingKeys: String, CodingKey {
        case exposure
        case contrast
        case saturation
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            exposure: try container.decodeIfPresent(Double.self, forKey: .exposure) ?? 0,
            contrast: try container.decodeIfPresent(Double.self, forKey: .contrast) ?? 1,
            saturation: try container.decodeIfPresent(Double.self, forKey: .saturation) ?? 1
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(exposure, forKey: .exposure)
        try container.encode(contrast, forKey: .contrast)
        try container.encode(saturation, forKey: .saturation)
    }
}

public struct CustomPreset: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var name: String {
        didSet { name = Self.normalizedName(name) }
    }
    public var settings: FilterSettings

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case settings
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            name: try container.decode(String.self, forKey: .name),
            settings: try container.decodeIfPresent(FilterSettings.self, forKey: .settings) ?? .identity
        )
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded("프리셋 \(name), 노출 \(String(format: "%.1f", settings.exposure)), 대비 \(String(format: "%.1f", settings.contrast)), 채도 \(String(format: "%.1f", settings.saturation))")
    }

    public init(id: UUID = UUID(), name: String, settings: FilterSettings) {
        self.id = id
        self.name = Self.normalizedName(name)
        self.settings = settings
    }

    private static func normalizedName(_ name: String) -> String {
        String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
    }
}

public struct PresetStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [CustomPreset] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([CustomPreset].self, from: data))
    }

    private static func normalized(_ presets: [CustomPreset]) -> [CustomPreset] {
        var seenIDs: Set<UUID> = []
        var seenNames: Set<String> = []
        return Array(presets.filter { !$0.name.isEmpty && seenIDs.insert($0.id).inserted && seenNames.insert($0.name).inserted }.prefix(100))
    }

    public func save(_ presets: [CustomPreset]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(presets)).write(to: fileURL, options: .atomic)
    }
}

public struct PhotoItem: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var title: String {
        didSet { title = Self.normalizedTitle(title) }
    }
    public var album: String {
        didSet { album = Self.normalizedAlbum(album) }
    }
    public var tags: [String] {
        didSet { tags = Self.normalizedTags(tags) }
    }
    public var rating: Int {
        didSet { rating = Self.normalizedRating(rating) }
    }
    public var isPinned: Bool
    public var isArchived: Bool

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case album
        case tags
        case rating
        case isPinned
        case isArchived
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            title: try container.decode(String.self, forKey: .title),
            album: try container.decode(String.self, forKey: .album),
            tags: try container.decodeIfPresent([String].self, forKey: .tags) ?? [],
            rating: try container.decodeIfPresent(Int.self, forKey: .rating) ?? 0,
            isPinned: try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false,
            isArchived: try container.decodeIfPresent(Bool.self, forKey: .isArchived) ?? false
        )
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded((tags.isEmpty ? "사진 \(title), 앨범 \(album), 태그 없음" : "사진 \(title), 앨범 \(album), 태그 \(tags.joined(separator: ", "))") + (isPinned ? ", 고정됨" : "") + (isArchived ? ", 보관됨" : ""))
    }

    public init(id: UUID = UUID(), title: String, album: String, tags: [String] = [], rating: Int = 0, isPinned: Bool = false, isArchived: Bool = false) {
        self.id = id
        self.title = Self.normalizedTitle(title)
        self.album = Self.normalizedAlbum(album)
        self.tags = Self.normalizedTags(tags)
        self.rating = Self.normalizedRating(rating)
        self.isPinned = isPinned
        self.isArchived = isArchived
    }

    public static func normalizedRating(_ rating: Int) -> Int {
        min(5, max(0, rating))
    }

    private static func normalizedTitle(_ title: String) -> String {
        String(title.trimmingCharacters(in: .whitespacesAndNewlines).prefix(120))
    }

    private static func normalizedAlbum(_ album: String) -> String {
        String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
    }

    private static func normalizedTags(_ tags: [String]) -> [String] {
        Array(Set(tags.map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "#")).lowercased().prefix(40)) }.filter { !$0.isEmpty })).sorted().prefix(20).map { $0 }
    }
}

public struct PhotoLibrary: Equatable, Sendable {
    public var photos: [PhotoItem] {
        didSet { photos = Self.normalized(photos) }
    }

    public init(photos: [PhotoItem] = []) {
        self.photos = Self.normalized(photos)
    }

    private static func normalized(_ photos: [PhotoItem]) -> [PhotoItem] {
        var seen: Set<UUID> = []
        return Array(photos.filter { seen.insert($0.id).inserted }.prefix(1000))
    }

    public var albums: [String] {
        Array(Set(photos.map(\.album))).sorted()
    }

    public var pinnedCount: Int {
        photos.filter(\.isPinned).count
    }

    public var archivedCount: Int {
        photos.filter(\.isArchived).count
    }

    public var activeCount: Int {
        photos.count - archivedCount
    }

    public var archivedPhotos: [PhotoItem] {
        Self.pinnedFirst(photos.filter(\.isArchived))
    }

    static func pinnedFirst(_ photos: [PhotoItem]) -> [PhotoItem] {
        photos.filter(\.isPinned) + photos.filter { !$0.isPinned }
    }

    public var tags: [String] {
        Array(Set(photos.flatMap(\.tags))).sorted()
    }

    public func search(_ query: String, includeArchived: Bool = false) -> [PhotoItem] {
        let normalized = String(query.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "#")).prefix(120))
        let visible = includeArchived ? photos : photos.filter { !$0.isArchived }
        guard !normalized.isEmpty else { return Self.pinnedFirst(visible) }
        let terms = normalized.split(whereSeparator: { $0.isWhitespace || $0 == ")" || $0 == "]" || $0 == "}" || $0 == ">" || $0 == "," || $0 == "*" || $0 == "!" || $0 == "?" || $0 == "%" || $0 == "@" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "_" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "/" || $0 == "." || $0 == "|" || $0 == ";" || $0 == ";" || $0 == "," || $0 == "*" || $0 == "!" || $0 == "?" || $0 == "%" || $0 == "@" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "_" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "/" || $0 == "." || $0 == "|" || $0 == ";" || $0 == ";" || $0 == "+" || $0 == "&" || $0 == "|" || $0 == "/" || $0 == "/" || $0 == ":" || $0 == "$" || $0 == "$" || $0 == "'" || $0 == "'" || $0 == "<" || $0 == "<" || $0 == "{" || $0 == "{" || $0 == "[" || $0 == "[" || $0 == "(" || $0 == "(" || $0 == "=" || $0 == "=" || $0 == "^" || $0 == "^" || $0 == "*" || $0 == "*" || $0 == "!" || $0 == "!" || $0 == "?" || $0 == "?" || $0 == "%" || $0 == "%" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "@" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "_" || $0 == "." || $0 == "." || $0 == ";" || $0 == ";" || $0 == "," || $0 == "*" || $0 == "!" || $0 == "?" || $0 == "%" || $0 == "@" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "_" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "/" || $0 == "." || $0 == "|" || $0 == ";" || $0 == ";" || $0 == "," || $0 == "*" || $0 == "!" || $0 == "?" || $0 == "%" || $0 == "@" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "_" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "/" || $0 == "." || $0 == "|" || $0 == ";" || $0 == ";" || $0 == "+" || $0 == "&" || $0 == "|" || $0 == "/" || $0 == "/" || $0 == ":" || $0 == "$" || $0 == "$" || $0 == "'" || $0 == "'" || $0 == "<" || $0 == "<" || $0 == "{" || $0 == "{" || $0 == "[" || $0 == "[" || $0 == "(" || $0 == "(" || $0 == "=" || $0 == "=" || $0 == "^" || $0 == "^" || $0 == "*" || $0 == "*" || $0 == "!" || $0 == "!" || $0 == "?" || $0 == "?" || $0 == "%" || $0 == "%" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "@" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "_" || $0 == "." || $0 == "." || $0 == ";" || $0 == ";" || $0 == "," || $0 == "*" || $0 == "!" || $0 == "?" || $0 == "%" || $0 == "@" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "_" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "/" || $0 == "." || $0 == "|" || $0 == ";" || $0 == ";" || $0 == "," || $0 == "*" || $0 == "!" || $0 == "?" || $0 == "%" || $0 == "@" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "_" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "/" || $0 == "." || $0 == "|" || $0 == ";" || $0 == ";" || $0 == "+" || $0 == "&" || $0 == "|" || $0 == "/" || $0 == "/" || $0 == ":" || $0 == "$" || $0 == "$" || $0 == "'" || $0 == "'" || $0 == "<" || $0 == "<" || $0 == "{" || $0 == "{" || $0 == "[" || $0 == "[" || $0 == "(" || $0 == "(" || $0 == "=" || $0 == "=" || $0 == "^" || $0 == "^" || $0 == "*" || $0 == "*" || $0 == "!" || $0 == "!" || $0 == "?" || $0 == "?" || $0 == "%" || $0 == "%" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "@" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "_" || $0 == "." || $0 == "." || $0 == ";" || $0 == ";" || $0 == "," || $0 == "*" || $0 == "!" || $0 == "?" || $0 == "%" || $0 == "@" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "_" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "/" || $0 == "." || $0 == "|" || $0 == ";" || $0 == ";" || $0 == "," || $0 == "*" || $0 == "!" || $0 == "?" || $0 == "%" || $0 == "@" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "_" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "/" || $0 == "." || $0 == "|" || $0 == ";" || $0 == ";" || $0 == "+" || $0 == "&" || $0 == "|" || $0 == "/" || $0 == "/" || $0 == ":" || $0 == "$" || $0 == "$" || $0 == "'" || $0 == "'" || $0 == "<" || $0 == "<" || $0 == "{" || $0 == "{" || $0 == "[" || $0 == "[" || $0 == "(" || $0 == "(" || $0 == "=" || $0 == "=" || $0 == "^" || $0 == "^" || $0 == "*" || $0 == "*" || $0 == "!" || $0 == "!" || $0 == "?" || $0 == "?" || $0 == "%" || $0 == "%" || $0 == "~" || $0 == "~" || $0 == "@" || $0 == "@" || $0 == "-" || $0 == "-" || $0 == "_" || $0 == "_" || $0 == "." || $0 == "." || $0 == ";" || $0 == ";" || $0 == "+" || $0 == "+" || $0 == "&" || $0 == "&" || $0 == "|" || $0 == "|" || $0 == "/" || $0 == "/" || $0 == ":" || $0 == ":" || $0 == "°" || $0 == "\"" || $0 == "`" || $0 == "$" || $0 == "'" || $0 == "<" || $0 == "{" || $0 == "[" || $0 == "(" || $0 == "\\" || $0 == "=" || $0 == "^" || $0 == "*" || $0 == "!" || $0 == "?" || $0 == "%" || $0 == "~" || $0 == "@" || $0 == "-" || $0 == "_" || $0 == "." || $0 == ":" || $0 == "+" || $0 == "&" || $0 == "|" || $0 == "/" || $0 == ";" }).map { String($0.trimmingCharacters(in: CharacterSet(charactersIn: "#"))) }.filter { !$0.isEmpty }
        return Self.pinnedFirst(visible.filter { photo in terms.allSatisfy { term in photo.title.localizedCaseInsensitiveContains(term) || photo.album.localizedCaseInsensitiveContains(term) || photo.tags.contains { $0.localizedCaseInsensitiveContains(term) } } })
    }

    public func photos(album: String?, tag: String?, includeArchived: Bool = false) -> [PhotoItem] {
        let trimmedAlbum = album.map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80)) }
        let trimmedTag = tag.map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "#")).lowercased().prefix(40)) }
        let normalizedAlbum = trimmedAlbum?.isEmpty == true ? nil : trimmedAlbum
        let normalizedTag = trimmedTag?.isEmpty == true ? nil : trimmedTag
        return Self.pinnedFirst(photos.filter { photo in
            (includeArchived || !photo.isArchived) && (normalizedAlbum == nil || photo.album.localizedCaseInsensitiveCompare(normalizedAlbum!) == .orderedSame) && (normalizedTag == nil || photo.tags.contains(normalizedTag!))
        })
    }
}

public struct PhotoLibraryView: View {
    public let library: PhotoLibrary
    private let onRatingChange: ((PhotoItem, Int) -> Void)?
    private let onDuplicate: ((PhotoItem) -> Void)?
    private let onTogglePin: ((PhotoItem) -> Void)?
    private let onToggleArchive: ((PhotoItem) -> Void)?
    private let onDelete: ((PhotoItem) -> Void)?
    @State private var showArchived = false
    @State private var selectedAlbum: String?
    @State private var selectedTag: String?
    @State private var searchText = ""

    public init(library: PhotoLibrary, onRatingChange: ((PhotoItem, Int) -> Void)? = nil, onDuplicate: ((PhotoItem) -> Void)? = nil, onTogglePin: ((PhotoItem) -> Void)? = nil, onToggleArchive: ((PhotoItem) -> Void)? = nil, onDelete: ((PhotoItem) -> Void)? = nil) {
        self.library = library
        self.onRatingChange = onRatingChange
        self.onDuplicate = onDuplicate
        self.onTogglePin = onTogglePin
        self.onToggleArchive = onToggleArchive
        self.onDelete = onDelete
    }

    public var body: some View {
        let visiblePhotos = library.filteredPhotos(query: searchText, album: selectedAlbum, tag: selectedTag, includeArchived: showArchived)
        VStack {
            HStack(spacing: 8) {
                TextField("사진 제목·앨범·태그 검색", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityLabel("사진 검색")
                if !searchText.isEmpty {
                    Button("검색 지우기") { searchText = "" }
                        .accessibilityHint("검색어를 지우고 전체 사진을 다시 보여요")
                }
            }
            HStack {
                Text(library.searchResultSummaryText(query: searchText, album: selectedAlbum, tag: selectedTag, includeArchived: showArchived))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if selectedAlbum != nil || selectedTag != nil || !searchText.isEmpty {
                    Button("필터 초기화") {
                        searchText = ""
                        selectedAlbum = nil
                        selectedTag = nil
                    }
                    .font(.caption)
                }
            }
            if library.archivedCount > 0 {
                Toggle("보관된 사진 \(library.archivedCount)개 보기", isOn: $showArchived)
            }
            Picker("앨범", selection: $selectedAlbum) {
                Text("전체").tag(String?.none)
                ForEach(library.albums, id: \.self) { album in
                    Text(album).tag(String?.some(album))
                }
            }
            Picker("태그", selection: $selectedTag) {
                Text("전체").tag(String?.none)
                ForEach(library.tags, id: \.self) { tag in
                    Text(tag).tag(String?.some(tag))
                }
            }
            if library.duplicateCandidateGroupCount > 0 {
                VStack(alignment: .leading, spacing: 2) {
                    Text(library.duplicateCandidateSummaryText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ForEach(library.duplicateCandidateGroups()) { group in
                        Text(group.summaryText)
                            .font(.caption)
                            .accessibilityLabel(group.accessibilitySummaryText)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if visiblePhotos.isEmpty {
                Text(library.searchEmptyMessage(query: searchText, album: selectedAlbum, tag: selectedTag, includeArchived: showArchived))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel(library.searchEmptyMessage(query: searchText, album: selectedAlbum, tag: selectedTag, includeArchived: showArchived))
            }
            List(visiblePhotos) { photo in
                VStack(alignment: .leading, spacing: 4) {
                    VStack(alignment: .leading) {
                        HStack(spacing: 6) {
                            Text(photo.title)
                            if photo.isPinned {
                                Text("고정됨")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            if photo.isArchived {
                                Text("보관됨")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Text(photo.tags.joined(separator: ", "))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(photo.accessibilitySummaryText)
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Button(star <= photo.rating ? "★" : "☆") {
                                onRatingChange?(photo, star)
                            }
                            .buttonStyle(.plain)
                            .disabled(onRatingChange == nil)
                            .accessibilityLabel("\(photo.title) 별점 \(star)점")
                            .accessibilityValue(photo.ratingText)
                        }
                        Text(photo.ratingText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button(photo.isPinned ? "고정 해제" : "고정") { onTogglePin?(photo) }
                            .font(.caption)
                            .disabled(onTogglePin == nil)
                            .accessibilityLabel(photo.isPinned ? "\(photo.title) 고정 해제" : "\(photo.title) 고정")
                            .accessibilityHint(photo.isPinned ? "고정을 풀어 원래 순서로 돌려요" : "이 사진을 목록 맨 위에 고정해요")
                        Button(photo.isArchived ? "복원" : "보관") { onToggleArchive?(photo) }
                            .font(.caption)
                            .disabled(onToggleArchive == nil)
                            .accessibilityLabel(photo.isArchived ? "\(photo.title) 복원" : "\(photo.title) 보관")
                            .accessibilityHint(photo.isArchived ? "보관을 풀어 기본 목록에 다시 보여요" : "기본 목록과 검색에서 숨기고 보관함에 넣어요")
                        Button("삭제", role: .destructive) { onDelete?(photo) }
                            .font(.caption)
                            .disabled(onDelete == nil)
                            .accessibilityLabel("\(photo.title) 삭제")
                            .accessibilityHint("사진을 삭제합니다. 삭제한 뒤에는 삭제 취소로 되돌릴 수 있어요")
                        Button("복제") { onDuplicate?(photo) }
                            .font(.caption)
                            .disabled(onDuplicate == nil)
                            .accessibilityLabel("\(photo.title) 복제")
                            .accessibilityHint("같은 앨범에 태그와 별점을 유지한 복사본을 만들어요")
                    }
                }
            }
        }
    }
}
