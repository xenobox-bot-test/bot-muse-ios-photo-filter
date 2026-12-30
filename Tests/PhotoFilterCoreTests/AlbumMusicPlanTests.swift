import XCTest
@testable import PhotoFilterCore

final class AlbumMusicPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumMusicPlan(albumTitle: " 음악 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumMusicPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumMusicPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumMusicPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumMusicPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumMusicPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumMusicPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumMusicPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumMusicPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumMusicPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumMusicPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumMusicPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumMusicPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumMusicPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumMusicPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
