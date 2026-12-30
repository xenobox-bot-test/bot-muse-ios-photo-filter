import XCTest
@testable import PhotoFilterCore

final class PrepReviewWeather3PlanTests: XCTestCase {
    func testSnowPlanSaveLoad() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PrepReviewWeather3PlanTests"))
        defaults.removePersistentDomain(forName: "PrepReviewWeather3PlanTests")
        var plan = AlbumSnowPlan(albumTitle: "눈")
        try plan.addSuggested()
        try plan.save(to: defaults, key: "snow")
        XCTAssertEqual(try AlbumSnowPlan.load(from: defaults, key: "snow"), plan)
    }
    func testRainPlanProgress() throws {
        var plan = AlbumRainPlan(albumTitle: "비")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testWindPlanRemove() throws {
        var plan = AlbumWindPlan(albumTitle: "바람")
        try plan.addSuggested()
        try plan.remove(id: plan.items[2].id)
        XCTAssertEqual(plan.items.count, 2)
    }
}
