import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor6PlanTests: XCTestCase {
    func testStraitRoundtrip() throws {
        var plan = AlbumStraitPlan(albumTitle: "해협")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumStraitPlan.decoded(plan.encoded()), plan)
    }
    func testChannelRoundtrip() throws {
        var plan = AlbumChannelPlan(albumTitle: "수로")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumChannelPlan.decoded(plan.encoded()), plan)
    }
    func testCoastRoundtrip() throws {
        var plan = AlbumCoastPlan(albumTitle: "해안")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumCoastPlan.decoded(plan.encoded()), plan)
    }
}
