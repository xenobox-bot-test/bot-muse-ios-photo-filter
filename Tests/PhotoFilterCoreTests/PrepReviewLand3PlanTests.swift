import XCTest
@testable import PhotoFilterCore

final class PrepReviewLand3PlanTests: XCTestCase {
    func testIslandPlanSaveLoad() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PrepReviewLand3PlanTests"))
        defaults.removePersistentDomain(forName: "PrepReviewLand3PlanTests")
        var plan = AlbumIslandPlan(albumTitle: "섬")
        try plan.addSuggested()
        try plan.save(to: defaults, key: "island")
        XCTAssertEqual(try AlbumIslandPlan.load(from: defaults, key: "island"), plan)
    }
    func testLakePlanProgress() throws {
        var plan = AlbumLakePlan(albumTitle: "호수")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testValleyPlanRemove() throws {
        var plan = AlbumValleyPlan(albumTitle: "계곡")
        try plan.addSuggested()
        try plan.remove(id: plan.items[1].id)
        XCTAssertEqual(plan.items.count, 2)
    }
}
