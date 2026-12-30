import XCTest
@testable import PhotoFilterCore

final class PrepReviewGeo6PlanTests: XCTestCase {
    func testVolcanoRoundtrip() throws {
        var plan = AlbumVolcanoPlan(albumTitle: "화산")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumVolcanoPlan.decoded(plan.encoded()), plan)
    }
    func testCaveRoundtrip() throws {
        var plan = AlbumCavePlan(albumTitle: "동굴")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumCavePlan.decoded(plan.encoded()), plan)
    }
    func testCliffRoundtrip() throws {
        var plan = AlbumCliffPlan(albumTitle: "절벽")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumCliffPlan.decoded(plan.encoded()), plan)
    }
}
