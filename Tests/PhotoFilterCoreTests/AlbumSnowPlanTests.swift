import XCTest
@testable import PhotoFilterCore

final class AlbumSnowPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumSnowPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumSnowPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumSnowPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumSnowPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumSnowPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumSnowPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumSnowPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumSnowPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumSnowPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumSnowPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumSnowPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumSnowPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumSnowPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumSnowPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumSnowPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
