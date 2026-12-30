import Foundation
import SwiftUI

public enum AlbumContestStatus: String, Codable, CaseIterable, Sendable {
    case draft
    case submitted
    case closed
    public var title: String {
        switch self {
        case .draft: return "준비 중"
        case .submitted: return "출품 완료"
        case .closed: return "마감"
        }
    }
}

public struct AlbumContestEntry: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var album: String
    public var contestName: String
    public var maximumEntries: Int
    public var minimumRating: Int
    public var deadline: Date
    public var status: AlbumContestStatus
    public var submittedAt: Date?

    public init(id: UUID = UUID(), album: String, contestName: String, maximumEntries: Int = 3, minimumRating: Int = 4, deadline: Date, status: AlbumContestStatus = .draft, submittedAt: Date? = nil) {
        self.id = id
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.contestName = String(contestName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.maximumEntries = min(20, max(1, maximumEntries))
        self.minimumRating = min(5, max(0, minimumRating))
        self.deadline = deadline
        self.status = status
        self.submittedAt = submittedAt
    }

    public var isValid: Bool { !album.isEmpty && !contestName.isEmpty }
    public func selectedPhotos(in library: PhotoLibrary) -> [PhotoItem] {
        let eligible = library.photos(album: album, tag: nil, includeArchived: false).filter { $0.rating >= minimumRating }
        let sorted = eligible.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned }
            if $0.rating != $1.rating { return $0.rating > $1.rating }
            return $0.id.uuidString < $1.id.uuidString
        }
        return Array(sorted.prefix(maximumEntries))
    }
    public func isDeadlineSoon(at date: Date = Date()) -> Bool {
        status == .draft && deadline >= date && deadline.timeIntervalSince(date) <= 259200
    }
    public func isOverdue(at date: Date = Date()) -> Bool {
        status == .draft && deadline < date
    }
    public func summaryText(in library: PhotoLibrary) -> String {
        "\(album) · \(contestName) · 출품작 \(selectedPhotos(in: library).count)/\(maximumEntries)장 · \(status.title)"
    }
}

public struct AlbumContestEntryStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [AlbumContestEntry] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumContestEntry].self, from: data))
    }
    public func save(_ entries: [AlbumContestEntry]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(entries)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ entries: [AlbumContestEntry]) -> [AlbumContestEntry] {
        var seen: Set<UUID> = []
        let clean = entries.map { AlbumContestEntry(id: $0.id, album: $0.album, contestName: $0.contestName, maximumEntries: $0.maximumEntries, minimumRating: $0.minimumRating, deadline: $0.deadline, status: $0.status, submittedAt: $0.submittedAt) }
        return Array(clean.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(100))
    }
}

@MainActor
public final class AlbumContestEntryModel: ObservableObject {
    @Published public private(set) var entries: [AlbumContestEntry]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumContestEntryStore
    public init(store: AlbumContestEntryStore) {
        self.store = store
        do { entries = try store.load(); errorMessage = nil }
        catch { entries = []; errorMessage = "공모전 출품 계획을 읽을 수 없어요" }
    }
    public var summaryText: String { "공모전 출품 \(entries.count)개 · 출품 완료 \(entries.filter { $0.status == .submitted }.count)개" }
    public func sortedEntries() -> [AlbumContestEntry] {
        entries.sorted {
            if ($0.status == .closed) != ($1.status == .closed) { return $1.status == .closed }
            if $0.deadline != $1.deadline { return $0.deadline < $1.deadline }
            return $0.id.uuidString < $1.id.uuidString
        }
    }
    @discardableResult
    public func add(album: String, contestName: String, maximumEntries: Int, minimumRating: Int, deadline: Date, in library: PhotoLibrary) -> Bool {
        let entry = AlbumContestEntry(album: album, contestName: contestName, maximumEntries: maximumEntries, minimumRating: minimumRating, deadline: deadline)
        guard entry.isValid else { errorMessage = "앨범과 공모전 이름을 입력해 주세요"; return false }
        guard entries.count < 100 else { errorMessage = "공모전 출품 계획은 최대 100개까지 만들 수 있어요"; return false }
        guard !entry.selectedPhotos(in: library).isEmpty else { errorMessage = "이 조건으로 출품할 사진이 없어요"; return false }
        return persist(entries + [entry])
    }
    @discardableResult
    public func submit(_ id: UUID, in library: PhotoLibrary, at date: Date = Date()) -> Bool {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { errorMessage = "출품 계획을 찾을 수 없어요"; return false }
        guard entries[index].status == .draft else { errorMessage = "준비 중인 계획만 출품할 수 있어요"; return false }
        guard !entries[index].isOverdue(at: date) else { errorMessage = "마감이 지나 출품할 수 없어요"; return false }
        guard !entries[index].selectedPhotos(in: library).isEmpty else { errorMessage = "출품할 사진이 없어요"; return false }
        var next = entries
        next[index].status = .submitted
        next[index].submittedAt = date
        return persist(next)
    }
    @discardableResult
    public func close(_ id: UUID) -> Bool {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { errorMessage = "출품 계획을 찾을 수 없어요"; return false }
        guard entries[index].status != .closed else { errorMessage = "이미 마감된 계획이에요"; return false }
        var next = entries
        next[index].status = .closed
        return persist(next)
    }
    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = entries.filter { $0.id != id }
        guard next.count < entries.count else { errorMessage = "지울 출품 계획을 찾을 수 없어요"; return false }
        return persist(next)
    }
    private func persist(_ next: [AlbumContestEntry]) -> Bool {
        do { try store.save(next); entries = AlbumContestEntryStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "공모전 출품 계획을 저장할 수 없어요"; return false }
    }
}

public struct AlbumContestEntryView: View {
    @ObservedObject private var model: AlbumContestEntryModel
    public let library: PhotoLibrary
    @State private var album = ""
    @State private var contestName = ""
    @State private var maximumEntries = 3
    @State private var minimumRating = 4
    public init(model: AlbumContestEntryModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("앨범 공모전 출품").font(.headline)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            TextField("공모전 이름", text: $contestName)
            Stepper("최대 \(maximumEntries)장", value: $maximumEntries, in: 1...20)
            Stepper("별점 \(minimumRating) 이상만", value: $minimumRating, in: 0...5)
            Button("출품 계획 저장하기") {
                model.add(album: album, contestName: contestName, maximumEntries: maximumEntries, minimumRating: minimumRating, deadline: Date().addingTimeInterval(1209600), in: library)
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.entries.isEmpty {
                Text("아직 출품 계획이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.sortedEntries()) { entry in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(entry.summaryText(in: library))
                        Text(entry.isOverdue() ? "마감이 지났어요" : entry.isDeadlineSoon() ? "사흘 안에 마감해요" : "마감 \(entry.deadline.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("출품") { model.submit(entry.id, in: library) }
                            Button("마감") { model.close(entry.id) }
                            Button("삭제", role: .destructive) { model.delete(entry.id) }
                        }.font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(entry.summaryText(in: library)))
                }
            }
        }
    }
}
