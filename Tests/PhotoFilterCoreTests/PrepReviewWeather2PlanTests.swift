import XCTest
@testable import PhotoFilterCore

final class PrepReviewWeather2PlanTests: XCTestCase {
    func testRainPlanSaveLoad() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PrepReviewWeather2PlanTests"))
        defaults.removePersistentDomain(forName: "PrepReviewWeather2PlanTests")
        var plan = AlbumRainPlan(albumTitle: "비")
        try plan.addSuggested()
        try plan.save(to: defaults, key: "rain")
        XCTAssertEqual(try AlbumRainPlan.load(from: defaults, key: "rain"), plan)
    }
    func testSnowPlanRemove() throws {
        var plan = AlbumSnowPlan(albumTitle: "눈")
        try plan.addSuggested()
        try plan.remove(id: plan.items[0].id)
        XCTAssertEqual(plan.items.count, 2)
    }
    func testWindPlanCompleteAll() throws {
        var plan = AlbumWindPlan(albumTitle: "바람")
        try plan.addSuggested()
        for item in plan.items { try plan.complete(id: item.id) }
        XCTAssertTrue(plan.isComplete)
    }
}
