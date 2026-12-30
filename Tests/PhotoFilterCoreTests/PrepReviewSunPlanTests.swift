import XCTest
@testable import PhotoFilterCore

final class PrepReviewSunPlanTests: XCTestCase {
    func testSunsetPlanRemainingAfterComplete() throws {
        var plan = AlbumSunsetPlan(albumTitle: "노을")
        try plan.addSuggested()
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testSunrisePlanDecodedEmptyItems() throws {
        let plan = AlbumSunrisePlan(albumTitle: "일출", items: [AlbumSunrisePlanItem(title: " ")])
        XCTAssertTrue(plan.items.isEmpty)
        XCTAssertFalse(plan.isComplete)
        XCTAssertEqual(try AlbumSunrisePlan.decoded(plan.encoded()), plan)
    }
    func testIslandPlanRemoveMissingThrows() {
        var plan = AlbumIslandPlan(albumTitle: "섬")
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumIslandPlanError, .missingItem) }
    }
}
