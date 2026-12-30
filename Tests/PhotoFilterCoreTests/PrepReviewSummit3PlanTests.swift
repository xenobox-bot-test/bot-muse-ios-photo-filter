import XCTest
@testable import PhotoFilterCore

final class PrepReviewSummit3PlanTests: XCTestCase {
    func testSummit3Missing() {
        var plan = AlbumSummit3Plan(albumTitle: "산장")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testRidgeMissing() {
        var plan = AlbumCampPlan(albumTitle: "야영")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testPeakMissing() {
        var plan = AlbumLodgePlan(albumTitle: "숙소")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
}
