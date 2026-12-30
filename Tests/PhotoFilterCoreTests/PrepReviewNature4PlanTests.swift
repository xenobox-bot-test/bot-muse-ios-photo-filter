import XCTest
@testable import PhotoFilterCore

final class PrepReviewNature4PlanTests: XCTestCase {
    func testMoonPlanProgress() throws {
        var plan = AlbumMoonPlan(albumTitle: "달")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testCloudPlanRemaining() throws {
        var plan = AlbumCloudPlan(albumTitle: "구름")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testWindPlanAlreadyDone() throws {
        var plan = AlbumWindPlan(albumTitle: "바람")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
