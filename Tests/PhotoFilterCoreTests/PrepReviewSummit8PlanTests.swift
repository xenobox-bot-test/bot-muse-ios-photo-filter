import XCTest
@testable import PhotoFilterCore

final class PrepReviewSummit8PlanTests: XCTestCase {
    func testTentRoundtrip() throws {
        var plan = AlbumTentPlan(albumTitle: "텐트")
        try plan.addSuggested()
        let restored = try AlbumTentPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "텐트")
    }
    func testFireRoundtrip() throws {
        var plan = AlbumFirePlan(albumTitle: "모닥불")
        try plan.addSuggested()
        let restored = try AlbumFirePlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "모닥불")
    }
    func testStarCampRoundtrip() throws {
        var plan = AlbumStarCampPlan(albumTitle: "별빛야영")
        try plan.addSuggested()
        let restored = try AlbumStarCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "별빛야영")
    }
}
