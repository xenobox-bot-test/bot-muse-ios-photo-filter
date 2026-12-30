import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoGiftPlanTests: XCTestCase {
    func testGiftFlowAndPersistence() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("gift.json")
        let model = PhotoGiftPlanModel(store: PhotoGiftPlanStore(fileURL: url))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "가족", rating: 5),
            PhotoItem(title: "둘", album: "가족", rating: 4, isPinned: true),
            PhotoItem(title: "셋", album: "가족", rating: 4),
            PhotoItem(title: "넷", album: "가족", rating: 1)
        ])
        XCTAssertFalse(model.add(album: "가족", recipient: " ", occasion: "생일", maximumPhotos: 3, minimumRating: 4, giftDate: Date(), in: library))
        XCTAssertTrue(model.add(album: "가족", recipient: "엄마", occasion: "생일", maximumPhotos: 2, minimumRating: 4, giftDate: Date().addingTimeInterval(86400), in: library))
        XCTAssertEqual(model.plans[0].selectedPhotos(in: library).map(\.title), ["둘", "하나"])
        XCTAssertTrue(model.plans[0].isGiftDateSoon())
        XCTAssertFalse(model.markReady(model.plans[0].id, in: library))
        XCTAssertFalse(model.markGiven(model.plans[0].id))
        XCTAssertTrue(model.add(album: "가족", recipient: "아빠", occasion: "기념일", maximumPhotos: 3, minimumRating: 4, giftDate: Date().addingTimeInterval(86400), in: library))
        XCTAssertTrue(model.markReady(model.plans[1].id, in: library))
        XCTAssertTrue(model.markGiven(model.plans[1].id))
        let reloaded = PhotoGiftPlanModel(store: PhotoGiftPlanStore(fileURL: url))
        XCTAssertEqual(reloaded.plans[1].status, .given)
        XCTAssertNotNil(reloaded.plans[1].givenAt)
    }
}
