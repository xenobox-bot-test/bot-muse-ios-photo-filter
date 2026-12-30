import XCTest
@testable import PhotoFilterCore

final class PrepReviewSun2PlanTests: XCTestCase {
    func testSunsetPlanAlreadyDoneThrows() throws {
        var plan = AlbumSunsetPlan(albumTitle: "노을")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[0].id)) { XCTAssertEqual($0 as? AlbumSunsetPlanError, .alreadyDone) }
    }
    func testSunrisePlanTrimTitle() {
        XCTAssertEqual(AlbumSunrisePlan(albumTitle: "  아침  ").albumTitle, "아침")
    }
    func testRiverPlanEmptyItemFiltered() {
        let plan = AlbumRiverPlan(albumTitle: "강", items: [AlbumRiverPlanItem(title: " ")])
        XCTAssertTrue(plan.items.isEmpty)
    }
}
