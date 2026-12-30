import XCTest
@testable import PhotoFilterCore

final class PrepReviewLand4PlanTests: XCTestCase {
    func testValleyPlanProgress() throws {
        var plan = AlbumValleyPlan(albumTitle: "계곡")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testIslandPlanRemaining() throws {
        var plan = AlbumIslandPlan(albumTitle: "섬")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testLakePlanAlreadyDone() throws {
        var plan = AlbumLakePlan(albumTitle: "호수")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
