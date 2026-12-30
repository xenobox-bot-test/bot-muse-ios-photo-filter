import XCTest
@testable import PhotoFilterCore

final class AlbumDesertPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumDesertPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumDesertPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumDesertPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumDesertPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumDesertPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumDesertPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumDesertPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumDesertPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumDesertPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumDesertPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumDesertPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumDesertPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumDesertPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumDesertPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumDesertPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
