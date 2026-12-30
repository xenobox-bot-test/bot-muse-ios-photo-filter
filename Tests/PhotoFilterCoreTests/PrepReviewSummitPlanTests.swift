import XCTest
@testable import PhotoFilterCore

final class PrepReviewSummitPlanTests: XCTestCase {
    func testSummitMissing() {
        var plan = AlbumSummitPlan(albumTitle: "정상")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testRidgeMissing() {
        var plan = AlbumRidgePlan(albumTitle: "능선")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testPeakMissing() {
        var plan = AlbumPeakPlan(albumTitle: "봉우리")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
}
