import Foundation
import SwiftUI

public struct AlbumCoverPick: Codable, Equatable, Identifiable, Sendable {
    public var album: String
    public var photoID: UUID
    public var updatedAt: Date

    public var id: String { album.lowercased() }

    private enum CodingKeys: String, CodingKey {
        case album
        case photoID
        case updatedAt
    }

    public init(album: String, photoID: UUID, updatedAt: Date = Date()) {
        self.album = Self.normalizedAlbum(album)
        self.photoID = photoID
        self.updatedAt = updatedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            album: try container.decode(String.self, forKey: .album),
            photoID: try container.decode(UUID.self, forKey: .photoID),
            updatedAt: try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date(timeIntervalSince1970: 0)
        )
    }

    public var isValid: Bool { !album.isEmpty }

    static func normalizedAlbum(_ album: String) -> String {
        String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
    }
}

public struct AlbumCoverPickStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [AlbumCoverPick] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumCoverPick].self, from: data))
    }

    public func save(_ picks: [AlbumCoverPick]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(picks)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ picks: [AlbumCoverPick]) -> [AlbumCoverPick] {
        var seen: Set<String> = []
        return Array(picks.filter { $0.isValid && seen.insert($0.album.lowercased()).inserted }.prefix(200))
    }
}

@MainActor
public final class AlbumCoverPickModel: ObservableObject {
    @Published public private(set) var picks: [AlbumCoverPick]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumCoverPickStore

    public init(store: AlbumCoverPickStore) {
        self.store = store
        do {
            picks = try store.load()
            errorMessage = nil
        } catch {
            picks = []
            errorMessage = "앨범 대표 사진을 읽을 수 없어요"
        }
    }

    public var summaryText: String {
        "대표 사진을 정한 앨범 \(picks.count)개"
    }

    public func pick(for album: String) -> AlbumCoverPick? {
        let clean = AlbumCoverPick.normalizedAlbum(album)
        return picks.first { $0.album.localizedCaseInsensitiveCompare(clean) == .orderedSame }
    }

    public func coverPhoto(for album: String, in library: PhotoLibrary) -> PhotoItem? {
        let clean = AlbumCoverPick.normalizedAlbum(album)
        let candidates = library.photos.filter { $0.album.localizedCaseInsensitiveCompare(clean) == .orderedSame && !$0.isArchived }
        if let pick = pick(for: clean), let chosen = candidates.first(where: { $0.id == pick.photoID }) {
            return chosen
        }
        return candidates.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
            if $0.rating != $1.rating { return $0.rating > $1.rating }
            let order = $0.title.localizedCaseInsensitiveCompare($1.title)
            if order != .orderedSame { return order == .orderedAscending }
            return $0.id.uuidString < $1.id.uuidString
        }.first
    }

    public func coverSummaryText(for album: String, in library: PhotoLibrary) -> String {
        guard let cover = coverPhoto(for: album, in: library) else {
            return "\(AlbumCoverPick.normalizedAlbum(album)) 앨범에 대표 사진으로 쓸 사진이 없어요"
        }
        let source = pick(for: album)?.photoID == cover.id ? "직접 정한 대표 사진" : "자동 대표 사진"
        return "\(cover.album) 앨범 · \(source) · \(cover.title)"
    }

    public func stalePickCount(in library: PhotoLibrary) -> Int {
        picks.filter { pick in
            !library.photos.contains { $0.id == pick.photoID && $0.album.localizedCaseInsensitiveCompare(pick.album) == .orderedSame && !$0.isArchived }
        }.count
    }

    @discardableResult
    public func setCover(album: String, photoID: UUID, in library: PhotoLibrary, at date: Date = Date()) -> Bool {
        let clean = AlbumCoverPick.normalizedAlbum(album)
        guard !clean.isEmpty else {
            errorMessage = "앨범 이름을 확인해 주세요"
            return false
        }
        guard library.photos.contains(where: { $0.id == photoID && $0.album.localizedCaseInsensitiveCompare(clean) == .orderedSame && !$0.isArchived }) else {
            errorMessage = "이 앨범에 있는 보관되지 않은 사진만 대표 사진으로 정할 수 있어요"
            return false
        }
        var next = picks.filter { $0.album.localizedCaseInsensitiveCompare(clean) != .orderedSame }
        next.append(AlbumCoverPick(album: clean, photoID: photoID, updatedAt: date))
        return persist(next)
    }

    @discardableResult
    public func clearCover(album: String) -> Bool {
        let clean = AlbumCoverPick.normalizedAlbum(album)
        let next = picks.filter { $0.album.localizedCaseInsensitiveCompare(clean) != .orderedSame }
        guard next.count < picks.count else {
            errorMessage = "지울 대표 사진 설정이 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func pruneStalePicks(in library: PhotoLibrary) -> Bool {
        let next = picks.filter { pick in
            library.photos.contains { $0.id == pick.photoID && $0.album.localizedCaseInsensitiveCompare(pick.album) == .orderedSame && !$0.isArchived }
        }
        guard next.count < picks.count else {
            errorMessage = "정리할 오래된 대표 사진 설정이 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            picks = try store.load()
            errorMessage = nil
            return true
        } catch {
            errorMessage = "앨범 대표 사진을 읽을 수 없어요"
            return false
        }
    }

    private func persist(_ next: [AlbumCoverPick]) -> Bool {
        do {
            try store.save(next)
            picks = AlbumCoverPickStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "앨범 대표 사진을 저장할 수 없어요"
            return false
        }
    }
}

public struct AlbumCoverPickView: View {
    @ObservedObject private var model: AlbumCoverPickModel
    public let library: PhotoLibrary

    public init(model: AlbumCoverPickModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("앨범 대표 사진").font(.headline)
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            if library.albums.isEmpty {
                Text("아직 앨범이 없어요").foregroundStyle(.secondary)
            } else {
                List(library.albums, id: \.self) { album in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(model.coverSummaryText(for: album, in: library))
                        HStack {
                            ForEach(library.photos(album: album, tag: nil).prefix(5)) { photo in
                                Button(photo.title) { model.setCover(album: album, photoID: photo.id, in: library) }
                            }
                            if model.pick(for: album) != nil {
                                Button("자동으로 되돌리기") { model.clearCover(album: album) }
                            }
                        }
                        .font(.caption)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(AccessibilityText.bounded(model.coverSummaryText(for: album, in: library)))
                }
            }
            if model.stalePickCount(in: library) > 0 {
                Button("오래된 대표 사진 설정 \(model.stalePickCount(in: library))개 정리하기") {
                    model.pruneStalePicks(in: library)
                }
                .font(.caption)
            }
        }
    }
}
