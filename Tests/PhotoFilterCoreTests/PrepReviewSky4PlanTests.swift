import XCTest
@testable import PhotoFilterCore

final class PrepReviewSky4PlanTests: XCTestCase {
    func testStarPlanProgress() throws {
        var plan = AlbumStarPlan(albumTitle: "별")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testMoonPlanRemaining() throws {
        var plan = AlbumMoonPlan(albumTitle: "달")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testCloudPlanAlreadyDone() throws {
        var plan = AlbumCloudPlan(albumTitle: "구름")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
