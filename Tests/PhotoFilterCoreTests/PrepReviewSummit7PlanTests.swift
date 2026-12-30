import XCTest
@testable import PhotoFilterCore

final class PrepReviewSummit7PlanTests: XCTestCase {
    func testSummitRoundtrip() throws {
        var plan = AlbumPeakPlan(albumTitle: "봉우리")
        try plan.addSuggested()
        let restored = try AlbumPeakPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "봉우리")
        XCTAssertEqual(restored.items.count, plan.items.count)
    }
    func testSlopeRoundtrip() throws {
        var plan = AlbumCampPlan(albumTitle: "야영")
        try plan.addSuggested()
        let restored = try AlbumCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "야영")
    }
    func testCabinRoundtrip() throws {
        var plan = AlbumLodgePlan(albumTitle: "숙소")
        try plan.addSuggested()
        let restored = try AlbumLodgePlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "숙소")
    }
}
