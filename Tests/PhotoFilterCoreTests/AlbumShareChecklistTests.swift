import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumShareChecklistTests: XCTestCase {
    func testReadinessRequiresChecksRatingAndTags() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("share.json")
        let model = AlbumShareChecklistModel(store: AlbumShareChecklistStore(fileURL: url))
        XCTAssertFalse(model.add(album: "  ", minimumRating: 0))
        XCTAssertTrue(model.add(album: "여행", minimumRating: 4))
        XCTAssertFalse(model.add(album: "여행", minimumRating: 0))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "여행", tags: ["바다"], rating: 5),
            PhotoItem(title: "둘", album: "여행", tags: [], rating: 3),
            PhotoItem(title: "보관", album: "여행", tags: [], rating: 0, isArchived: true)
        ])
        var readiness = model.checklists[0].readiness(in: library)
        XCTAssertEqual(readiness.photoCount, 2)
        XCTAssertEqual(readiness.belowRatingCount, 1)
        XCTAssertEqual(readiness.untaggedCount, 1)
        XCTAssertFalse(readiness.isReady)
        for check in AlbumShareCheck.allCases {
            XCTAssertTrue(model.toggle(model.checklists[0].id, check: check))
        }
        let readyLibrary = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "여행", tags: ["바다"], rating: 5),
            PhotoItem(title: "둘", album: "여행", tags: ["산"], rating: 4)
        ])
        readiness = model.checklists[0].readiness(in: readyLibrary)
        XCTAssertTrue(readiness.isReady)
        let reloaded = AlbumShareChecklistModel(store: AlbumShareChecklistStore(fileURL: url))
        XCTAssertEqual(reloaded.checklists[0].completedChecks.count, 3)
        XCTAssertTrue(model.toggle(model.checklists[0].id, check: .privacy))
        XCTAssertEqual(model.checklists[0].completedChecks.count, 2)
    }
}
