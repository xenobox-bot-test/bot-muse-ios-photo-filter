import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoReviewQueueTests: XCTestCase {
    func testQueuePersistsDecisionAndOverdue() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("reviews.json")
        let model = PhotoReviewModel(store: PhotoReviewStore(fileURL: url))
        let photoID = UUID()
        let now = Date(timeIntervalSince1970: 1000)
        XCTAssertTrue(model.enqueue(photoID: photoID, dueAt: now.addingTimeInterval(-10), note: "  흔들림 확인  "))
        XCTAssertFalse(model.enqueue(photoID: photoID, dueAt: now))
        XCTAssertEqual(model.overdueCount(at: now), 1)
        XCTAssertEqual(model.items.first?.note, "흔들림 확인")
        XCTAssertTrue(model.decide(model.items[0].id, decision: .keep, at: now))
        XCTAssertEqual(model.pendingCount, 0)
        let reloaded = PhotoReviewModel(store: PhotoReviewStore(fileURL: url))
        XCTAssertEqual(reloaded.items.first?.decision, .keep)
        XCTAssertTrue(reloaded.removeCompleted())
        XCTAssertTrue(reloaded.items.isEmpty)
    }

    func testMissingItemReportsError() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("reviews.json")
        let model = PhotoReviewModel(store: PhotoReviewStore(fileURL: url))
        XCTAssertFalse(model.decide(UUID(), decision: .archive))
        XCTAssertNotNil(model.errorMessage)
    }
}
