import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarborPlanTests: XCTestCase {
    func testHarborProgress() throws {
        var plan = AlbumHarborPlan(albumTitle: "항구")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testPierRemaining() throws {
        var plan = AlbumPierPlan(albumTitle: "부두")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testBayAlreadyDone() throws {
        var plan = AlbumBayPlan(albumTitle: "만")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
