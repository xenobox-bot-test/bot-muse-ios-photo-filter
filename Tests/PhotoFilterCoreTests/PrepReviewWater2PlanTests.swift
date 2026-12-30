import XCTest
@testable import PhotoFilterCore

final class PrepReviewWater2PlanTests: XCTestCase {
    func testLakePlanRemaining() throws {
        var plan = AlbumLakePlan(albumTitle: "호수")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testRiverPlanAlreadyDone() throws {
        var plan = AlbumRiverPlan(albumTitle: "강")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[1].id))
    }
    func testIslandPlanProgress() throws {
        var plan = AlbumIslandPlan(albumTitle: "섬")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
}
