import XCTest
@testable import PhotoFilterCore

final class PrepReviewLandPlanTests: XCTestCase {
    func testValleyPlanSuggestedUnique() {
        XCTAssertEqual(Set(AlbumValleyPlan.suggestedTitles).count, AlbumValleyPlan.suggestedTitles.count)
    }
    func testIslandPlanBlankTitleRejectsAdd() {
        var plan = AlbumIslandPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("등대")) { XCTAssertEqual($0 as? AlbumIslandPlanError, .emptyAlbumTitle) }
    }
    func testLakePlanRemainingTitles() throws {
        var plan = AlbumLakePlan(albumTitle: "호수")
        try plan.addSuggested()
        XCTAssertEqual(plan.remainingTitles, AlbumLakePlan.suggestedTitles)
    }
}
