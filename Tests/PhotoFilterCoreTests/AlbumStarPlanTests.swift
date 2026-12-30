import XCTest
@testable import PhotoFilterCore

final class AlbumStarPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumStarPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumStarPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumStarPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumStarPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumStarPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumStarPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumStarPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumStarPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumStarPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumStarPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumStarPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumStarPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumStarPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumStarPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumStarPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
