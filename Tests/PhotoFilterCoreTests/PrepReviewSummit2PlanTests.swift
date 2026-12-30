import XCTest
@testable import PhotoFilterCore

final class PrepReviewSummit2PlanTests: XCTestCase {
    func testSummit2Missing() {
        var plan = AlbumSummit2Plan(albumTitle: "비탈")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testRidgeMissing() {
        var plan = AlbumPassPlan(albumTitle: "고개")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testPeakMissing() {
        var plan = AlbumTrailPlan(albumTitle: "산길")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
}
