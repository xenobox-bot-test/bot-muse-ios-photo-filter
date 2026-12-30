import XCTest
@testable import PhotoFilterCore

final class PrepReviewSun3PlanTests: XCTestCase {
    func testSunsetPlanRemaining() throws {
        var plan = AlbumSunsetPlan(albumTitle: "노을")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testSunrisePlanProgress() throws {
        var plan = AlbumSunrisePlan(albumTitle: "일출")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testStarPlanAlreadyDone() throws {
        var plan = AlbumStarPlan(albumTitle: "별")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
