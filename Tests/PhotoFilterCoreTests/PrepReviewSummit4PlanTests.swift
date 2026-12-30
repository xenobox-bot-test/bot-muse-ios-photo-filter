import XCTest
@testable import PhotoFilterCore

final class PrepReviewSummit4PlanTests: XCTestCase {
    func testSummit4Missing() {
        var plan = AlbumSummit4Plan(albumTitle: "텐트")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testRidgeMissing() {
        var plan = AlbumFirePlan(albumTitle: "모닥불")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testPeakMissing() {
        var plan = AlbumStarCampPlan(albumTitle: "별빛야영")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
}
