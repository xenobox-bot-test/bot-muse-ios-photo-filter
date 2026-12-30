import XCTest
@testable import PhotoFilterCore

final class PrepReviewWaterPlanTests: XCTestCase {
    func testRiverPlanStorageMissingKey() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PrepReviewWaterPlanTests"))
        defaults.removePersistentDomain(forName: "PrepReviewWaterPlanTests")
        XCTAssertNil(try AlbumRiverPlan.load(from: defaults, key: "missing"))
    }
    func testLakePlanSuggestedTitlesUnique() {
        XCTAssertEqual(Set(AlbumLakePlan.suggestedTitles).count, AlbumLakePlan.suggestedTitles.count)
    }
    func testIslandPlanCompleteAll() throws {
        var plan = AlbumIslandPlan(albumTitle: "섬")
        try plan.addSuggested()
        for item in plan.items { try plan.complete(id: item.id) }
        XCTAssertTrue(plan.isComplete)
        XCTAssertEqual(plan.progressText, "3/3")
    }
}
