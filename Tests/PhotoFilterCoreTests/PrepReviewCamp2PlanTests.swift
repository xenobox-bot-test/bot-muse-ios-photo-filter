import XCTest
@testable import PhotoFilterCore

final class PrepReviewCamp2PlanTests: XCTestCase {
    func testForestRoundtrip() throws {
        var plan = AlbumRiverCampPlan(albumTitle: "강가야영")
        try plan.addSuggested()
        let restored = try AlbumRiverCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "강가야영")
    }
    func testLakeRoundtrip() throws {
        var plan = AlbumSnowCampPlan(albumTitle: "눈야영")
        try plan.addSuggested()
        let restored = try AlbumSnowCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "눈야영")
    }
    func testBeachRoundtrip() throws {
        var plan = AlbumDesertCampPlan(albumTitle: "사막야영")
        try plan.addSuggested()
        let restored = try AlbumDesertCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "사막야영")
    }
}
