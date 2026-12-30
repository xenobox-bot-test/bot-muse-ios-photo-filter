import XCTest
@testable import PhotoFilterCore

final class PrepReviewLand2PlanTests: XCTestCase {
    func testValleyPlanSaveLoad() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PrepReviewLand2PlanTests"))
        defaults.removePersistentDomain(forName: "PrepReviewLand2PlanTests")
        var plan = AlbumValleyPlan(albumTitle: "계곡")
        try plan.addSuggested()
        try plan.save(to: defaults, key: "valley")
        XCTAssertEqual(try AlbumValleyPlan.load(from: defaults, key: "valley"), plan)
    }
    func testIslandPlanProgress() throws {
        var plan = AlbumIslandPlan(albumTitle: "섬")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testLakePlanAlreadyDone() throws {
        var plan = AlbumLakePlan(albumTitle: "호수")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[0].id))
    }
}
