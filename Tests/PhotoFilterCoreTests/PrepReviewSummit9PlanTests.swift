import XCTest
@testable import PhotoFilterCore

final class PrepReviewSummit9PlanTests: XCTestCase {
    func testTentRoundtrip() throws {
        var plan = AlbumSummitPlan(albumTitle: "산꼭대기")
        try plan.addSuggested()
        let restored = try AlbumSummitPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "산꼭대기")
    }
    func testFireRoundtrip() throws {
        var plan = AlbumRidgePlan(albumTitle: "능선")
        try plan.addSuggested()
        let restored = try AlbumRidgePlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "능선")
    }
    func testStarCampRoundtrip() throws {
        var plan = AlbumPeakPlan(albumTitle: "봉우리")
        try plan.addSuggested()
        let restored = try AlbumPeakPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "봉우리")
    }
}
