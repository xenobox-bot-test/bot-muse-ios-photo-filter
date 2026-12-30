import XCTest
@testable import PhotoFilterCore

@MainActor
final class PrepPlanDuplicateIDTests: XCTestCase {
    private func url(_ name: String) -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent(name)
    }

    func testStoresDropSecondItemWithSameID() throws {
        let id = UUID()
        let goalStore = AlbumGoalStore(fileURL: url("goals.json"))
        try goalStore.save([
            AlbumGoal(id: id, album: "여행", targetPhotoCount: 3, dueAt: Date()),
            AlbumGoal(id: id, album: "가족", targetPhotoCount: 3, dueAt: Date())
        ])
        XCTAssertEqual(try goalStore.load().map(\.album), ["여행"])

        let checklistStore = AlbumShareChecklistStore(fileURL: url("checklists.json"))
        try checklistStore.save([
            AlbumShareChecklist(id: id, album: "여행"),
            AlbumShareChecklist(id: id, album: "가족")
        ])
        XCTAssertEqual(try checklistStore.load().map(\.album), ["여행"])

        let slideshowStore = AlbumSlideshowPlanStore(fileURL: url("slideshows.json"))
        try slideshowStore.save([
            AlbumSlideshowPlan(id: id, name: "첫 쇼", album: "여행"),
            AlbumSlideshowPlan(id: id, name: "둘째 쇼", album: "가족")
        ])
        XCTAssertEqual(try slideshowStore.load().map(\.name), ["첫 쇼"])

        let backupStore = PhotoBackupPlanStore(fileURL: url("backups.json"))
        try backupStore.save([
            PhotoBackupPlan(id: id, album: "여행", destination: .cloud, frequency: .weekly),
            PhotoBackupPlan(id: id, album: "여행", destination: .computer, frequency: .weekly)
        ])
        XCTAssertEqual(try backupStore.load().map(\.destination), [.cloud])

        let reviewStore = PhotoReviewStore(fileURL: url("reviews.json"))
        let firstPhotoID = UUID()
        try reviewStore.save([
            PhotoReviewItem(id: id, photoID: firstPhotoID, dueAt: Date()),
            PhotoReviewItem(id: id, photoID: UUID(), dueAt: Date())
        ])
        XCTAssertEqual(try reviewStore.load().map(\.photoID), [firstPhotoID])
    }

    func testCleanupRecordReviewedCapsHugeCount() {
        let model = PhotoCleanupPlanModel(store: PhotoCleanupPlanStore(fileURL: url("cleanup.json")))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "여행", rating: 1),
            PhotoItem(title: "둘", album: "여행", rating: 2)
        ])
        XCTAssertTrue(model.add(album: "여행", maximumRating: 2, targetCount: 10, dueDate: Date(), in: library))
        XCTAssertTrue(model.start(model.plans[0].id))
        XCTAssertTrue(model.recordReviewed(model.plans[0].id, count: Int.max, in: library))
        XCTAssertEqual(model.plans[0].reviewedCount, 2)
        XCTAssertEqual(model.plans[0].remainingCount(in: library), 0)
    }
}
