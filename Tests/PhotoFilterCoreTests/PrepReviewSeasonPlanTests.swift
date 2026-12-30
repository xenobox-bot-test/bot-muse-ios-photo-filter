import XCTest
@testable import PhotoFilterCore

final class PrepReviewSeasonPlanTests: XCTestCase {
    func testSnowPlanProgressAfterOne() throws {
        var plan = AlbumSnowPlan(albumTitle: "눈")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertFalse(plan.isComplete)
    }
    func testRainPlanRemoveMissingThrows() {
        var plan = AlbumRainPlan(albumTitle: "비")
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumRainPlanError, .missingItem) }
    }
    func testWindPlanSuggestedCount() {
        XCTAssertEqual(AlbumWindPlan.suggestedTitles.count, 3)
    }
}
