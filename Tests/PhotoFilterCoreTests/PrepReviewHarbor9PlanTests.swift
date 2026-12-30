import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor9PlanTests: XCTestCase {
    func testHarborEmptyTitle() {
        XCTAssertThrowsError(try AlbumHarborPlan(albumTitle: " ").add("사진"))
    }
    func testPierMissing() {
        var plan = AlbumPierPlan(albumTitle: "부두")
        XCTAssertThrowsError(try plan.complete("없음"))
    }
    func testBayDuplicate() throws {
        var plan = AlbumBayPlan(albumTitle: "만")
        try plan.addSuggested()
        let count = plan.items.count
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, count)
    }
}
