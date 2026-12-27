import Foundation
import SwiftUI

public struct PhotoLibraryStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [PhotoItem] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return PhotoLibrary(photos: try JSONDecoder().decode([PhotoItem].self, from: data)).photos
    }

    public func save(_ photos: [PhotoItem]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(PhotoLibrary(photos: photos).photos).write(to: fileURL, options: .atomic)
    }
}

@MainActor
public final class PhotoLibraryModel: ObservableObject {
    @Published public private(set) var library: PhotoLibrary
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var lastDeletedPhoto: PhotoItem?
    private var lastDeletedIndex = 0
    private let store: PhotoLibraryStore
    public let maxPhotoCount: Int
    public var photoCount: Int { library.photos.count }
    public var remainingPhotoCount: Int { max(0, maxPhotoCount - library.photos.count) }
    public var hasError: Bool { errorMessage != nil }
    public var photoFullSummaryText: String { "\(photoSummaryText) \(photoLimitText)" }
    public var photoSummaryText: String { "\(photoCountText) \(remainingPhotoText)" }
    public var photoErrorText: String { errorMessage ?? "사진 오류 없음" }
    public var photoLimitText: String { "최대 사진 \(maxPhotoCount)개" }
    public var remainingPhotoText: String { "남은 사진 \(remainingPhotoCount)개" }
    public var photoCountText: String { "사진 \(photoCount)개" }
    public var pinnedPhotoCount: Int { library.pinnedCount }
    public var pinnedPhotoText: String { "고정한 사진 \(pinnedPhotoCount)개" }
    public var archivedPhotoCount: Int { library.archivedCount }
    public var activePhotoCount: Int { library.activeCount }
    public var archivedPhotoText: String { "보관한 사진 \(archivedPhotoCount)개" }
    public var activePhotoText: String { "보이는 사진 \(activePhotoCount)개" }
    public func addButtonTitle(title: String, album: String = "") -> String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanAlbum = album.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "사진 정보 추가" }
        return cleanAlbum.isEmpty ? "사진 정보 추가 \(trimmed)" : "사진 정보 추가 \(trimmed) \(cleanAlbum)"
    }

    public init(store: PhotoLibraryStore, maxPhotoCount: Int = 1000) {
        self.store = store
        self.maxPhotoCount = min(1000, max(1, maxPhotoCount))
        do {
            library = PhotoLibrary(photos: try store.load())
            errorMessage = nil
        } catch {
            library = PhotoLibrary()
            errorMessage = "사진 목록을 읽을 수 없어요"
        }
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            library = PhotoLibrary(photos: try store.load())
            errorMessage = nil
            return true
        } catch {
            errorMessage = "사진 목록을 읽을 수 없어요"
            return false
        }
    }

    public func contains(title: String, album: String) -> Bool {
        let cleanTitle = String(String(title.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(120))
        let cleanAlbum = String(String(album.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        return library.photos.contains { $0.title == cleanTitle && $0.album == cleanAlbum }
    }

    public static func applicationSupport() -> PhotoLibraryModel {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return PhotoLibraryModel(store: PhotoLibraryStore(fileURL: directory.appendingPathComponent("photo-library.json")))
    }

    @discardableResult
    public func clearError() -> Bool {
        guard errorMessage != nil else { return false }
        errorMessage = nil
        return true
    }

    @discardableResult
    public func add(title: String, album: String, tagsText: String) -> Bool {
        let cleanTitle = String(String(title.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(120))
        let cleanAlbum = String(String(album.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard !cleanTitle.isEmpty, !cleanAlbum.isEmpty else {
            errorMessage = "제목과 앨범을 입력해 주세요"
            return false
        }
        guard !library.photos.contains(where: { $0.title.localizedCaseInsensitiveCompare(cleanTitle) == .orderedSame && $0.album.localizedCaseInsensitiveCompare(cleanAlbum) == .orderedSame }) else {
            errorMessage = "같은 제목의 사진이 이미 있어요"
            return false
        }
        guard library.photos.count < maxPhotoCount else {
            errorMessage = "사진 정보는 최대 \(maxPhotoCount)개까지 저장할 수 있어요"
            return false
        }
        let boundedTagsText = String(tagsText.prefix(1000))
        let tags = boundedTagsText.split(whereSeparator: { $0 == "," || $0 == ";" || $0 == "\n" }).map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        library.photos.append(PhotoItem(title: cleanTitle, album: cleanAlbum, tags: tags))
        return persist()
    }

    public var canUndoDelete: Bool { lastDeletedPhoto != nil }
    public var undoDeleteButtonTitle: String {
        guard let lastDeletedPhoto else { return "삭제 취소" }
        return "\(lastDeletedPhoto.title) 삭제 취소"
    }
    public var lastDeletedText: String {
        guard let lastDeletedPhoto else { return "삭제한 사진 없음" }
        return "\(lastDeletedPhoto.title) 사진을 삭제했어요"
    }

    @discardableResult
    public func delete(_ photo: PhotoItem) -> Bool {
        guard let index = library.photos.firstIndex(where: { $0.id == photo.id }) else { return false }
        let removed = library.photos.remove(at: index)
        guard persist() else {
            library.photos.insert(removed, at: min(index, library.photos.count))
            return false
        }
        lastDeletedPhoto = removed
        lastDeletedIndex = index
        return true
    }

    @discardableResult
    public func undoDelete() -> Bool {
        guard let photo = lastDeletedPhoto else { return false }
        guard !library.photos.contains(where: { $0.id == photo.id }) else { return false }
        guard library.photos.count < maxPhotoCount else {
            errorMessage = "사진 정보는 최대 \(maxPhotoCount)개까지 저장할 수 있어요"
            return false
        }
        guard !library.photos.contains(where: { $0.title.localizedCaseInsensitiveCompare(photo.title) == .orderedSame && $0.album.localizedCaseInsensitiveCompare(photo.album) == .orderedSame }) else {
            errorMessage = "같은 제목의 사진이 이미 있어요"
            return false
        }
        library.photos.insert(photo, at: min(lastDeletedIndex, library.photos.count))
        guard persist() else {
            library.photos.removeAll { $0.id == photo.id }
            return false
        }
        lastDeletedPhoto = nil
        return true
    }

    @discardableResult
    public func dismissUndoDelete() -> Bool {
        guard lastDeletedPhoto != nil else { return false }
        lastDeletedPhoto = nil
        return true
    }

    @discardableResult
    public func delete(title: String, album: String) -> Bool {
        let cleanTitle = String(title.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanAlbum = String(album.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines)
        guard let photo = library.photos.first(where: { $0.title == cleanTitle && $0.album == cleanAlbum }) else { return false }
        return delete(photo)
    }

    @discardableResult
    public func deleteAll() -> Int {
        let count = library.photos.count
        guard count > 0 else { return 0 }
        library.photos = []
        lastDeletedPhoto = nil
        return persist() ? count : 0
    }

    @discardableResult
    public func rename(_ photo: PhotoItem, to newTitle: String) -> Bool {
        let clean = String(String(newTitle.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(120))
        guard !clean.isEmpty else {
            errorMessage = "사진 제목을 입력해 주세요"
            return false
        }
        guard let index = library.photos.firstIndex(where: { $0.id == photo.id }) else { return false }
        guard library.photos[index].title != clean else { return false }
        guard !library.photos.contains(where: { $0.id != photo.id && $0.title.localizedCaseInsensitiveCompare(clean) == .orderedSame && $0.album == library.photos[index].album }) else {
            errorMessage = "같은 제목의 사진이 이미 있어요"
            return false
        }
        library.photos[index].title = clean
        return persist()
    }

    @discardableResult
    public func rename(title: String, album: String, to newTitle: String) -> Bool {
        let cleanTitle = String(String(title.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(120))
        let cleanAlbum = String(String(album.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard let photo = library.photos.first(where: { $0.title == cleanTitle && $0.album == cleanAlbum }) else { return false }
        return rename(photo, to: newTitle)
    }

    @discardableResult
    public func move(_ photo: PhotoItem, toAlbum newAlbum: String) -> Bool {
        let cleanAlbum = String(String(newAlbum.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard !cleanAlbum.isEmpty else {
            errorMessage = "옮길 앨범을 입력해 주세요"
            return false
        }
        guard let index = library.photos.firstIndex(where: { $0.id == photo.id }) else {
            errorMessage = "옮길 사진을 찾을 수 없어요"
            return false
        }
        guard library.photos[index].album.localizedCaseInsensitiveCompare(cleanAlbum) != .orderedSame else {
            errorMessage = "이미 그 앨범에 있어요"
            return false
        }
        guard !library.photos.contains(where: { $0.id != photo.id && $0.album.localizedCaseInsensitiveCompare(cleanAlbum) == .orderedSame && $0.title.localizedCaseInsensitiveCompare(library.photos[index].title) == .orderedSame }) else {
            errorMessage = "옮길 앨범에 같은 제목의 사진이 이미 있어요"
            return false
        }
        library.photos[index].album = cleanAlbum
        return persist()
    }

    public func photoCount(inAlbum album: String) -> Int {
        let cleanAlbum = String(String(album.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        return library.photos.filter { $0.album.localizedCaseInsensitiveCompare(cleanAlbum) == .orderedSame }.count
    }

    @discardableResult
    public func renameAlbum(from oldAlbum: String, to newAlbum: String) -> Int {
        let cleanOld = String(String(oldAlbum.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        let cleanNew = String(String(newAlbum.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard !cleanNew.isEmpty else {
            errorMessage = "새 앨범 이름을 입력해 주세요"
            return 0
        }
        let indices = library.photos.indices.filter { library.photos[$0].album.localizedCaseInsensitiveCompare(cleanOld) == .orderedSame }
        guard !indices.isEmpty else {
            errorMessage = "이름을 바꿀 앨범을 찾을 수 없어요"
            return 0
        }
        guard indices.contains(where: { library.photos[$0].album != cleanNew }) else {
            errorMessage = "이미 그 앨범 이름이에요"
            return 0
        }
        let renamingTitles = Set(indices.map { library.photos[$0].title.lowercased() })
        let indexSet = Set(indices)
        guard !library.photos.indices.contains(where: { !indexSet.contains($0) && library.photos[$0].album.localizedCaseInsensitiveCompare(cleanNew) == .orderedSame && renamingTitles.contains(library.photos[$0].title.lowercased()) }) else {
            errorMessage = "옮길 앨범에 같은 제목의 사진이 이미 있어요"
            return 0
        }
        let previousAlbums = indices.map { library.photos[$0].album }
        for index in indices {
            library.photos[index].album = cleanNew
        }
        guard persist() else {
            for (index, album) in zip(indices, previousAlbums) {
                library.photos[index].album = album
            }
            return 0
        }
        return indices.count
    }

    @discardableResult
    public func duplicate(_ photo: PhotoItem) -> Bool {
        guard let index = library.photos.firstIndex(where: { $0.id == photo.id }) else {
            errorMessage = "복제할 사진을 찾을 수 없어요"
            return false
        }
        guard library.photos.count < maxPhotoCount else {
            errorMessage = "사진 정보는 최대 \(maxPhotoCount)개까지 저장할 수 있어요"
            return false
        }
        let original = library.photos[index]
        let taken = Set(library.photos.filter { $0.album.localizedCaseInsensitiveCompare(original.album) == .orderedSame }.map { $0.title.lowercased() })
        var number = 1
        var title = ""
        while title.isEmpty {
            let suffix = number == 1 ? " 복사본" : " 복사본 \(number)"
            let candidate = String(original.title.prefix(max(1, 120 - suffix.count))) + suffix
            if !taken.contains(candidate.lowercased()) {
                title = candidate
            } else {
                number += 1
            }
        }
        library.photos.insert(PhotoItem(title: title, album: original.album, tags: original.tags, rating: original.rating), at: index + 1)
        return persist()
    }

    public func duplicateButtonTitle(for photo: PhotoItem) -> String {
        "\(photo.title) 복제"
    }

    @discardableResult
    public func togglePin(_ photo: PhotoItem) -> Bool {
        guard let index = library.photos.firstIndex(where: { $0.id == photo.id }) else {
            errorMessage = "고정할 사진을 찾을 수 없어요"
            return false
        }
        library.photos[index].isPinned.toggle()
        return persist()
    }

    public func pinButtonTitle(for photo: PhotoItem) -> String {
        photo.isPinned ? "\(photo.title) 고정 해제" : "\(photo.title) 고정"
    }

    @discardableResult
    public func toggleArchive(_ photo: PhotoItem) -> Bool {
        guard let index = library.photos.firstIndex(where: { $0.id == photo.id }) else {
            errorMessage = "보관할 사진을 찾을 수 없어요"
            return false
        }
        library.photos[index].isArchived.toggle()
        return persist()
    }

    public func archiveButtonTitle(for photo: PhotoItem) -> String {
        photo.isArchived ? "\(photo.title) 복원" : "\(photo.title) 보관"
    }

    @discardableResult
    public func setRating(_ photo: PhotoItem, rating: Int) -> Bool {
        guard let index = library.photos.firstIndex(where: { $0.id == photo.id }) else { return false }
        let clean = PhotoItem.normalizedRating(rating)
        let next = library.photos[index].rating == clean && clean != 0 ? 0 : clean
        guard library.photos[index].rating != next else { return false }
        library.photos[index].rating = next
        return persist()
    }

    private func persist() -> Bool {
        do {
            try store.save(library.photos)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "사진 목록을 저장할 수 없어요"
            return false
        }
    }
}

public struct PhotoLibraryManagerView: View {
    @ObservedObject private var model: PhotoLibraryModel
    @State private var title = ""
    @State private var album = ""
    @State private var tags = ""

    public init(model: PhotoLibraryModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("사진 제목", text: $title)
            TextField("앨범", text: $album)
            TextField("태그, 쉼표로 구분", text: $tags)
            Button(model.addButtonTitle(title: title, album: album)) {
                if model.add(title: title, album: album, tagsText: tags) {
                    title = ""
                    tags = ""
                }
            }
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            Text(model.photoCountText)
            Text(model.remainingPhotoText)
            Text(model.photoLimitText)
            Text(model.photoErrorText)
            Text(model.photoSummaryText)
            Text(model.photoFullSummaryText)
            if model.pinnedPhotoCount > 0 {
                Text(model.pinnedPhotoText)
            }
            if model.archivedPhotoCount > 0 {
                Text(model.activePhotoText)
                Text(model.archivedPhotoText)
            }
            if model.canUndoDelete {
                HStack {
                    Text(model.lastDeletedText)
                    Button(model.undoDeleteButtonTitle) { model.undoDelete() }
                        .accessibilityHint("방금 삭제한 사진을 원래 자리로 되돌립니다")
                    Button("닫기") { model.dismissUndoDelete() }
                        .accessibilityLabel("삭제 취소 안내 닫기")
                }
            }
            PhotoTopPicksView(library: model.library)
            PhotoAlbumRenameView(model: model)
            PhotoLibraryView(library: model.library, onRatingChange: { photo, star in model.setRating(photo, rating: star) }, onDuplicate: { photo in model.duplicate(photo) }, onTogglePin: { photo in model.togglePin(photo) }, onToggleArchive: { photo in model.toggleArchive(photo) }, onDelete: { photo in model.delete(photo) })
        }
    }
}
