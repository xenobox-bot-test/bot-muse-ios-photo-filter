import XCTest
@testable import PhotoFilterCore

final class PrepReviewSummit6PlanTests: XCTestCase {
    func testSummitRoundtrip() throws {
        var plan = AlbumRidgePlan(albumTitle: "능선")
        try plan.addSuggested()
        let restored = try AlbumRidgePlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "능선")
        XCTAssertEqual(restored.items.count, plan.items.count)
    }
    func testSlopeRoundtrip() throws {
        var plan = AlbumPassPlan(albumTitle: "고개")
        try plan.addSuggested()
        let restored = try AlbumPassPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "고개")
    }
    func testCabinRoundtrip() throws {
        var plan = AlbumTrailPlan(albumTitle: "산길")
        try plan.addSuggested()
        let restored = try AlbumTrailPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "산길")
    }
}
