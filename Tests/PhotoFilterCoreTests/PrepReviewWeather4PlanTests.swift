import XCTest
@testable import PhotoFilterCore

final class PrepReviewWeather4PlanTests: XCTestCase {
    func testRainPlanProgress() throws {
        var plan = AlbumRainPlan(albumTitle: "비")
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
    func testWindPlanProgress() throws {
        var plan = AlbumWindPlan(albumTitle: "바람")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
}
