import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumArchivePlanTests: XCTestCase {
    func testArchiveFlowAndPersistence() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("archive.json")
        let model = AlbumArchivePlanModel(store: AlbumArchivePlanStore(fileURL: url))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "낮음", album: "여행", rating: 1),
            PhotoItem(title: "고정", album: "여행", rating: 1, isPinned: true),
            PhotoItem(title: "높음", album: "여행", rating: 5),
            PhotoItem(title: "보관됨", album: "여행", rating: 0, isArchived: true)
        ])
        XCTAssertFalse(model.add(album: " ", maximumRating: 2, includePinned: false, reviewAt: Date(), in: library))
        XCTAssertFalse(model.add(album: "없는 앨범", maximumRating: 2, includePinned: false, reviewAt: Date(), in: library))
        XCTAssertTrue(model.add(album: "여행", maximumRating: 2, includePinned: false, reviewAt: Date().addingTimeInterval(86400), in: library))
        XCTAssertEqual(model.plans[0].candidates(in: library).map(\.title), ["낮음"])
        XCTAssertFalse(model.restore(model.plans[0].id))
        XCTAssertTrue(model.activate(model.plans[0].id, in: library))
        XCTAssertTrue(model.plans[0].isReviewDue(at: Date().addingTimeInterval(90000)))
        XCTAssertTrue(model.restore(model.plans[0].id))
        let reloaded = AlbumArchivePlanModel(store: AlbumArchivePlanStore(fileURL: url))
        XCTAssertEqual(reloaded.plans[0].status, .restored)
        XCTAssertNotNil(reloaded.plans[0].activatedAt)
    }
}
