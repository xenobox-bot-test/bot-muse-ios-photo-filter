import XCTest
@testable import PhotoFilterCore

final class PrepReviewCamp4PlanTests: XCTestCase {
    func testForestRoundtrip() throws {
        var plan = AlbumCanyonCampPlan(albumTitle: "협곡야영")
        try plan.addSuggested()
        let restored = try AlbumCanyonCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "협곡야영")
    }
    func testLakeRoundtrip() throws {
        var plan = AlbumGlacierCampPlan(albumTitle: "빙하야영")
        try plan.addSuggested()
        let restored = try AlbumGlacierCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "빙하야영")
    }
    func testBeachRoundtrip() throws {
        var plan = AlbumVolcanoCampPlan(albumTitle: "화산야영")
        try plan.addSuggested()
        let restored = try AlbumVolcanoCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "화산야영")
    }
}
