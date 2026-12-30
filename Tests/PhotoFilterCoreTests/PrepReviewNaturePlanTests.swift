import XCTest
@testable import PhotoFilterCore

final class PrepReviewNaturePlanTests: XCTestCase {
    func testRiverPlanRemoveAndCompleteAll() throws {
        var plan = AlbumRiverPlan(albumTitle: "강")
        try plan.addSuggested()
        let first = try XCTUnwrap(plan.items.first)
        try plan.remove(id: first.id)
        XCTAssertEqual(plan.items.count, 2)
        for item in plan.items { try plan.complete(id: item.id) }
        XCTAssertTrue(plan.isComplete)
        XCTAssertEqual(plan.progressText, "2/2")
        XCTAssertTrue(plan.remainingTitles.isEmpty)
    }
    func testLakePlanRoundtripKeepsDoneState() throws {
        var plan = AlbumLakePlan(albumTitle: "호수")
        try plan.add("반영")
        let item = try XCTUnwrap(plan.items.first)
        try plan.complete(id: item.id)
        let restored = try AlbumLakePlan.decoded(plan.encoded())
        XCTAssertEqual(restored, plan)
        XCTAssertTrue(restored.isComplete)
    }
    func testValleyPlanRejectsBlankItemAndMissingRemoval() {
        var plan = AlbumValleyPlan(albumTitle: "계곡")
        XCTAssertThrowsError(try plan.add("  ")) { XCTAssertEqual($0 as? AlbumValleyPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumValleyPlanError, .missingItem) }
        XCTAssertFalse(plan.isComplete)
    }
}
