import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor10PlanTests: XCTestCase {
    func testStraitMissing() {
        var plan = AlbumStraitPlan(albumTitle: "해협")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testChannelMissing() {
        var plan = AlbumChannelPlan(albumTitle: "수로")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testCoastMissing() {
        var plan = AlbumCoastPlan(albumTitle: "해안")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
}
