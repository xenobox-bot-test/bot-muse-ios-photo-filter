import XCTest
@testable import PhotoFilterCore

final class PrepReviewSky3PlanTests: XCTestCase {
    func testStarPlanSaveLoad() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PrepReviewSky3PlanTests"))
        defaults.removePersistentDomain(forName: "PrepReviewSky3PlanTests")
        var plan = AlbumStarPlan(albumTitle: "별")
        try plan.addSuggested()
        try plan.save(to: defaults, key: "star")
        XCTAssertEqual(try AlbumStarPlan.load(from: defaults, key: "star"), plan)
    }
    func testSunsetPlanProgress() throws {
        var plan = AlbumSunsetPlan(albumTitle: "노을")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testSunrisePlanRemove() throws {
        var plan = AlbumSunrisePlan(albumTitle: "일출")
        try plan.addSuggested()
        try plan.remove(id: plan.items[0].id)
        XCTAssertEqual(plan.items.count, 2)
    }
}
