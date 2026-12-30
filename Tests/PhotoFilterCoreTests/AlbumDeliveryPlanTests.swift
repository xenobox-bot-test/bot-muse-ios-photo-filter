import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumDeliveryPlanTests: XCTestCase {
    func testDeliveryFlowAndPersistence() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("delivery.json")
        let model = AlbumDeliveryPlanModel(store: AlbumDeliveryPlanStore(fileURL: url))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "여행", rating: 5),
            PhotoItem(title: "둘", album: "여행", rating: 2),
            PhotoItem(title: "보관", album: "여행", rating: 5, isArchived: true)
        ])
        XCTAssertFalse(model.add(album: "여행", recipientName: " ", format: .edited, minimumRating: 0, dueAt: Date(), in: library))
        XCTAssertFalse(model.add(album: "없는 앨범", recipientName: "민준", format: .edited, minimumRating: 0, dueAt: Date(), in: library))
        XCTAssertTrue(model.add(album: "여행", recipientName: "민준", format: .both, minimumRating: 4, dueAt: Date().addingTimeInterval(86400), in: library))
        XCTAssertEqual(model.plans[0].deliverablePhotos(in: library).count, 1)
        XCTAssertFalse(model.markSent(model.plans[0].id))
        XCTAssertTrue(model.markReady(model.plans[0].id, in: library))
        XCTAssertTrue(model.markSent(model.plans[0].id, at: Date()))
        XCTAssertFalse(model.plans[0].isOverdue(at: Date().addingTimeInterval(999999)))
        let reloaded = AlbumDeliveryPlanModel(store: AlbumDeliveryPlanStore(fileURL: url))
        XCTAssertEqual(reloaded.plans[0].status, .sent)
        XCTAssertNotNil(reloaded.plans[0].sentAt)
    }
}
