import XCTest
@testable import PhotoFilterCore

final class PrepReviewRooftopPlanTests: XCTestCase {
    func testForestRoundtrip() throws {
        var plan = AlbumRooftopPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        let restored = try AlbumRooftopPlan.decoded(plan.encoded())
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
