import XCTest
@testable import PhotoFilterCore

final class PrepReviewSeason2PlanTests: XCTestCase {
    func testRiverPlanProgress() throws {
        var plan = AlbumRiverPlan(albumTitle: "강")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testSnowPlanRemaining() throws {
        var plan = AlbumSnowPlan(albumTitle: "눈")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testRainPlanAlreadyDone() throws {
        var plan = AlbumRainPlan(albumTitle: "비")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
