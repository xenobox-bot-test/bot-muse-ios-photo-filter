import XCTest
@testable import PhotoFilterCore

final class PrepReviewCamp3PlanTests: XCTestCase {
    func testForestRoundtrip() throws {
        var plan = AlbumIslandCampPlan(albumTitle: "섬야영")
        try plan.addSuggested()
        let restored = try AlbumIslandCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "섬야영")
    }
    func testLakeRoundtrip() throws {
        var plan = AlbumMountainCampPlan(albumTitle: "산야영")
        try plan.addSuggested()
        let restored = try AlbumMountainCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "산야영")
    }
    func testBeachRoundtrip() throws {
        var plan = AlbumValleyCampPlan(albumTitle: "계곡야영")
        try plan.addSuggested()
        let restored = try AlbumValleyCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "계곡야영")
    }
}
