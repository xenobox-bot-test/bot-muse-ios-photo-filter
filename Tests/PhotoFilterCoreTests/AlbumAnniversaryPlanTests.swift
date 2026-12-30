import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumAnniversaryPlanTests: XCTestCase {
    func testCleanupFlowAndPersistence() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("cleanup.json")
        let model = AlbumAnniversaryPlanModel(store: AlbumAnniversaryPlanStore(fileURL: url))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "여행", rating: 1),
            PhotoItem(title: "둘", album: "여행", rating: 2),
            PhotoItem(title: "셋", album: "여행", rating: 0, isPinned: true),
            PhotoItem(title: "넷", album: "여행", rating: 5),
            PhotoItem(title: "다섯", album: "여행", rating: 0, isArchived: true)
        ])
        XCTAssertFalse(model.add(album: " ", maximumRating: 2, targetCount: 10, dueDate: Date(), in: library))
        XCTAssertTrue(model.add(album: "여행", maximumRating: 2, targetCount: 10, dueDate: Date().addingTimeInterval(86400), in: library))
        XCTAssertEqual(model.plans[0].candidatePhotos(in: library).map(\.title), ["하나", "둘"])
        XCTAssertTrue(model.plans[0].isDueSoon())
        XCTAssertFalse(model.recordReviewed(model.plans[0].id, count: 1, in: library))
        XCTAssertTrue(model.start(model.plans[0].id))
        XCTAssertFalse(model.complete(model.plans[0].id, in: library))
        XCTAssertTrue(model.recordReviewed(model.plans[0].id, count: 5, in: library))
        XCTAssertEqual(model.plans[0].reviewedCount, 2)
        XCTAssertEqual(model.plans[0].remainingCount(in: library), 0)
        XCTAssertTrue(model.complete(model.plans[0].id, in: library))
        let reloaded = AlbumAnniversaryPlanModel(store: AlbumAnniversaryPlanStore(fileURL: url))
        XCTAssertEqual(reloaded.plans[0].status, .completed)
        XCTAssertNotNil(reloaded.plans[0].completedAt)
    }
}
