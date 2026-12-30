import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor9PlanTests: XCTestCase {
    func testHarborEmptyTitle() {
        var plan = AlbumHarborPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("사진"))
    }
    func testPierMissing() {
        var plan = AlbumPierPlan(albumTitle: "부두")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testBayDuplicate() throws {
        var plan = AlbumBayPlan(albumTitle: "만")
        try plan.addSuggested()
        let count = plan.items.count
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, count)
    }
}
