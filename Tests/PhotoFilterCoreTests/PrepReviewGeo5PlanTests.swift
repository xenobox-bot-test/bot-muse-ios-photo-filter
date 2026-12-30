import XCTest
@testable import PhotoFilterCore

final class PrepReviewGeo5PlanTests: XCTestCase {
    func testWaterfallRoundtrip() throws {
        var plan = AlbumWaterfallPlan(albumTitle: "폭포")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumWaterfallPlan.decoded(plan.encoded()), plan)
    }
    func testCanyonRoundtrip() throws {
        var plan = AlbumCanyonPlan(albumTitle: "협곡")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumCanyonPlan.decoded(plan.encoded()), plan)
    }
    func testGlacierRoundtrip() throws {
        var plan = AlbumGlacierPlan(albumTitle: "빙하")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumGlacierPlan.decoded(plan.encoded()), plan)
    }
}
