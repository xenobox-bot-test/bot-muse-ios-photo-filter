import XCTest
@testable import PhotoFilterCore

final class PrepReviewNature2PlanTests: XCTestCase {
    func testLakePlanSaveLoad() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PrepReviewNature2PlanTests"))
        defaults.removePersistentDomain(forName: "PrepReviewNature2PlanTests")
        var plan = AlbumLakePlan(albumTitle: "호수")
        try plan.addSuggested()
        try plan.save(to: defaults, key: "lake")
        XCTAssertEqual(try AlbumLakePlan.load(from: defaults, key: "lake"), plan)
    }
    func testIslandPlanRemainingAfterComplete() throws {
        var plan = AlbumIslandPlan(albumTitle: "섬")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testValleyPlanBlankAddThrows() {
        var plan = AlbumValleyPlan(albumTitle: "계곡")
        XCTAssertThrowsError(try plan.add(" "))
    }
}
