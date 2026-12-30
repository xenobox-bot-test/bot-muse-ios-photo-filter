import XCTest
@testable import PhotoFilterCore

final class PrepReviewCamp5PlanTests: XCTestCase {
    func testForestRoundtrip() throws {
        var plan = AlbumForestCampPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        let restored = try AlbumForestCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "숲야영")
    }
    func testLakeRoundtrip() throws {
        var plan = AlbumLakeCampPlan(albumTitle: "호수야영")
        try plan.addSuggested()
        let restored = try AlbumLakeCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "호수야영")
    }
    func testBeachRoundtrip() throws {
        var plan = AlbumBeachCampPlan(albumTitle: "해변야영")
        try plan.addSuggested()
        let restored = try AlbumBeachCampPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "해변야영")
    }
}
