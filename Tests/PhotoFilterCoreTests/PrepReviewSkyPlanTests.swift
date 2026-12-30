import XCTest
@testable import PhotoFilterCore

final class PrepReviewSkyPlanTests: XCTestCase {
    func testStarPlanSuggestedIsIdempotent() throws {
        var plan = AlbumStarPlan(albumTitle: "별")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumStarPlan.suggestedTitles.count)
        XCTAssertEqual(plan.remainingTitles, AlbumStarPlan.suggestedTitles)
    }
    func testMoonPlanStorageRoundtrip() throws {
        var plan = AlbumMoonPlan(albumTitle: "달")
        try plan.add("보름달")
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PrepReviewSkyPlanTests"))
        defaults.removePersistentDomain(forName: "PrepReviewSkyPlanTests")
        try plan.save(to: defaults, key: "moon")
        XCTAssertEqual(try AlbumMoonPlan.load(from: defaults, key: "moon"), plan)
        XCTAssertNil(try AlbumMoonPlan.load(from: defaults, key: "missing"))
    }
    func testCloudPlanEmptyTitleRejectsSuggested() {
        var plan = AlbumCloudPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumCloudPlanError, .emptyAlbumTitle) }
        XCTAssertTrue(plan.items.isEmpty)
    }
}
