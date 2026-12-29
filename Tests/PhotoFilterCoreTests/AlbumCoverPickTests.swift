import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumCoverPickTests: XCTestCase {
    private func makeStore() -> AlbumCoverPickStore {
        AlbumCoverPickStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("album-covers.json"))
    }

    func testAutomaticCoverPrefersPinnedThenRating() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "가 사진", album: "여행", rating: 5),
            PhotoItem(title: "나 사진", album: "여행", rating: 3, isPinned: true),
            PhotoItem(title: "보관 사진", album: "여행", rating: 5, isArchived: true),
            PhotoItem(title: "도시 사진", album: "도시", rating: 1)
        ])
        let model = AlbumCoverPickModel(store: makeStore())
        XCTAssertEqual(model.coverPhoto(for: "여행", in: library)?.title, "나 사진")
        XCTAssertTrue(model.coverSummaryText(for: "여행", in: library).contains("자동 대표 사진"))
        XCTAssertNil(model.coverPhoto(for: "없는 앨범", in: library))
    }

    func testSetCoverValidationReplaceClearAndPersistence() throws {
        let first = PhotoItem(title: "첫 사진", album: "여행", rating: 5)
        let second = PhotoItem(title: "둘째 사진", album: "여행", rating: 1)
        let other = PhotoItem(title: "도시 사진", album: "도시", rating: 5)
        let archived = PhotoItem(title: "보관 사진", album: "여행", isArchived: true)
        let library = PhotoLibrary(photos: [first, second, other, archived])
        let store = makeStore()
        let model = AlbumCoverPickModel(store: store)
        XCTAssertFalse(model.setCover(album: "여행", photoID: other.id, in: library))
        XCTAssertFalse(model.setCover(album: "여행", photoID: archived.id, in: library))
        XCTAssertTrue(model.setCover(album: " 여행 ", photoID: second.id, in: library))
        XCTAssertEqual(model.coverPhoto(for: "여행", in: library)?.id, second.id)
        XCTAssertTrue(model.setCover(album: "여행", photoID: first.id, in: library))
        XCTAssertEqual(model.picks.count, 1)
        let reloaded = AlbumCoverPickModel(store: store)
        XCTAssertEqual(reloaded.coverPhoto(for: "여행", in: library)?.id, first.id)
        XCTAssertTrue(reloaded.clearCover(album: "여행"))
        XCTAssertFalse(reloaded.clearCover(album: "여행"))
    }

    func testStalePickFallsBackAndPrunes() {
        let kept = PhotoItem(title: "남은 사진", album: "여행", rating: 4)
        let moved = PhotoItem(title: "옮긴 사진", album: "도시", rating: 5)
        let library = PhotoLibrary(photos: [kept, moved])
        let model = AlbumCoverPickModel(store: makeStore())
        XCTAssertTrue(model.setCover(album: "도시", photoID: moved.id, in: library))
        let changed = PhotoLibrary(photos: [kept, PhotoItem(id: moved.id, title: moved.title, album: "여행", rating: 5)])
        XCTAssertEqual(model.stalePickCount(in: changed), 1)
        XCTAssertEqual(model.coverPhoto(for: "도시", in: changed), nil)
        XCTAssertTrue(model.pruneStalePicks(in: changed))
        XCTAssertEqual(model.picks.count, 0)
        XCTAssertFalse(model.pruneStalePicks(in: changed))
    }

    func testCorruptStoreAndLegacyDecoding() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        let model = AlbumCoverPickModel(store: store)
        XCTAssertTrue(model.picks.isEmpty)
        XCTAssertNotNil(model.errorMessage)
        let photoID = UUID()
        let json = ##"[{"album":"여행","photoID":"\##(photoID.uuidString)"}]"##
        let picks = try JSONDecoder().decode([AlbumCoverPick].self, from: Data(json.utf8))
        XCTAssertEqual(picks.first?.photoID, photoID)
        XCTAssertEqual(picks.first?.updatedAt, Date(timeIntervalSince1970: 0))
    }
}
