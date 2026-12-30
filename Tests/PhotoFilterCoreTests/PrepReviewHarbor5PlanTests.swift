import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor5PlanTests: XCTestCase {
    func testHarborRoundtrip() throws {
        var plan = AlbumHarborPlan(albumTitle: "항구")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumHarborPlan.decoded(plan.encoded()), plan)
    }
    func testPierRoundtrip() throws {
        var plan = AlbumPierPlan(albumTitle: "부두")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumPierPlan.decoded(plan.encoded()), plan)
    }
    func testBayRoundtrip() throws {
        var plan = AlbumBayPlan(albumTitle: "만")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumBayPlan.decoded(plan.encoded()), plan)
    }
}
