import XCTest
@testable import PhotoFilterCore

final class PrepReviewSky2PlanTests: XCTestCase {
    func testStarPlanRoundtrip() throws {
        var plan = AlbumStarPlan(albumTitle: "별")
        try plan.addSuggested()
        let data = try plan.encoded()
        XCTAssertEqual(try AlbumStarPlan.decoded(from: data), plan)
    }
    func testMoonPlanDuplicateSuggestedIdempotent() throws {
        var plan = AlbumMoonPlan(albumTitle: "달")
        try plan.addSuggested(); try plan.addSuggested()
        XCTAssertEqual(plan.items.count, 3)
    }
    func testCloudPlanEmptyItemsProgress() {
        XCTAssertEqual(AlbumCloudPlan(albumTitle: "구름").progressText, "0/0")
    }
}
