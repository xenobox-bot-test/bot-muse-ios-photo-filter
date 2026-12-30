import XCTest
@testable import PhotoFilterCore

@MainActor
final class PrepPlanCapacityTests: XCTestCase {
    private func url(_ name: String) -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent(name)
    }

    func testAddAtCapacityFailsInsteadOfSilentlyDroppingNewPlan() throws {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "좋은 사진", album: "여행", rating: 5),
            PhotoItem(title: "낮은 사진", album: "여행", rating: 1)
        ])
        let future = Date().addingTimeInterval(86400)

        let goalStore = AlbumGoalStore(fileURL: url("goals.json"))
        try goalStore.save((0..<100).map { AlbumGoal(album: "앨범\($0)", targetPhotoCount: 3, dueAt: future) })
        let goalModel = AlbumGoalModel(store: goalStore)
        XCTAssertFalse(goalModel.add(album: "새 앨범", targetPhotoCount: 3, minimumAverageRating: 0, dueAt: future))
        XCTAssertEqual(goalModel.goals.count, 100)
        XCTAssertNotNil(goalModel.errorMessage)

        let checklistStore = AlbumShareChecklistStore(fileURL: url("checklists.json"))
        try checklistStore.save((0..<100).map { AlbumShareChecklist(album: "앨범\($0)") })
        let checklistModel = AlbumShareChecklistModel(store: checklistStore)
        XCTAssertFalse(checklistModel.add(album: "새 앨범", minimumRating: 0))
        XCTAssertEqual(checklistModel.checklists.count, 100)
        XCTAssertNotNil(checklistModel.errorMessage)

        let backupStore = PhotoBackupPlanStore(fileURL: url("backups.json"))
        try backupStore.save((0..<100).map { PhotoBackupPlan(album: "앨범\($0)", destination: .cloud, frequency: .weekly) })
        let backupModel = PhotoBackupPlanModel(store: backupStore)
        XCTAssertFalse(backupModel.add(album: "새 앨범", destination: .cloud, frequency: .weekly, includeArchived: false))
        XCTAssertEqual(backupModel.plans.count, 100)
        XCTAssertNotNil(backupModel.errorMessage)

        let slideshowStore = AlbumSlideshowPlanStore(fileURL: url("slideshows.json"))
        try slideshowStore.save((0..<100).map { AlbumSlideshowPlan(name: "쇼\($0)", album: "여행") })
        let slideshowModel = AlbumSlideshowPlanModel(store: slideshowStore)
        XCTAssertFalse(slideshowModel.add(name: "새 쇼", album: "여행", secondsPerPhoto: 4, transition: .fade, order: .pinnedFirst, minimumRating: 0, in: library))
        XCTAssertEqual(slideshowModel.plans.count, 100)
        XCTAssertNotNil(slideshowModel.errorMessage)

        let deliveryStore = AlbumDeliveryPlanStore(fileURL: url("deliveries.json"))
        try deliveryStore.save((0..<100).map { AlbumDeliveryPlan(album: "여행", recipientName: "사람\($0)", format: .original, dueAt: future) })
        let deliveryModel = AlbumDeliveryPlanModel(store: deliveryStore)
        XCTAssertFalse(deliveryModel.add(album: "여행", recipientName: "새 사람", format: .original, minimumRating: 0, dueAt: future, in: library))
        XCTAssertEqual(deliveryModel.plans.count, 100)
        XCTAssertNotNil(deliveryModel.errorMessage)

        let archiveStore = AlbumArchivePlanStore(fileURL: url("archives.json"))
        try archiveStore.save((0..<100).map { _ in AlbumArchivePlan(album: "여행", reviewAt: future) })
        let archiveModel = AlbumArchivePlanModel(store: archiveStore)
        XCTAssertFalse(archiveModel.add(album: "여행", maximumRating: 2, includePinned: false, reviewAt: future, in: library))
        XCTAssertEqual(archiveModel.plans.count, 100)
        XCTAssertNotNil(archiveModel.errorMessage)

        let exhibitionStore = AlbumExhibitionPlanStore(fileURL: url("exhibitions.json"))
        try exhibitionStore.save((0..<100).map { AlbumExhibitionPlan(album: "여행", venue: "장소\($0)", opensAt: future) })
        let exhibitionModel = AlbumExhibitionPlanModel(store: exhibitionStore)
        XCTAssertFalse(exhibitionModel.add(album: "여행", venue: "새 장소", maximumPhotos: 12, minimumRating: 0, opensAt: future, in: library))
        XCTAssertEqual(exhibitionModel.plans.count, 100)
        XCTAssertNotNil(exhibitionModel.errorMessage)

        let contestStore = AlbumContestEntryStore(fileURL: url("contests.json"))
        try contestStore.save((0..<100).map { AlbumContestEntry(album: "여행", contestName: "공모\($0)", deadline: future) })
        let contestModel = AlbumContestEntryModel(store: contestStore)
        XCTAssertFalse(contestModel.add(album: "여행", contestName: "새 공모", maximumEntries: 3, minimumRating: 0, deadline: future, in: library))
        XCTAssertEqual(contestModel.entries.count, 100)
        XCTAssertNotNil(contestModel.errorMessage)

        let giftStore = PhotoGiftPlanStore(fileURL: url("gifts.json"))
        try giftStore.save((0..<100).map { PhotoGiftPlan(album: "여행", recipient: "사람\($0)", occasion: "기념일", giftDate: future) })
        let giftModel = PhotoGiftPlanModel(store: giftStore)
        XCTAssertFalse(giftModel.add(album: "여행", recipient: "새 사람", occasion: "기념일", maximumPhotos: 10, minimumRating: 0, giftDate: future, in: library))
        XCTAssertEqual(giftModel.plans.count, 100)
        XCTAssertNotNil(giftModel.errorMessage)

        let cleanupStore = PhotoCleanupPlanStore(fileURL: url("cleanups.json"))
        try cleanupStore.save((0..<100).map { _ in PhotoCleanupPlan(album: "여행", dueDate: future) })
        let cleanupModel = PhotoCleanupPlanModel(store: cleanupStore)
        XCTAssertFalse(cleanupModel.add(album: "여행", maximumRating: 2, targetCount: 10, dueDate: future, in: library))
        XCTAssertEqual(cleanupModel.plans.count, 100)
        XCTAssertNotNil(cleanupModel.errorMessage)
    }
}
