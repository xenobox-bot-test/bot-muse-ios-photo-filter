import XCTest
@testable import PhotoFilterCore

final class PrepPlanStoreNormalizationTests: XCTestCase {
    private func write(_ json: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("plans.json")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(json.utf8).write(to: url)
        return url
    }

    func testContestEntryClampsStoredCounts() throws {
        let id = UUID()
        let url = try write("""
        [{"id":"\(id.uuidString)","album":" 여행 ","contestName":" 공모전 ","maximumEntries":-3,"minimumRating":99,"deadline":0,"status":"draft"}]
        """)
        let entries = try AlbumContestEntryStore(fileURL: url).load()
        XCTAssertEqual(entries.count, 1)
        XCTAssertEqual(entries[0].album, "여행")
        XCTAssertEqual(entries[0].maximumEntries, 1)
        XCTAssertEqual(entries[0].minimumRating, 5)
        let library = PhotoLibrary(photos: [PhotoItem(title: "하나", album: "여행", rating: 5)])
        XCTAssertEqual(entries[0].selectedPhotos(in: library).count, 1)
    }

    func testCleanupPlanClampsStoredCountsAndDropsBlankAlbum() throws {
        let url = try write("""
        [{"id":"\(UUID().uuidString)","album":"여행","maximumRating":-1,"targetCount":-10,"reviewedCount":-2,"dueDate":0,"status":"planned"},
         {"id":"\(UUID().uuidString)","album":"   ","maximumRating":2,"targetCount":10,"reviewedCount":0,"dueDate":0,"status":"planned"}]
        """)
        let plans = try PhotoCleanupPlanStore(fileURL: url).load()
        XCTAssertEqual(plans.count, 1)
        XCTAssertEqual(plans[0].maximumRating, 0)
        XCTAssertEqual(plans[0].targetCount, 1)
        XCTAssertEqual(plans[0].reviewedCount, 0)
    }

    func testAlbumGoalClampsStoredTargetAndRating() throws {
        let url = try write("""
        [{"id":"\(UUID().uuidString)","album":"여행","targetPhotoCount":0,"minimumAverageRating":99,"dueAt":0,"isCompleted":false}]
        """)
        let goals = try AlbumGoalStore(fileURL: url).load()
        XCTAssertEqual(goals[0].targetPhotoCount, 1)
        XCTAssertEqual(goals[0].minimumAverageRating, 5)
        XCTAssertEqual(goals[0].progress(in: PhotoLibrary()).fraction, 0)
    }

    func testStoryDraftDeduplicatesStoredPhotoIDs() throws {
        let photoID = UUID()
        let url = try write("""
        [{"id":"\(UUID().uuidString)","title":" 이야기 ","introduction":" 소개 ","photoIDs":["\(photoID.uuidString)","\(photoID.uuidString)"],"isPublished":false,"updatedAt":0}]
        """)
        let drafts = try PhotoStoryStore(fileURL: url).load()
        XCTAssertEqual(drafts[0].title, "이야기")
        XCTAssertEqual(drafts[0].photoIDs, [photoID])
    }

    func testShareChecklistDeduplicatesStoredChecks() throws {
        let url = try write("""
        [{"id":"\(UUID().uuidString)","album":"여행","minimumRating":-4,"completedChecks":["tags","tags","captions"],"updatedAt":0}]
        """)
        let checklists = try AlbumShareChecklistStore(fileURL: url).load()
        XCTAssertEqual(checklists[0].minimumRating, 0)
        XCTAssertEqual(checklists[0].completedChecks, [.captions, .tags])
    }
}
