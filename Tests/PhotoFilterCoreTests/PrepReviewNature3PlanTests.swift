import XCTest
@testable import PhotoFilterCore

final class PrepReviewNature3PlanTests: XCTestCase {
    func testRiverPlanSaveLoad() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PrepReviewNature3PlanTests"))
        defaults.removePersistentDomain(forName: "PrepReviewNature3PlanTests")
        var plan = AlbumRiverPlan(albumTitle: "강")
        try plan.addSuggested()
        try plan.save(to: defaults, key: "river")
        XCTAssertEqual(try AlbumRiverPlan.load(from: defaults, key: "river"), plan)
    }
    func testCloudPlanProgress() throws {
        var plan = AlbumCloudPlan(albumTitle: "구름")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testMoonPlanRemaining() throws {
        var plan = AlbumMoonPlan(albumTitle: "달")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
}
