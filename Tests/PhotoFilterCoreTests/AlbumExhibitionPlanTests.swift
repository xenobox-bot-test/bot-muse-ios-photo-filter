import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumExhibitionPlanTests: XCTestCase {
    func testExhibitionFlowAndPersistence() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("exhibition.json")
        let model = AlbumExhibitionPlanModel(store: AlbumExhibitionPlanStore(fileURL: url))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "여행", rating: 5),
            PhotoItem(title: "둘", album: "여행", rating: 4, isPinned: true),
            PhotoItem(title: "셋", album: "여행", rating: 4),
            PhotoItem(title: "넷", album: "여행", rating: 2)
        ])
        XCTAssertFalse(model.add(album: "여행", venue: " ", maximumPhotos: 2, minimumRating: 4, opensAt: Date(), in: library))
        XCTAssertTrue(model.add(album: "여행", venue: "동네 카페", maximumPhotos: 2, minimumRating: 4, opensAt: Date().addingTimeInterval(86400), in: library))
        XCTAssertEqual(model.plans[0].selectedPhotos(in: library).map(\.title), ["둘", "하나"])
        XCTAssertFalse(model.confirm(model.plans[0].id, in: library))
        XCTAssertTrue(model.add(album: "여행", venue: "도서관", maximumPhotos: 3, minimumRating: 4, opensAt: Date().addingTimeInterval(86400), in: library))
        XCTAssertTrue(model.confirm(model.plans[1].id, in: library))
        XCTAssertTrue(model.plans[1].isOpeningSoon())
        XCTAssertTrue(model.markHeld(model.plans[1].id))
        let reloaded = AlbumExhibitionPlanModel(store: AlbumExhibitionPlanStore(fileURL: url))
        XCTAssertEqual(reloaded.plans[1].status, .held)
        XCTAssertNotNil(reloaded.plans[1].heldAt)
    }
}
